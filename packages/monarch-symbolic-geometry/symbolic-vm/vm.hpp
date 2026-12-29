// SPDX-License-Identifier: AGPL-3.0-only
#ifndef MONARCH_SYMBOLIC_VM_HPP
#define MONARCH_SYMBOLIC_VM_HPP

#include <algorithm>
#include <array>
#include <cstdint>
#include <limits>
#include <locale>
#include <map>
#include <optional>
#include <set>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace monarch::symbolic {

using Cell = std::size_t;
using Word = std::int64_t;

enum class Op {
    Void, Seed, Drop, Fuse, Cut, Forge, Echo, Listen, Gate, Rupture, Seal,
    Origin, Cube, Triangle, Hexagon, Pentacle, Circle
};

inline constexpr std::array<std::string_view,17> glyphs{
    "0","1","2","3","4","5","6","7","8","M","Ω","☉","◇","△","⬡","⌹","○"
};

inline Op decode(std::string_view glyph) {
    const auto it = std::find(glyphs.begin(), glyphs.end(), glyph);
    if (it == glyphs.end()) throw std::invalid_argument("unknown glyph");
    return static_cast<Op>(it - glyphs.begin());
}

enum class Topology { VonNeumann, Moore, Hexagonal, Toroidal, Graph };

inline constexpr std::array<std::pair<int,int>,8> displacement{{
    {1,0}, {0,1}, {-1,0}, {0,-1}, {1,-1}, {-1,1}, {1,1}, {-1,-1}
}};

struct Arc { Cell from; std::size_t direction; Cell to; };

class Board {
    Topology topology_;
    std::vector<Op> code_;
    Cell origin_;
    std::vector<std::map<std::size_t, Cell>> moves_;
    std::vector<std::set<Cell>> neighbors_;

    Board(Topology kind, std::vector<Op> code)
        : topology_(kind), code_(std::move(code)), origin_(0),
          moves_(code_.size()), neighbors_(code_.size()) {
        bool found = false;
        for (Cell i = 0; i < code_.size(); ++i)
            if (code_[i] == Op::Origin) {
                if (found) throw std::invalid_argument("multiple origins");
                found = true;
                origin_ = i;
            }
        if (!found) throw std::invalid_argument("missing origin");
    }

    void add(Arc a) {
        if (a.from >= code_.size() || a.to >= code_.size())
            throw std::invalid_argument("arc endpoint outside board");
        if (!moves_[a.from].emplace(a.direction, a.to).second)
            throw std::invalid_argument("duplicate direction at vertex");
        if (a.to != a.from) neighbors_[a.from].insert(a.to);
    }

public:
    static Board grid(Topology kind, int w, int h, std::vector<Op> code) {
        if (kind == Topology::Graph || w <= 0 || h <= 0 ||
            static_cast<std::uint64_t>(w) * static_cast<std::uint64_t>(h) != code.size())
            throw std::invalid_argument("invalid grid dimensions");
        Board b(kind, std::move(code));
        const auto directions = b.direction_count();
        for (int y = 0; y < h; ++y)
            for (int x = 0; x < w; ++x)
                for (std::size_t d = 0; d < directions; ++d) {
                    auto [dx,dy] = displacement[d];
                    int nx = x + dx, ny = y + dy;
                    if (kind == Topology::Toroidal) {
                        if (nx < 0) nx += w;
                        if (ny < 0) ny += h;
                        if (nx >= w) nx -= w;
                        if (ny >= h) ny -= h;
                    }
                    if (nx >= 0 && nx < w && ny >= 0 && ny < h)
                        b.add({static_cast<Cell>(y)*w+x, d, static_cast<Cell>(ny)*w+nx});
                }
        return b;
    }

    static Board graph(std::vector<Op> code, const std::vector<Arc>& arcs) {
        Board b(Topology::Graph, std::move(code));
        for (auto a : arcs) b.add(a);
        return b;
    }

    std::size_t direction_count() const {
        switch (topology_) {
        case Topology::VonNeumann: case Topology::Toroidal: return 4;
        case Topology::Moore: return 8;
        case Topology::Hexagonal: return 6;
        case Topology::Graph: return 0; // open set of labels
        }
        throw std::logic_error("unknown topology");
    }

    bool valid_direction(std::size_t d) const {
        return topology_ == Topology::Graph || d < direction_count();
    }
    Cell origin() const { return origin_; }
    Op op(Cell a) const { return code_.at(a); }
    const std::set<Cell>& nearby(Cell a) const { return neighbors_.at(a); }

    std::optional<Cell> advance(Cell a, std::size_t direction) const {
        const auto& next = moves_.at(a);
        const auto it = next.find(direction);
        return it == next.end() ? std::nullopt : std::optional<Cell>(it->second);
    }

    std::optional<Cell> gate(Cell a, std::size_t direction) const {
        const auto first = advance(a, direction);
        std::set<Cell> visited{a};
        for (auto next = first; next && visited.insert(*next).second;
             next = advance(*next, direction))
            if (op(*next) == Op::Rupture) return next;
        return first;
    }
};

enum class Halt { Running, Seal, Boundary, StackUnderflow, InputExhausted, Overflow, Fuel };

inline const char* halt_name(Halt h) {
    switch(h) {
    case Halt::Running: return "running";
    case Halt::Seal: return "seal";
    case Halt::Boundary: return "boundary";
    case Halt::StackUnderflow: return "stack_underflow";
    case Halt::InputExhausted: return "input_exhausted";
    case Halt::Overflow: return "overflow";
    case Halt::Fuel: return "fuel";
    }
    throw std::logic_error("unknown halt");
}

