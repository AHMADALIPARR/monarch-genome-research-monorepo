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
# Inputs: generated fixture (2 header lines + 1024 pixels), then native replay.
FNR==NR { if (FNR>2) values[0,FNR-3]=$1; next }
FNR<=3072 { panel=1+int((FNR-1)/1024); values[panel,(FNR-1)%1024]=$1 }
END {
    print "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 800 252\" role=\"img\">"
    print "<title>Synthetic crescent CLEAN fixture</title><desc>Truth, dirty observation, recovered component model, and signed residual; each panel uses its own absolute intensity scale.</desc>"
    print "<rect width=\"800\" height=\"252\" fill=\"#fff\"/>"
    split("Truth;Dirty;Model;Residual",names,";")
    split("#f2f6fa #d7e8f4 #b4d7ed #79bce0 #459ace #2475ad #15588a #103c62",blue," ")
    split("#f2f6fa #fbe5d8 #f7c8a8 #f4a376 #e67d4c #c95332 #9a3926 #68271b",red," ")
    for(p=0;p<4;p++) {
        ox=16+p*198; oy=29; max=0
        for(i=0;i<1024;i++) {
            v=values[p,i]+0; a=v<0?-v:v; if(a>max)max=a
        }
        printf "<text x=\"%d\" y=\"19\" font-family=\"sans-serif\" font-size=\"14\" font-weight=\"bold\" fill=\"#19354a\">%s</text>\n",ox,names[p+1]
        for(i=0;i<1024;i++) {
            v=values[p,i]+0; a=v<0?-v:v; b=max?int(7*a/max):0
            color=v<0?red[b+1]:blue[b+1]
            paths[color]=paths[color] sprintf("M%d %dh5v5h-5z",ox+5*(i%32),oy+5*int(i/32))
        }
        for(j=1;j<=8;j++) {
            color=blue[j]; if(paths[color]!="")printf "<path fill=\"%s\" d=\"%s\"/>\n",color,paths[color]
            delete paths[color]
            color=red[j]; if(paths[color]!="")printf "<path fill=\"%s\" d=\"%s\"/>\n",color,paths[color]
            delete paths[color]
        }
        printf "<rect x=\"%d\" y=\"%d\" width=\"160\" height=\"160\" fill=\"none\" stroke=\"#19354a\"/><text x=\"%d\" y=\"207\" font-family=\"sans-serif\" font-size=\"12\">max |value| = %d</text>\n",ox,oy,ox,max
    }
    print "<text x=\"16\" y=\"232\" font-family=\"sans-serif\" font-size=\"12\" fill=\"#19354a\">Blue: positive · orange: negative · independently scaled panels · 32×32 periodic synthetic pixels</text></svg>"
}
