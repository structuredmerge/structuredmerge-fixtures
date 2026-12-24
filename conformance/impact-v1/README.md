# Dependency impact cases

The Rust and Ruby CLI suites read `ruby_cases.json` from this checkout. Each
case supplies the dependency `before` and `after`, the `consumer` source and
the expected verdict. Optional fields assert the affected call count, the
sorted change kinds (`expected_kinds`) and the sorted checks of the unchecked
findings (`expected_unchecked`). `expected_load_time` lists the sorted checks of
the load-time changes the consumer runs; both suites take it to be empty when
absent. Both suites name the dependency file
`dep.rb`, so a consumer `require "dep"` loads it. Keep labels unique.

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

Known gaps, recorded here because such cases would fail this check:

- load-time code that changes state a consumer reads through an unrelated
  class is reported as BEHAVIORAL when the consumer runs it and UNKNOWN when
  it may not, never traced to the call that reads it;
- an object that reaches the core library through a value the analyzers cannot
  type (the result of another call, a block argument) is matched by method
  name only, so a changed `==` or `to_s` on it is UNKNOWN or missed when the
  consumer never names the method;
- `method_added`, `const_added` and other hooks besides `inherited`,
  `included`, `extended` and `prepended` are not followed.

## Public API cases

`api_cases.json` is the contract for `impact --api`, which compares two
versions of a library with no consumer. Each case gives `before` and `after`
(a `dep.rb`), optionally `internal` (namespaces passed with `--internal`), and
`expected`: the `[kind, symbol]` of every fact, in report order. Facts are
neutral: mapping a kind to a version bump is the caller's policy.

After committing fixture changes, update the fixtures revision in the Rust
workflows and workflow tests and in the Ruby family's `.structuredmerge/fixtures.lock`.
