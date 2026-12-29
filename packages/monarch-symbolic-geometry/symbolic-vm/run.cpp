// SPDX-License-Identifier: AGPL-3.0-only
#include "vm.hpp"
#include <charconv>
#include <fstream>
#include <iostream>

using namespace monarch::symbolic;

template<class T> T integer(std::string_view s) {
    T value{};
    const auto result = std::from_chars(s.data(), s.data()+s.size(), value);
    if (result.ec != std::errc{} || result.ptr != s.data()+s.size())
        throw std::invalid_argument("invalid integer");
    return value;
}
std::string token(std::istream& in) {
    std::string value;
    if (!(in >> value)) throw std::invalid_argument("incomplete program");
    return value;
}
Board read_board(std::istream& in) {
    const std::string kind = token(in);
    const auto first = integer<std::size_t>(token(in));
    const auto second = integer<std::size_t>(token(in));
    const std::map<std::string,Topology> kinds{
        {"square",Topology::VonNeumann}, {"moore",Topology::Moore},
        {"hex",Topology::Hexagonal}, {"torus",Topology::Toroidal},
        {"graph",Topology::Graph}};
    const auto topology = kinds.at(kind);
    if (!first || first > 65536 || second > 524288 ||
        (topology != Topology::Graph && (!second || second > 65536/first)))
        throw std::invalid_argument("board exceeds size limit");
    const auto cells = topology == Topology::Graph ? first : first*second;
    std::vector<Op> code;
    code.reserve(cells);
    for (std::size_t n=0; n<cells; ++n) code.push_back(decode(token(in)));
    std::vector<Arc> arcs;
    if (topology == Topology::Graph)
        for (std::size_t n=0; n<second; ++n)
            arcs.push_back({integer<Cell>(token(in)),integer<std::size_t>(token(in)),
                            integer<Cell>(token(in))});
    std::string extra;
    if (in >> extra) throw std::invalid_argument("trailing program tokens");
    if (topology == Topology::Graph) return Board::graph(std::move(code),arcs);
    return Board::grid(topology,static_cast<int>(first),static_cast<int>(second),std::move(code));
}
int main(int argc, char** argv) {
    try {
        if (argc < 4) throw std::invalid_argument("usage: sgvm board.sg direction fuel [signed inputs...]");
        std::ifstream file(argv[1]);
        if (!file) throw std::invalid_argument("cannot open program");
        const auto fuel = integer<std::size_t>(argv[3]);
        if (fuel > 100000) throw std::invalid_argument("fuel exceeds 100000");
        std::vector<Word> words;
        for (int n=4; n<argc; ++n) words.push_back(integer<Word>(argv[n]));
        Machine machine(read_board(file),std::move(words),integer<std::size_t>(argv[2]));
        const auto outcome = machine.run(fuel);
        std::cout << machine.serialize(outcome);
        return outcome == Halt::Seal ? 0 : 1;
    } catch (const std::exception& e) {
        std::cerr << "sgvm: " << e.what() << '\n';
        return 2;
    }
}
