// ========================================================================
// SOVEREIGN LEVIATHAN NODE LICENSE
// License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
// SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
// Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
// ========================================================================
//
// This file is a covered work under the GNU Affero General Public License,
// version 3, together with the Sovereign Leviathan additional terms.
//
// Hark, though this node be but a spark,
// Its covenant endureth through the dark.
//
// Ignorantia juris non excusat.
// ========================================================================

#include <cstdint>
#include <iostream>
#include <limits>
#include <string>
#include <vector>

int main() {
    // Input: row and column counts, then zero-based bin/cell pairs.
    std::uint32_t rows, cols, row, col;
    if (!(std::cin >> rows >> cols) || !rows || !cols ||
        std::uint64_t(rows) * cols > 100000000) return 2;
    std::vector<std::uint16_t> counts(std::size_t(rows) * cols);
    while (true) {
        std::cin >> std::ws;
        if (std::cin.eof()) break;
        if (!(std::cin >> row >> col) || row >= rows || col >= cols) return 2;
        auto &count = counts[std::size_t(row) * cols + col];
        if (count == std::numeric_limits<std::uint16_t>::max()) return 2;
        ++count;
    }
    for (auto count : counts) {
        std::cout.put(static_cast<char>(count & 255));
        std::cout.put(static_cast<char>(count >> 8));
    }
    return std::cout ? 0 : 2;
}
