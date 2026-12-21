"""Tests for stdlib containers, numeric widths, and SIMD vectors."""

from std.collections import Dict, List, Optional, Set
from std.testing import TestSuite, assert_equal, assert_false, assert_true

from pprint import PrettyPrinter, pformat
from tests.fixtures import Address, Person, SingleField


@fieldwise_init
struct Team(Copyable):
    """Struct containing multiple stdlib containers."""

    var name: String
    var members: List[String]
    var lead: Optional[String]
    var scores: Dict[String, Int]


@fieldwise_init
struct NumericPack(Copyable):
    """Struct containing fixed-width integers, unsigned ints, floats, and SIMD.
    """

    var i8: Int8
    var i16: Int16
    var i32: Int32
    var i64: Int64
    var u8: UInt8
    var u16: UInt16
    var u32: UInt32
    var u64: UInt64
    var u: UInt
    var f16: Float16
    var f32: Float32
    var f64: Float64
    var vec: SIMD[DType.int32, 4]


# =============================================================================
# List tests
# =============================================================================


def test_list_empty() raises:
    var xs = List[Int]()
    assert_equal(pformat(xs), "[]")


def test_list_ints_inline() raises:
    var xs: List[Int] = [1, 2, 3, 4]
    assert_equal(pformat(xs), "[1, 2, 3, 4]")


def test_list_strings_inline() raises:
    var xs: List[String] = ["ada", "grace", "linus"]
    assert_equal(pformat(xs), '["ada", "grace", "linus"]')


def test_list_of_structs() raises:
    var xs = List[Address]()
    xs.append(Address("London", 100))
    xs.append(Address("Paris", 200))
    var out = pformat(xs)
    assert_true(out.startswith("[\n"))
    assert_true('city: "London"' in out)
    assert_true('city: "Paris"' in out)
    assert_true(out.endswith("\n]"))


def test_list_max_items() raises:
    var xs: List[Int] = [1, 2, 3, 4, 5]
    assert_equal(pformat(xs, PrettyPrinter(max_items=3)), "[1, 2, 3, ...]")


def test_list_max_items_zero() raises:
    var xs: List[Int] = [1, 2, 3]
    assert_equal(pformat(xs, PrettyPrinter(max_items=0)), "[...]")


def test_list_max_depth_zero() raises:
    var xs: List[Int] = [1, 2, 3]
    assert_equal(pformat(xs, PrettyPrinter(max_depth=0)), "...")


def test_list_nested() raises:
    var inner1: List[Int] = [1, 2]
    var inner2: List[Int] = [3, 4]
    var nested = List[List[Int]]()
    nested.append(inner1^)
    nested.append(inner2^)
    assert_equal(pformat(nested), "[[1, 2], [3, 4]]")
    assert_equal(pformat(nested, PrettyPrinter(max_depth=1)), "[..., ...]")


# =============================================================================
# Optional tests
# =============================================================================


def test_optional_none() raises:
    var opt = Optional[Int](None)
    assert_equal(pformat(opt), "null")


def test_optional_some_scalar() raises:
    var opt = Optional[Int](42)
    assert_equal(pformat(opt), "42")


def test_optional_some_string() raises:
    var opt = Optional[String]("hello")
    assert_equal(pformat(opt), '"hello"')


def test_optional_some_struct() raises:
    var opt = Optional[SingleField](SingleField(7))
    assert_equal(pformat(opt), "{\n  value: 7\n}")


def test_optional_some_list() raises:
    var xs: List[Int] = [10, 20]
    var opt = Optional[List[Int]](xs^)
    assert_equal(pformat(opt), "[10, 20]")


# =============================================================================
# Dict tests
# =============================================================================


def test_dict_empty() raises:
    var d = Dict[String, Int]()
    assert_equal(pformat(d), "{}")


def test_dict_basic() raises:
    var d = Dict[String, Int]()
    d["a"] = 1
    d["b"] = 2
    var out = pformat(d)
    assert_true('"a": 1' in out)
    assert_true('"b": 2' in out)


def test_dict_sort_keys() raises:
    var d = Dict[String, Int]()
    d["zebra"] = 3
    d["alpha"] = 1
    d["middle"] = 2
    var out = pformat(d, PrettyPrinter(sort_keys=True))
    var expected = '{\n  "alpha": 1,\n  "middle": 2,\n  "zebra": 3\n}'
    assert_equal(out, expected)


def test_dict_sort_keys_compact() raises:
    var d = Dict[String, Int]()
    d["b"] = 2
    d["a"] = 1
    var out = pformat(d, PrettyPrinter(compact=True, sort_keys=True))
    assert_equal(out, '{ "a": 1, "b": 2 }')


def test_dict_max_items() raises:
    var d = Dict[String, Int]()
    d["c"] = 3
    d["a"] = 1
    d["b"] = 2
    var out = pformat(d, PrettyPrinter(max_items=2, sort_keys=True))
    assert_true('"a": 1' in out)
    assert_true('"b": 2' in out)
    assert_false('"c": 3' in out)
    assert_true("..." in out)


