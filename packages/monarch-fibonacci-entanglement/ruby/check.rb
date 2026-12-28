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
checks = 0
check = lambda do |label, ok|
  raise label unless ok
  checks += 1
end

prefixes = %w[A AB ABA ABAAB ABAABABA ABAABABAABAAB]
prefixes.each_with_index { |s, n| check.call("Fibonacci prefix #{n}", m.fibonacci_word(n) == s) }
lengths = (0..10).map { |n| m.fibonacci_word(n).length }
check.call("length recurrence", lengths.each_cons(3).all? { |a, b, c| a + b == c })
rows = m.frequency_table
check.call("frequency count and input symbols", rows.size == 144 && rows.map { |r| r[1] }.join == m.fibonacci_word)
check.call("frequency baseline", rows[0][2] == 440.0)
check.call("coincident B/A frequencies", rows[1][2] == rows[2][2])
check.call("frequency projection", (rows[1][2] - 440 * (0.618**3)).abs < 1e-10)
check.call("nonincreasing frequencies", rows.each_cons(2).all? { |a, b| a[2] >= b[2] && b[2] > 0 })
check.call("specified underflow behavior", m.frequency_table(20).last[2] == 0.0 && m.frequency_table(20).last[3].finite?)

uniform = m::UNIFORM
same = m.cnot(uniform)
check.call("uniform fixed point", same == uniform)
check.call("product state", m.concurrence(same) == 0)
check.call("uniform readout", m.marginals(m.gated_collapse(same)) == [0.5, 0.5])
h = Math.sqrt(0.5)
input = [h, 0, h, 0]
bell = m.cnot(input)
check.call("Bell prepared", bell == [h, 0, 0, h])
check.call("CNOT involution", m.cnot(bell) == input)
check.call("Bell concurrence", (m.concurrence(bell) - 1).abs < 1e-12)
check.call("Bell marginals", m.marginals(bell).all? { |p| (p - 0.5).abs < 1e-12 })
check.call("gate returns basis state with first-index tie break", m.gated_collapse(bell) == [1, 0, 0, 0])
check.call("threshold uses strict comparison", m.gated_collapse(bell, 1.0) == bell)
check.call("complex Born probabilities", m.marginals([0, Complex(0, h), h, 0]).all? { |p| (p - 0.5).abs < 1e-12 })

[
  ["iteration validation", -> { m.fibonacci_word(-1) }],
  ["normalization validation", -> { m.concurrence([1, 1, 0, 0]) }],
  ["nonfinite validation", -> { m.probabilities([Float::NAN, 0, 0, 0]) }],
  ["threshold validation", -> { m.gated_collapse(bell, -0.1) }]
].each do |label, action|
  rejected = begin
    action.call
    false
  rescue ArgumentError
    true
  end
  check.call(label, rejected)
end

puts "PASS Fibonacci and entanglement: #{checks} checks"
