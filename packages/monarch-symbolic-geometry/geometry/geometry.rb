# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
# Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
module SymbolicGeometry
  TAU = 2 * Math::PI
  TRIANGULAR_OFFSETS = [[1, 0], [0, 1], [-1, 1]].map(&:freeze).freeze
  SQUARE_OFFSETS = [[1, 0], [0, 1]].map(&:freeze).freeze

  # Integer vertex positions in the ordered array are identity, not coordinates.
  Graph = Struct.new(:vertices, :edges, keyword_init: true) do
    def initialize(vertices:, edges:)
      dimension = vertices.first&.length
      raise ArgumentError, "expected finite coordinates of one dimension" unless
        [2, 3].include?(dimension) &&
        vertices.all? { |v| v.length == dimension && v.all? { |x| x.is_a?(Numeric) && x.real? && x.finite? } }
      raise ArgumentError, "invalid undirected edge" unless edges.all? do |e|
        e.length == 2 && e[0] != e[1] &&
          e.all? { |i| i.is_a?(Integer) && i.between?(0, vertices.length - 1) }
      end
      super(vertices: vertices.map { |v| v.dup.freeze }.freeze,
            edges: edges.map(&:sort).uniq.sort.map(&:freeze).freeze)
      freeze
    end
  end

  Circle = Struct.new(:center, :radius, keyword_init: true) do
    def initialize(center:, radius:)
      raise ArgumentError, "invalid circle" unless center.length == 2 &&
        center.all? { |x| x.is_a?(Numeric) && x.real? && x.finite? } &&
        radius.is_a?(Numeric) && radius.real? && radius.finite? && radius.positive?
      super(center: center.dup.freeze, radius: radius)
      freeze
    end
  end

  module_function

  def dot(a, b)
    raise ArgumentError, "dimension mismatch" unless a.size == b.size
    a.zip(b).sum { |x, y| x * y }
  end

  def gram(a, b)
    [[dot(a, a), dot(a, b)], [dot(b, a), dot(b, b)]]
  end

  def distance2(a, b)
    raise ArgumentError, "dimension mismatch" unless a.size == b.size
    a.zip(b).sum { |x, y| (x - y)**2 }
  end

  def change_coordinates(graph, &f)
    Graph.new(vertices: graph.vertices.map(&f), edges: graph.edges)
  end

  def affine(matrix, offset)
    d = offset.length
    raise ArgumentError, "invalid affine dimensions" unless [2, 3].include?(d) &&
      matrix.length == d && matrix.all? { |row| row.length == d }
    m = matrix.map(&:dup)
    c = offset.dup
    ->(v) { m.zip(c).map { |row, t| dot(row, v) + t } }
  end

  # compose(f, g) applies g first.
  def compose(f, g)
    ->(point) { f.call(g.call(point)) }
  end

  def translation(offset)
    affine(Array.new(offset.length) { |i| Array.new(offset.length) { |j| i == j ? 1 : 0 } }, offset)
  end

  def rotation(theta)
    c, s = Math.cos(theta), Math.sin(theta)
    affine([[c, -s], [s, c]], [0, 0])
  end

  def reflection(theta)
    c, s = Math.cos(2 * theta), Math.sin(2 * theta)
    affine([[c, s], [s, -c]], [0, 0])
  end

  def scaling(factor, dimension = 2)
    affine(Array.new(dimension) { |i| Array.new(dimension) { |j| i == j ? factor : 0 } }, Array.new(dimension, 0))
  end

  def invert(point, circle)
    d2 = distance2(point, circle.center)
    raise ArgumentError, "circle inversion undefined at center" if d2.zero?
    point.zip(circle.center).map { |x, c| c + (x - c) * (circle.radius**2).fdiv(d2) }
  end

  # Returns [], one tangent point, or two points. Identical circles are not a finite intersection.
  def intersect(a, b, tolerance: 1e-12)
    dx, dy = b.center.zip(a.center).map { |x, y| x - y }
    d = Math.hypot(dx, dy)
    raise ArgumentError, "coincident circles" if d.zero? && a.radius == b.radius
    return [] if d.zero? || d > a.radius + b.radius + tolerance ||
                 d < (a.radius - b.radius).abs - tolerance
    u = (a.radius**2 - b.radius**2 + d**2).fdiv(2 * d)
    h2 = a.radius**2 - u**2
    return [] if h2 < -tolerance
    h = Math.sqrt([h2, 0].max)
    x = a.center[0] + u * dx / d
    y = a.center[1] + u * dy / d
    return [[x, y]] if h2 <= tolerance
    [[x - h * dy / d, y + h * dx / d], [x + h * dy / d, y - h * dx / d]].sort
  end

  def edge_rewrite(graph, remove:, add:)
    canonical = remove.map(&:sort)
    raise ArgumentError, "rewrite removes a missing edge" unless (canonical - graph.edges).empty?
    Graph.new(vertices: graph.vertices, edges: (graph.edges - canonical) + add)
  end

  def project(point, periods)
    raise ArgumentError, "invalid periods" unless periods.size == point.size &&
      periods.all? { |p| p.is_a?(Numeric) && p.real? && p.finite? && p.positive? }
    point.zip(periods).map { |x, width| x % width }
  end

  # Rectangular flat torus only; skew bases require a closest-lattice-image solve.
  def periodic_distance2(a, b, periods)
    raise ArgumentError, "dimension mismatch" unless a.size == b.size
    delta = project(a.zip(b).map { |x, y| x - y }, periods)
    delta.zip(periods).sum { |x, width| [x, width - x].min**2 }
  end

  def polygon(sides, radius: 1.0)
    raise ArgumentError, "invalid polygon" unless sides.is_a?(Integer) && sides >= 3 && radius.positive?
    points = Array.new(sides) { |i| [radius * Math.cos(TAU * i / sides), radius * Math.sin(TAU * i / sides)] }
    Graph.new(vertices: points, edges: Array.new(sides) { |i| [i, (i + 1) % sides] })
  end

  def triangular_coordinates(q, r)
    [q + r.fdiv(2), Math.sqrt(3) * r / 2]
  end

  def lattice(width, height, kind: :square, periodic: false)
    raise ArgumentError, "invalid dimensions" unless [width, height].all? { |n| n.is_a?(Integer) && n >= 2 }
    raise ArgumentError, "periodic graph requires at least three cells on each side" if periodic &&
      [width, height].min < 3
    offsets = { square: SQUARE_OFFSETS, triangular: TRIANGULAR_OFFSETS }.fetch(kind)
    points = (0...height).flat_map { |y| (0...width).map { |x| [x, y] } }
    edges = points.each_with_index.flat_map do |(x, y), i|
      offsets.filter_map do |dx, dy|
        a, b = x + dx, y + dy
        a, b = project([a, b], [width, height]) if periodic
        [i, a + width * b] if a.between?(0, width - 1) && b.between?(0, height - 1)
      end
    end
    vertices = kind == :triangular ? points.map { |x, y| triangular_coordinates(x, y) } : points
    Graph.new(vertices: vertices, edges: edges)
  end

  # Axial hexagonal shells with triangular nearest-neighbor adjacency.
  def hex_patch(shells)
    raise ArgumentError, "expected nonnegative integer shell count" unless shells.is_a?(Integer) && shells >= 0
    axial = (-shells..shells).flat_map do |r|
      (-shells..shells).filter_map { |q| [q, r] if [q.abs, r.abs, (q + r).abs].max <= shells }
    end
    ids = axial.each_with_index.to_h
    edges = axial.each_with_index.flat_map do |(q, r), i|
      TRIANGULAR_OFFSETS.filter_map do |dq, dr|
        j = ids[[q + dq, r + dr]]
        [i, j] if j
      end
    end
    Graph.new(vertices: axial.map { |q, r| triangular_coordinates(q, r) }, edges: edges)
  end

  # These named circle/graph arrangements have explicit conventions; they do not measure a physical effect.
  def seed_of_life
    circle_arrangement(1)
  end

  def flower_of_life
    circle_arrangement(2)
  end

  def circle_arrangement(shells)
    graph = hex_patch(shells)
    [graph, graph.vertices.map { |c| Circle.new(center: c, radius: 1) }]
  end

  def metatron_graph
    ring = polygon(6).vertices
    vertices = [[0, 0]] + ring + ring.map { |x, y| [2 * x, 2 * y] }
    Graph.new(vertices: vertices, edges: (0...vertices.length).to_a.combination(2).to_a)
  end

  def vesica_piscis
    circles = [Circle.new(center: [-0.5, 0], radius: 1), Circle.new(center: [0.5, 0], radius: 1)]
    points = circles.map(&:center) + intersect(*circles)
    [Graph.new(vertices: points, edges: [[0, 2], [0, 3], [1, 2], [1, 3]]), circles]
  end

  # Sampled polar Fibonacci spiral: radius at each quarter turn is the next Fibonacci number.
  # This defines a polyline, not a golden logarithmic spiral or the square-arc construction.
  def fibonacci_spiral(count)
    raise ArgumentError, "expected 2..64 radii" unless count.is_a?(Integer) && count.between?(2, 64)
    a = b = 1
    points = Array.new(count) do |i|
      x, y = [[1, 0], [0, 1], [-1, 0], [0, -1]][i % 4]
      point = [a * x, a * y]
      a, b = b, a + b
      point
    end
    Graph.new(vertices: points, edges: Array.new(count - 1) { |i| [i, i + 1] })
  end

  def platonic(solid)
    phi = (1 + Math.sqrt(5)) / 2
    signs = [-1, 1]
    cube = signs.repeated_permutation(3).to_a
    vertices = case solid
               when :tetrahedron then cube.select { |v| v.inject(:*) == 1 }
               when :cube then cube
               when :octahedron
                 (0...3).flat_map { |i| signs.map { |s| Array.new(3) { |j| i == j ? s : 0 } } }
               when :icosahedron, :dodecahedron
                 a, b = solid == :icosahedron ? [1, phi] : [1 / phi, phi]
                 v = signs.repeated_permutation(2).flat_map do |s, t|
                   row = [0, a * s, b * t]
                   solid == :icosahedron ? [row, row.rotate, row.rotate(2)] :
                                            [row.reverse, row.reverse.rotate, row.reverse.rotate(2)]
                 end
                 solid == :icosahedron ? v : cube + v
               else raise ArgumentError, "unknown Platonic solid"
               end
    candidates = (0...vertices.length).to_a.combination(2).map { |i, j| [distance2(vertices[i], vertices[j]), i, j] }
    edge2 = candidates.map(&:first).min
    Graph.new(vertices: vertices, edges: candidates.filter_map { |d, i, j| [i, j] if (d - edge2).abs <= 1e-10 })
  end

  # Sierpinski gasket, subdividing barycentric integer grid positions without approximate vertex merging.
  def sierpinski(depth)
    raise ArgumentError, "expected depth 0..8" unless depth.is_a?(Integer) && depth.between?(0, 8)
    scale = 2**depth
    triangles = [[[0, 0], [scale, 0], [0, scale]]]
    midpoint = ->(a, b) { a.zip(b).map { |x, y| (x + y) / 2 } }
    depth.times do
      triangles = triangles.flat_map do |a, b, c|
        ab, bc, ca = midpoint.call(a, b), midpoint.call(b, c), midpoint.call(c, a)
        [[a, ab, ca], [ab, b, bc], [ca, bc, c]]
      end
    end
    vertices = triangles.flatten(1).uniq.sort
    ids = vertices.each_with_index.to_h
    edges = triangles.flat_map { |corners| corners.map { |v| ids.fetch(v) }.combination(2).to_a }
    Graph.new(vertices: vertices.map { |q, r| triangular_coordinates(q.fdiv(scale), r.fdiv(scale)) }, edges: edges)
  end

  def toroidal_lattice(width, height)
    lattice(width, height, periodic: true)
  end
end
