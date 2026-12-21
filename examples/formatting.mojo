"""Example showcasing compact mode, width wrapping, ANSI colors, and pwrite."""

from std.collections import List

from pprint import PrettyPrinter, pformat, pprint, pwrite


@fieldwise_init
struct Metric(Copyable):
    var name: String
    var p50_ms: Float64
    var p99_ms: Float64
    var samples: List[Int]


def main() raises:
    var m = Metric(
        "http_request_duration",
        1.42,
        12.8,
        [1, 2, 3, 4, 5, 8, 13, 21, 34, 55, 89],
    )

    print("=== Multi-line (width=32 wraps samples) ===")
    pprint(m, PrettyPrinter(width=32))
    print()

    print("=== Compact packed (width=32) ===")
    pprint(m, PrettyPrinter(compact=True, width=32))
    print()

    print("=== ANSI colorized ===")
    pprint(m, PrettyPrinter(color=True, show_struct_names=True))
    print()

    print("=== Streaming with pwrite ===")
    var log_line = String("[METRICS] ")
    pwrite(log_line, m, PrettyPrinter(compact=True, width=0))
    print(log_line)
