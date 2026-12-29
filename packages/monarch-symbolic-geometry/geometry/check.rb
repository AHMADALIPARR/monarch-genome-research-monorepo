# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
require_relative 'render'

g = SymbolicGeometry
count = 0
check = ->(name, cond) { raise name unless cond; count += 1 }
reject = ->(name, &f) do
  begin
    f.call
  rescue ArgumentError
    count += 1
  else
    raise "accepted invalid input: #{name}"
  end
end
close = ->(a, b) { (a - b).abs < 1e-10 }
degrees = ->(graph) do
  graph.edges.flatten.tally.values.uniq
end

seed, seed_circles = g.seed_of_life
flower, flower_circles = g.flower_of_life
check.call("Seed", [seed.vertices.size, seed.edges.size, seed_circles.size] == [7, 12, 7])
check.call("Flower", [flower.vertices.size, flower.edges.size, flower_circles.size] == [19, 42, 19])
check.call("all flower radii", flower_circles.all? { |c| c.radius == 1 })
check.call("Metatron K13", [g.metatron_graph.vertices.size, g.metatron_graph.edges.size] == [13, 78])
vesica, circles = g.vesica_piscis
check.call("vesica intersects both circles", vesica.vertices.last(2).all? do |p|
  circles.all? { |c| close.call(g.distance2(p, c.center), c.radius**2) }
end)
circle = ->(x, y, r) { g::Circle.new(center: [x, y], radius: r) }
check.call("external tangent", g.intersect(circle.call(0, 0, 1), circle.call(2, 0, 1)) == [[1.0, 0.0]])
check.call("disjoint", g.intersect(circle.call(0, 0, 1), circle.call(3, 0, 1)).empty?)
check.call("concentric", g.intersect(circle.call(0, 0, 1), circle.call(0, 0, 2)).empty?)
reject.call("coincident circles") { g.intersect(*[circle.call(0, 0, 1)] * 2) }
check.call("circle inverse radius", g.invert([2, 0], circle.call(0, 0, 3)) == [4.5, 0.0])
check.call("inversion involutive", g.invert(g.invert([2, 0], circle.call(0, 0, 3)), circle.call(0, 0, 3)) == [2.0, 0.0])
reject.call("circle inversion at center") { g.invert([0, 0], circle.call(0, 0, 2)) }

poly = g.polygon(5)
check.call("regular polygon", poly.edges.all? { |i, j| close.call(g.distance2(poly.vertices[i], poly.vertices[j]), 2 - 2 * Math.cos(g::TAU / 5)) })
check.call("square grid", g.lattice(4, 3).edges.size == 17)
check.call("triangular grid", g.lattice(4, 3, kind: :triangular).edges.size == 23)
check.call("hex shell center degree", g.hex_patch(2).edges.count { |e| e.include?(9) } == 6)
check.call("square versus triangular Gram", g.gram([1, 0], [0, 1])[0][1].zero? &&
  close.call(g.gram([1, 0], g.triangular_coordinates(0, 1))[0][1], 0.5))
torus = g.toroidal_lattice(4, 3)
check.call("torus degree and count", degrees.call(torus) == [4] && torus.edges.size == 24)
check.call("triangular torus degree", degrees.call(g.lattice(4, 3, kind: :triangular, periodic: true)) == [6])
check.call("seam shortest distance", g.periodic_distance2([0, 0], [3, 2], [4, 3]) == 2)
check.call("periodic projection", g.project([-1, 8], [4, 3]) == [3, 2])
check.call("periodic distance invariant", g.periodic_distance2([4, -3], [3, 2], [4, 3]) == 2)
reject.call("degenerate periodic graph") { g.toroidal_lattice(2, 3) }
check.call("Fibonacci radii", g.fibonacci_spiral(7).vertices.map { |v| v.sum(&:abs) } == [1, 1, 2, 3, 5, 8, 13])
check.call("gasket depth 3", [g.sierpinski(3).vertices.size, g.sierpinski(3).edges.size] == [42, 81])

{ tetrahedron: [4, 6, 3], cube: [8, 12, 3], octahedron: [6, 12, 4],
  icosahedron: [12, 30, 5], dodecahedron: [20, 30, 3] }.each do |solid, (v, e, d)|
  graph = g.platonic(solid)
  check.call(solid, [graph.vertices.size, graph.edges.size, degrees.call(graph)] == [v, e, [d]])
end

r = g.rotation(0.421)
f = g.reflection(0.76)
s = g.scaling(3)
t = g.translation([4, -2])
p = [2.0, -5.0]
q = [4.5, 3.2]
d2 = g.distance2(p, q)
check.call("rotation distance", close.call(g.distance2(r.call(p), r.call(q)), d2))
check.call("reflection distance", close.call(g.distance2(f.call(p), f.call(q)), d2))
check.call("scaling distance", close.call(g.distance2(s.call(p), s.call(q)), 9 * d2))
check.call("translation distance", close.call(g.distance2(t.call(p), t.call(q)), d2))
check.call("composition order", g.compose(t, r).call(p) == t.call(r.call(p)))
check.call("geometry change preserves vertex IDs and adjacency", g.change_coordinates(poly, &t).edges == poly.edges)
edit = g.edge_rewrite(poly, remove: [[1, 0]], add: [[0, 2]])
check.call("edge rewrite", edit.edges.include?([0, 2]) && !edit.edges.include?([0, 1]) && edit.vertices == poly.vertices)
reject.call("missing rewrite edge") { g.edge_rewrite(poly, remove: [[0, 2]], add: []) }

svg = GeometrySVG.sheet
check.call("SVG reproducible", svg == GeometrySVG.sheet && svg == File.binread(File.join(__dir__, "constructions.svg")))
puts "PASS symbolic geometry: #{count} checks"
