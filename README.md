<h1 align="center">
  <img src="docs/logo.svg" alt="pprint" width="120">
  <br>pprint
</h1>

<p align="center">
  <a href="https://prefix.dev/channels/mojo-forge/packages/pprint"><img src="https://img.shields.io/badge/mojo--forge-v1.0.0-f97316?style=flat-square" alt="mojo-forge v1.0.0"></a>
  <a href="https://github.com/ehsanmok/pprint/actions/workflows/ci.yaml"><img src="https://img.shields.io/github/actions/workflow/status/ehsanmok/pprint/ci.yaml?branch=main&label=CI&style=flat-square" alt="CI"></a>
  <a href="https://ehsanmok.github.io/pprint/"><img src="https://img.shields.io/github/actions/workflow/status/ehsanmok/pprint/docs.yaml?branch=main&label=docs&style=flat-square" alt="Docs"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-eab308?style=flat-square" alt="License: MIT"></a>
</p>

<p align="center"><em>A pretty printer for Mojo structs, containers and SIMD values, with no Writable needed.</em></p>

<p align="center">
  <a href="https://ehsanmok.github.io/pprint/"><strong>Documentation</strong></a> ·
  <a href="https://ehsanmok.github.io/pprint/docs/getting-started/index.html">Getting started</a> ·
  <a href="https://ehsanmok.github.io/pprint/docs/tutorial/01-first-pprint/index.html">Tutorial</a> ·
  <a href="https://ehsanmok.github.io/pprint/docs/formatting-and-configuration/index.html">Formatting</a> ·
  <a href="https://ehsanmok.github.io/pprint/docs/examples/index.html">Examples</a> ·
  <a href="https://ehsanmok.github.io/pprint/pprint/index.html">API Reference</a>
</p>

```mojo
from std.collections import List, Optional
from pprint import pprint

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

<!-- output -->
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

## What pprint is

Mojo's built-in `print()` requires types to conform to `Writable`:

```mojo
@fieldwise_init
struct Person(Copyable):
    var name: String
    var age: Int

def main():
    var p = Person("Ada", 36)
    print(p)  # ERROR: 'Person' does not implement 'Writable'
```

`pprint` takes any value without traits or boilerplate. It reads struct fields at compile time, formats standard library containers without exposing their internals, and lets a type override its own output.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/diagrams/pprint-at-a-glance.dark.excalidraw.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/diagrams/pprint-at-a-glance.excalidraw.svg">
    <img src="docs/diagrams/pprint-at-a-glance.excalidraw.svg" alt="Mojo values go through PrettyPrinter to stdout, a String or a Writer" width="80%">
  </picture>
</p>

## What is in it

- Scalars and strings: `String`, `StringSpan`, `StaticString`, `StringLiteral` (`\"`, `\\`, `\n`, `\r`, `\t` and `\xNN` are escaped, UTF-8 is kept as is), `Bool`, `Int`, `UInt`, `Int8` to `Int64`, `UInt8` to `UInt64`, `Float16`/`Float32`/`Float64`/`BFloat16`, and multi-lane `SIMD[dtype, N]`.
- Containers: `List[T]`, `Dict[K, V]`, `Optional[T]`, `Set[T]`, `Span[T]`, `Tuple[*Ts]`.
- Structs and extensions: Any user struct (recursive), custom `PrettyPrintable` types, and `Writable` fallback for opaque non-struct types.

## Install

