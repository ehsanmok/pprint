"""Public extensibility traits for custom pretty printing.

Implement `PrettyPrintable` on any struct to override default reflection-based
formatting — for example, to redact secrets, summarize opaque FFI handles, or
render domain-specific types compactly.
"""

from .config import PrettyPrinter


trait PrettyPrintable:
    """Custom pretty-printing hook for user-defined types.

    When a type conforms to `PrettyPrintable`, `pprint()`, `pformat()`, and
    `pwrite()` call `pretty_format()` instead of reflecting over its fields.
    This works both at top level and when the type appears inside another
    struct or container (`List`, `Dict`, `Optional`, `Set`, `Span`, `Tuple`).

    Example:
    ```mojo
    from pprint import PrettyPrintable, PrettyPrinter, pprint

    @fieldwise_init
    struct Secret(Copyable, PrettyPrintable):
        var label: String
        var token: String

        def pretty_format(self, pp: PrettyPrinter, depth: Int) -> String:
            return "Secret(" + self.label + ", <redacted>)"

    def main():
        pprint(Secret("api_key", "sk-live-12345"))
        # Output: Secret(api_key, <redacted>)
    ```
    """

    def pretty_format(self, pp: PrettyPrinter, depth: Int) -> String:
        """Return a pretty-formatted representation of `self`.

        Args:
            pp: Active `PrettyPrinter` configuration (indent, width, color, etc.).
            depth: Current nesting depth (`0` for top-level values).

        Returns:
            Formatted string representation of this value.
        """
        ...
