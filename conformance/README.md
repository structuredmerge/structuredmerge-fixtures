# Conformance Fixtures

The [impact cases](impact-v1/README.md) compare dependency upgrades against Ruby consumers in both CLI implementations.

The [Ruby merge cases](prism-merge-v1/README.md) are recorded from the Ruby `prism-merge` gem and hold the Rust port to it.

Shared manifests and other fixture-index material used by multiple language
implementations to discover the same portable fixture subsets.

The separate [CLI v1 subset](cli-v1/README.md) runs real executable discovery and
argument-rejection cases; it does not confer full CLI or semantic conformance.

The conformance manifest is intentionally selective. It indexes representative
roles that multiple language implementations should exercise in common, rather
than attempting to enumerate every fixture in the corpus.

Canonical suite membership is more selective still. The current Markdown
delegated nested suite remains outside the canonical stable and widened suite
sets. Ruby nested delegated coverage now participates in the widened canonical
suite set, but remains outside the canonical stable suite set.

The manifest has two top-level sections:

- `family_feature_profiles` for per-family profile fixtures
- `families` for family-indexed fixture role entries

`diagnostics` is represented as a family inside `families`, not as a special
out-of-band fixture bucket.
