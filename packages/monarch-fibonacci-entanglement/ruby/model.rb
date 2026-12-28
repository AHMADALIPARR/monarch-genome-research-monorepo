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

module FibonacciEntanglement
  module_function

  MAX_ITERATIONS = 20
  WEIGHTS = { "A" => 0, "B" => 1 }.freeze
  LOG_RATIO = Math.log(0.618)
  UNIFORM = Array.new(4, Rational(1, 2)).freeze

  def fibonacci_word(iterations = 10)
    unless iterations.is_a?(Integer) && (0..MAX_ITERATIONS).cover?(iterations)
      raise ArgumentError, "iterations must be an integer from 0 to #{MAX_ITERATIONS}"
    end

    word = "A"
    iterations.times { word = word.gsub(/[AB]/, { "A" => "AB", "B" => "A" }) }
    word
  end

  # The leading A gives Emax=1. Retain log Hz even when the float underflows.
  def frequency_table(iterations = 10)
    fibonacci_word(iterations).each_char.with_index.map do |label, index|
      exponent = index + WEIGHTS.fetch(label)
      log_hz = Math.log(440.0) + 1.5 * exponent * LOG_RATIO
      [index, label, 440.0 * Math.exp(1.5 * exponent * LOG_RATIO), log_hz]
    end
  end

  def probabilities(state)
    unless state.is_a?(Array) && state.size == 4 &&
           state.all? { |a| a.is_a?(Numeric) && a.finite? }
      raise ArgumentError, "expected four finite amplitudes"
    end

    p = state.map(&:abs2)
    raise ArgumentError, "state is not normalized" if (p.sum - 1).abs > 1e-12

    p
  end

  # Basis ordering: |00>, |01>, |10>, |11>; first bit is the control.
  def cnot(state)
    probabilities(state)
    a, b, c, d = state
    [a, b, d, c]
  end

  def concurrence(state)
    norm = probabilities(state).sum
    a, b, c, d = state
    (2 * (a * d - b * c).abs).quo(norm)
  end

  # Deterministic label selection, not a physical quantum measurement.
  # The first maximum wins a tie; return a basis vector, not a scalar index.
  def gated_collapse(state, threshold = 0.707)
    unless threshold.is_a?(Numeric) && threshold.real? && threshold.finite? &&
           (0..1).cover?(threshold)
      raise ArgumentError, "threshold must be a finite real number in [0, 1]"
    end

    p = probabilities(state)
    return state.dup unless concurrence(state) > threshold

    basis = p.index(p.max)
    Array.new(4) { |i| i == basis ? 1 : 0 }
  end

  def marginals(state)
    _, b, c, d = probabilities(state)
    [c + d, b + d]
  end
end

if $PROGRAM_NAME == __FILE__
  model = FibonacciEntanglement
  case ARGV.shift
  when "frequencies"
    abort "usage: ruby model.rb frequencies [iterations]" if ARGV.size > 1
    puts "index,symbol,frequency_hz,ln_frequency_hz"
    iterations = ARGV.empty? ? 10 : Integer(ARGV.first, 10)
    model.frequency_table(iterations).each { |row| puts row.join(",") }
  when "entanglement"
    abort "usage: ruby model.rb entanglement" unless ARGV.empty?
    h = Math.sqrt(0.5)
    { "uniform" => model::UNIFORM, "bell_control" => [h, 0, h, 0] }.each do |label, input|
      state = model.cnot(input)
      p0, p1 = model.marginals(state)
      g0, g1 = model.marginals(model.gated_collapse(state))
      printf "%s concurrence=%.12g marginals_before_gate=[%.12g,%.12g] after_gate=[%.12g,%.12g]\n",
             label, model.concurrence(state), p0, p1, g0, g1
    end
  else
    abort "usage: ruby model.rb {frequencies [iterations]|entanglement}"
  end
end
