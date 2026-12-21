"""Compile-time reflection and retroactive-conformance formatting engine.

This module implements unified value formatting using Mojo's compile-time
reflection (`reflect[T]`) and retroactive trait conformance (`__extension` +
`conforms_to` + `downcast`).

Dispatch order (resolved entirely at compile time):
1. User-defined `PrettyPrintable` trait override.
2. String types (`String`, `StaticString`, `StringSpan`, `StringLiteral`).
3. `Bool`, `Int`, `UInt`.
4. Retroactively extended stdlib types via `_PrettyEmit` (`SIMD`, `List`,
   `Optional`, `Dict`, `Set`, `Span`, `Tuple`) — checked BEFORE
   `reflect[T].is_struct()` so container internals are never leaked.
5. Arbitrary structs via `reflect[T]` field iteration.
6. `Writable` fallback for non-struct or opaque types.
7. `<unknown>` placeholder when no formatting path applies.
"""

from std.builtin.rebind import downcast
from std.collections import Dict, List, Optional, Set
from std.format import Writable

from .config import (
    PrettyPrinter,
    _format_quoted_string,
    _format_type_name,
    _layout_braced_entries,
    _layout_sequence,
    _style_bool,
    _style_dim,
    _style_key,
    _style_number,
    _style_type,
)
from .traits import PrettyPrintable


trait _PrettyEmit:
    """Internal formatting hook for retroactively extended stdlib types."""

    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        ...


# =============================================================================
# Retroactive conformances for stdlib numeric & string-view types
# =============================================================================


