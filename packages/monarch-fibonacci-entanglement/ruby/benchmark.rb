# =======================================================================
# SOVEREIGN LEVIATHAN NODE LICENSE
# License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
# ========================================================================
#
# This file is a covered work under the GNU Affero General Public License,
# version 3, together with the Sovereign Leviathan additional terms.
#
# Hark, though this node be but a spark,
# Its covenant endureth through the dark.
#
# Ignorantia juris non excusat.
# ========================================================================

require_relative "model"
m = FibonacciEntanglement

# The Ruby process is an independent reference. It intentionally does not
# share the native array implementations or normalize any state vectors.
if ARGV.first == "--reference"
  case ARGV.fetch(1)
  when "words"
    puts (0...12_000).sum { |i| w = m.fibonacci_word(5 + i % 6); w.length + 3 * w.count("B") }
  when "states"
    puts (0...65_536).sum { |i|
      a, b, d, c = [1, 4, 16, 64].map { |k| i.div(k) % 4 - 1 }
      c += 2
      p = [a * a, b * b, c * c, d * d]
      norm = p.sum
      4 * (a * d - b * c)**2 + norm**2 +
        p.each_with_index.sum { |v, k| v * (k + 1) } + 5 * norm
    }
  else
    abort "unknown reference workload"
  end
  exit
end
abort "usage: ruby benchmark.rb" unless ARGV.empty?

root = File.expand_path("..", __dir__)
Dir.chdir(root)
uiua = ENV.fetch("UIUA", "uiua")
bqn = ENV.fetch("CBQN", "BQN")
ruby = ENV.fetch("RUBY", "ruby")
scratch = ENV.fetch("SCOUT_BENCH_TMP")
workloads = {
  "words" => [12_000, 1_528_000, "BenchWords.ua"],
  "states" => [65_536, 21_463_040, "BenchStates.ua"]
}

def timed(cmd, expected, cwd)
  start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  output = IO.popen(cmd, "r", chdir: cwd, &:read)
  elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
  abort "failed or wrong checksum from #{cmd.join(' ')}: #{output.inspect}" unless
    $?.success? && output.strip == expected.to_s
  elapsed
end

puts "workload,runtime,items,checksum,median_ms,min_ms,max_ms,ns_per_item"
workloads.each do |name, (count, expected, ua)|
  commands = {
    "ruby_reference" => [ruby, "--disable-gems", "ruby/benchmark.rb", "--reference", name],
    "cbqn" => [bqn, "cbqn/Bench.bqn", name],
    "uiua" => [uiua, "run", "--no-format", File.join(root, "uiua", ua)]
  }
  results = commands.transform_values { [] }
  commands.each { |runtime, cmd| timed(cmd, expected, runtime == "uiua" ? scratch : root) } # untimed warm-up per runtime
  7.times do |round|
    # Rotate run order so one runtime does not always run first.
    commands.to_a.rotate(round).each do |runtime, cmd|
      results.fetch(runtime) << timed(cmd, expected, runtime == "uiua" ? scratch : root)
    end
  end
  results.each do |runtime, times|
    lo, median, hi = times.min, times.sort.fetch(3), times.max
    printf "%s,%s,%d,%d,%.3f,%.3f,%.3f,%.1f\n",
           name, runtime, count, expected, median * 1e3, lo * 1e3, hi * 1e3, median * 1e9 / count
  end
end
