# frozen_string_literal: true

# Records `cases.json` from the Ruby `prism-merge` gem, which defines the behavior.
#
#   ruby record.rb path/to/structuredmerge-ruby/gems          # rewrite cases.json
#   ruby record.rb path/to/structuredmerge-ruby/gems --check  # fail if it is out of date
#
# Inputs live in `inputs.txt`: `=== <id> <feature> [dsl]`, the template, `---`,
# then the destination. Every pair is merged under every option set.

require "json"

gems = File.expand_path(ARGV.fetch(0))
Dir["#{gems}/*/lib"].sort.each { |dir| $LOAD_PATH.unshift(dir) }
require "prism/merge"

OPTION_SETS = {
  "destination_add" => {preference: :destination, add_template_only_nodes: true},
  "destination_add_requires" => {preference: :destination, add_template_only_nodes: true, merge_template_requires: true},
  "destination_only" => {preference: :destination, add_template_only_nodes: false},
  "template_add" => {preference: :template, add_template_only_nodes: true},
  "template_only" => {preference: :template, add_template_only_nodes: false},
  "template_exact" => {preference: :template, add_template_only_nodes: true, remove_template_missing_nodes: true},
  "destination_tail" => {preference: :destination, add_template_only_nodes: true, template_only_placement: :destination_tail}
}.freeze

def record(template, destination, options)
  {output: Prism::Merge::SmartMerger.new(template, destination, **options).merge.to_s}
rescue Prism::Merge::TemplateParseError
  {error: "template_parse_error"}
rescue Prism::Merge::DestinationParseError
  {error: "destination_parse_error"}
end

text = File.read(File.join(__dir__, "inputs.txt"))
cases = text.split(/^=== /).drop(1).map do |chunk|
  header, body = chunk.split("\n", 2)
  id, feature, *flags = header.split
  template, destination = "\n#{body}".split("\n---\n", 2).map { |part| part.delete_prefix("\n") }
  template = "#{template}\n" unless template.empty?
  dsl = flags.include?("dsl")
  expected = OPTION_SETS.transform_values do |options|
    options = options.merge(signature_generator: Prism::Merge.ruby_dsl_signature_generator) if dsl
    record(template, destination, options)
  end
  {id: id, feature: feature, signature_generator: (dsl ? "ruby_dsl" : nil), template: template,
   destination: destination, expected: expected}.compact
end
duplicates = cases.map { |entry| entry[:id] }.tally.select { |_, count| count > 1 }.keys
abort "duplicate case ids: #{duplicates.join(", ")}" if duplicates.any?

document = JSON.pretty_generate(
  recorded_from: {prism_merge: Prism::Merge::VERSION, prism: Prism::VERSION},
  option_sets: OPTION_SETS,
  cases: cases
)
path = File.join(__dir__, "cases.json")
if ARGV.include?("--check")
  abort "cases.json does not match the prism-merge gem; rerun record.rb" unless File.read(path) == "#{document}\n"
  puts "#{cases.size} pairs, #{cases.size * OPTION_SETS.size} merges match"
else
  File.write(path, "#{document}\n")
  puts "recorded #{cases.size} pairs, #{cases.size * OPTION_SETS.size} merges"
end
