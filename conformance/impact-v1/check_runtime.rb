# frozen_string_literal: true

# Opt-in execution of reviewed Ruby snippets. A fresh namespace prevents
# declarations from leaking between cases. It is not a security sandbox.
#
# Every case is executed against both dependency versions:
# - a case marked `runtime` must produce exactly the recorded outcomes;
# - a case expected to be SAFE must behave the same before and after.
require "json"

PLAIN = [NilClass, TrueClass, FalseClass, Integer, Float, String, Symbol].freeze

# Values that survive JSON are compared as-is; anything else by class name,
# without the per-run namespace or object address.
def portable(value)
  case value
  when *PLAIN then JSON.parse(JSON.generate([value])).first
  when Array then value.map { |item| portable(item) }
  when Hash then value.to_h { |key, item| [key.to_s, portable(item)] }
  else value.class.name.to_s.split("::").last
  end
end

def observe(dependency, consumer, label)
  {"returns" => portable(Module.new.module_eval([dependency, consumer].join("\n"), label))}
rescue StandardError, ScriptError, SystemStackError => error
  {"raises" => error.class.name.to_s.split("::").last}
end

cases = JSON.parse(File.read(File.join(__dir__, "ruby_cases.json")))
abort "duplicate impact label" unless cases.map { |row| row.fetch("label") }.uniq.size == cases.size
abort "missing runtime examples" if cases.none? { |row| row.key?("runtime") }

recorded = 0
cases.each do |row|
  label = row.fetch("label")
  observed = %w[before after].map { |version| observe(row.fetch(version), row.fetch("consumer"), label) }
  if row.key?("runtime")
    recorded += 1
    abort "#{label} produced #{observed.inspect}" unless observed == row.fetch("runtime")
  end
  abort "#{label} changed despite SAFE: #{observed.inspect}" if row.fetch("expected") == "SAFE" && observed.first != observed.last
end
puts "#{cases.size} cases executed, #{recorded} recorded outcomes matched"
