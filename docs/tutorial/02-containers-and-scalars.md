---
title: 2. Containers and scalars
section: Tutorial
order: 2
summary: Lists, dicts, sets, tuples, optionals, SIMD vectors and strings, and how each one is written.
---

# 2. Containers and scalars

Real values are mostly containers. Each kind gets its own brackets, so you can tell a list from a set or a tuple by looking at the output.

## One of each

```mojo
from std.collections import Dict, List, Optional, Set
from pprint import pprint


@fieldwise_init
struct Sample(Copyable):
    var list: List[Int]
    var tuple: Tuple[Int, String]
    var set: Set[String]
    var dict: Dict[String, Int]
    var some: Optional[Int]
    var none: Optional[Int]
    var lanes: SIMD[DType.float32, 4]
    var flag: Bool


def main() raises:
    var ports: Dict[String, Int] = {"https": 443, "http": 80}
    pprint(
        Sample(
            [1, 2, 3],
            (200, "OK"),
            Set[String]("read", "write"),
            ports^,
            Optional[Int](7),
            Optional[Int](None),
            SIMD[DType.float32, 4](0.5, 1.0, 1.5, 2.0),
            True,
        )
    )
```

<!-- output -->
```text
{
  list: [1, 2, 3],
  tuple: (200, "OK"),
  set: Set{"read", "write"},
  dict: {
    "https": 443,
    "http": 80
  },
  some: 7,
  none: null,
  lanes: [0.5, 1.0, 1.5, 2.0],
  flag: true
}
```

| Value | Written as |
|---|---|
| `List`, `Span`, multi-lane `SIMD` | `[a, b]` |
| `Tuple` | `(a, b)`, and `(a,)` for one element |
| `Set` | `Set{a, b}` |
| `Dict` | `{ key: value }`, one entry per line |
| `Optional` | the value inside, or `null` |
| `Bool` | `true` or `false` |

The full list of types is in [Types & Extensions](../types-and-extensions.md).

## Dict order

A `Dict` prints in the order it iterates, which in Mojo 1.3 is the order the keys were inserted. Two dicts with the same content built in a different order print differently. `sort_keys=True` removes that difference, which matters when you compare output in a test.

```mojo
from std.collections import Dict
from pprint import PrettyPrinter, pprint


def main() raises:
    var codes: Dict[Int, String] = {2: "two", 10: "ten", 1: "one"}
    pprint(codes)
    pprint(codes, PrettyPrinter(sort_keys=True))
```

<!-- output -->
```text
{
  2: "two",
  10: "ten",
  1: "one"
}
{
  1: "one",
  10: "ten",
  2: "two"
}
```

The sort compares the formatted keys as text, so `10` comes before `2`.

## Strings are escaped

A string is printed with quotes, and characters that would break the line or hide in a terminal are escaped. UTF-8 text is left as it is.

```mojo
from pprint import pprint


def main():
    pprint('tab:\there "quoted" café 🔥\nsecond line')
```

<!-- output -->
```text
"tab:\there \"quoted\" café 🔥\nsecond line"
```

Next: [layout and width](03-layout.md).
