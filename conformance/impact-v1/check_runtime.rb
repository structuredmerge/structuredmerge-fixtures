# frozen_string_literal: true

# Execute reviewed snippets in fresh Ruby processes. This is not a sandbox.
#
# Every case is executed against both dependency versions:
# - a case marked `runtime` must produce exactly the recorded outcomes;
# - a case expected to be SAFE must behave the same before and after.
require "json"
require "open3"
require "rbconfig"

module ImpactRuntime
  module_function

  PLAIN = [NilClass, TrueClass, FalseClass, Integer, Float, String, Symbol].freeze

  # Values that survive JSON are compared as-is; anything else by class name,
  # without the per-run object address.
  def portable(value)
    case value
    when *PLAIN then JSON.parse(JSON.generate([value])).first
    when Array then value.map { |item| portable(item) }
    when Hash then value.to_h { |key, item| [key.to_s, portable(item)] }
    else value.class.name.to_s
    end
  end

  # A module wrapper would insert a lexical scope ahead of inherited constants.
  # Keep fixture stdout separate from the observation.
  def run_fixture
    output = STDOUT.dup
    STDOUT.reopen(File::NULL, "w")
    observation = begin
      {"returns" => portable(TOPLEVEL_BINDING.eval(STDIN.read, ARGV.fetch(1)))}
    rescue StandardError, ScriptError, SystemStackError => error
      {"raises" => error.class.name.to_s}
    end
    output.puts JSON.generate(observation)
  end

  def observe(dependency, consumer, label)
    out, err, status = Open3.capture3(
      RbConfig.ruby, "--disable-gems", __FILE__, "--observe", label,
      stdin_data: [dependency, consumer].join("\n")
    )
    abort "#{label}: runtime check failed: #{err}" unless status.success?
    JSON.parse(out)
  end

  def check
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
  end
end

if ARGV.first == "--observe"
  ImpactRuntime.run_fixture
else
  ImpactRuntime.check
end
