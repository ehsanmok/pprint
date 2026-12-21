# pprint

[![CI](https://github.com/ehsanmok/pprint/actions/workflows/ci.yaml/badge.svg)](https://github.com/ehsanmok/pprint/actions/workflows/ci.yaml)
[![Docs](https://github.com/ehsanmok/pprint/actions/workflows/docs.yaml/badge.svg)](https://ehsanmok.github.io/pprint/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Reflection-driven pretty printer for Mojo structs, containers, SIMD vectors, and custom types.

## Why pprint?

Mojo's built-in `print()` requires types to implement the `Writable` trait:

```mojo
@fieldwise_init
struct Person(Copyable):
    var name: String
    var age: Int

def main():
    var p = Person("Ada", 36)
    print(p)  # ERROR: 'Person' does not implement 'Writable'
```

With `pprint`, no trait boilerplate is required. Compile-time reflection and retroactive conformance inspect and format any struct, container, or SIMD value automatically:

```mojo
from std.collections import List, Optional
from pprint import PrettyPrinter, pprint

@fieldwise_init
struct Address(Copyable):
    var city: String
    var zip: Int

@fieldwise_init
struct Person(Copyable):
    var name: String
    var age: Int
    var tags: List[String]
    var nickname: Optional[String]
    var address: Address

def main():
    var p = Person(
        "Ada",
        36,
        ["math", "computing"],
        Optional[String]("Countess"),
        Address("London", 12345),
    )
    pprint(p)
```

Output:

```text
{
  name: "Ada",
  age: 36,
  tags: ["math", "computing"],
  nickname: "Countess",
  address: {
    city: "London",
    zip: 12345
  }
}
```

## Installation

Add `pprint` from [mojo-forge](https://prefix.dev/channels/mojo-forge) to your project's `pixi.toml`:

```toml
[workspace]
channels = [
  "https://prefix.dev/mojo-forge",
  "https://conda.modular.com/max",
  "conda-forge",
]

[dependencies]
pprint = ">=1.0.0,<2"
```

Then run:

```bash
pixi install
```

Requires [pixi](https://pixi.sh) (pulls the compatible Mojo release automatically).

For the latest development version from git (requires `preview = ["pixi-build"]` under `[workspace]`):

```toml
[dependencies]
pprint = { git = "https://github.com/ehsanmok/pprint.git", branch = "main" }
```

## Features

- **Zero boilerplate**: Works on arbitrary structs with zero `Writable` implementations
- **Standard library containers & SIMD**: `List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`, `StringSpan`, `StaticString`, all `Int`/`UInt`/`Float` widths, and multi-lane `SIMD`
- **Smart layout**: Multi-line struct formatting, width-aware wrapping (`width=80`), and single-line / packed compact mode (`compact=True`)
- **Terminal & debug options**: ANSI syntax coloring (`color=True`), struct headers (`show_struct_names=True`), type annotations (`show_types=True`), deterministic `Dict` sorting (`sort_keys=True`), plus `max_depth` and `max_items`
- **Safe string escaping**: Escapes `\"`, `\\`, `\n`, `\r`, `\t`, and control bytes while preserving UTF-8
- **Extensible**: Implement `PrettyPrintable` for custom formatting (e.g. secret redaction) and use `pwrite()` to stream into any `Writer`

Full documentation & API reference: [ehsanmok.github.io/pprint](https://ehsanmok.github.io/pprint/)

## Development

```bash
git clone https://github.com/ehsanmok/pprint.git && cd pprint
pixi install
pixi run tests
```

### Tasks

```bash
pixi run tests         # Run all 7 test suites
pixi run examples      # Run all runnable examples
pixi run format-check  # Check Mojo formatting
pixi run docs          # Build and open docs locally with mojodoc
pixi run docs-build    # Build static docs site to target/doc/
```

## License

[MIT](./LICENSE)
