"""Tests for compact mode, width wrapping, ANSI colors, escaping, struct names, and pwrite."""

from std.collections import List
from std.testing import TestSuite, assert_equal, assert_false, assert_true

from pprint import PrettyPrinter, pformat, pwrite
from tests.fixtures import Address, Empty, ManyFields, Person, SingleField


# =============================================================================
# Compact mode tests
# =============================================================================


def test_compact_single_field() raises:
    var pp = PrettyPrinter(compact=True)
    assert_equal(pformat(SingleField(42), pp), "{ value: 42 }")


def test_compact_address() raises:
    var pp = PrettyPrinter(compact=True)
    assert_equal(
        pformat(Address("Paris", 75001), pp),
        '{ city: "Paris", zip: 75001 }',
    )


def test_compact_nested_person() raises:
    var pp = PrettyPrinter(compact=True, width=120)
    var p = Person("Ada", 36, True, 95.5, Address("London", 12345))
    var out = pformat(p, pp)
    assert_false("\n" in out)
    assert_true('name: "Ada"' in out)
    assert_true('address: { city: "London", zip: 12345 }' in out)


def test_compact_width_wrapping_struct() raises:
    var pp = PrettyPrinter(compact=True, width=28)
    var m = ManyFields(1, 2, 3, 4, 5, 6, 7, 8)
    var out = pformat(m, pp)
    assert_true("\n" in out)
    assert_true("a: 1, b: 2" in out)


def test_compact_width_wrapping_list() raises:
    var xs: List[Int] = [10, 20, 30, 40, 50, 60, 70, 80, 90, 100]
    var pp = PrettyPrinter(compact=True, width=22)
    var out = pformat(xs, pp)
    assert_true("\n" in out)
    # Multiple items packed per line
    assert_true("10, 20" in out)


# =============================================================================
# Width-aware wrapping tests (non-compact)
# =============================================================================


def test_width_list_inline_when_fits() raises:
    var xs: List[String] = ["a", "b", "c"]
    assert_equal(pformat(xs, PrettyPrinter(width=40)), '["a", "b", "c"]')


def test_width_list_expands_when_exceeds() raises:
    var xs: List[String] = ["alpha", "beta", "gamma", "delta"]
    var out = pformat(xs, PrettyPrinter(width=20))
    var expected = '[\n  "alpha",\n  "beta",\n  "gamma",\n  "delta"\n]'
    assert_equal(out, expected)


def test_width_zero_unlimited() raises:
    var xs: List[String] = [
        "alpha",
        "beta",
        "gamma",
        "delta",
        "epsilon",
        "zeta",
        "eta",
        "theta",
    ]
    var out = pformat(xs, PrettyPrinter(width=0))
    assert_false("\n" in out)


# =============================================================================
# String escaping tests
# =============================================================================


def test_escape_quotes() raises:
    assert_equal(pformat('say "hi"'), '"say \\"hi\\""')


def test_escape_backslash() raises:
    assert_equal(pformat("a\\b"), '"a\\\\b"')


def test_escape_newline_tab_cr() raises:
    assert_equal(pformat("a\nb\tc\rd"), '"a\\nb\\tc\\rd"')


def test_escape_control_char() raises:
    var raw: List[UInt8] = [0x01, 0x7F]
    var s = String(unsafe_from_utf8=Span(raw))
    assert_equal(pformat(s), '"\\x01\\x7f"')


def test_escape_preserves_utf8() raises:
    assert_equal(pformat("café 🔥"), '"café 🔥"')


# =============================================================================
# max_items=0 regression fix (no leading comma)
# =============================================================================


def test_max_items_zero_no_leading_comma() raises:
    var out = pformat(Address("NYC", 10001), PrettyPrinter(max_items=0))
    assert_equal(out, "{\n  ...\n}")
    assert_false("{," in out)


def test_max_items_zero_compact() raises:
    var out = pformat(
        Address("NYC", 10001), PrettyPrinter(max_items=0, compact=True)
    )
    assert_equal(out, "{ ... }")


# =============================================================================
# show_struct_names tests
# =============================================================================


def test_show_struct_names_multiline() raises:
    var pp = PrettyPrinter(show_struct_names=True)
    assert_equal(pformat(SingleField(5), pp), "SingleField {\n  value: 5\n}")


def test_show_struct_names_empty() raises:
    var pp = PrettyPrinter(show_struct_names=True)
    assert_equal(pformat(Empty(), pp), "Empty {}")


def test_show_struct_names_compact() raises:
    var pp = PrettyPrinter(show_struct_names=True, compact=True)
    assert_equal(
        pformat(Address("Rome", 100), pp),
        'Address { city: "Rome", zip: 100 }',
    )


def test_show_struct_names_nested() raises:
    var pp = PrettyPrinter(show_struct_names=True, compact=True, width=120)
    var p = Person("Ada", 36, True, 95.5, Address("London", 12345))
    var out = pformat(p, pp)
    assert_true(out.startswith("Person {"))
    assert_true('Address { city: "London", zip: 12345 }' in out)


# =============================================================================
# ANSI color tests
# =============================================================================


def test_color_disabled_by_default() raises:
    var out = pformat(Address("NYC", 10001))
    assert_false("\x1b[" in out)


def test_color_enabled_scalars() raises:
    var pp = PrettyPrinter(color=True)
    assert_true("\x1b[32m" in pformat("hi", pp))  # green string
    assert_true("\x1b[33m" in pformat(42, pp))  # yellow number
    assert_true("\x1b[35m" in pformat(True, pp))  # magenta bool
    assert_true("\x1b[0m" in pformat(42, pp))  # reset


def test_color_enabled_struct_keys() raises:
    var pp = PrettyPrinter(color=True)
    var out = pformat(Address("NYC", 10001), pp)
    assert_true("\x1b[36mcity\x1b[0m" in out)
    assert_true('\x1b[32m"NYC"\x1b[0m' in out)
    assert_true("\x1b[33m10001\x1b[0m" in out)


def test_color_does_not_inflate_width_wrapping() raises:
    # Visible width of ["a", "b", "c"] is 15 chars, well under width=20
    # even though ANSI escape codes add ~30 extra bytes.
    var xs: List[String] = ["a", "b", "c"]
    var out = pformat(xs, PrettyPrinter(color=True, width=20))
    assert_false("\n" in out)


# =============================================================================
# pwrite tests
# =============================================================================


def test_pwrite_into_string() raises:
    var buf = String("prefix: ")
    pwrite(buf, Address("Berlin", 10115), PrettyPrinter(compact=True))
    assert_equal(buf, 'prefix: { city: "Berlin", zip: 10115 }')


def test_pwrite_default_config() raises:
    var buf = String()
    pwrite(buf, SingleField(9))
    assert_equal(buf, "{\n  value: 9\n}")


def main() raises:
    print("=" * 60)
    print("test_formatting.mojo")
    print("=" * 60)
    print()
    TestSuite.discover_tests[__functions_in_module()]().run()
