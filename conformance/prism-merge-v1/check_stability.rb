# frozen_string_literal: true

# Merges each case in `unstable.txt` again and again, feeding the output back in as
# the destination. The first output should already be final.
#
#   ruby check_stability.rb path/to/structuredmerge-ruby/gems
#
# Exits with 1 while any case still changes on its second merge.

gems = File.expand_path(ARGV.fetch(0))
Dir["#{gems}/*/lib"].sort.each { |dir| $LOAD_PATH.unshift(dir) }
require "prism/merge"

OPTION_SETS = {
  "destination_add" => {preference: :destination, add_template_only_nodes: true},
  "template_add" => {preference: :template, add_template_only_nodes: true}
}.freeze
MAX_RUNS = 6

def side(text)
  (text.empty? || text.end_with?("\n")) ? text : "#{text}\n"
end

text = File.read(File.join(__dir__, "unstable.txt"))
cases = text.split(/^=== /).drop(1).map do |chunk|
  header, body = chunk.split("\n", 2)
  id, group, option_set = header.split
  template, destination = body.split(/^---\n/, 2)
  {id: id, group: group, option_set: option_set, template: side(template), destination: side(destination)}
end

unstable = cases.reject do |entry|
  runs = [entry[:destination]]
  MAX_RUNS.times do
    merger = Prism::Merge::SmartMerger.new(entry[:template], runs.last, **OPTION_SETS.fetch(entry[:option_set]))
    runs << merger.merge.to_s
    break if runs.size > 2 && runs[-1] == runs[-2]
  end
  outputs = runs.drop(1)
  outputs.pop if outputs[-1] == outputs[-2]
  puts "#{(outputs.size == 1) ? "stable  " : "UNSTABLE"} #{entry[:id]} (#{entry[:group]}, #{entry[:option_set]})"
  outputs.each_with_index { |output, index| puts "  run #{index + 1}: #{output.inspect}" } if outputs.size > 1
  outputs.size == 1
end

puts "prism-merge #{Prism::Merge::VERSION}: #{unstable.size} of #{cases.size} cases change on the second merge"
exit 1 if unstable.any?
