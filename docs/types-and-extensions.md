---
title: Types & Extensions
section: Guides
order: 3
summary: Every supported scalar, SIMD, container, and struct type in pprint, plus custom formatting with PrettyPrintable and Writable fallback.
---

# Types & extensions

`pprint` formats Mojo's built-in scalars, SIMD vectors, standard library containers, and arbitrary structs without any setup, and provides `PrettyPrintable` when you need custom output.

## Supported types

| Category | Mojo Type | Output Format | Normalized `<Type>` |
|---|---|---|---|
| Strings | `String`, `StringSpan`, `StaticString`, `StringLiteral` | Escaped, double-quoted `"hello\n"` | `<String>`, `<StringSpan[...]>` |
| Booleans | `Bool` | JSON-style `true` / `false` | `<Bool>` |
| Signed integers | `Int`, `Int8`, `Int16`, `Int32`, `Int64` | Base-10 integer | `<Int>`, `<Int8>`..`<Int64>` |
| Unsigned integers | `UInt`, `UInt8`, `UInt16`, `UInt32`, `UInt64` | Base-10 unsigned integer | `<UInt>`, `<UInt8>`..`<UInt64>` |
| Floating point | `Float16`, `Float32`, `Float64`, `BFloat16` | Decimal / scientific | `<Float16>`, `<Float32>`, `<Float64>`, `<BFloat16>` |
| SIMD vectors | `SIMD[dtype, N]` (`N > 1`) | Sequence `[lane0, lane1, ...]` | `<SIMD[float32, 4]>` |
| Lists & spans | `List[T]`, `Span[T]` | `[a, b, c]` (width-aware) | `<List[T]>`, `<Span[T]>` |
| Dictionaries | `Dict[K, V]` | `{ k: v, ... }` (`sort_keys` optional) | `<Dict[K, V]>` |
| Optionals | `Optional[T]` | Inner value or `null` | `<Optional[T]>` |
| Sets | `Set[T]` | `Set{a, b}` / `Set{}` | `<Set[T]>` |
| Tuples | `Tuple[*Ts]` | `(a, b)` / `(a,)` / `()` | `<Tuple[...]>` |
| Structs | Any user struct | `{ field: value }` or `Name { ... }` | `<StructName>` |
| Custom types | Any `PrettyPrintable` | Result of `pretty_format(pp, depth)` | `<TypeName>` |
| Opaque fallback | Non-struct `Writable` | Output of `write_to()` | `<TypeName>` |
| Unformattable | Other non-struct types | `<unknown>` | `<TypeName>` |

The `<Type>` column shows the short form. For containers, `show_types=True` prints the name that reflection reports, which can be longer: a `List[Int]` field is annotated `<List[SIMD[DType.int, 1]]>`, and a `Dict` annotation also lists its hasher.

## Custom formatting with `PrettyPrintable`

Some types should not expose their raw fields, for example credentials that must be redacted, pointers/file descriptors, or compact value objects like timestamps and IP addresses.

Conform your struct to `PrettyPrintable` and implement `pretty_format(self, pp: PrettyPrinter, depth: Int) -> String`:

```mojo
from std.collections import List, Optional
from pprint import PrettyPrintable, PrettyPrinter, pprint

@fieldwise_init
struct Secret(Copyable, PrettyPrintable):
    var name: String
    var raw_value: String

    def pretty_format(self, pp: PrettyPrinter, depth: Int) -> String:
        return "Secret(" + self.name + ", <redacted>)"

@fieldwise_init
struct AppConfig(Copyable):
    var app: String
    var credentials: List[Secret]
    var fallback: Optional[Secret]

def main():
    var creds = List[Secret]()
    creds.append(Secret("db_password", "hunter2"))
    var cfg = AppConfig("billing-api", creds^, Optional[Secret](None))
    pprint(cfg, PrettyPrinter(show_struct_names=True))
```

Output:

```text
AppConfig {
  app: "billing-api",
  credentials: [Secret(db_password, <redacted>)],
  fallback: null
}
```

Because `PrettyPrintable` is checked first in `_format_value`, your override automatically applies everywhere the type appears:

- At top level (`pprint(secret)`)
- As a field inside any reflected struct
- Inside `List[Secret]`, `Optional[Secret]`, `Dict[String, Secret]`, `Span[Secret]`, `Set[Secret]`, and `Tuple`

Inside `pretty_format`, you receive both `pp` (`PrettyPrinter`) and `depth` (`Int`), so custom formatters can honor `pp.indent`, `pp.compact`, `pp.color`, and `pp.max_depth` if desired.

## Streaming to a `Writer` with `pwrite`

If you want to integrate `pprint` inside a `Writable` type, a structured logger, or a string builder, use `pwrite()`:

```mojo
from std.format import Writable, Writer
from pprint import PrettyPrinter, pwrite

@fieldwise_init
struct RequestSummary(Copyable, Writable):
    var method: String
    var status: Int

    def write_to[W: Writer](self, mut writer: W):
        pwrite(writer, self, PrettyPrinter(compact=True, show_struct_names=True))
```

Note that `pwrite()` formats plain structs via reflection rather than calling `write_to()`, so calling `pwrite(writer, self)` inside `write_to()` does not recurse.
