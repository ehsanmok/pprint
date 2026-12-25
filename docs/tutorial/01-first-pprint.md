---
title: 1. Your first pprint
section: Tutorial
order: 1
summary: Print a struct that has no Writable conformance, then a struct inside a struct.
---

# 1. Your first pprint

`print()` only accepts types that conform to `Writable`, so a struct you wrote five minutes ago cannot be printed until you write a `write_to` method for it. `pprint()` reads the struct's fields at compile time and prints them for you.

Install pprint first ([Getting Started](../getting-started.md)).

## Print one struct

```mojo
from pprint import pprint


@fieldwise_init
struct Point(Copyable):
    var x: Int
    var y: Int


def main():
    pprint(Point(3, 4))
```

<!-- output -->
```text
{
  x: 3,
  y: 4
}
```

`Point` declares two fields and nothing else. pprint takes the names and values of those fields, in declaration order, and lays them out one per line.

## Structs inside structs

A field can be another struct. pprint goes into it and indents one more level.

```mojo
from std.collections import List
from pprint import pprint


@fieldwise_init
struct Point(Copyable):
    var x: Int
    var y: Int


@fieldwise_init
struct Shape(Copyable):
    var name: String
    var origin: Point
    var sides: List[Int]


def main():
    pprint(Shape("triangle", Point(0, 0), [3, 4, 5]))
```

<!-- output -->
```text
{
  name: "triangle",
  origin: {
    x: 0,
    y: 0
  },
  sides: [3, 4, 5]
}
```

![How pprint walks a struct](../diagrams/tutorial-walk.excalidraw.svg)

Read the diagram from the top. `Shape` is a struct, so pprint visits each of its fields. `name` is a string and is printed quoted. `origin` is a struct again, so the same step repeats one level down. `sides` is a list, which stays on one line while it fits.

The list did not expose its internal pointer or capacity. Standard library containers have their own formatting, covered in the [next chapter](02-containers-and-scalars.md).

## Common mistake: a bare list literal

`pprint([1, 2, 3])` does not compile in pprint 1.0.0 with Mojo 1.3. The compiler reports `function instantiation failed`, which does not mention the literal. Give the list a type first. A literal passed to a `List` field, as in `Shape` above, is already typed.

```mojo
from std.collections import List
from pprint import pprint


def main():
    var sides: List[Int] = [3, 4, 5]
    pprint(sides)
```

<!-- output -->
```text
[3, 4, 5]
```

Next: [containers and scalars](02-containers-and-scalars.md).
