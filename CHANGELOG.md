# Changelog

## [Unreleased]

### Added

- `polyglot/ast-merge/two_way_list_items.json` says which items of a template's list a two-way merge adds. YAML, JSON, TOML and Ruby hold to the same cases: a missing item is added, an item the destination has elsewhere is not repeated, and where both sides hold an item of their own in one spot the preferred side's stands.

### Removed

- **Breaking:** remove the ten `python_native_merge` and `yaml_native_merge` fixtures (`python_independent_assignments`, `python_byte_preservation`, `python_conflicting_assignment`, `python_unsupported_owner`, `python_native_syntax_failure`, `yaml_independent_entries`, `yaml_byte_preservation`, `yaml_conflicting_entry`, `yaml_unsupported_owner`, `yaml_native_syntax_failure`). Core no longer has `merge_python_declarations` or `merge_yaml_mapping`; the `python_common_*` and `yaml_common_*` fixtures cover the same merges through the common operation.

### Changed

- **Behaviour change:** `yaml/slice-99-merge/mapping-merge.json` keeps the destination's `tags` again. The template's only tag stands where the destination has one of its own.

- The three-way fixtures under `polyglot/typed-core` hold one expected result each. The per-host results (`ruby_native_expected`, `rust_host_expected`, `rust_host`, `ruby_native*`) are gone, and `expected_conflicted_output` is a string. Two stale expectations now follow the walk: `rust_merge3_two_tip_owner_removals` ends without a blank line, and `rust_merge3_comment_rehome_on_owner_deletion_with_independent_edit` merges cleanly.

- **Behaviour change:** `java/slice-104-merge/module-merge.json` keeps the import only the template has, as every other language does. `capability_inventory` counts 19 operation profiles: C, C++, C#, Java, JavaScript, text and YAML documents are new.

- **Breaking:** the array policy a merge reports is `destination_preferred_array`, not `destination_wins_array`. The old name promised that a template never adds an element; the recursive walk keeps every destination element and adds the ones only the template has, except where the destination has its own in the same spot.

- **Behaviour change:** `markdown/slice-286-merge/section-merge.json` and `text/slice-12-merge/match-driven-merge.json` follow the recursive walk: a section only the template has goes after its template sibling, not at the end. Text paragraphs that differ in one place are one paragraph changed on both sides, so the destination's stands and `Template only` is no longer added. The template tree fixtures (diagnostics slices 345, 346 and 349) follow the same merge.

- JSON and Git-JSON common merges are the recursive walk's results. `git_conflict_absent` and `git_conflict_overlap` show a conflict on a one-line object as that line in a scoped review block (the overlap case is one rendered conflict, not two unrendered ones); `git_conflict_mixed` merges theirs' change outside the conflict block; `git_conflict_custom` reports `outside_conflicts: merged`. `json_duplicate_object_keys`: the Rust profile's `merge2` pairs a name written twice by occurrence and succeeds, and its `merge3` conflict is the line (`/`). `conformance/cli-v1/typed-git.json`: `ours-parse-error` is merged as text and is a conflict (driver exit 1), not an error.

- Python common merges are the recursive walk's results: `python_common_merge2_reordered_anchors` succeeds and adds `b = 2` after `a`; `python_common_merge2_insert` reports no `changes` (the walk reports what it copied as source segments).

- Bash merges are the recursive walk's results. **Behaviour change:** `bash_merge3_inline_comment_owner_deletion` no longer promotes the inline comment of a removed assignment to a line of its own; the line is removed as the side that removed it wrote. `ast-merge/bash_unmanaged_source_membership_conflict` case 1 (renamed `deleted_function_takes_its_comment_beside_an_independent_edit`) merges cleanly instead of conflicting. `bash_merge2_reordered` succeeds and adds `new=3` after `b`.

- The generated assertions of four Rust fixtures follow the recursive walk, as their merges already did: `rust_merge3_guard` and `rust_merge3_guard_shortcut` merge cleanly, `rust_merge2_use_rejected` adds the incoming `use` and item, `rust_merge3_malformed_owner` is a clean text merge.

- TypeScript and TSX typed-core merges are the recursive walk's results: `typescript_merge3_multi_declarator` merges edits to separate declarators (`const first = 3, second = 4;`) instead of failing; `typescript_merge2_rejected` and `tsx_merge2_rejected` succeed, keeping the current import of a bound name and adding the incoming declaration; `typescript_merge2_header` and `tsx_merge2_header` keep the comment directly above the incoming first item with that item.