def test_dict_int_keys() raises:
    var d = Dict[Int, String]()
    d[1] = "one"
    var out = pformat(d, PrettyPrinter(compact=True))
    assert_equal(out, '{ 1: "one" }')


def test_dict_max_depth() raises:
    var d = Dict[String, Int]()
    d["k"] = 1
    assert_equal(pformat(d, PrettyPrinter(max_depth=0)), "...")


# =============================================================================
# Set tests
# =============================================================================


def test_set_empty() raises:
    var s = Set[Int]()
    assert_equal(pformat(s), "Set{}")


def test_set_single() raises:
    var s = Set[Int](42)
    assert_equal(pformat(s), "Set{42}")


def test_set_multiple() raises:
    var s = Set[String]("x", "y")
    var out = pformat(s)
    assert_true(out.startswith("Set{"))
    assert_true('"x"' in out)
    assert_true('"y"' in out)
    assert_true(out.endswith("}"))


def test_set_max_items() raises:
    var s = Set[Int](1, 2, 3)
    var out = pformat(s, PrettyPrinter(max_items=1))
    assert_true("..." in out)


# =============================================================================
# Span tests
# =============================================================================


def test_span_basic() raises:
    var xs: List[Int] = [10, 20, 30]
    var sp = Span(xs)
    assert_equal(pformat(sp), "[10, 20, 30]")


def test_span_empty() raises:
    var xs = List[Int]()
    var sp = Span(xs)
    assert_equal(pformat(sp), "[]")


def test_span_max_items() raises:
    var xs: List[Int] = [1, 2, 3, 4]
    var sp = Span(xs)
    assert_equal(pformat(sp, PrettyPrinter(max_items=2)), "[1, 2, ...]")


# =============================================================================
# Tuple tests
# =============================================================================


def test_tuple_pair() raises:
    var t = (1, "hello")
    assert_equal(pformat(t), '(1, "hello")')


def test_tuple_triple() raises:
    var t = (True, 3.5, "ok")
    assert_equal(pformat(t), '(true, 3.5, "ok")')


def test_tuple_singleton() raises:
    var t = Tuple[Int](99)
    assert_equal(pformat(t), "(99,)")


def test_tuple_max_items() raises:
    var t = (1, 2, 3, 4)
    assert_equal(pformat(t, PrettyPrinter(max_items=2)), "(1, 2, ...)")


# =============================================================================
# Struct containing containers
# =============================================================================


def test_struct_with_containers() raises:
    var scores = Dict[String, Int]()
    scores["ada"] = 100
    scores["grace"] = 98
    var team = Team(
        "Core",
        ["ada", "grace"],
        Optional[String]("ada"),
        scores^,
    )
    var out = pformat(team, PrettyPrinter(sort_keys=True))
    assert_true('name: "Core"' in out)
    assert_true('members: ["ada", "grace"]' in out)
    assert_true('lead: "ada"' in out)
    assert_true('"ada": 100' in out)
    assert_true('"grace": 98' in out)


def test_struct_with_none_optional() raises:
    var team = Team(
        "Solo",
        List[String](),
        Optional[String](None),
        Dict[String, Int](),
    )
    var out = pformat(team)
    assert_true("members: []" in out)
    assert_true("lead: null" in out)
    assert_true("scores: {}" in out)


# =============================================================================
# All numeric widths, SIMD vectors, and string views
# =============================================================================


def test_fixed_width_numerics_and_simd() raises:
    var pack = NumericPack(
        Int8(-8),
        Int16(-16),
        Int32(-32),
        Int64(-64),
        UInt8(8),
        UInt16(16),
        UInt32(32),
        UInt64(64),
        UInt(128),
        Float16(1.5),
        Float32(2.5),
        Float64(3.5),
        SIMD[DType.int32, 4](1, 2, 3, 4),
    )
    var out = pformat(pack, PrettyPrinter(show_types=True))
    assert_true("i8: -8 <Int8>" in out)
    assert_true("i16: -16 <Int16>" in out)
    assert_true("i32: -32 <Int32>" in out)
    assert_true("i64: -64 <Int64>" in out)
    assert_true("u8: 8 <UInt8>" in out)
    assert_true("u16: 16 <UInt16>" in out)
    assert_true("u32: 32 <UInt32>" in out)
    assert_true("u64: 64 <UInt64>" in out)
    assert_true("u: 128 <UInt>" in out)
    assert_true("f16: 1.5 <Float16>" in out)
    assert_true("f32: 2.5 <Float32>" in out)
    assert_true("f64: 3.5 <Float64>" in out)
    assert_true("vec: [1, 2, 3, 4] <SIMD[int32, 4]>" in out)


def test_simd_bool_vector() raises:
    var mask = SIMD[DType.bool, 4](True, False, True, False)
    assert_equal(pformat(mask), "[true, false, true, false]")


def test_string_views() raises:
    var s = String("hello")
    var sp = StringSpan(s)
    assert_equal(pformat(sp), '"hello"')
    var st: StaticString = "static"
    assert_equal(pformat(st), '"static"')


def main() raises:
    print("=" * 60)
    print("test_containers.mojo")
    print("=" * 60)
    print()
    TestSuite.discover_tests[__functions_in_module()]().run()
