---
title: 4. Limits and annotations
section: Tutorial
order: 4
summary: Cut off deep or long values, and add struct names, types and color while debugging.
---

# 4. Limits and annotations

A large value can bury the part you care about, and a small one can leave you unsure which type you are looking at. `max_depth` and `max_items` remove detail. `show_struct_names`, `show_types` and `color` add it.

## max_depth

The top-level value is at depth 0, its fields are at depth 1, and so on. A struct or container at depth `max_depth` or deeper is replaced by `...`. Scalars and strings are always printed.

```mojo
from std.collections import List
from pprint import PrettyPrinter, pprint


@fieldwise_init
struct Leaf(Copyable):
    var values: List[Int]


@fieldwise_init
struct Branch(Copyable):
    var label: String
    var leaf: Leaf


@fieldwise_init
struct Tree(Copyable):
    var name: String
    var branch: Branch


def main():
    var t = Tree("root", Branch("left", Leaf([1, 2, 3])))
    pprint(t, PrettyPrinter(max_depth=1))
    pprint(t, PrettyPrinter(max_depth=2))
```

<!-- output -->
```text
{
  name: "root",
  branch: ...
}
{
  name: "root",
  branch: {
    label: "left",
    leaf: ...
  }
}
```

![Depth levels and where max_depth cuts](../diagrams/tutorial-depth.excalidraw.svg)

Each box in the diagram is labelled with its depth. With `max_depth=2`, `branch` (depth 1) is still opened, its string `label` is printed, and the struct `leaf` (depth 2) becomes `...`. The default is 6.

## max_items

`max_items` limits the fields of a struct and the elements of a container. It applies at every level, and the default is 64.

```mojo
from std.collections import List
from pprint import PrettyPrinter, pprint


def main():
    var ids = List[Int]()
    for i in range(1000):
        ids.append(i)
    pprint(ids, PrettyPrinter(max_items=5))
```

<!-- output -->
```text
[0, 1, 2, 3, 4, ...]
```

## Struct names and types

```mojo
from pprint import PrettyPrinter, pprint


@fieldwise_init
struct Owner(Copyable):
    var name: String


@fieldwise_init
struct Account(Copyable):
    var owner: Owner
    var balance: Float64
    var active: Bool


def main():
    var a = Account(Owner("Ada"), 12.5, True)
    pprint(a, PrettyPrinter(show_struct_names=True, show_types=True))
```

<!-- output -->
```text
Account {
  owner: Owner {
    name: "Ada" <String>
  } <Owner>,
  balance: 12.5 <Float64>,
  active: true <Bool>
}
```

`show_types` marks struct fields, dict values, and a scalar or container passed directly to `pprint`. A top-level struct gets no trailing annotation, and list, set and tuple elements are not annotated one by one.

The annotation is the name Mojo's reflection reports. It reads well for scalars, strings and your own structs. For containers it can be long: a `List[Int]` field shows as `<List[SIMD[DType.int, 1]]>`, and a `Dict` also lists its hasher. Turn `show_types` off if that gets in the way.

## Color

`color=True` adds ANSI escape codes for a terminal. To see the codes themselves, format to a string and print that string with `pprint`, which escapes them.

```mojo
from pprint import PrettyPrinter, pformat, pprint


def main():
    pprint(pformat(42, PrettyPrinter(color=True)))
```

<!-- output -->
```text
"\x1b[33m42\x1b[0m"
```

Color does not move line breaks, because width is measured on visible characters. Leave it off for log files and test assertions.

Next: [custom types](05-custom-types.md).
