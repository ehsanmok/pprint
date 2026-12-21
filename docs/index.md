---
title: Overview
section: Getting Started
order: 0
summary: Reflection-driven pretty printer for Mojo structs, standard library containers, SIMD vectors, and custom types with compact/width-aware layout and ANSI coloring.
---

# pprint documentation

`pprint` is a zero-boilerplate, reflection-driven pretty printer for Mojo. It formats arbitrary structs, standard library containers (`List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`), fixed-width scalars, and multi-lane `SIMD` vectors without requiring `Writable` implementations.

All type inspection is resolved at compile time via `reflect[T]` and Mojo 1.3 retroactive trait conformance (`__extension` + `conforms_to` + `downcast`), so there is no runtime reflection overhead.

![pprint v1.0 module architecture](diagrams/architecture-overview.excalidraw.svg)

## Highlights in v1.0.0

- **Zero boilerplate**: Works on any struct without implementing `Writable` or macros.
- **Full standard library coverage**: Formats `List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`, `String`, `StringSpan`, `StaticString`, `Bool`, `Int`, `UInt`, `Int8`–`Int64`, `UInt8`–`UInt64`, `Float16`/`Float32`/`Float64`/`BFloat16`, and multi-lane `SIMD`.
- **Smart layout engine**: Multi-line struct formatting by default, width-aware inline vs. expanded containers (`width=80`), and single-line / packed wrapping (`compact=True`).
- **Terminal-ready output**: Opt-in ANSI syntax highlighting (`color=True`) with escape-aware width calculation, struct type headers (`show_struct_names=True`), type annotations (`show_types=True`), and deterministic `Dict` ordering (`sort_keys=True`).
- **Safe string escaping**: Escapes `\"`, `\\`, `\n`, `\r`, `\t`, and ASCII control bytes while preserving UTF-8 text verbatim.
- **Extensible**: Implement `PrettyPrintable` on any type to redact secrets or customize rendering; write directly to any `Writer` with `pwrite()`.

## Choose your starting point

| If you want to... | Start here |
|---|---|
| Install `pprint` from `mojo-forge` and format your first structs & containers | [Getting Started](getting-started.md) |
| Tune `indent`, `width`, `compact`, `color`, `max_depth`, `max_items`, and `sort_keys` | [Formatting & Configuration](formatting-and-configuration.md) |
| See every supported type and write custom `PrettyPrintable` formatters | [Types & Extensions](types-and-extensions.md) |
| Run the bundled examples with exact expected outputs | [Examples](examples.md) |
| Understand the compile-time reflection & retroactive conformance engine | [Architecture](architecture.md) |
| Browse every public module, struct, trait, and function signature | [API Reference](pprint/index.html) |
