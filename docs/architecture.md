---
title: Architecture
section: Reference
order: 5
summary: How pprint combines Mojo 1.3 compile-time reflection (reflect[T]), retroactive trait conformance (__extension + conforms_to + downcast), and an escape-aware layout engine.
---

# Architecture

All type inspection in `pprint` is resolved at compile time via `reflect[T]` and Mojo 1.3 retroactive trait conformance (`__extension` + `conforms_to` + `downcast`), so there is no runtime reflection overhead.

## Module layout

`pprint` is structured as a small, strictly acyclic package under `pprint/`:

![pprint module architecture](diagrams/architecture-overview.excalidraw.svg)

| Module | Responsibility |
|---|---|
| `pprint/config.mojo` | `PrettyPrinter`, ANSI styling helpers, escape-aware `_visible_len`, UTF-8 string escaping, type-name normalization, and width-aware layout (`_layout_sequence`, `_layout_braced_entries`). |
| `pprint/traits.mojo` | Public `PrettyPrintable` trait for user-defined formatting overrides. |
| `pprint/format.mojo` | Internal `_PrettyEmit` trait, retroactive `__extension` conformances for stdlib containers and `SIMD`, unified `_format_value[T]`, and `_format_struct[T]`. |
| `pprint/core.mojo` | Public entry points `pprint()`, `pformat()`, and `pwrite()`. |
| `pprint/__init__.mojo` | Public package facade re-exporting `PrettyPrinter`, `PrettyPrintable`, `pprint`, `pformat`, and `pwrite`. |

## Compile-time dispatch pipeline

Every call to `pprint()`, `pformat()`, or `pwrite()` resolves the formatting path entirely at compile time:

![pprint compile-time dispatch pipeline](diagrams/reflection-pipeline.excalidraw.svg)

1. **`PrettyPrintable`** runs first so custom user overrides always take precedence.
2. **Scalars & `SIMD`** format strings (with escaping), booleans, integers, unsigned integers, floats, and multi-lane vectors directly.
3. **Standard library containers** (`List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`) dispatch through retroactive `__extension` conformances *before* `reflect[T].is_struct()` so internal pointer/capacity fields are never exposed.
4. **Arbitrary structs** recurse over reflected fields via `reflect[T]`.
5. **Fallback** uses `Writable` for opaque non-struct types, or renders `<unknown>`.

## Why retroactive conformance instead of type-name matching

Earlier versions of `pprint` dispatched types by comparing `reflect[T].name()` against string constants. That approach had two structural limitations:

1. **Symbolic element types**: Inside a generic function `def _format_value[T: AnyType](value: T)`, a reflected field of type `List[Person]` or `Dict[String, List[Int]]` is only bounded by `AnyType`. You cannot match `List[E]` by name without hardcoding every element combination, and `reflect[List[Int]].is_struct()` is `True` — so an unmatched container would reflect over its internal pointer, length, and capacity fields.
2. **Numeric widths and SIMD**: Every scalar width (`Int8`–`Int64`, `UInt8`–`UInt64`, `Float16`/`32`/`64`, `BFloat16`, and multi-lane `SIMD[dtype, N]`) shares the `SIMD[dtype, length]` type family.

Mojo 1.3 solves both cleanly with **retroactive conformance**:

```mojo
trait _PrettyEmit:
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        ...

__extension List(_PrettyEmit):
    def _emit_pretty(self, pp: PrettyPrinter, depth: Int) -> String:
        # Inside the extension, Self.T is concrete for every instantiation,
        # so indexing self[i] and calling _format_value(self[i], ...) works
        # for List[Int], List[Person], List[List[String]], etc.
        ...
```

Inside `_format_value[T]`, `comptime if conforms_to(T, _PrettyEmit)` runs **before** `elif reflect[T].is_struct()` and dispatches through `rebind[downcast[T, _PrettyEmit]](value)._emit_pretty(pp, depth)`.

Because every branch is a `comptime if`, the Mojo compiler eliminates all non-matching arms at compile time and generates direct monomorphized code for the concrete type `T`.

## Layout engine & escape-aware width accounting

![PrettyPrinter layout and rendering engine](diagrams/layout-engine.excalidraw.svg)

When `color=True`, tokens contain ANSI CSI sequences such as `\x1b[32m"Ada"\x1b[0m`. Counting raw byte length would cause colored output to wrap much earlier than plain output.

`_visible_len()` walks the UTF-8 bytes of a rendered item, skipping ANSI CSI sequences (`0x1B '[' ... 0x40..0x7E`) and counting UTF-8 codepoint start bytes (skipping continuation bytes `10xxxxxx`). Both inline-fit checks and compact packed wrapping rely solely on `_visible_len()`, guaranteeing identical line breaks with or without ANSI color.
