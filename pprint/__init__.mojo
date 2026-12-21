"""Reflection-driven pretty printer for Mojo.

`pprint` formats any Mojo value — scalars, SIMD vectors, standard library
containers (`List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`), and arbitrary
structs — without requiring `Writable` boilerplate.

## Quick Start

```mojo
from pprint import PrettyPrinter, pprint, pformat

@fieldwise_init
struct Person(Copyable):
    var name: String
    var age: Int
    var tags: List[String]

def main():
    var p = Person("Ada", 36, ["math", "computing"])
    pprint(p)
    pprint(p, PrettyPrinter(compact=True, color=True, show_struct_names=True))
```

## Public API

- `pprint(value, pp)`: Print any value to stdout.
- `pformat(value, pp)`: Format any value to a `String`.
- `pwrite(writer, value, pp)`: Write any formatted value into a `Writer`.
- `PrettyPrinter`: Configuration struct (`indent`, `max_depth`, `max_items`,
  `show_types`, `compact`, `width`, `color`, `show_struct_names`, `sort_keys`).
- `PrettyPrintable`: Trait for custom user-defined formatting overrides.
"""

from .config import PrettyPrinter
from .core import pformat, pprint, pwrite
from .traits import PrettyPrintable
