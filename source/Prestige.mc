import Toybox.Graphics;
import Toybox.Lang;

// 4 · Prestige — montre de plongée à aiguilles, lunette 60 min, deux compteurs, guichet date
module Prestige {
    const HOUR_HAND = [[0, -109], [9, -87], [6, 17], [-6, 17], [-9, -87]];
    const HOUR_LUME = [[0, -97], [4.5, -84], [2.5, -13], [-2.5, -13], [-4.5, -84]];
    const MIN_HAND = [[0, -187], [6, -169], [4.5, 21], [-4.5, 21], [-6, -169]];
    const MIN_LUME = [[0, -175], [3, -164], [2, -15], [-2, -15], [-3, -164]];

    function draw(dc as Graphics.Dc, g as Geo, d as Snapshot, showSec as Boolean) as Void {
        var dial = g.c(0x0B0D10, 0x000000);
        var bezel = g.c(0x12161B, 0x000000);
        var silver = g.c(0xC9CED4, 0xAAAAAA);
        var steel = g.c(0x8A929B, 0x555555);
        var lume = g.c(0xEAF2E8, 0xFFFFFF);
        var dark = g.c(0x252B32, 0x555555);
        var red = g.c(0xE2463B, 0xFF0000);
        var sub = g.c(0xAEB5BC, 0xAAAAAA);

        dc.setColor(bezel, bezel);
        dc.clear();

        // ---- lunette ----
        dc.setColor(dial, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(g.cx, g.cy, g.p(199));
        dc.setColor(g.c(0x4A525B, 0x555555), Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(g.cx, g.cy, g.p(199));
        if (!g.amoled) {
            dc.drawCircle(g.cx, g.cy, g.p(226));
        }
        var fb = g.tf(18);
        for (var m = 1; m < 60; m++) {
            var a = m * 6;
            dc.setColor(silver, Graphics.COLOR_TRANSPARENT);
            if (m % 10 == 0) {
                var pt = U.polar(g.cx, g.cy, g.p(213), a);
                U.txt(dc, pt[0], pt[1], fb, silver, m.toString(), U.CENTER);
            } else if (m % 5 == 0) {
                dc.setPenWidth(g.p(4) < 2 ? 2 : g.p(4));
                U.radial(dc, g, 205, 221, a);
            } else if (m < 15) {
                dc.setPenWidth(g.p(2) < 1 ? 1 : g.p(2));
                U.radial(dc, g, 214, 222, a);
            }
        }
        dc.setPenWidth(1);
        dc.setColor(silver, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(U.poly(g, [[215, 4], [239, 4], [227, 24]]));
        dc.setColor(lume, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(g.p(227), g.p(11), g.p(3.2) < 2 ? 2 : g.p(3.2));

        // ---- piste minutes ----
        dc.setColor(g.c(0x5A626B, 0x555555), Graphics.COLOR_TRANSPARENT);
        for (var m = 0; m < 60; m++) {
            if (m % 5 != 0) {
                U.radial(dc, g, 187, 193, m * 6);
            }
        }

        // ---- index ----
        for (var i = 0; i < 12; i++) {
            var a = i * 30;
            if (i == 0) {
                dc.setColor(lume, Graphics.COLOR_TRANSPARENT);
                dc.fillPolygon(U.poly(g, [[211, 42], [243, 42], [227, 68]]));
            } else if (i == 3 || i == 6 || i == 9) {
                dc.setColor(silver, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(g.p(16) < 5 ? 5 : g.p(16));
                U.radial(dc, g, 159, 187, a);
                dc.setColor(lume, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(g.p(11) < 3 ? 3 : g.p(11));
                U.radial(dc, g, 161, 185, a);
                dc.setPenWidth(1);
            } else {
                var pt = U.polar(g.cx, g.cy, g.p(172), a);
                var r = g.p(9) < 3 ? 3 : g.p(9);
                dc.setColor(silver, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(pt[0], pt[1], r + 1);
                dc.setColor(lume, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(pt[0], pt[1], r - 1);
            }
        }

        // ---- compteurs ----
        subdial(dc, g, 147, d.bb, 100, d.n(d.bb), Lbl.bodyBatt, Lbl.bb, silver, dark, lume, sub);
        subdial(dc, g, 307, d.rec, 72 * 60, d.recH(), Lbl.recH, Lbl.recShort, silver, dark, lume, sub);

        // ---- inscriptions ----
        var fi = g.tf(12);
        var top = d.tempStr();
        if (!d.windStr().equals("")) {
            top += " · " + Lbl.wind + " " + d.windStr();
        }
        // la hauteur de ligne suit la police réelle (la plus petite police système varie selon l'écran)
        var lh = dc.getFontHeight(fi);
        U.txt(dc, g.cx, g.p(84) + lh / 2, fi, silver, top, U.CENTER);
        U.txt(dc, g.cx, g.p(84) + lh * 3 / 2, fi, red, d.batStr().toUpper(), U.CENTER);
        var fs = g.tf(11);
        var lh2 = dc.getFontHeight(fs);
        var yb = g.cy + g.p(48) + lh2 / 2;
        U.txt(dc, g.cx, yb, fs, silver, d.stepsStr() + " " + Lbl.steps + " · " + Lbl.hr + " " + d.n(d.hr), U.CENTER);
        U.txt(dc, g.cx, yb + lh2, fs, silver, "VO2 " + d.n(d.vo2) + " · " + d.n(d.alt) + " M", U.CENTER);

        // ---- guichet date ----
        var fd = g.tf(14);
        var ds = d.dow + " " + d.day;
        var ww = dc.getTextWidthInPixels(ds, fd) + g.p(14);
        if (ww < g.p(62)) {
            ww = g.p(62);
        }
        var wh = dc.getFontHeight(fd);
        if (wh < g.p(26)) {
            wh = g.p(26);
        }
        var wy = yb + lh2 + lh2 / 2 + wh / 2;
        if (wy + wh / 2 > g.p(384)) {
            wy = g.p(384) - wh / 2;
        }
        dc.setColor(g.c(0xF4F2EC, 0xFFFFFF), Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(g.cx - ww / 2, wy - wh / 2, ww, wh);
        dc.setColor(steel, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(g.cx - ww / 2, wy - wh / 2, ww, wh);
        U.txt(dc, g.cx, wy, fd, 0x111418, ds, U.CENTER);

        // ---- aiguilles ----
        var ha = (d.hour % 12 + d.min / 60.0) * 30;
        var ma = (d.min + d.sec / 60.0) * 6;
        hand(dc, g, HOUR_HAND, HOUR_LUME, ha, silver, lume);
        hand(dc, g, MIN_HAND, MIN_LUME, ma, silver, lume);
        if (showSec) {
            var sa = d.sec * 6;
            var p1 = U.rot(g, [[0, 39], [0, -189]], sa, g.cx, g.cy);
            var a = p1[0] as Array<Number>;
            var b = p1[1] as Array<Number>;
            dc.setColor(red, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(g.p(2) < 1 ? 1 : g.p(2));
            dc.drawLine(a[0], a[1], b[0], b[1]);
            dc.setPenWidth(1);
            var lp = U.polar(g.cx, g.cy, g.p(151), sa);
            dc.fillCircle(lp[0], lp[1], g.p(7) < 3 ? 3 : g.p(7));
            dc.setColor(lume, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(lp[0], lp[1], g.p(5) < 2 ? 2 : g.p(5));
        }
        dc.setColor(silver, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(g.cx, g.cy, g.p(7) < 3 ? 3 : g.p(7));
        dc.setColor(red, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(g.cx, g.cy, g.p(2.5) < 1 ? 1 : g.p(2.5));
    }

    function hand(dc as Graphics.Dc, g as Geo, shape as Array, lumeShape as Array, deg as Numeric, metal as Number, lume as Number) as Void {
        dc.setColor(metal, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(U.rot(g, shape, deg, g.cx, g.cy));
        dc.setColor(lume, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(U.rot(g, lumeShape, deg, g.cx, g.cy));
    }

    function subdial(dc as Graphics.Dc, g as Geo, x454 as Number, val as Number?, max as Number, str as String, label as String,
                     shortLabel as String, silver as Number, dark as Number, lume as Number, sub as Number) as Void {
        var x = g.p(x454);
        var y = g.cy;
        dc.setColor(g.c(0x4A525B, 0x555555), Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(x, y, g.p(43));
        var pen = g.p(4) < 2 ? 2 : g.p(4);
        var r = g.p(35);
        U.arc(dc, x, y, r, pen, dark, Graphics.ARC_CLOCKWISE, 225, -45);
        if (val != null) {
            var f = (val as Number).toFloat() / max;
            if (f > 1.0) {
                f = 1.0;
            }
            U.arc(dc, x, y, r, pen, silver, Graphics.ARC_CLOCKWISE, 225, 225 - 270 * f);
        }
        U.txt(dc, x, y - g.p(6), g.nf(24), lume, str, U.CENTER);
        var fl = g.tf(8);
        var lab = label;
        if (dc.getTextWidthInPixels(lab, fl) > g.p(60)) {
            lab = shortLabel;
        }
        // petits écrans : pas de place pour le libellé sous la valeur
        if (dc.getFontHeight(fl) <= g.p(30)) {
            U.txt(dc, x, y + g.p(30), fl, sub, lab, U.CENTER);
        }
    }
}
