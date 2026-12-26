import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// 3 · Bathymétrie — lignes de fond marin, profil Body Battery 24 h façon profil de plongée
module Bathymetrie {
    function draw(dc as Graphics.Dc, g as Geo, d as Snapshot, hist as Array<Number>) as Void {
        var bg = g.c(0x05272B, 0x000000);
        var contour = g.c(0x0F4A4E, 0x005555);
        var text = g.c(0xE6F7F4, 0xFFFFFF);
        var gray = g.c(0x8DBDB6, 0xAAAAAA);
        var acc = g.c(0x6FE7CF, 0x55FFAA);
        var coral = g.c(0xFF8A65, 0xFFAA55);
        var area = g.c(0x0D4A47, 0x005555);

        dc.setColor(bg, bg);
        dc.clear();

        // lignes bathymétriques
        dc.setColor(contour, Graphics.COLOR_TRANSPARENT);
        var bases = [70, 120, 160, 300, 340, 380, 420];
        for (var b = 0; b < bases.size(); b++) {
            var y0 = bases[b] as Number;
            var px = -1;
            var py = -1;
            for (var x = -10; x <= 470; x += 20) {
                var y = y0 + 14 * Math.sin(x / 70.0 + y0 * 0.37);
                var sx = g.p(x);
                var sy = g.p(y);
                if (px >= -g.p(10)) {
                    dc.drawLine(px, py, sx, sy);
                }
                px = sx;
                py = sy;
            }
        }

        // date + météo
        U.txt(dc, g.cx, g.p(50), g.tf(16), acc, d.dateStr(), U.CENTER);
        var fw = g.tf(15);
        U.row(dc, g.cx, g.p(50) + dc.getFontHeight(g.tf(16)) * 9 / 10, [
            [U.K_WEATHER, d.cond, fw, text],
            [U.K_GAP, g.p(6)],
            [U.K_TEXT, d.tempStr(), fw, text],
            [U.K_GAP, g.p(10)],
            [U.K_WIND, null, fw, gray],
            [U.K_GAP, g.p(5)],
            [U.K_TEXT, d.windStr(), fw, gray]
        ], U.CENTER);

        // heure
        U.txt(dc, g.cx, g.p(152), g.nf(100), text, d.timeStr(), U.CENTER);

        // profil Body Battery
        var gx0 = 80;
        var gx1 = 374;
        var gTop = 204;
        var gBot = 274;
        dc.setColor(g.c(0x2A6A6E, 0x00AAAA), Graphics.COLOR_TRANSPARENT);
        dc.drawLine(g.p(gx0), g.p(gBot), g.p(gx1), g.p(gBot));
        var n = hist.size();
        if (n >= 2) {
            var pts = [] as Array<Graphics.Point2D>;
            for (var i = 0; i < n; i++) {
                var x = gx0 + (gx1 - gx0) * i / (n - 1.0);
                var y = gTop + (100 - (hist[i] as Number)) * (gBot - gTop) / 100.0;
                pts.add([g.p(x), g.p(y)]);
            }
            var fillPts = [] as Array<Graphics.Point2D>;
            for (var i = 0; i < pts.size(); i++) {
                fillPts.add(pts[i]);
            }
            fillPts.add([g.p(gx1), g.p(gBot)]);
            fillPts.add([g.p(gx0), g.p(gBot)]);
            dc.setColor(area, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(fillPts);
            dc.setColor(acc, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(g.p(3) < 2 ? 2 : g.p(3));
            for (var i = 1; i < n; i++) {
                var a = pts[i - 1] as Array<Number>;
                var c = pts[i] as Array<Number>;
                dc.drawLine(a[0], a[1], c[0], c[1]);
            }
            dc.setPenWidth(1);
            var last = pts[n - 1] as Array<Number>;
            dc.fillCircle(last[0], last[1], g.p(5) < 3 ? 3 : g.p(5));
        }

        // Body Battery | récupération
        var fl = g.tf(12);
        var fv = g.tf(26);
        var lBB = Lbl.bodyBatt + " ";
        var lRec = Lbl.rec + " ";
        var need = dc.getTextWidthInPixels(lBB + lRec, fl) + dc.getTextWidthInPixels(d.n(d.bb) + d.recH() + " h", fv);
        if (need > g.p(280)) {
            lBB = Lbl.bb + " ";
            lRec = Lbl.recShort + " ";
        }
        U.row(dc, g.p(78), g.p(292), [
            [U.K_TEXT, lBB, fl, gray],
            [U.K_TEXT, d.n(d.bb), fv, acc]
        ], U.LEFT);
        U.row(dc, g.p(376), g.p(292), [
            [U.K_TEXT, lRec, fl, gray],
            [U.K_TEXT, d.recH() + " h", fv, coral]
        ], U.RIGHT);

        // FC · VO2 · pas · altitude
        var labels = [Lbl.hr, "VO2", Lbl.steps, "ALT"];
        var vals = [d.n(d.hr), d.n(d.vo2), d.stepsCompact(), d.n(d.alt) + " m"];
        var fs = g.tf(11);
        var fval = g.tf(22);
        for (var i = 0; i < 4; i++) {
            var x = g.p(103 + 82.5 * i);
            U.txt(dc, x, g.p(330), fs, gray, labels[i], U.CENTER);
            U.txt(dc, x, g.p(354), fval, text, vals[i], U.CENTER);
        }

        // autonomie
        var fb = g.tf(18);
        U.row(dc, g.cx, g.p(394), [
            [U.K_BATT, d.batPct, fb, gray, text],
            [U.K_GAP, g.p(8)],
            [U.K_TEXT, d.batStr(), fb, text]
        ], U.CENTER);
    }
}
