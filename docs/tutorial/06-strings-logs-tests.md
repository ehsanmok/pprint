---
title: 6. Strings, logs and tests
section: Tutorial
order: 6
summary: Get the output as a String with pformat, or write it into any Writer with pwrite.
---

# 6. Strings, logs and tests

Printing to the terminal is one destination. A test wants a `String` to compare, and a logger wants the text appended to something it already holds.

![Three entry points, one formatter](../diagrams/tutorial-entry-points.excalidraw.svg)

All three functions share one formatter, as the diagram shows. `pprint` prints the result of `pformat`, and `pwrite` writes it into the writer you give it. The same `PrettyPrinter` therefore produces the same text through any of them.

## Assert on output

```mojo
from std.collections import Dict
from std.testing import assert_equal
from pprint import PrettyPrinter, pformat


def main() raises:
    var tags: Dict[String, Int] = {"b": 2, "a": 1}
    var stable = PrettyPrinter(compact=True, width=0, sort_keys=True)
    assert_equal(pformat(tags, stable), '{ "a": 1, "b": 2 }')
    print("ok")
```

<!-- output -->
```text
ok
```

`compact=True` with `width=0` gives one line, and `sort_keys=True` makes the order independent of how the dict was built. Keep `color` off here.

## Append to a log line

```mojo
from pprint import PrettyPrinter, pwrite


@fieldwise_init
struct Request(Copyable):
    var method: String
    var status: Int


def main():
    var line = String("[http] ")
    pwrite(line, Request("GET", 200), PrettyPrinter(compact=True, width=0))
    print(line)
```

<!-- output -->
```text
[http] { method: "GET", status: 200 }
```

## Make a struct work with print()

Once a type conforms to `Writable`, `print()` accepts it. `write_to` can hand the work to `pwrite`.

```mojo
from std.format import Writable, Writer
from pprint import PrettyPrinter, pwrite


@fieldwise_init
struct Request(Copyable, Writable):
    var method: String
    var status: Int

    def write_to[W: Writer](self, mut writer: W):
        pwrite(
            writer,
            self,
            PrettyPrinter(compact=True, width=0, show_struct_names=True),
        )


def main():
    print(Request("GET", 200))
```

<!-- output -->
```text
Request { method: "GET", status: 200 }
```

Passing `self` to `pwrite` inside `write_to` does not recurse: pprint reads a struct's fields and does not call its `write_to`.

That is the whole public API. For signatures see the [API reference](https://ehsanmok.github.io/pprint/pprint/index.html), and for complete programs see [Examples](../examples.md).
