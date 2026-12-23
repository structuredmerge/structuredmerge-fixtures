# Dependency impact cases

The Rust and Ruby CLI suites read `ruby_cases.json` from this checkout. Each
case supplies the dependency `before` and `after`, the `consumer` source and
the expected verdict. Optional fields assert the affected call count and
sorted change kinds. Keep labels unique.

Run `ruby conformance/impact-v1/check_runtime.rb` from the repository root to
execute every case against both dependency versions. CI runs it too. It fails
when:

- a case marked `runtime` does not produce the recorded return values or
  exception classes;
- a case expected to be SAFE behaves differently before and after.

Only add trusted fixtures. The check executes Ruby code, in separate
processes at top level, without a sandbox. The analyzers themselves only parse the examples.

When you add a case, record `runtime` unless the outcome depends on something
outside the snippet. A verdict above SAFE with identical outcomes is allowed:
it marks a place where the analyzers are deliberately conservative.

After committing fixture changes, update the fixtures revision in the Rust
workflows and workflow tests and in the Ruby family's `.structuredmerge/fixtures.lock`.
