// SPDX-License-Identifier: AGPL-3.0-only
#include "vm.hpp"
#include <iostream>
#include <stdexcept>
#include <string>
#include <tuple>

using namespace monarch::symbolic;

static int passed = 0;
static void check(bool ok, const char* name) {
    if (!ok) throw std::runtime_error(name);
    ++passed;
}
template<class F> static bool rejects(F fn) {
    try { fn(); }
    catch (const std::invalid_argument&) { return true; }
    return false;
}
static std::vector<Op> row(std::initializer_list<std::string_view> entries) {
    std::vector<Op> result;
    for (auto e : entries) result.push_back(decode(e));
    return result;
}

int main(int argc,char** argv) {
    try {
        std::vector<Op> nine(9,Op::Void);
        nine[4] = Op::Origin;
        nine[0] = Op::Rupture;
        check(Board::grid(Topology::VonNeumann,3,3,nine).nearby(4).size()==4,"von Neumann");
        check(Board::grid(Topology::Moore,3,3,nine).nearby(4).size()==8,"Moore");
        check(Board::grid(Topology::Hexagonal,3,3,nine).nearby(4).size()==6,"hexagonal");
        check(Board::grid(Topology::Toroidal,3,3,nine).advance(0,2)==2,"periodic x");
        check(Board::grid(Topology::Toroidal,3,3,nine).advance(0,3)==6,"periodic y");
        const auto tiny=Board::grid(Topology::Toroidal,1,2,row({"☉","M"}));
        check(tiny.nearby(0)==std::set<Cell>{1},"periodic duplicate and self exclusion");
        check(tiny.advance(0,0)==0,"periodic self motion");

        const auto g=Board::graph(row({"☉","1","M","6","Ω"}),
                                 {{0,9,1},{1,9,2},{2,9,3},{3,9,4},{2,2,4}});
        Machine graph(g,{},9);
        check(graph.run(10)==Halt::Seal,"non-grid graph traversal");
        check(graph.context().output==std::vector<Word>{1},"graph neighbor mine count");
        check(graph.trace()[2].rupture==1,"rupture power");
        check(graph.context().revealed==std::set<Cell>{0,1,2,3,4},"rupture reveals");
        check(graph.trace()[2].revealed==std::vector<Cell>{2,3,4},"ordered reveal delta");
        check(graph.transforms().size()+1==graph.trace().size(),"trace/transform edge count");
        check(graph.transforms()[2].from==2 && graph.transforms()[2].to==3,"transform coordinates");
        Machine staged(g,{},9);
        check(staged.run(2)==Halt::Fuel && staged.run(3)==Halt::Seal,"fuel resumability");
        check(graph.serialize(Halt::Seal)==staged.serialize(Halt::Seal),"deterministic trace");
        const std::string golden =
            "monarch-sgvm-1\ndirection=9|halt=seal\n"
            "0|11|1|0|||0,\n1|1|2|1|||1,\n2|9|3|1||1|2,3,4,\n"
            "3|6|4|0|1||\n4|10||0|||\n";
        check(graph.serialize(Halt::Seal)==golden,"canonical trace golden");
        check(!graph.step(),"terminal idempotence");

        const auto gate=Board::grid(Topology::VonNeumann,6,1,row({"☉","8","0","M","◇","Ω"}));
        Machine jumper(gate);
        check(jumper.run(8)==Halt::Seal && jumper.trace()[1].to==3,"bounded gate lands on mine");
        check(!jumper.trace()[2].rupture,"empty rupture inert");
        const auto loop=Board::grid(Topology::Toroidal,2,1,row({"☉","8"}));
        Machine looping(loop);
        check(looping.run(9)==Halt::Fuel && looping.trace().size()==9,"gate terminates scan on cycle");

        const auto ops=Board::grid(Topology::Moore,13,1,
            row({"☉","7","7","4","7","5","7","3","6","7","2","△","Ω"}));
        Machine m(ops,{8,3,4,-2,99});
        check(m.run(13)==Halt::Seal && m.context().output==std::vector<Word>{18} && m.stack().empty(),
              "input/subtract/multiply/add/output/drop/marker");
        Machine exhausted(ops);
        check(exhausted.run(13)==Halt::InputExhausted && exhausted.trace().size()==2,"input exhausted");

        const auto cut=Board::grid(Topology::VonNeumann,2,1,row({"☉","4"}));
        Machine under(cut);
        check(under.run(3)==Halt::StackUnderflow && under.stack().empty(),"arithmetic underflow");
        const auto boundary=Board::grid(Topology::VonNeumann,2,1,row({"☉","○"}));
        Machine at_edge(boundary);
        check(at_edge.run(3)==Halt::Boundary && at_edge.trace()[1].op==Op::Circle,
              "boundary after inert marker");
        const Word min=std::numeric_limits<Word>::min(), max=std::numeric_limits<Word>::max();
        for (const auto &[op,a,b]: std::array<std::tuple<Op,Word,Word>,9>{{
                std::tuple<Op,Word,Word>{Op::Fuse,max,1}, {Op::Fuse,min,-1},
                {Op::Cut,min,1},{Op::Cut,max,-1},{Op::Forge,min,-1},
                {Op::Forge,-1,min},{Op::Forge,max,2},{Op::Forge,max,-2},{Op::Forge,min,2}}}) {
            const auto math=Board::grid(Topology::VonNeumann,4,1,{Op::Origin,Op::Listen,Op::Listen,op});
            Machine overflow(math,{a,b});
            check(overflow.run(4)==Halt::Overflow && overflow.stack()==std::vector<Word>{a,b},
                  "overflow without partial stack update");
        }
        check(rejects([]{ Board::graph(row({"0"}),{}); }),"missing origin");
        check(rejects([]{ Board::graph(row({"☉","☉"}),{}); }),"multiple origins");
        check(rejects([]{ Board::graph(row({"☉"}),{{0,0,1}}); }),"bad endpoint");
        check(rejects([]{ Board::graph(row({"☉","0"}),{{0,0,1},{0,0,0}}); }),"ambiguous direction");
        check(rejects([]{ Board::grid(Topology::Moore,2,1,row({"☉"})); }),"dimension mismatch");
        check(rejects([&]{ Machine wrong(cut,{},8); }),"invalid grid direction");
        check(rejects([]{ decode("?"); }),"invalid glyph");
        if (argc==2 && std::string_view(argv[1])=="--trace") std::cout << graph.serialize(Halt::Seal);
        else if (argc==1) std::cout << "symbolic-vm: " << passed << " checks passed\n";
        else return 2;
        return 0;
    } catch (const std::exception& error) {
        std::cerr<<"symbolic-vm test failed: "<<error.what()<<'\n';
        return 1;
    }
}