- Rust merge expectations follow the recursive walk (spec slice 1061). Blank lines a side wrote are kept (`rust_merge3_two_tip_additions`, `rust_merge3_block_doc_two_tip_additions`, `rust_merge3_addition_with_crate_docs`, `rust_merge2_comment_owner`, `rust_merge2_block_doc_comment_owner`); a group does not end with a blank line no side ended it with (`rust_merge3_owner_membership_change_with_independent_edit`); reorders on both sides merge instead of conflicting (`rust_merge3_two_sided_owner_reorder_boundary`, `rust_merge3_reorder_crossed_gap_boundary`); a comment a side kept after removing its item stays (`rust_merge3_multiple_deletions_keep_preamble_comment_and_remove_attached_comment`); a template-only item follows its template sibling instead of going to the end (`rust/slice-108-merge/module-merge.json`, `rust/slice-118-native/module-parity.json`); a conflict review is scoped to the changed line (`rust_merge3_conflict`, Rust backends only); an input the parser rejects is merged as text (`rust_merge3_malformed_owner` gains `expected_merge`); tree-sitter merges a foreign module (`rust_parser_owner_profile_failure_boundary`). `ruby_native` expectations are not changed.

- Go two-way merge places a template-only declaration after the template sibling before it instead of at the end of the file (spec slice 1059): `go/slice-112-merge/module-merge.json` now expects `FormatName` before `Greet`, as in the template, after the destination's last import. **Implementations that append template-only declarations no longer conform.**

- Go `merge2` adds an import the incoming source brings: `polyglot/typed-core/go_merge2_import_rejected.json` is renamed `go_merge2_import_added.json` and now expects the merged output instead of a refusal.

- Go `merge3` with an input the parser rejects (spec slice 1058): `go/slice-114-native/merge3-one-sided-parser-failure.json` no longer expects the merge to fail. Every case gains `expected_merge`, the text merge of the three files (output, or conflict count and review); two new cases merge cleanly. `expected` now describes only the parse of `malformed_source`. **Consumers that asserted a failed merge from this file must read `expected_merge`.**

- Recursive merge cases (spec slice 1057): every conflict case now gives what base, ours and theirs hold as exact text (`null` when absent) and `review`, the exact conflict review text. `must_contain_outside_conflicts` is removed in favour of it. `same-token-conflict` and `same-statement-conflict-is-scoped` report level `lines`: a conflict is never smaller than a line. `polyglot/typed-core/go_merge3_conflict.json` `rust_host` is the scoped review, and the descriptions of two Go deletion cases say what the Rust host now does.

### Added

