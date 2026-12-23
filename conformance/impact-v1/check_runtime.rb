# frozen_string_literal: true

# Opt-in execution of reviewed Ruby snippets. A fresh namespace prevents
# declarations from leaking between cases. It is not a security sandbox.
require "json"

cases = JSON.parse(File.read(File.join(__dir__, "ruby_cases.json")))
abort "duplicate impact label" unless cases.map { |row| row.fetch("label") }.uniq.size == cases.size
examples = cases.select { |row| row.key?("runtime") }
abort "missing runtime examples" if examples.empty?
examples.each do |row|
  observed = %w[before after].map do |version|
    source = [row.fetch(version), row.fetch("consumer")].join("\n")
    begin
      value = Module.new.module_eval(source, row.fetch("label"))
      {"returns" => JSON.parse(JSON.generate(value))}
    rescue StandardError => error
      {"raises" => error.class.name}
    end
  end
  abort "#{row.fetch("label")} produced #{observed.inspect}" unless observed == row.fetch("runtime")
  abort "#{row.fetch("label")} changed despite SAFE" if row.fetch("expected") == "SAFE" && observed.first != observed.last
end
puts "#{examples.size} runtime checks passed"
