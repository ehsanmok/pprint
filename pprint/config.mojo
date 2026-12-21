"""Configuration, ANSI styling, string escaping, and layout helpers for pprint.

This module defines `PrettyPrinter`, the central configuration struct shared by
`pprint()`, `pformat()`, `pwrite()`, and custom `PrettyPrintable` implementations,
together with internal helpers for string escaping, type-name cleanup, ANSI color
styling, and width-aware sequence/mapping layout.
"""

from std.collections import List


struct PrettyPrinter(ImplicitlyCopyable):
    """Configuration for pretty printing, inspired by Python's `pprint.PrettyPrinter`.

    Create an instance with custom formatting options and pass it to `pprint()`,
    `pformat()`, or `pwrite()`. All options have sensible defaults so
    `PrettyPrinter()` works out of the box.

    Example:
    ```mojo
    from pprint import PrettyPrinter, pprint

    # Default multi-line formatting
    pprint(my_struct)

    # Compact single-line formatting with 60-column wrapping
    pprint(my_struct, PrettyPrinter(compact=True, width=60))

    # Colored output with struct names and type annotations
    var pp = PrettyPrinter(color=True, show_struct_names=True, show_types=True)
    pprint(my_struct, pp)
    ```
    """

    var indent: Int
    """Number of spaces per indentation level."""
    var max_depth: Int
    """Maximum nesting depth before truncating with `...`."""
    var max_items: Int
    """Maximum number of fields or container elements shown before `...`."""
    var show_types: Bool
    """Whether to append type annotations (e.g. `<Int>`) after values."""
    var compact: Bool
    """Whether to format structs and containers compactly (single-line / packed)."""
    var width: Int
    """Target maximum line width for inline vs. multi-line wrapping (`0` = unlimited)."""
    var color: Bool
    """Whether to colorize output with ANSI terminal escape codes."""
    var show_struct_names: Bool
    """Whether to prefix struct braces with the struct type name (e.g. `Person { ... }`)."""
    var sort_keys: Bool
    """Whether to sort `Dict` entries lexicographically by formatted key."""

    def __init__(
        out self,
        indent: Int = 2,
        max_depth: Int = 6,
        max_items: Int = 64,
        show_types: Bool = False,
        compact: Bool = False,
        width: Int = 80,
        color: Bool = False,
        show_struct_names: Bool = False,
        sort_keys: Bool = False,
    ):
        """Initialize a `PrettyPrinter` with the given formatting options.

        Args:
            indent: Number of spaces per indentation level. Default: `2`.
            max_depth: Maximum nesting depth before showing `...`. Default: `6`.
            max_items: Maximum fields or elements shown per struct/container. Default: `64`.
            show_types: Append type annotations like `<Int>`. Default: `False`.
            compact: Format structs and containers compactly on fewer lines. Default: `False`.
            width: Target line width for wrapping (`0` disables width limits). Default: `80`.
            color: Enable ANSI syntax highlighting for terminals. Default: `False`.
            show_struct_names: Prefix struct braces with the struct's name. Default: `False`.
            sort_keys: Sort `Dict` entries by formatted key. Default: `False`.
        """
        self.indent = indent
        self.max_depth = max_depth
        self.max_items = max_items
        self.show_types = show_types
        self.compact = compact
        self.width = width
        self.color = color
        self.show_struct_names = show_struct_names
        self.sort_keys = sort_keys


# =============================================================================
# ANSI styling helpers
# =============================================================================

comptime _ANSI_RESET: StaticString = "\x1b[0m"
comptime _ANSI_DIM: StaticString = "\x1b[2m"
comptime _ANSI_GREEN: StaticString = "\x1b[32m"
comptime _ANSI_YELLOW: StaticString = "\x1b[33m"
comptime _ANSI_MAGENTA: StaticString = "\x1b[35m"
comptime _ANSI_CYAN: StaticString = "\x1b[36m"
comptime _ANSI_DIM_BLUE: StaticString = "\x1b[2;34m"


