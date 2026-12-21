"""Example demonstrating custom formatting via PrettyPrintable."""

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
    var debug: Bool
    var credentials: List[Secret]
    var fallback: Optional[Secret]


def main() raises:
    var creds = List[Secret]()
    creds.append(Secret("db_password", "hunter2"))
    creds.append(Secret("jwt_signing_key", "sk-live-987654321"))

    var cfg = AppConfig(
        "billing-api",
        False,
        creds^,
        Optional[Secret](Secret("backup_token", "tok-000")),
    )

    pprint(cfg, PrettyPrinter(show_struct_names=True))
