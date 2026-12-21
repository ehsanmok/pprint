"""Public formatting functions for pprint.

Provides `pprint()` for printing directly to stdout, `pformat()` for returning
a formatted `String`, and `pwrite()` for streaming formatted output into any
Mojo `Writer`. Also re-exports `PrettyPrinter` and `PrettyPrintable` for
convenience.
"""

from std.format import Writer

from .config import PrettyPrinter
from .format import _PrettyEmit, _format_value
from .traits import PrettyPrintable


def pprint[T: AnyType](value: T, pp: PrettyPrinter = PrettyPrinter()):
    """Pretty-print any value to stdout.

    Formats `value` using compile-time reflection and retroactive container
    conformances, then prints the result to stdout.

    Parameters:
        T: The type of the value to print (inferred automatically).

    Args:
        value: Any scalar, SIMD vector, stdlib container, struct, or
            `PrettyPrintable` value.
        pp: Optional `PrettyPrinter` configuration. Uses defaults if omitted.

    Example:
    ```mojo
    from pprint import PrettyPrinter, pprint

    @fieldwise_init
    struct Point(Copyable):
        var x: Int
        var y: Int

    def main():
        var p = Point(10, 20)
        pprint(p)
        pprint(p, PrettyPrinter(compact=True, show_struct_names=True))
    ```
    """
    print(pformat(value, pp))


def pformat[
    T: AnyType
](value: T, pp: PrettyPrinter = PrettyPrinter()) -> String:
    """Format any value as a pretty-printed `String`.

    Use `pformat()` when you need the formatted text for logging, assertions,
    snapshot tests, or embedding into larger messages.

    Parameters:
        T: The type of the value to format (inferred automatically).

    Args:
        value: Any scalar, SIMD vector, stdlib container, struct, or
            `PrettyPrintable` value.
        pp: Optional `PrettyPrinter` configuration. Uses defaults if omitted.

    Returns:
        The formatted string representation of `value`.

    Example:
    ```mojo
    from pprint import PrettyPrinter, pformat

    def main():
        var nums = List[Int](1, 2, 3)
        var text = pformat(nums)
        print("items = " + text)
    ```
    """
    comptime is_top_level_struct = (
        reflect[T].is_struct()
        and not conforms_to(T, PrettyPrintable)
        and not conforms_to(T, _PrettyEmit)
        and T != String
        and T != StaticString
        and T != Bool
        and T != Int
        and T != UInt
    )
    # Preserve top-level struct output without a trailing `<StructName>`
    # unless it is a scalar or container (matching v0.x expectations).
    comptime if is_top_level_struct:
        return _format_value[T](value, pp, 0, append_type=False)
    else:
        return _format_value[T](value, pp, 0, append_type=pp.show_types)


def pwrite[
    T: AnyType, W: Writer
](mut writer: W, value: T, pp: PrettyPrinter = PrettyPrinter()):
    """Write a pretty-formatted representation of `value` into a `Writer`.

    Streams the output of `pformat(value, pp)` directly into `writer`, making
    it easy to integrate `pprint` into custom `Writable` implementations,
    file loggers, or string builders.

    Parameters:
        T: The type of the value to format (inferred automatically).
        W: Any type conforming to `std.format.Writer`.

    Args:
        writer: Mutable destination `Writer`.
        value: The value to format and write.
        pp: Optional `PrettyPrinter` configuration. Uses defaults if omitted.

    Example:
    ```mojo
    from pprint import PrettyPrinter, pwrite

    def main():
        var buf = String()
        pwrite(buf, [1, 2, 3])
        print(buf)
    ```
    """
    writer.write(pformat(value, pp))
