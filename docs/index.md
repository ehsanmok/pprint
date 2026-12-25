---
title: Overview
section: Getting Started
order: 0
summary: Reflection-driven pretty printer for Mojo structs, standard library containers, SIMD vectors, and custom types with compact/width-aware layout and ANSI coloring.
---

# pprint documentation

`pprint` is a pretty printer for Mojo. Pass a struct, a standard library container (`List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`), a scalar or a `SIMD` vector to `pprint()` and it prints structured output. You do not need to implement `Writable`.

![pprint at a glance: any Mojo value to clean output](diagrams/pprint-at-a-glance.excalidraw.svg)

## Highlights in v1.0.0

- Works on any struct without implementing `Writable` or macros.
- Formats `List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`, `String`, `StringSpan`, `StaticString`, `Bool`, `Int`, `UInt`, `Int8` to `Int64`, `UInt8` to `UInt64`, `Float16`/`Float32`/`Float64`/`BFloat16`, and multi-lane `SIMD`.
- Prints structs on multiple lines by default, expands containers that do not fit in `width=80`, and packs lines with `compact=True`.
- Can add ANSI syntax highlighting (`color=True`), struct type headers (`show_struct_names=True`), type annotations (`show_types=True`) and sorted `Dict` keys (`sort_keys=True`).
- Escapes `\"`, `\\`, `\n`, `\r`, `\t` and ASCII control bytes, and keeps UTF-8 text as it is.
- Lets a type override its output with `PrettyPrintable`, for example to redact secrets. `pwrite()` writes to any `Writer`.

## Choose your starting point

| If you want to... | Start here |
|---|---|
| Install `pprint` from `mojo-forge` and format your first structs & containers | [Getting Started](getting-started.md) |
| Learn the library one step at a time | [Tutorial](tutorial/01-first-pprint.md) |
| Tune `indent`, `width`, `compact`, `color`, `max_depth`, `max_items`, and `sort_keys` | [Formatting & Configuration](formatting-and-configuration.md) |
| See every supported type and write custom `PrettyPrintable` formatters | [Types & Extensions](types-and-extensions.md) |
| Run the bundled examples with exact expected outputs | [Examples](examples.md) |
| Read how compile-time reflection and layout work under the hood | [Architecture](architecture.md) |
| Browse every public module, struct, trait, and function signature | [API Reference](pprint/index.html) |
