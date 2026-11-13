import Toybox.Graphics;
import Toybox.Lang;

// 2 · Ordinateur de plongée — fond noir, grille 3 × 2, barre d'autonomie segmentée
module Ordinateur {
    function draw(dc as Graphics.Dc, g as Geo, d as Snapshot) as Void {
        var text = g.c(0xF2F2F2, 0xFFFFFF);
        var gray = g.c(0xA3A3A3, 0xAAAAAA);
        var line = g.c(0x2E2E2E, 0x555555);
        var acc = g.c(0xFFB000, 0xFFAA00);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // en-tête : date | météo | vent
        var fh = g.tf(19);
        U.row(dc, g.cx, g.p(56), [
            [U.K_TEXT, d.dow + " " + d.day.format("%02d") + "." + d.monNum.format("%02d"), fh, text],
            [U.K_GAP, g.p(14)],
            [U.K_WEATHER, d.cond, fh, text],
            [U.K_GAP, g.p(5)],
            [U.K_TEXT, d.tempStr(), fh, text],
            [U.K_GAP, g.p(12)],
            [U.K_TEXT, d.windStr(), fh, gray]
        ], U.CENTER);
        dc.setColor(line, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(g.p(70), g.p(84), g.p(384), g.p(84));

        // heure
        U.txt(dc, g.cx, g.p(153), g.nf(128), text, d.timeStr(), U.CENTER);

        dc.setColor(acc, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(g.p(40), g.p(223), g.p(414), g.p(223));
        dc.setPenWidth(1);

        // grille
        var x0 = g.p(47);
        var cw = g.p(120);
        dc.setColor(line, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(x0 + cw, g.p(234), x0 + cw, g.p(362));
        dc.drawLine(x0 + 2 * cw, g.p(234), x0 + 2 * cw, g.p(362));
        dc.drawLine(x0, g.p(302), x0 + 3 * cw, g.p(302));

        var fl = g.tf(12);
        var f1 = g.nf(40);
        var f2 = g.nf(30);
        var labels = [Lbl.body, Lbl.recH, Lbl.hr, "VO2", Lbl.steps, Lbl.altM];
        var vals = [d.n(d.bb), d.recH(), d.n(d.hr), d.n(d.vo2), d.stepsCompact(), d.n(d.alt)];
        for (var i = 0; i < 6; i++) {
            var col = i % 3;
            var rowI = i / 3;
            var x = x0 + cw * col + cw / 2;
            var ly = rowI == 0 ? g.p(248) : g.p(316);
            var vy = rowI == 0 ? g.p(278) : g.p(343);
            U.txt(dc, x, ly, fl, gray, labels[i], U.CENTER);
            U.txt(dc, x, vy, rowI == 0 ? f1 : f2, (i < 2) ? acc : text, vals[i], U.CENTER);
        }

        // autonomie : 10 segments
        var segW = g.p(9) < 4 ? 4 : g.p(9);
        var segH = g.p(14) < 6 ? 6 : g.p(14);
        var gap = g.p(3) < 2 ? 2 : g.p(3);
        var fb = g.tf(19);
        var str = d.batStr();
        var segsW = 10 * segW + 9 * gap;
        var total = segsW + g.p(10) + dc.getTextWidthInPixels(str, fb);
        var x = g.cx - total / 2;
        var y = g.p(386);
        var filled = d.batPct == null ? 0 : ((d.batPct as Number) + 5) / 10;
        for (var i = 0; i < 10; i++) {
            dc.setColor(i < filled ? acc : line, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x + i * (segW + gap), y - segH / 2, segW, segH);
        }
        U.txt(dc, x + segsW + g.p(10), y, fb, text, str, U.LEFT);
    }
}
