---
title: 5. Custom types
section: Tutorial
order: 5
summary: Replace the field-by-field output with your own by conforming to PrettyPrintable.
---

# 5. Custom types

Printing every field is wrong for some types: a token should stay secret, and a list of bytes may read better as a single summary. Conform to `PrettyPrintable` and pprint calls your method instead of reading the fields.

## Redact a secret

```mojo
from std.collections import List
from pprint import PrettyPrintable, PrettyPrinter, pprint


@fieldwise_init
struct ApiKey(Copyable, PrettyPrintable):
    var owner: String
    var token: String

    def pretty_format(self, pp: PrettyPrinter, depth: Int) -> String:
        return "ApiKey(" + self.owner + ", <redacted>)"


@fieldwise_init
struct Service(Copyable):
    var name: String
    var keys: List[ApiKey]


def main():
    var keys: List[ApiKey] = [ApiKey("ci", "tok-123"), ApiKey("ops", "tok-456")]
    pprint(Service("billing", keys^))
```

<!-- output -->
```text
{
  name: "billing",
  keys: [ApiKey(ci, <redacted>), ApiKey(ops, <redacted>)]
}
```

The override applies wherever the type appears, here inside a list inside a struct. You do not register anything.

![Which formatter pprint picks](../diagrams/tutorial-dispatch.excalidraw.svg)

The diagram shows the order in which pprint chooses a formatter for every value it meets. `PrettyPrintable` is asked first, which is why your method wins over field reflection. A struct that is only `Writable` is still printed field by field, so `write_to` does not hide anything from pprint. If a field must not appear in output, use `PrettyPrintable`.

## Format a value inside your method

`pretty_format` receives the active `PrettyPrinter` and the current depth. To format one of your fields, call `pformat`. It starts again at depth 0, so a multi-line result would not be indented to match its surroundings. Ask for a single line instead.

```mojo
from std.collections import List
from pprint import PrettyPrintable, PrettyPrinter, pformat, pprint


@fieldwise_init
struct Histogram(Copyable, PrettyPrintable):
    var buckets: List[Int]

    def pretty_format(self, pp: PrettyPrinter, depth: Int) -> String:
        var inline = PrettyPrinter(
            compact=True, width=0, max_items=pp.max_items, color=pp.color
        )
        return "Histogram " + pformat(self.buckets, inline)


@fieldwise_init
struct Report(Copyable):
    var latency: Histogram


def main():
    var r = Report(Histogram([4, 9, 2, 1, 0, 0]))
    pprint(r)
    pprint(r, PrettyPrinter(max_items=3))
```

<!-- output -->
```text
{
  latency: Histogram [4, 9, 2, 1, 0, 0]
}
{
  latency: Histogram [4, 9, 2, ...]
}
```

Passing `pp.max_items` and `pp.color` through keeps the caller's choices working inside your type.

Next: [strings, logs and tests](06-strings-logs-tests.md).