- Add `include-guard-merge.json` (C, C++) and `namespace-merge.json` (C++, C#): a template's function, `using` or overload is added inside the include guard, `#ifdef` branch, namespace, linkage block or class it was written in.

- Use one expected output for Ruby merges and template callbacks, based on the recursive walk.

- Add `ruby_merge2_addition_gap` and `ruby_merge2_addition_gap_destination_only`: a member the template adds above a current member that has no blank line above it brings the blank line that followed it in the template.
- Add `json_merge2_written_separator` and `json_merge3_written_separator`: no source has a comma to copy, and the merge writes the one the group declares.
- Add `json_merge3_refused_comment` and `json_merge3_refused_jsonc_syntax`: a `merge3` of what the dialect refuses is merged as text with a warning.
- Add the call `ruby_common_merge3_additions` (`input.concurrent_additions`) with `ruby_merge3_additions_keep_both`, `ruby_merge3_additions_conflict` and `ruby_merge3_additions_text_lines`: the caller chooses whether two different additions at one place of an ordered group conflict or are both kept, ours first.
- Add Ruby typed-core fixtures for `kernel.ruby.statements.v1` (calls `ruby_common_merge3`, `ruby_common_merge2`, and `capability_ruby`): methods added by both sides, a nested class, singleton and instance methods of one name, a Gemfile, a gemspec block, a removed method with its comment, a conflict scoped to one method, and a template merge. Core runs each through both Prism and tree-sitter. `capability_inventory` counts twelve profiles.

- Add Markdown typed-core fixtures for `kernel.markdown.sections.v1` (calls `markdown_common_merge3`, `markdown_common_merge2`, and `capability_markdown`): independent edits, a removed section, a section and a paragraph added where they touch, subsections, front matter and code, a list, a conflict scoped to one section, and a template merge. `capability_inventory` counts eleven profiles.

- Add RBS typed-core fixtures for `kernel.rbs.declarations.v1` (calls `rbs_common_merge3`, `rbs_common_merge2`, and `capability_rbs`): methods and declarations added by both sides, a nested class, singleton and instance methods of one name, a removed method with its comment, every declaration kind, overloads, a conflict scoped to one method, and a template merge. `capability_inventory` counts ten profiles.

- Add TOML typed-core fixtures for `kernel.toml.document.v1` (calls `toml_common_merge3`, `toml_common_merge2`, and `capability_toml`): pairs and tables added by both sides, a document pair placed above the tables, inline and multi-line arrays, inline tables, arrays of tables paired by occurrence, a removed table with its comment, a conflict scoped to one pair, and three template merges.

- `json_merge3_added_members`, `json_merge3_removed_last_member` and `json_merge3_trailing_comma`: members added below the last one by both sides, a removed last member, an array appended to, and a JSON5 trailing comma with a comment, merged with the commas where they belong.

- Add `polyglot/typed-core/yaml_common_nested_merge.json`: a YAML common merge descends into a nested mapping (spec slice 1065), merging an edit of one entry with an entry added to the same mapping.
- Add recursive merge cases for the text and Go profiles (spec slice 1056): descent into an owner both sides edited, occurrence pairing, ordered and unordered child groups, scoped conflicts and two-way preference at the deepest difference. Each three-way case records what `git merge-file` does with the same inputs.
- Add Ruby merge cases recorded from the `prism-merge` gem 8.1.0 (`conformance/prism-merge-v1`), with the script that records and checks them.
- Record the 14 Ruby merges that changed on the second run and no longer do, and re-record the rest from `prism-merge` after 8.1.0 (structuredmerge-ruby#289, #292 and #293).
- Re-record two Ruby merges where the gem now adds a template statement whose only copy in the destination is removed (structuredmerge-ruby#291).
- Add shared Ruby dependency impact cases for both CLIs and a runtime check that executes every case: recorded outcomes must match, and SAFE cases must behave the same before and after.
- Add impact cases for load-time code, implicit calls (`to_s`, `==`, `each`, hooks), protected visibility, core extensions and `frozen_string_literal`.
- Add impact cases for declarations inside class-body and top-level conditionals. The existing `class body conditional def` case now expects BEHAVIORAL, because a method declared in a conditional is followed like any other.
- Add impact cases for mixins applied by `included`, `extended` and `prepended` hooks, by `ActiveSupport::Concern`, and from outside a class body (`Const.extend(Mod)`, `Const.class_eval { extend Mod }`).
- Add impact cases for string quote style: `'a'` to `"a"` is no change, unless an escape or interpolation gains meaning.
- Add impact cases for guard style: `body if condition` and the `if` block that holds the same single statement are no change, unless the condition assigns a local.
- Add impact cases for receivers typed through what a method returns (`client.run` where `client` ends in `Dep::Client.new`, also memoized) and through constructor arguments (`@client = client` in `initialize`, when every construction passes the same class), with the cases that must hide the type.

- Add merge-driver v1 conformance subset (`conformance/merge-driver-v1`) covering two-sided disjoint-edit merges across twelve format families plus designed fail-closed cases (YAML flow-style, HTML unowned edits), with a portable runner (`tools/check_merge_driver_conformance.py`) for any installed full `smorg*` CLI.

- Add shared typed-core native profile conformance fixtures for Alef-generated Ruby and Python suites.

- Add shared LibCST-backed Rust merge fixtures for independent edits, conflicts, malformed input, unsupported owners, and exact source preservation.

- Add Psych-backed native YAML fixtures for independent edits, conflicts, syntax rejection, unsupported sequences, and byte preservation.

- Add common typed analyze, diff2, and merge3 fixtures for installed Ruby/Psych and Python/LibCST bindings, including syntax rejection, conflicts, and byte preservation.

- Add common Python merge2 fixtures for current-preferred insertion with byte preservation, reversed direction, and rejection of reordered shared anchors.

- Add eleven shared typed JSON operation fixtures for generated Ruby/Python analysis, diff, merge, conflict and exact-byte checks.

- Map the installed typed-core JSON benchmark adapter and descriptor to JSON-family cases in the retained Slice 1023 changed-path selector.

- Expand the typed benchmark adapter changed-path mapping to Bash, Go, Rust and TypeScript alongside JSON-family cases.

- Map shared typed-core changes to all retained operation families so affected-dev selection does not silently omit cases when facade validation changes.

- Map typed benchmark and LibCST conformance helper changes to Python corpus coverage without changing benchmark cases or oracles.

- Map installed Ruby/Psych benchmark adapter and shared Ruby conformance helper changes to the retained affected-case selector.

- Add twelve cross-runtime typed capability manifest fixtures separating declared scope, parser eligibility, and default approval.

- Add twenty portable CLI discovery and argument-rejection cases with a bounded real-process runner, exact output and file-state evidence, and failure/cleanup self-tests.

- Add explicit typed-kernel real-Git CLI fixtures distinguishing Git status from driver error/conflict outcomes and checking clean writes, conflict policies, and preservation on failure.

- Add twelve portable CLI conflict-review cases and a bounded real-process runner checking exact source digests, role byte ranges, errors, and source preservation.

- Add designed slice-1045 ingest-observation fixtures and executable fail-closed evidence/deletion-authority checks, preserving both legacy adapter dialects (plans #12, #2, #3).

### Fixed

- Include shared ast-merge and native Python crate changes in the Slice 1023 affected-case benchmark selection.

- Map the shared kernel CLI source directory to all benchmark operation capabilities so affected dev runs include every corpus case when CLI routing changes.

- Require exact unresolved review output for the typed Git absent-owner case now supported by the kernel; retain failure status and absence of merged output.

- Disable child core dumps and cap per-file writes in POSIX CLI conformance runs, with a pre-launch disk-reserve check and cleanup/resource-limit regressions.
