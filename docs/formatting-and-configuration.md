---
title: Formatting & Configuration
section: Guides
order: 2
summary: Complete guide to PrettyPrinter options — indent, width, compact, color, max_depth, max_items, show_types, show_struct_names, and sort_keys.
---

# Formatting & configuration

All formatting behavior is controlled by `PrettyPrinter`, an `ImplicitlyCopyable` configuration struct with predictable defaults. The same value can be rendered for readable diffs, compact log lines, type debugging, or bounded previews:

![One struct rendered with four PrettyPrinter presets](diagrams/formatting-presets.excalidraw.svg)

## Option reference

| Option | Type | Default | Description |
|---|---|---|---|
| `indent` | `Int` | `2` | Spaces per indentation level (`0` disables leading spaces). |
| `max_depth` | `Int` | `6` | Maximum nesting depth for structs and containers before emitting `...`. |
| `max_items` | `Int` | `64` | Maximum fields or elements shown per struct or container before emitting `...`. |
| `show_types` | `Bool` | `False` | Append normalized type annotations like `<Int>`, `<Float64>`, or `<List[String]>`. |
| `compact` | `Bool` | `False` | Format structs and containers inline, or pack multiple items per line up to `width`. |
| `width` | `Int` | `80` | Target column width for inline vs. multi-line wrapping (`0` disables wrapping). |
| `color` | `Bool` | `False` | Emit ANSI terminal escape codes for keys, strings, numbers, booleans, types, and dim tokens. |
| `show_struct_names` | `Bool` | `False` | Prefix struct braces with the normalized struct name (e.g. `Person { ... }`). |
| `sort_keys` | `Bool` | `False` | Sort `Dict` entries lexicographically by formatted key for deterministic output. |

## Width-aware wrapping and `compact`

`width` and `compact` work together to keep output readable without breaking predictable struct diffs:

- **Default (`compact=False, width=80`)**:
  - Structs and `Dict`s format one entry per line for clear field alignment.
  - Sequences (`List`, `Span`, `Set`, `Tuple`, multi-lane `SIMD`) stay inline (`[1, 2, 3, 4]`) when all elements are single-line and fit within `width` at the current indentation level, and automatically expand to one element per line when they overflow.
- **Compact (`compact=True`)**:
  - Structs and `Dict`s collapse to `{ city: "Paris", zip: 75001 }` when they fit within `width`.
  - When a struct or sequence exceeds `width`, items are packed across multiple lines up to `width` (similar to Python's `pprint.PrettyPrinter(compact=True, width=...)`).
- **Unlimited width (`width=0`)**:
  - Disables column-width line breaks for flat sequences and compact structs.

```mojo
from std.collections import List
from pprint import PrettyPrinter, pprint

var samples: List[Int] = [1, 2, 3, 4, 5, 8, 13, 21, 34, 55, 89]

# Expands one item per line when exceeding width=24
pprint(samples, PrettyPrinter(width=24))

# Packs multiple items per line up to width=24
pprint(samples, PrettyPrinter(compact=True, width=24))
```

Compact packed output:

```text
[
  1, 2, 3, 4, 5, 8,
  13, 21, 34, 55, 89
]
```

## Truncation guards (`max_depth` and `max_items`)

Use `max_depth` and `max_items` to bound log output on large or deeply nested values:

```mojo
# Limit nesting to 2 levels
pprint(deep_tree, PrettyPrinter(max_depth=2))

# Show at most 3 fields/elements per struct or container
pprint(large_payload, PrettyPrinter(max_items=3))
```

`max_items=0` cleanly displays `{\n  ...\n}` (or `{ ... }` in compact mode) for non-empty structs and `[...]` for non-empty lists without stray commas.

## Struct headers and type annotations

Combine `show_struct_names=True` and `show_types=True` when debugging generic structs or mixed numeric widths:

```mojo
pprint(person, PrettyPrinter(show_struct_names=True, show_types=True))
```

```text
Person {
  name: "Ada" <String>,
  age: 36 <Int>,
  score: 95.5 <Float64>,
  tags: ["math", "computing"] <List[String]>,
  address: Address {
    city: "London" <String>,
    zip: 12345 <Int>
  } <Address>
}
```

## ANSI syntax coloring (`color=True`)

Setting `color=True` applies a clean, restrained ANSI palette while keeping `color=False` as the default so logs and snapshot tests remain plain text:

| Token | ANSI Color |
|---|---|
| Struct field names | Cyan (`\x1b[36m`) |
| Strings | Green (`\x1b[32m`) |
| Numbers & `SIMD` lanes | Yellow (`\x1b[33m`) |
| Booleans (`true`/`false`) | Magenta (`\x1b[35m`) |
| `null`, `...`, `<unknown>` | Dim (`\x1b[2m`) |
| Type annotations & struct headers | Dim blue (`\x1b[2;34m`) |

Enabling `color=True` never shifts your line breaks: column width is always measured on visible characters rather than raw ANSI escape bytes.

## String escaping

All string types (`String`, `StringSpan`, `StaticString`, `StringLiteral`) escape special characters safely while preserving valid UTF-8 text:

| Character | Escaped output |
|---|---|
| `"` | `\"` |
| `\` | `\\` |
| newline (`0x0A`) | `\n` |
| carriage return (`0x0D`) | `\r` |
| tab (`0x09`) | `\t` |
| other ASCII control bytes (`< 0x20`, `0x7F`) | `\xNN` |
| UTF-8 multibyte text (`café`, `🔥`, `こんにちは`) | Preserved verbatim |

## Deterministic `Dict` ordering (`sort_keys=True`)

`Dict` iteration order depends on hash bucket layout. Pass `sort_keys=True` in tests, golden snapshots, and structured logs to sort entries lexicographically by formatted key:

```mojo
pprint(labels, PrettyPrinter(sort_keys=True))
```