__extension StringSpan(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        return _format_quoted_string(self.as_bytes(), pp)


__extension StringLiteral(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        return _format_quoted_string(StaticString(self).as_bytes(), pp)


__extension SIMD(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        comptime if Self.length == 1:
            comptime if Self.dtype == DType.bool:
                var txt = String("true") if self[0] else String("false")
                return _style_bool(txt, pp)
            else:
                return _style_number(String(self[0]), pp)
        else:
            if depth >= pp.max_depth:
                return _style_dim("...", pp)
            var items = List[String]()
            var shown = 0
            comptime for lane in range(Self.length):
                if shown < pp.max_items:
                    comptime if Self.dtype == DType.bool:
                        var txt = String("true") if self[lane] else String(
                            "false"
                        )
                        items.append(_style_bool(txt, pp))
                    else:
                        items.append(_style_number(String(self[lane]), pp))
                    shown += 1
            var truncated = shown < Self.length
            return _layout_sequence("[", "]", items, truncated, pp, depth)


# =============================================================================
# Retroactive conformances for stdlib containers
# =============================================================================


__extension List(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        if depth >= pp.max_depth:
            return _style_dim("...", pp)
        var n = len(self)
        if n == 0:
            return "[]"
        var limit = pp.max_items if pp.max_items >= 0 else 0
        var count = n if n < limit else limit
        var items = List[String](capacity=count)
        for i in range(count):
            items.append(
                _format_value(self[i], pp, depth + 1, append_type=False)
            )
        var truncated = count < n
        return _layout_sequence("[", "]", items, truncated, pp, depth)


__extension Span(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        if depth >= pp.max_depth:
            return _style_dim("...", pp)
        var n = len(self)
        if n == 0:
            return "[]"
        var limit = pp.max_items if pp.max_items >= 0 else 0
        var count = n if n < limit else limit
        var items = List[String](capacity=count)
        comptime if Self.address_space == AddressSpace.generic:
            var generic_span = rebind[Span[Self.T, Self.origin]](self)
            for i in range(count):
                items.append(
                    _format_value(
                        generic_span[i], pp, depth + 1, append_type=False
                    )
                )
        else:
            return _style_dim("<Span>", pp)
        var truncated = count < n
        return _layout_sequence("[", "]", items, truncated, pp, depth)


__extension Optional(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        if not self:
            return _style_dim("null", pp)
        return _format_value(self.value(), pp, depth, append_type=False)


def _sort_key_value_pairs(mut keys: List[String], mut entries: List[String]):
    """Insertion-sort `(keys, entries)` in place by `keys` lexicographically."""
    var n = len(keys)
    for i in range(1, n):
        var k = keys[i]
        var e = entries[i]
        var j = i - 1
        while j >= 0 and keys[j] > k:
            keys[j + 1] = keys[j]
            entries[j + 1] = entries[j]
            j -= 1
        keys[j + 1] = k
        entries[j + 1] = e


__extension Dict(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        if depth >= pp.max_depth:
            return _style_dim("...", pp)
        var n = len(self)
        if n == 0:
            return "{}"

        var limit = pp.max_items if pp.max_items >= 0 else 0

        if pp.sort_keys:
            var all_keys = List[String](capacity=n)
            var all_entries = List[String](capacity=n)
            for entry in self.items():
                var k_plain = _format_value(
                    entry.key,
                    PrettyPrinter(
                        indent=pp.indent,
                        max_depth=pp.max_depth,
                        max_items=pp.max_items,
                        show_types=False,
                        compact=True,
                        width=0,
                        color=False,
                    ),
                    depth + 1,
                    append_type=False,
                )
                var k_rendered = _format_value(
                    entry.key, pp, depth + 1, append_type=False
                )
                var v_rendered = _format_value(
                    entry.value, pp, depth + 1, append_type=pp.show_types
                )
                all_keys.append(k_plain^)
                all_entries.append(k_rendered + ": " + v_rendered)
            _sort_key_value_pairs(all_keys, all_entries)
            var count = n if n < limit else limit
            var trimmed = List[String](capacity=count)
            for i in range(count):
                trimmed.append(all_entries[i])
            return _layout_braced_entries("", trimmed, count < n, pp, depth)

        var entries = List[String]()
        var shown = 0
        for entry in self.items():
            if shown >= limit:
                break
            var k_rendered = _format_value(
                entry.key, pp, depth + 1, append_type=False
            )
            var v_rendered = _format_value(
                entry.value, pp, depth + 1, append_type=pp.show_types
            )
            entries.append(k_rendered + ": " + v_rendered)
            shown += 1
        return _layout_braced_entries("", entries, shown < n, pp, depth)


__extension Set(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        if depth >= pp.max_depth:
            return _style_dim("...", pp)
        var n = len(self)
        if n == 0:
            return "Set{}"
        var limit = pp.max_items if pp.max_items >= 0 else 0
        var items = List[String]()
        var shown = 0
        for elem in self:
            if shown >= limit:
                break
            items.append(_format_value(elem, pp, depth + 1, append_type=False))
            shown += 1
        var prefix = _style_type("Set", pp) + "{"
        return _layout_sequence(prefix, "}", items, shown < n, pp, depth)


__extension Tuple(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        if depth >= pp.max_depth:
            return _style_dim("...", pp)
        comptime n = Self.__len__()
        comptime if n == 0:
            return "()"
        var limit = pp.max_items if pp.max_items >= 0 else 0
        var items = List[String]()
        var shown = 0
        comptime for idx in range(n):
            if shown < limit:
                items.append(
                    _format_value(self[idx], pp, depth + 1, append_type=False)
                )
                shown += 1
        var truncated = shown < n
        comptime if n == 1:
            if not truncated and len(items) == 1:
                return "(" + items[0] + ",)"
        return _layout_sequence("(", ")", items, truncated, pp, depth)


# =============================================================================
# Core compile-time dispatch & struct reflection
# =============================================================================


def _append_type_if_needed[
    T: AnyType
](rendered: String, pp: PrettyPrinter, append_type: Bool) -> String:
    """Optionally append ` <TypeName>` to `rendered`."""
    if not append_type:
        return rendered
    comptime tname = reflect[T].name()
    var label = "<" + _format_type_name(tname) + ">"
    return rendered + " " + _style_type(label, pp)


def _format_value[
    T: AnyType
](value: T, pp: PrettyPrinter, depth: Int, append_type: Bool,) -> String:
    """Format any value using compile-time trait and reflection dispatch."""
    comptime if conforms_to(T, PrettyPrintable):
        var rendered = rebind[downcast[T, PrettyPrintable]](
            value
        ).pretty_format(pp, depth)
        return _append_type_if_needed[T](rendered, pp, append_type)
    elif T == String:
        var rendered = _format_quoted_string(
            rebind[String](value).as_bytes(), pp
        )
        return _append_type_if_needed[T](rendered, pp, append_type)
    elif T == StaticString:
        var rendered = _format_quoted_string(
            rebind[StaticString](value).as_bytes(), pp
        )
        return _append_type_if_needed[T](rendered, pp, append_type)
    elif T == Bool:
        var txt = String("true") if rebind[Bool](value) else String("false")
        var rendered = _style_bool(txt, pp)
        return _append_type_if_needed[T](rendered, pp, append_type)
    elif T == Int:
        var rendered = _style_number(String(rebind[Int](value)), pp)
        return _append_type_if_needed[T](rendered, pp, append_type)
    elif T == UInt:
        var rendered = _style_number(String(rebind[UInt](value)), pp)
        return _append_type_if_needed[T](rendered, pp, append_type)
    elif conforms_to(T, _PrettyEmit):
        var rendered = rebind[downcast[T, _PrettyEmit]](value)._emit_pretty(
            pp, depth
        )
        return _append_type_if_needed[T](rendered, pp, append_type)
    elif reflect[T].is_struct():
        var rendered = _format_struct[T](value, pp, depth)
        return _append_type_if_needed[T](rendered, pp, append_type)
    elif conforms_to(T, Writable):
        var buf = String()
        rebind[downcast[T, Writable]](value).write_to(buf)
        return _append_type_if_needed[T](buf, pp, append_type)
    else:
        var rendered = _style_dim("<unknown>", pp)
        return _append_type_if_needed[T](rendered, pp, append_type)


def _format_struct[
    T: AnyType
](value: T, pp: PrettyPrinter, depth: Int) -> String:
    """Format an arbitrary struct by reflecting over its fields at compile time.
    """
    if depth >= pp.max_depth:
        return _style_dim("...", pp)

    comptime field_count = reflect[T].field_count()
    comptime field_names = reflect[T].field_names()
    comptime field_types = reflect[T].field_types()
    comptime struct_name = reflect[T].name()

    var prefix = String("")
    if pp.show_struct_names:
        prefix = _style_type(_format_type_name(struct_name), pp)

    comptime if field_count == 0:
        if prefix.byte_length() > 0:
            return prefix + " {}"
        return "{}"

    var limit = pp.max_items if pp.max_items >= 0 else 0
    var entries = List[String]()
    var shown = 0

    comptime for idx in range(field_count):
        if shown < limit:
            comptime field_name = field_names[idx]
            comptime field_type = field_types[idx]
            ref field = reflect[T].field_ref[idx](value)
            var key = _style_key(String(field_name), pp)
            var val = _format_value[field_type](
                rebind[field_type](field),
                pp,
                depth + 1,
                append_type=pp.show_types,
            )
            entries.append(key + ": " + val)
            shown += 1

    var truncated = shown < field_count
    return _layout_braced_entries(prefix, entries, truncated, pp, depth)
