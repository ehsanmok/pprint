"""Quickstart example demonstrating pprint basics and v1.0 formatting options."""

from std.collections import List, Optional

from pprint import PrettyPrinter, pformat, pprint


@fieldwise_init
struct Address(Copyable):
    var city: String
    var zip: Int


@fieldwise_init
struct Person(Copyable):
    var name: String
    var age: Int
    var active: Bool
    var score: Float64
    var tags: List[String]
    var nickname: Optional[String]
    var address: Address


def main() raises:
    var p = Person(
        "Ada",
        36,
        True,
        95.5,
        ["math", "computing"],
        Optional[String]("Countess"),
        Address("London", 12345),
    )

    print("=== Default ===")
    pprint(p)
    print()

    print("=== Compact with struct names ===")
    pprint(p, PrettyPrinter(compact=True, show_struct_names=True, width=72))
    print()

    print("=== With type annotations ===")
    pprint(p, PrettyPrinter(show_types=True))
    print()

    print("=== Scalars via pformat ===")
    print("Int:", pformat(42))
    print("Bool:", pformat(True))
    print("Float:", pformat(3.14))
    print("String:", pformat('hello "mojo"\nnext line'))
