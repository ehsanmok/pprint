# pprint

[![CI](https://github.com/ehsanmok/pprint/actions/workflows/ci.yaml/badge.svg)](https://github.com/ehsanmok/pprint/actions/workflows/ci.yaml)
[![Docs](https://github.com/ehsanmok/pprint/actions/workflows/docs.yaml/badge.svg)](https://ehsanmok.github.io/pprint/)
[![mojo-forge](https://img.shields.io/badge/mojo--forge-pprint-f97316)](https://prefix.dev/channels/mojo-forge/packages/pprint)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Zero-boilerplate pretty printer for Mojo.** Inspect any struct, standard library container (`List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`), scalar, or `SIMD` vector with readable multi-line or compact output, ANSI syntax highlighting, safe string escaping, and `PrettyPrintable` customization — without implementing `Writable`.

![pprint at a glance](docs/diagrams/pprint-at-a-glance.excalidraw.svg)

## Why pprint?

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

With `pprint`, pass any value directly — no traits or boilerplate required:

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

## Everyday usage

### Entry points

- `pprint(value, pp=PrettyPrinter())` — Print formatted output to stdout.
- `pformat(value, pp=PrettyPrinter()) -> String` — Return formatted text for logs or test assertions.
- `pwrite(writer, value, pp=PrettyPrinter())` — Stream formatted output into any `std.format.Writer`.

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

Override formatting on any type (e.g. to redact secrets or summarize opaque handles) — it applies automatically at top level, inside structs, and inside containers:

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

## Supported types

- **Scalars & strings**: `String`, `StringSpan`, `StaticString`, `StringLiteral` (with safe `\"`, `\\`, `\n`, `\r`, `\t`, `\xNN` escaping and UTF-8 preservation), `Bool`, `Int`, `UInt`, `Int8`–`Int64`, `UInt8`–`UInt64`, `Float16`/`Float32`/`Float64`/`BFloat16`, and multi-lane `SIMD[dtype, N]`.
- **Containers**: `List[T]`, `Dict[K, V]`, `Optional[T]`, `Set[T]`, `Span[T]`, `Tuple[*Ts]`.
- **Structs & extensions**: Any user struct (recursive), custom `PrettyPrintable` types, and `Writable` fallback for opaque non-struct types.

## Documentation

Full guides, visual examples, and API reference are published at **[ehsanmok.github.io/pprint](https://ehsanmok.github.io/pprint/)**:

- [Getting Started](https://ehsanmok.github.io/pprint/docs/getting-started/index.html)
- [Formatting & Configuration](https://ehsanmok.github.io/pprint/docs/formatting-and-configuration/index.html)
- [Types & Extensions](https://ehsanmok.github.io/pprint/docs/types-and-extensions/index.html)
- [Runnable Examples](https://ehsanmok.github.io/pprint/docs/examples/index.html)
- [Architecture](https://ehsanmok.github.io/pprint/docs/architecture/index.html)
- [API Reference](https://ehsanmok.github.io/pprint/pprint/index.html)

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