def _style(text: String, code: StaticString, enabled: Bool) -> String:
    """Wrap `text` in an ANSI escape code when `enabled` is True."""
    if not enabled:
        return text
    return String(code) + text + String(_ANSI_RESET)


def _style_key(text: String, pp: PrettyPrinter) -> String:
    """Colorize a struct field name."""
    return _style(text, _ANSI_CYAN, pp.color)


def _style_string(text: String, pp: PrettyPrinter) -> String:
    """Colorize a quoted string literal."""
    return _style(text, _ANSI_GREEN, pp.color)


def _style_number(text: String, pp: PrettyPrinter) -> String:
    """Colorize a numeric value."""
    return _style(text, _ANSI_YELLOW, pp.color)


def _style_bool(text: String, pp: PrettyPrinter) -> String:
    """Colorize a boolean literal."""
    return _style(text, _ANSI_MAGENTA, pp.color)


def _style_dim(text: String, pp: PrettyPrinter) -> String:
    """Colorize dimmed tokens (`null`, `...`, `<unknown>`)."""
    return _style(text, _ANSI_DIM, pp.color)


def _style_type(text: String, pp: PrettyPrinter) -> String:
    """Colorize type annotations and struct name headers."""
    return _style(text, _ANSI_DIM_BLUE, pp.color)


def _visible_len(text: String) -> Int:
    """Return the visible character length of `text`, ignoring ANSI CSI codes.
    """
    var raw = text.as_bytes()
    var n = len(raw)
    var i = 0
    var count = 0
    while i < n:
        var b = raw[i]
        # Skip ANSI CSI sequence: ESC '[' ... final byte in 0x40..0x7E
        if b == 0x1B and i + 1 < n and raw[i + 1] == 0x5B:
            i += 2
            while i < n:
                var c = raw[i]
                i += 1
                if c >= 0x40 and c <= 0x7E:
                    break
            continue
        # Count UTF-8 codepoint start bytes (skip continuation bytes 10xxxxxx)
        if (b & 0xC0) != 0x80:
            count += 1
        i += 1
    return count


def _indent(spaces: Int, depth: Int) -> String:
    """Create an indentation string for `depth` levels."""
    if spaces <= 0 or depth <= 0:
        return ""
    return " " * (spaces * depth)


# =============================================================================
# String escaping
# =============================================================================

comptime _HEX_DIGITS: StaticString = "0123456789abcdef"


def _escape_string_bytes(raw: Span[UInt8, _]) -> String:
    """Escape a UTF-8 byte span into a double-quoted string literal."""
    var n = len(raw)
    var out = String(capacity_bytes=n + 2)
    out += '"'
    var start = 0
    var i = 0
    var hex_bytes = _HEX_DIGITS.as_bytes()
    while i < n:
        var b = raw[i]
        var needs_escape = (
            b == 0x22  # "
            or b == 0x5C  # \
            or b < 0x20  # ASCII control chars
            or b == 0x7F  # DEL
        )
        if needs_escape:
            if i > start:
                out += String(unsafe_from_utf8=raw[start:i])
            if b == 0x22:
                out += '\\"'
            elif b == 0x5C:
                out += "\\\\"
            elif b == 0x0A:
                out += "\\n"
            elif b == 0x0D:
                out += "\\r"
            elif b == 0x09:
                out += "\\t"
            else:
                var hi = Int((b >> 4) & 0x0F)
                var lo = Int(b & 0x0F)
                out += "\\x"
                out += String(unsafe_from_utf8=hex_bytes[hi : hi + 1])
                out += String(unsafe_from_utf8=hex_bytes[lo : lo + 1])
            start = i + 1
        i += 1
    if start < n:
        out += String(unsafe_from_utf8=raw[start:n])
    out += '"'
    return out^


