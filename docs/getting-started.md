---
title: Getting Started
section: Getting Started
order: 1
summary: Install pprint from mojo-forge, format your first structs and containers, and pick the right API and PrettyPrinter preset.
---

# Getting started

This guide takes you from a fresh Pixi workspace to formatting nested Mojo structs, containers, and custom types.

## 1. Install pprint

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

Then install the environment:

```bash
pixi install
```

To track the latest development commit from GitHub instead (requires `preview = ["pixi-build"]` under `[workspace]`):

```toml
[dependencies]
pprint = { git = "https://github.com/ehsanmok/pprint.git", branch = "main" }
```

## 2. Format any struct without `Writable`

Mojo's built-in `print()` requires types to conform to `Writable`. With `pprint`, you can inspect any struct immediately:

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
    var active: Bool
    var tags: List[String]
    var nickname: Optional[String]
    var address: Address

def main():
    var p = Person(
        "Ada",
        36,
        True,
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
  active: true,
  tags: ["math", "computing"],
  nickname: "Countess",
  address: {
    city: "London",
    zip: 12345
  }
}
```

## 3. Capture or stream formatted output

Use `pformat()` when you need a `String` (for logging or test assertions) or `pwrite()` to stream directly into any `std.format.Writer`:

```mojo
from pprint import PrettyPrinter, pformat, pwrite

def main():
    var nums: List[Int] = [1, 2, 3]
    var text = pformat(nums)
    print("nums = " + text)

    var log_line = String("[DEBUG] ")
    pwrite(log_line, nums, PrettyPrinter(compact=True))
    print(log_line)
```

## 4. Common `PrettyPrinter` presets

Pass a `PrettyPrinter` as the second argument to tailor output for terminals, logs, or deep data structures:

```mojo
from pprint import PrettyPrinter, pprint

# Compact single-line / width-wrapped output with struct headers
pprint(p, PrettyPrinter(compact=True, show_struct_names=True, width=72))

# Terminal-friendly ANSI syntax colors
pprint(p, PrettyPrinter(color=True, show_struct_names=True))

# Deterministic inspection with type annotations and sorted Dict keys
pprint(p, PrettyPrinter(show_types=True, sort_keys=True))

# Guard against huge payloads
pprint(p, PrettyPrinter(max_depth=3, max_items=10))
```

## 5. Choosing the right API

Not sure which entry point or option fits your workflow? Follow this quick map:

![Which pprint API should I use](diagrams/choosing-an-api.excalidraw.svg)

## Next steps

- Work through the [Tutorial](tutorial/01-first-pprint.md), from a first struct to tests and logs.
- Learn every layout and styling option in [Formatting & Configuration](formatting-and-configuration.md).
- Review the complete type table and `PrettyPrintable` guide in [Types & Extensions](types-and-extensions.md).
- Explore runnable programs in [Examples](examples.md).
- To see how it works, read [Architecture](architecture.md).
