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
# awk -v kind=point -f generate.awk
BEGIN {
    if (kind!="point" && kind!="double" && kind!="ring" && kind!="crescent") exit 2
    n=32; print n; print 128
    for (y=0;y<n;y++) for (x=0;x<n;x++) {
        dx=x-16; dy=y-16; r=dx*dx+dy*dy; z=0
        if (kind=="point" && x==16 && y==16) z=128
        if (kind=="double") {
            if (x==10 && y==12) z=128
            if (x==21 && y==20) z=96
        }
        if (kind=="ring" && r>=64 && r<=81) z=96
        if (kind=="crescent" && r<=100 && (dx-4)*(dx-4)+dy*dy>=64) z=96
        print z
    }
}