def _format_quoted_string(raw: Span[UInt8, _], pp: PrettyPrinter) -> String:
    """Escape, quote, and optionally colorize a UTF-8 byte span."""
    return _style_string(_escape_string_bytes(raw), pp)


# =============================================================================
# Type name normalization
# =============================================================================


def _strip_module_prefix(name: String) -> String:
    """Strip leading module qualifiers while preserving generic arguments."""
    var bracket = name.find("[")
    if bracket:
        var idx = bracket.value()
        var head = String(name[byte=:idx])
        var tail = String(name[byte=idx:])
        var dot_pos = -1
        var head_bytes = head.as_bytes()
        for i in range(len(head_bytes)):
            if head_bytes[i] == 0x2E:  # '.'
                dot_pos = i
        if dot_pos >= 0:
            var trimmed = String(head[byte = dot_pos + 1 :])
            head = trimmed^
        return head + tail

    var dot_pos = -1
    var name_bytes = name.as_bytes()
    for i in range(len(name_bytes)):
        if name_bytes[i] == 0x2E:  # '.'
            dot_pos = i
    if dot_pos >= 0:
        return String(name[byte = dot_pos + 1 :])
    return name


def _format_type_name(name: StaticString) -> String:
    """Format a reflected type name into a clean human-readable label.

    Normalizes scalar SIMD aliases (`SIMD[DType.int, 1]` -> `Int`,
    `SIMD[DType.float64, 1]` -> `Float64`, `SIMD[DType.uint8, 1]` -> `UInt8`,
    etc.), simplifies multi-lane SIMD names, and strips module prefixes.
    """
    var type_str = String(name)

    # Exact scalar SIMD aliases (width 1)
    if type_str == "SIMD[DType.int, 1]":
        return "Int"
    if type_str == "SIMD[DType.uint, 1]":
        return "UInt"
    if type_str == "SIMD[DType.bool, 1]":
        return "Bool"
    if type_str == "SIMD[DType.float64, 1]":
        return "Float64"
    if type_str == "SIMD[DType.float32, 1]":
        return "Float32"
    if type_str == "SIMD[DType.float16, 1]":
        return "Float16"
    if type_str == "SIMD[DType.bfloat16, 1]":
        return "BFloat16"
    if type_str == "SIMD[DType.int64, 1]":
        return "Int64"
    if type_str == "SIMD[DType.int32, 1]":
        return "Int32"
    if type_str == "SIMD[DType.int16, 1]":
        return "Int16"
    if type_str == "SIMD[DType.int8, 1]":
        return "Int8"
    if type_str == "SIMD[DType.uint64, 1]":
        return "UInt64"
    if type_str == "SIMD[DType.uint32, 1]":
        return "UInt32"
    if type_str == "SIMD[DType.uint16, 1]":
        return "UInt16"
    if type_str == "SIMD[DType.uint8, 1]":
        return "UInt8"

    # Multi-lane SIMD: drop `DType.` prefix for readability
    if type_str.startswith("SIMD[DType."):
        return type_str.replace("DType.", "")

    return _strip_module_prefix(type_str)


# =============================================================================
# Width-aware sequence & mapping layout helpers
# =============================================================================


def _has_newline(s: String) -> Bool:
    """Return True if `s` contains a newline character."""
    return "\n" in s