struct Transform { Cell from; Cell to; };
struct Context {
    std::vector<Word> input;
    std::size_t read = 0;
    std::vector<Word> output;
    std::set<Cell> revealed;
};
struct Event {
    Cell from;
    Op op;
    std::optional<Cell> to;
    std::size_t depth;
    std::optional<Word> io;
    std::optional<Word> rupture;
    std::vector<Cell> revealed;
};

class Machine {
    Board board_;
    Cell cursor_;
    std::size_t direction_;
    std::vector<Word> stack_;
    Context context_;
    std::vector<Transform> transforms_;
    std::vector<Event> trace_;
    Halt halt_ = Halt::Running;

    static std::optional<Word> arithmetic(Op op, Word a, Word b) {
        constexpr Word min = std::numeric_limits<Word>::min(), max = std::numeric_limits<Word>::max();
        if (op == Op::Fuse) {
            if ((b > 0 && a > max-b) || (b < 0 && a < min-b)) return std::nullopt;
            return a + b;
        }
        if (op == Op::Cut) {
            if ((b < 0 && a > max+b) || (b > 0 && a < min+b)) return std::nullopt;
            return a - b;
        }
        if (a > 0) {
            if ((b > 0 && a > max/b) || (b < 0 && b < min/a)) return std::nullopt;
        } else if (a < 0) {
            if ((b > 0 && a < min/b) || (b < 0 && a < max/b)) return std::nullopt;
        }
        return a * b;
    }

public:
    Machine(Board b, std::vector<Word> input = {}, std::size_t direction = 0)
        : board_(std::move(b)), cursor_(board_.origin()), direction_(direction), context_{std::move(input),0,{},{}} {
        if (!board_.valid_direction(direction)) throw std::invalid_argument("invalid direction");
    }

    bool step() {
        const auto& b = board_;
        if (halt_ != Halt::Running) return false;
        const Op op = b.op(cursor_);
        auto next = op == Op::Gate ? b.gate(cursor_,direction_) : b.advance(cursor_,direction_);
        Event e{cursor_,op,std::nullopt,0,std::nullopt,std::nullopt,{}};
        auto reveal = [&](Cell c) {
            if (context_.revealed.insert(c).second) e.revealed.push_back(c);
        };
        reveal(cursor_);

        switch (op) {
        case Op::Seed: {
            const auto& adjacent = b.nearby(cursor_);
            stack_.push_back(std::count_if(adjacent.begin(),adjacent.end(),
                [&](Cell c){ return b.op(c) == Op::Rupture; }));
            break;
        }
        case Op::Fuse: case Op::Cut: case Op::Forge:
            if (stack_.size() < 2) halt_ = Halt::StackUnderflow;
            else {
                auto r = arithmetic(op,stack_[stack_.size()-2],stack_.back());
                if (!r) halt_ = Halt::Overflow;
                else {
                    stack_.pop_back();
                    stack_.back() = *r;
                }
            }
            break;
        case Op::Drop: case Op::Echo:
            if (stack_.empty()) halt_ = Halt::StackUnderflow;
            else {
                if (op == Op::Echo) {
                    context_.output.push_back(stack_.back());
                    e.io = stack_.back();
                }
                stack_.pop_back();
            }
            break;
        case Op::Listen:
            if (context_.read == context_.input.size()) halt_ = Halt::InputExhausted;
            else {
                e.io = context_.input[context_.read++];
                stack_.push_back(*e.io);
            }
            break;
        case Op::Rupture:
            if (!stack_.empty() && stack_.back() != 0) {
                e.rupture = stack_.back();
                for (Cell c : b.nearby(cursor_)) reveal(c);
            }
            break;
        case Op::Seal: halt_ = Halt::Seal; break;
        case Op::Void: case Op::Gate: case Op::Origin: case Op::Cube:
        case Op::Triangle: case Op::Hexagon: case Op::Pentacle: case Op::Circle:
            break;
        }

        if (halt_ == Halt::Running) {
            if (!next) halt_ = Halt::Boundary;
            else {
                e.to = *next;
                transforms_.push_back({cursor_,*next});
                cursor_ = *next;
            }
        }
        e.depth = stack_.size();
        trace_.push_back(std::move(e));
        return true;
    }

    Halt run(std::size_t fuel) {
        while (fuel > 0 && step()) --fuel;
        return halt_ == Halt::Running ? Halt::Fuel : halt_;
    }

    const std::vector<Word>& stack() const { return stack_; }
    const Context& context() const { return context_; }
    const std::vector<Transform>& transforms() const { return transforms_; }
    const std::vector<Event>& trace() const { return trace_; }
    Cell cursor() const { return cursor_; }

    // Versioned, ASCII, locale-stable trace text. Replay separately checks correctness.
    std::string serialize(Halt outcome) const {
        std::ostringstream os;
        os.imbue(std::locale::classic());
        os << "monarch-sgvm-1\ndirection=" << direction_ << "|halt=" << halt_name(outcome) << '\n';
        for (const auto& e : trace_) {
            os << e.from << '|' << static_cast<unsigned>(e.op) << '|';
            if (e.to) os << *e.to;
            os << '|' << e.depth << '|';
            if (e.io) os << *e.io;
            os << '|';
            if (e.rupture) os << *e.rupture;
            os << '|';
            for (const auto c : e.revealed) os << c << ',';
            os << '\n';
        }
        return os.str();
    }
};

} // namespace monarch::symbolic
#endif
