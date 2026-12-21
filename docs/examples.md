---
title: Examples
section: Guides
order: 4
summary: Runnable examples included in the pprint repository with exact commands and output.
---

# Runnable examples

Every example lives in `examples/` and can be executed directly with Pixi. Run all of them together with:

```bash
pixi run examples
```

## 1. Quickstart (`examples/example.mojo`)

Demonstrates nested structs, `List`, `Optional`, compact formatting with struct headers, `show_types=True`, and scalar string escaping.

```bash
pixi run example
```

Excerpted output:

```text
=== Default ===
{
  name: "Ada",
  age: 36,
  active: true,
  score: 95.5,
  tags: ["math", "computing"],
  nickname: "Countess",
  address: {
    city: "London",
    zip: 12345
  }
}

=== Compact with struct names ===
Person {
  name: "Ada", age: 36, active: true, score: 95.5,
  tags: ["math", "computing"], nickname: "Countess",
  address: Address { city: "London", zip: 12345 }
}
```

## 2. Containers & SIMD (`examples/containers.mojo`)

Shows `List`, `Dict` with `sort_keys=True`, `Optional(None)` (`null`), `UInt16`, `SIMD[DType.float32, 4]`, `Span`, `Set`, and `Tuple`.

```bash
pixi run example-containers
```

Output:

```text
=== Deployment (sorted dict keys + struct names) ===
Deployment {
  service: "gateway",
  replicas: 4,
  regions: ["us-east-1", "eu-west-1", "ap-northeast-1"],
  labels: {
    "env": "prod",
    "owner": "platform",
    "tier": "backend"
  },
  canary: null,
  weights: [0.5, 0.25, 0.15, 0.1]
}

=== Span, Set, and Tuple ===
[10, 20, 30, 40]
Set{"http2", "http3", "quic"}
(200, "OK", true)
```

## 3. Width, Compact Packing, Colors & `pwrite` (`examples/formatting.mojo`)

Compares standard width expansion (`width=32`), compact packed wrapping (`compact=True, width=32`), ANSI syntax coloring (`color=True`), and streaming into a log buffer via `pwrite()`.

```bash
pixi run example-formatting
```

Excerpted output:

```text
=== Compact packed (width=32) ===
{
  name: "http_request_duration",
  p50_ms: 1.42,
  p99_ms: 12.8,
  samples: [
    1, 2, 3, 4, 5, 8, 13, 21,
    34, 55, 89
  ]
}

=== Streaming with pwrite ===
[METRICS] { name: "http_request_duration", p50_ms: 1.42, p99_ms: 12.8, samples: [1, 2, 3, 4, 5, 8, 13, 21, 34, 55, 89] }
```

## 4. Custom Types via `PrettyPrintable` (`examples/custom_types.mojo`)

Shows a `Secret` type redacting sensitive tokens both inside `List[Secret]` and `Optional[Secret]`.

```bash
pixi run example-custom
```

Output:

```text
AppConfig {
  app: "billing-api",
  debug: false,
  credentials: [Secret(db_password, <redacted>), Secret(jwt_signing_key, <redacted>)],
  fallback: Secret(backup_token, <redacted>)
}
```
