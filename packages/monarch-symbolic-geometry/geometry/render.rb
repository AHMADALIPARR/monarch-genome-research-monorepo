# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
require_relative 'geometry'

module GeometrySVG
  module_function

  CELL = 240

  def diagram(graph, circles, index, name, caption)
    x = (index % 3) * CELL
    y = (index / 3) * CELL
    origin = [x + CELL / 2, y + 120]
    xs = graph.vertices.map(&:first) + circles.flat_map { |c| [c.center[0] - c.radius, c.center[0] + c.radius] }
    ys = graph.vertices.map { |p| p[1] } + circles.flat_map { |c| [c.center[1] - c.radius, c.center[1] + c.radius] }
    center = [(xs.min + xs.max) / 2.0, (ys.min + ys.max) / 2.0]
    scale = 160.0 / [xs.max - xs.min, ys.max - ys.min].max
    unless scale.finite? && scale.positive?
      raise ArgumentError, "diagram needs finite nonzero extent"
    end
    pixel = ->((a, b)) { [origin[0] + scale * (a - center[0]), origin[1] - scale * (b - center[1])] }
    vertices = graph.vertices.map(&pixel)
    out = [format('  <g><rect x="%d" y="%d" width="228" height="228" rx="10" fill="#f8fbff" stroke="#c4d3e3"/>', x + 6, y + 6),
           format('    <text x="%d" y="%d" font-size="17" font-weight="bold">%s</text>', origin[0], y + 29, name)]
    circles.each do |c|
      a, b = pixel.call(c.center)
      out << format('    <circle cx="%.3f" cy="%.3f" r="%.3f" fill="none" stroke="#187257"/>', a, b, c.radius * scale)
    end
    graph.edges.each do |i, j|
      a, b = vertices[i]
      c, d = vertices[j]
      out << format('    <line x1="%.3f" y1="%.3f" x2="%.3f" y2="%.3f" stroke="#346aab" stroke-opacity="0.56"/>', a, b, c, d)
    end
    vertices.each do |a, b|
      out << format('    <circle cx="%.3f" cy="%.3f" r="2.4" fill="#b04135"/>', a, b)
    end
    out << format('    <text x="%d" y="%d" font-size="13">%s</text></g>', origin[0], y + 221, caption)
    out
  end

  def sheet
    g = SymbolicGeometry
    items = [
      [*g.seed_of_life, "Seed of Life", "Seven equal-radius circles"],
      [*g.flower_of_life, "Flower of Life", "Nineteen circle centers"],
      [g.metatron_graph, [], "Metatron graph", "Complete graph on 13 centers"],
      [*g.vesica_piscis, "Vesica Piscis", "Two circles and their intersections"],
      [g.sierpinski(3), [], "Sierpinski gasket", "Three rounds of triangle recursion"],
      [g.toroidal_lattice(5, 4), [], "Periodic square lattice", "Edges connect opposite sides"]
    ]
    ([%(<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 720 480" role="img" aria-labelledby="name">),
      '  <title id="name">Constructed geometry and periodic adjacency</title>',
      '  <g font-family="system-ui,sans-serif" fill="#142b4c" text-anchor="middle">'] +
      items.each_with_index.flat_map { |(graph, circles, name, caption), i| diagram(graph, circles, i, name, caption) } +
      ['  </g>', '</svg>']).join("\n") + "\n"
  end
end

print GeometrySVG.sheet if $PROGRAM_NAME == __FILE__
