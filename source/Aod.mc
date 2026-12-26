import Toybox.Graphics;
import Toybox.Lang;

// Mode « always-on » AMOLED : peu de pixels allumés, léger décalage chaque minute (anti-marquage)
module Aod {
    function draw(dc as Graphics.Dc, g as Geo, d as Snapshot, style as Number) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        var shift = ((d.min % 5) - 2) * 2;
        var gray = 0x8A8A8A;
        var dim = 0x4A4A4A;

        if (style == Settings.STYLE_PRESTIGE) {
            var cx = g.cx + shift;
            var cy = g.cy + shift;
            dc.setColor(dim, Graphics.COLOR_TRANSPARENT);
            for (var i = 0; i < 12; i++) {
                var a = U.polar(cx, cy, g.p(176), i * 30);
                var b = U.polar(cx, cy, g.p(190), i * 30);
                dc.drawLine(a[0], a[1], b[0], b[1]);
            }
            outline(dc, U.rot(g, Prestige.HOUR_HAND, (d.hour % 12 + d.min / 60.0) * 30, cx, cy), gray);
            outline(dc, U.rot(g, Prestige.MIN_HAND, d.min * 6, cx, cy), gray);
            dc.drawCircle(cx, cy, g.p(6));
            return;
        }

        U.txt(dc, g.cx + shift, g.p(130) + shift, g.tf(18), dim, d.dateStr(), U.CENTER);
        U.txt(dc, g.cx + shift, g.p(220) + shift, g.nf(96), gray, d.timeStr(), U.CENTER);
        U.txt(dc, g.cx + shift, g.p(310) + shift, g.tf(18), dim, Lbl.bb + " " + d.n(d.bb), U.CENTER);
    }

    function outline(dc as Graphics.Dc, pts as Array<Graphics.Point2D>, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        for (var i = 0; i < pts.size(); i++) {
            var a = pts[i] as Array<Number>;
            var b = pts[(i + 1) % pts.size()] as Array<Number>;
            dc.drawLine(a[0], a[1], b[0], b[1]);
        }
        dc.setPenWidth(1);
    }
}
