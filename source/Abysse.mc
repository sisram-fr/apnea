import Toybox.Graphics;
import Toybox.Lang;

// 1 · Abysse — lunette de profondimètre, jauges Body Battery (gauche) et récupération (droite)
module Abysse {
    function draw(dc as Graphics.Dc, g as Geo, d as Snapshot) as Void {
        var bg = g.c(0x031423, 0x000055);
        var text = g.c(0xEAF4FA, 0xFFFFFF);
        var gray = g.c(0x8FB0C6, 0xAAAAAA);
        var track = g.c(0x0F2E44, 0x000000);
        var cBB = g.c(0x3FD3E6, 0x00FFFF);
        var cRec = g.c(0xFF9A4D, 0xFFAA00);
        var heart = g.c(0xFF7A86, 0xFF5555);

        dc.setColor(bg, bg);
        dc.clear();

        // lunette graduée
        for (var i = 0; i < 60; i++) {
            var major = (i % 5 == 0);
            dc.setColor(major ? g.c(0x6F9DBD, 0xAAAAAA) : g.c(0x1E4560, 0x0055AA), Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(major ? (g.p(4) > 2 ? g.p(4) : 2) : 1);
            U.radial(dc, g, major ? 207 : 216, 226, i * 6);
        }
        dc.setPenWidth(1);

        // jauges
        var pen = g.p(12) < 5 ? 5 : g.p(12);
        var r = g.p(194);
        U.arc(dc, g.cx, g.cy, r, pen, track, Graphics.ARC_CLOCKWISE, 225, 135);
        U.arc(dc, g.cx, g.cy, r, pen, track, Graphics.ARC_COUNTER_CLOCKWISE, 315, 405);
        if (d.bb != null) {
            U.arc(dc, g.cx, g.cy, r, pen, cBB, Graphics.ARC_CLOCKWISE, 225, 225 - 90 * (d.bb as Number) / 100.0);
        }
        U.arc(dc, g.cx, g.cy, r, pen, cRec, Graphics.ARC_COUNTER_CLOCKWISE, 315, 315 + 90 * d.recRatio());

        // date + météo
        U.txt(dc, g.cx, g.p(62), g.tf(20), text, d.dateStr(), U.CENTER);
        var fw = g.tf(16);
        U.row(dc, g.cx, g.p(92), [
            [U.K_WEATHER, d.cond, fw, text],
            [U.K_GAP, g.p(6)],
            [U.K_TEXT, d.tempStr(), fw, text],
            [U.K_GAP, g.p(12)],
            [U.K_WIND, null, fw, gray],
            [U.K_GAP, g.p(6)],
            [U.K_TEXT, d.windStr(), fw, gray]
        ], U.CENTER);

        // heure
        U.txt(dc, g.cx, g.p(168), g.nf(118), text, d.timeStr(), U.CENTER);

        // valeurs des jauges
        var fl = g.tf(10);
        var fv = g.nf(36);
        // (en bas des arcs, là où chaque jauge démarre)
        // libellés courts si la ligne des pas (centrée, même hauteur) ne laisse pas la place
        var fs0 = g.tf(12);
        var stepsW = dc.getTextWidthInPixels(d.stepsStr(), g.tf(26)) + g.p(8) + dc.getTextWidthInPixels(Lbl.steps, fs0);
        var room = g.cx - stepsW / 2 - g.p(82) - g.p(8);
        var lBody = dc.getTextWidthInPixels(Lbl.body, fl) > room ? Lbl.bb : Lbl.body;
        var lRec = dc.getTextWidthInPixels(Lbl.recH, fl) > room ? Lbl.recShort : Lbl.recH;
        U.txt(dc, g.p(82), g.p(296), fl, gray, lBody, U.LEFT);
        U.txt(dc, g.p(82), g.p(328), fv, cBB, d.n(d.bb), U.LEFT);
        U.txt(dc, g.p(372), g.p(296), fl, gray, lRec, U.RIGHT);
        U.txt(dc, g.p(372), g.p(328), fv, cRec, d.recH(), U.RIGHT);

        // FC · VO2 · altitude
        var f = g.tf(24);
        var fs = g.tf(12);
        U.row(dc, g.cx, g.p(258), [
            [U.K_HEART, null, f, heart],
            [U.K_GAP, g.p(6)],
            [U.K_TEXT, d.n(d.hr), f, text],
            [U.K_GAP, g.p(24)],
            [U.K_TEXT, "VO2 ", fs, gray],
            [U.K_TEXT, d.n(d.vo2), f, text],
            [U.K_GAP, g.p(24)],
            [U.K_MOUNT, null, f, gray],
            [U.K_GAP, g.p(6)],
            [U.K_TEXT, d.n(d.alt) + " m", f, text]
        ], U.CENTER);

        // pas + objectif
        U.row(dc, g.cx, g.p(298), [
            [U.K_TEXT, d.stepsStr(), g.tf(26), text],
            [U.K_GAP, g.p(8)],
            [U.K_TEXT, Lbl.steps, fs, gray]
        ], U.CENTER);
        var bw = g.p(120);
        var bh = g.p(4) < 2 ? 2 : g.p(4);
        dc.setColor(track, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(g.cx - bw / 2, g.p(322), bw, bh);
        dc.setColor(text, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(g.cx - bw / 2, g.p(322), (bw * d.stepRatio()).toNumber(), bh);

        // autonomie
        var fb = g.tf(20);
        U.row(dc, g.cx, g.p(356), [
            [U.K_BATT, d.batPct, fb, gray, g.c(0x7CE08A, 0x55FF55)],
            [U.K_GAP, g.p(10)],
            [U.K_TEXT, d.batStr(), fb, text]
        ], U.CENTER);
    }
}
