"""Example showcasing stdlib containers and fixed-width / SIMD numerics."""

from std.collections import Dict, List, Optional, Set

from pprint import PrettyPrinter, pprint


@fieldwise_init
struct Deployment(Copyable):
    var service: String
    var replicas: UInt16
    var regions: List[String]
    var labels: Dict[String, String]
    var canary: Optional[String]
    var weights: SIMD[DType.float32, 4]


def main() raises:
    var labels = Dict[String, String]()
    labels["tier"] = "backend"
    labels["env"] = "prod"
    labels["owner"] = "platform"

    var dep = Deployment(
        "gateway",
        UInt16(4),
        ["us-east-1", "eu-west-1", "ap-northeast-1"],
        labels^,
        Optional[String](None),
        SIMD[DType.float32, 4](0.5, 0.25, 0.15, 0.1),
    )

    print("=== Deployment (sorted dict keys + struct names) ===")
    pprint(dep, PrettyPrinter(sort_keys=True, show_struct_names=True))
    print()

    print("=== Span, Set, and Tuple ===")
    var nums: List[Int] = [10, 20, 30, 40]
    pprint(Span(nums))
    pprint(Set[String]("http2", "http3", "quic"))
    pprint((200, "OK", True))