Add `pprint` from [mojo-forge](https://prefix.dev/channels/mojo-forge) to your project's `pixi.toml`:

```toml
[workspace]
channels = [
  "https://prefix.dev/mojo-forge",
  "https://conda.modular.com/max",
  "conda-forge",
]
platforms = ["osx-arm64", "linux-64", "linux-aarch64"]

[dependencies]
mojo = ">=1.3.0,<2.0.0"
pprint = ">=1.0.0,<2"
```

```bash
pixi install
```

Requires [pixi](https://pixi.sh). For the latest commit on `main` (requires `preview = ["pixi-build"]` under `[workspace]`):

```toml
[dependencies]
pprint = { git = "https://github.com/ehsanmok/pprint.git", branch = "main" }
```

## Usage

### Entry points

- `pprint(value, pp=PrettyPrinter())` prints formatted output to stdout.
- `pformat(value, pp=PrettyPrinter()) -> String` returns the text, for logs or test assertions.
- `pwrite(writer, value, pp=PrettyPrinter())` writes it into any `std.format.Writer`.

### Presets & configuration

```mojo
from pprint import PrettyPrinter, pprint, pwrite

# Compact single-line / width-wrapped output with struct headers
pprint(p, PrettyPrinter(compact=True, show_struct_names=True, width=72))

# ANSI syntax colors for interactive terminal debugging
pprint(p, PrettyPrinter(color=True, show_struct_names=True))

# Type annotations & deterministic sorted Dict keys for tests
pprint(p, PrettyPrinter(show_types=True, sort_keys=True))

# Bound large or deeply nested payloads
pprint(p, PrettyPrinter(max_depth=2, max_items=10))

# Stream into a log buffer
var line = String("[DEBUG] ")
pwrite(line, p, PrettyPrinter(compact=True, width=0))
```

| Option | Default | Description |
|---|---|---|
| `indent` | `2` | Spaces per indentation level (`0` disables indentation) |
| `max_depth` | `6` | Maximum nesting depth before `...` |
| `max_items` | `64` | Maximum fields/elements per struct or container before `...` |
| `show_types` | `False` | Append normalized type annotations (`<Int>`, `<List[String]>`) |
| `compact` | `False` | Single-line / packed wrapping up to `width` |
| `width` | `80` | Target column width (`0` = unlimited) |
| `color` | `False` | ANSI terminal syntax highlighting (escape-aware width) |
| `show_struct_names` | `False` | Prefix struct braces with the type name (`Person { ... }`) |
| `sort_keys` | `False` | Sort `Dict` entries lexicographically by formatted key |

### Custom formatting with `PrettyPrintable`

Override formatting on any type (for example to redact secrets or summarize opaque handles) and the override applies at top level, inside structs and inside containers:

```mojo
from pprint import PrettyPrintable, PrettyPrinter, pprint

@fieldwise_init
struct Secret(Copyable, PrettyPrintable):
    var label: String
    var token: String

    def pretty_format(self, pp: PrettyPrinter, depth: Int) -> String:
        return "Secret(" + self.label + ", <redacted>)"

pprint(Secret("api_key", "sk-live-12345"))  # Secret(api_key, <redacted>)
```

## Documentation

The site is published at **[ehsanmok.github.io/pprint](https://ehsanmok.github.io/pprint/)**.

| Page | Covers |
|---|---|
| [Getting started](https://ehsanmok.github.io/pprint/docs/getting-started/index.html) | Install and first formatted values |
| [Tutorial](https://ehsanmok.github.io/pprint/docs/tutorial/01-first-pprint/index.html) | Six chapters, from one struct to tests and logs |
| [Formatting & Configuration](https://ehsanmok.github.io/pprint/docs/formatting-and-configuration/index.html) | Every `PrettyPrinter` option |
| [Types & Extensions](https://ehsanmok.github.io/pprint/docs/types-and-extensions/index.html) | Supported types and `PrettyPrintable` |
| [Examples](https://ehsanmok.github.io/pprint/docs/examples/index.html) | The runnable programs in `examples/` |
| [Architecture](https://ehsanmok.github.io/pprint/docs/architecture/index.html) | Reflection, dispatch and layout |
| [API Reference](https://ehsanmok.github.io/pprint/pprint/index.html) | Public structs, traits and functions |

## Development

```bash
git clone https://github.com/ehsanmok/pprint.git && cd pprint
pixi install
pixi run tests
```

```bash
pixi run tests         # Run all 7 test suites (173 tests)
pixi run examples      # Run all 4 runnable examples
pixi run format-check  # Check Mojo formatting
pixi run docs          # Build and serve docs locally with mojodoc
pixi run docs-build    # Build static docs site to target/doc/
```

## License

[MIT](./LICENSE)
