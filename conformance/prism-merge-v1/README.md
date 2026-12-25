# Ruby merge cases

Two-way merges recorded from the Ruby `prism-merge` gem. The gem defines the
behavior; the Rust `prism-merge` crate is held to it by
`crates/prism-merge/tests/merge_parity.rs`.

- `inputs.txt`: the sources. Each case is `=== <id> <feature> [dsl]`, the
  template, `---`, and the destination. `dsl` uses the gem's Gemfile and
  Rakefile signatures.
- `cases.json`: generated. Every pair merged under every option set, with the
  gem and Prism versions it was recorded from. Do not edit it.
- `record.rb`: writes `cases.json`, or checks it with `--check`:

  ```console
  ruby conformance/prism-merge-v1/record.rb path/to/structuredmerge-ruby/gems
  ```

A port must reproduce `core` exactly. For a feature it has not ported
(`begin`, `directives`, `comment_only`, `yard`) it may refuse the merge, but it
must never return something else than the gem does.

## Gem defects, deliberately not recorded

These lose source, produce invalid Ruby or raise in gem 8.1.0. A port should
refuse them. Add a case once the gem is fixed:

- `__END__` and the data after it are deleted.
- The body of a class or module that has its own `rescue` or `ensure` is
  deleted when both sides have it. (Blocks are fine.)
- `=begin` comments lose all but their first line when they come from the
  template.
- A comment that is the whole body of a class is deleted.
- A block call whose header spans several lines (arguments on their own lines,
  or `.each do` on a continuation line) loses part of that header.
- A block whose body has `next`, `break` or `yield` at its own level raises a
  parse error.
- A method with destructured parameters (`def a((b, c))`) raises.
- `@example` blocks that differ between the sides are placed by line offset,
  and doc comments are paired by bare name. That overwrites or deletes
  unrelated comment lines, or raises.
- With template preference, a class, module or block whose doc comment only the
  destination has can raise `MissingAnalyzedLineError`: the destination's line
  numbers are looked up in the template.

## Merges that change on the second run

Merging a template into its own output should change nothing. `unstable.txt` is for
minimal cases where the gem breaks that. It is empty now: the cases of
[structuredmerge-ruby#290](https://github.com/structuredmerge/structuredmerge-ruby/issues/290)
are fixed and recorded.
Each is `=== <id> <kind> <option set>`, the template, `---`, and the destination.

They fail on purpose, so CI does not run them and `cases.json` does not have them:

```console
ruby conformance/prism-merge-v1/check_stability.rb path/to/structuredmerge-ruby/gems
```

They say that the second output must equal the first, not what it should be. Once a
case is stable, move it to `inputs.txt` and record it.
