"""Tests for PrettyPrintable custom overrides and Writable fallback."""

from std.collections import List, Optional
from std.testing import TestSuite, assert_equal, assert_true

from pprint import PrettyPrintable, PrettyPrinter, pformat


@fieldwise_init
struct Secret(Copyable, PrettyPrintable):
    """Custom type that redacts its secret value."""

    var label: String
    var token: String

    def pretty_format(self, pp: PrettyPrinter, depth: Int) -> String:
        return "Secret(" + self.label + ", <redacted>)"


@fieldwise_init
struct ServiceConfig(Copyable):
    """Plain struct containing a PrettyPrintable field."""

    var host: String
    var port: Int
    var auth: Secret


@fieldwise_init
struct DepthAware(Copyable, PrettyPrintable):
    """Custom type that inspects depth and PrettyPrinter config."""

    var tag: String

    def pretty_format(self, pp: PrettyPrinter, depth: Int) -> String:
        return (
            self.tag
            + "@depth="
            + String(depth)
            + ",compact="
            + ("true" if pp.compact else "false")
        )


@fieldwise_init
struct CustomContainer(Copyable):
    var inner: DepthAware


def test_pretty_printable_top_level() raises:
    var s = Secret("api_key", "sk-live-secret")
    assert_equal(pformat(s), "Secret(api_key, <redacted>)")


def test_pretty_printable_with_show_types() raises:
    var s = Secret("db", "pw")
    var out = pformat(s, PrettyPrinter(show_types=True))
    assert_equal(out, "Secret(db, <redacted>) <Secret>")


def test_pretty_printable_inside_struct() raises:
    var cfg = ServiceConfig("localhost", 8080, Secret("jwt", "super-secret"))
    var out = pformat(cfg)
    assert_true('host: "localhost"' in out)
    assert_true("port: 8080" in out)
    assert_true("auth: Secret(jwt, <redacted>)" in out)
    assert_true("super-secret" not in out)


def test_pretty_printable_inside_list_and_optional() raises:
    var xs = List[Secret]()
    xs.append(Secret("a", "1"))
    xs.append(Secret("b", "2"))
    assert_equal(
        pformat(xs),
        "[Secret(a, <redacted>), Secret(b, <redacted>)]",
    )

    var opt = Optional[Secret](Secret("c", "3"))
    assert_equal(pformat(opt), "Secret(c, <redacted>)")


def test_pretty_printable_receives_depth_and_config() raises:
    var c = CustomContainer(DepthAware("node"))
    var out = pformat(c, PrettyPrinter(compact=True))
    assert_equal(out, "{ inner: node@depth=1,compact=true }")


def main() raises:
    print("=" * 60)
    print("test_custom.mojo")
    print("=" * 60)
    print()
    TestSuite.discover_tests[__functions_in_module()]().run()