def _layout_sequence(
    open_delim: String,
    close_delim: String,
    items: List[String],
    truncated: Bool,
    pp: PrettyPrinter,
    depth: Int,
    pad_inline: Bool = False,
) -> String:
    """Format a sequence of rendered item strings with width-aware wrapping.

    - Inline when all items are single-line and fit within `pp.width` (or `pp.width <= 0`).
    - When `pp.compact` is True and the single line overflows `pp.width`, packs multiple
      items per line up to `pp.width`.
    - Otherwise expands to one item per indented line.
    """
    var count = len(items)
    if count == 0 and not truncated:
        return open_delim + close_delim

    var ellipsis = _style_dim("...", pp)
    var pad = String(" ") if pad_inline else String("")

    # Check if all items are single-line
    var any_multiline = False
    for i in range(count):
        if _has_newline(items[i]):
            any_multiline = True
            break

    # Compute inline candidate length
    if not any_multiline:
        var inline_len = (
            _visible_len(open_delim)
            + _visible_len(close_delim)
            + pad.byte_length() * 2
        )
        for i in range(count):
            if i > 0:
                inline_len += 2  # ", "
            inline_len += _visible_len(items[i])
        if truncated:
            if count > 0:
                inline_len += 2
            inline_len += 3  # "..."

        var current_indent = (
            pp.indent * depth if (pp.indent > 0 and depth > 0) else 0
        )
        var fits = pp.width <= 0 or (current_indent + inline_len <= pp.width)
        if fits:
            var out = open_delim + pad
            for i in range(count):
                if i > 0:
                    out += ", "
                out += items[i]
            if truncated:
                if count > 0:
                    out += ", "
                out += ellipsis
            out += pad + close_delim
            return out^

        # Compact packed wrapping across lines when width is exceeded
        if pp.compact and pp.width > 0:
            var child_indent_str = _indent(pp.indent, depth + 1)
            var child_indent_len = child_indent_str.byte_length()
            var out = open_delim + "\n" + child_indent_str
            var line_len = child_indent_len
            var first_on_line = True
            for i in range(count):
                var item_len = _visible_len(items[i])
                var is_last = (i == count - 1) and not truncated
                var trailing = 0 if is_last else 1  # comma
                if not first_on_line and (
                    line_len + 2 + item_len + trailing > pp.width
                ):
                    out += ",\n" + child_indent_str
                    line_len = child_indent_len
                elif not first_on_line:
                    out += ", "
                    line_len += 2
                out += items[i]
                line_len += item_len
                first_on_line = False
            if truncated:
                if not first_on_line and (line_len + 2 + 3 > pp.width):
                    out += ",\n" + child_indent_str
                elif not first_on_line:
                    out += ", "
                out += ellipsis
            out += "\n" + _indent(pp.indent, depth) + close_delim
            return out^

    # Standard multi-line expansion: one item per indented line
    var child_indent = _indent(pp.indent, depth + 1)
    var out = open_delim + "\n"
    for i in range(count):
        if i > 0:
            out += ",\n"
        out += child_indent + items[i]
    if truncated:
        if count > 0:
            out += ",\n"
        out += child_indent + ellipsis
    out += "\n" + _indent(pp.indent, depth) + close_delim
    return out^


def _layout_braced_entries(
    prefix: String,
    entries: List[String],
    truncated: Bool,
    pp: PrettyPrinter,
    depth: Int,
) -> String:
    """Format braced `key: value` entries (structs and dicts).

    - When `pp.compact` is False (default): formats multi-line with one entry per line
      (preserving predictable struct/dict readability and v0.x compatibility).
    - When `pp.compact` is True: formats inline `{ k: v, ... }` if it fits `pp.width`,
      or wraps compactly across lines up to `pp.width`.
    """
    var count = len(entries)
    if count == 0 and not truncated:
        if prefix.byte_length() > 0:
            return prefix + " {}"
        return "{}"

    var open_delim = prefix + " {" if prefix.byte_length() > 0 else String("{")
    if pp.compact:
        return _layout_sequence(
            open_delim,
            "}",
            entries,
            truncated,
            pp,
            depth,
            pad_inline=True,
        )

    var ellipsis = _style_dim("...", pp)
    var child_indent = _indent(pp.indent, depth + 1)
    var out = open_delim + "\n"
    for i in range(count):
        if i > 0:
            out += ",\n"
        out += child_indent + entries[i]
    if truncated:
        if count > 0:
            out += ",\n"
        out += child_indent + ellipsis
    out += "\n" + _indent(pp.indent, depth) + "}"
    return out^
