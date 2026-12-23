# Dependency impact cases

The Rust and Ruby CLI suites read `ruby_cases.json` from this checkout. Each
case supplies the dependency `before` and `after`, the `consumer` source and
the expected verdict. Optional fields assert the affected call count and
sorted change kinds. Keep labels unique.

Run `ruby conformance/impact-v1/check_runtime.rb` from the repository root to
compare both versions with the recorded return values or exception classes
in cases marked `runtime`. Only run this on trusted fixtures. The check executes
Ruby code, with separate namespaces but no sandbox. The analyzers themselves
only parse the examples.

After committing fixture changes, update the fixtures revision in the Rust
workflows and workflow tests and in the Ruby family's `.structuredmerge/fixtures.lock`.
