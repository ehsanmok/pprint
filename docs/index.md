---
title: Overview
section: Getting Started
order: 0
summary: Reflection-driven pretty printer for Mojo structs, standard library containers, SIMD vectors, and custom types with compact/width-aware layout and ANSI coloring.
---

# pprint documentation

`pprint` is a zero-boilerplate pretty printer for Mojo. Pass any struct, standard library container (`List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`), scalar, or `SIMD` vector to `pprint()` and get readable, structured output immediately — without implementing `Writable`.

![pprint at a glance: any Mojo value to clean output](diagrams/pprint-at-a-glance.excalidraw.svg)

## Highlights in v1.0.0

- **Zero boilerplate**: Works on any struct without implementing `Writable` or macros.
- **Full standard library coverage**: Formats `List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`, `String`, `StringSpan`, `StaticString`, `Bool`, `Int`, `UInt`, `Int8`–`Int64`, `UInt8`–`UInt64`, `Float16`/`Float32`/`Float64`/`BFloat16`, and multi-lane `SIMD`.
- **Smart layout**: Multi-line struct formatting by default, width-aware inline vs. expanded containers (`width=80`), and single-line / packed wrapping (`compact=True`).
- **Terminal-ready output**: Opt-in ANSI syntax highlighting (`color=True`), struct type headers (`show_struct_names=True`), type annotations (`show_types=True`), and deterministic `Dict` ordering (`sort_keys=True`).
- **Safe string escaping**: Escapes `\"`, `\\`, `\n`, `\r`, `\t`, and ASCII control bytes while preserving UTF-8 text verbatim.
- **Extensible**: Implement `PrettyPrintable` on any type to redact secrets or customize rendering; write directly to any `Writer` with `pwrite()`.

## Choose your starting point

| If you want to... | Start here |
|---|---|
| Install `pprint` from `mojo-forge` and format your first structs & containers | [Getting Started](getting-started.md) |
| Tune `indent`, `width`, `compact`, `color`, `max_depth`, `max_items`, and `sort_keys` | [Formatting & Configuration](formatting-and-configuration.md) |
| See every supported type and write custom `PrettyPrintable` formatters | [Types & Extensions](types-and-extensions.md) |
| Run the bundled examples with exact expected outputs | [Examples](examples.md) |
| Read how compile-time reflection and layout work under the hood | [Architecture](architecture.md) |
| Browse every public module, struct, trait, and function signature | [API Reference](pprint/index.html) |
