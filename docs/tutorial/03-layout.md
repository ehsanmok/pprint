---
title: 3. Layout and width
section: Tutorial
order: 3
summary: Control where lines break with width, compact and indent.
---

# 3. Layout and width

One field per line is easy to read and takes a lot of room. Three options control where the lines break: `width`, `compact` and `indent`.

## The default

With `compact=False`, structs and dicts put one entry on each line. Lists, sets, tuples and SIMD vectors stay on one line until they pass `width`, which is 80.

```mojo
from std.collections import List
from pprint import PrettyPrinter, pprint


def main():
    var primes: List[Int] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]
    pprint(primes)
    pprint(primes, PrettyPrinter(width=20))
```

<!-- output -->
```text
[2, 3, 5, 7, 11, 13, 17, 19, 23, 29]
[
  2,
  3,
  5,
  7,
  11,
  13,
  17,
  19,
  23,
  29
]
```

Past the limit, the list switches to one element per line.

## compact=True

`compact=True` lets several items share a line. A struct that fits goes on one line, and anything too long is packed up to `width`.

```mojo
from std.collections import List
from pprint import PrettyPrinter, pprint


@fieldwise_init
struct Job(Copyable):
    var id: Int
    var queue: String
    var retries: Int
    var delays: List[Int]


def main():
    var job = Job(7, "email", 2, [1, 2, 4, 8, 16, 32, 64, 128])
    pprint(job, PrettyPrinter(compact=True))
    pprint(job, PrettyPrinter(compact=True, width=32))
```

<!-- output -->
```text
{ id: 7, queue: "email", retries: 2, delays: [1, 2, 4, 8, 16, 32, 64, 128] }
{
  id: 7, queue: "email",
  retries: 2,
  delays: [1, 2, 4, 8, 16, 32, 64, 128]
}
```

![How pprint decides where to break lines](../diagrams/tutorial-layout.excalidraw.svg)

The diagram is the decision pprint makes for each struct or container, from the inside out. The first question only concerns structs and dicts: without `compact`, they always expand. Next, if any item already spans several lines, the parent expands too. Otherwise pprint checks whether the items fit on one line, and `compact` chooses between packing and one item per line when they do not.

The width test counts the indentation and the brackets and items, but not the `name: ` in front of a field. A line can therefore run past `width` by the length of the field name. The `delays:` line in the narrow output above is an example.

## Indent and unlimited width

`indent` sets the spaces per level. `width=0` turns off the width limit, which together with `compact=True` puts a value on a single line, handy for logs.

```mojo
from pprint import PrettyPrinter, pprint


@fieldwise_init
struct Endpoint(Copyable):
    var host: String
    var port: Int


def main():
    var e = Endpoint("localhost", 8080)
    pprint(e, PrettyPrinter(indent=4))
    pprint(e, PrettyPrinter(compact=True, width=0))
```

<!-- output -->
```text
{
    host: "localhost",
    port: 8080
}
{ host: "localhost", port: 8080 }
```

All options are listed in [Formatting & Configuration](../formatting-and-configuration.md).

Next: [limits and annotations](04-limits-and-annotations.md).
