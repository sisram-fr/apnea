import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Weather;

// Géométrie et polices : toutes les maquettes sont dessinées en « unités 454 »
// (Descent Mk3i 51 mm) puis mises à l'échelle pour 240 → 466 px.
class Geo {
    var w as Number;
    var h as Number;
    var cx as Number;
    var cy as Number;
    var s as Float;
    var amoled as Boolean = false;

    private var _tf as Array<Graphics.FontType>;
    private var _th as Array<Number>;
    private var _nf as Array<Graphics.FontType>;
    private var _nh as Array<Number>;

    function initialize(dc as Graphics.Dc) {
        w = dc.getWidth();
        h = dc.getHeight();
        cx = w / 2;
        cy = h / 2;
        s = w / 454.0;
        var ds = System.getDeviceSettings();
        if (ds has :requiresBurnInProtection) {
            amoled = ds.requiresBurnInProtection;
        }
        _tf = [Graphics.FONT_XTINY, Graphics.FONT_TINY, Graphics.FONT_SMALL, Graphics.FONT_MEDIUM, Graphics.FONT_LARGE] as Array<Graphics.FontType>;
        _nf = [Graphics.FONT_NUMBER_MILD, Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_THAI_HOT] as Array<Graphics.FontType>;
        _th = [] as Array<Number>;
        _nh = [] as Array<Number>;
        for (var i = 0; i < _tf.size(); i++) {
            _th.add(dc.getFontHeight(_tf[i]));
        }
        for (var i = 0; i < _nf.size(); i++) {
            _nh.add(dc.getFontHeight(_nf[i]));
        }
    }

    // unités 454 → pixels
    function p(v as Numeric) as Number {
        return (v * s).toNumber();
    }

    // police texte la plus grande dont la hauteur tient dans une taille « CSS » donnée
    function tf(css as Numeric) as Graphics.FontType {
        var t = css * 1.35 * s;
        var best = _tf[0];
        for (var i = 0; i < _tf.size(); i++) {
            if (_th[i] <= t) {
                best = _tf[i];
            }
        }
        return best;
    }

    // police chiffres (uniquement 0-9 et « : »), repli sur police texte
    function nf(css as Numeric) as Graphics.FontType {
        var t = css * 1.1 * s;
        if (_nh[0] > t) {
            return tf(css);
        }
        var best = _nf[0];
        for (var i = 0; i < _nf.size(); i++) {
            if (_nh[i] <= t) {
                best = _nf[i];
            }
        }
        return best;
    }

    // couleur AMOLED / couleur MIP (palette 64 couleurs : composantes 00/55/AA/FF)
    function c(am as Number, mip as Number) as Number {
        return amoled ? am : mip;
    }
}

module U {
    const K_TEXT = 0;
    const K_HEART = 1;
    const K_MOUNT = 2;
    const K_BATT = 3;
    const K_WEATHER = 4;
    const K_WIND = 5;
    const K_GAP = 6;

    const LEFT = 0;
    const CENTER = 1;
    const RIGHT = 2;

    function txt(dc as Graphics.Dc, x as Number, y as Number, font as Graphics.FontType, color as Number, str as String, just as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var j = Graphics.TEXT_JUSTIFY_CENTER;
        if (just == LEFT) {
            j = Graphics.TEXT_JUSTIFY_LEFT;
        } else if (just == RIGHT) {
            j = Graphics.TEXT_JUSTIFY_RIGHT;
        }
        dc.drawText(x, y, font, str, j | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // point sur un cercle, angle en degrés horaire depuis 12 h
    function polar(cx as Numeric, cy as Numeric, r as Numeric, deg as Numeric) as Array<Number> {
        var a = Math.toRadians(deg);
        return [(cx + r * Math.sin(a)).toNumber(), (cy - r * Math.cos(a)).toNumber()];
    }

    function radial(dc as Graphics.Dc, g as Geo, r1 as Numeric, r2 as Numeric, deg as Numeric) as Void {
        var a = polar(g.cx, g.cy, g.p(r1), deg);
        var b = polar(g.cx, g.cy, g.p(r2), deg);
        dc.drawLine(a[0], a[1], b[0], b[1]);
    }

    // arc Garmin : angles en degrés, 0 = 3 h, sens trigonométrique
    function arc(dc as Graphics.Dc, cx as Number, cy as Number, r as Number, pen as Number, color as Number, dir as Graphics.ArcDirection, a0 as Numeric, a1 as Numeric) as Void {
        var d = (a1 - a0).abs();
        if (d < 1) {
            return;
        }
        dc.setPenWidth(pen);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy, r, dir, norm(a0), norm(a1));
        dc.setPenWidth(1);
    }

    function norm(a as Numeric) as Number {
        var n = a.toNumber() % 360;
        return n < 0 ? n + 360 : n;
    }

    // polygone défini en unités 454 autour du centre, tourné de deg (horaire)
    function rot(g as Geo, pts as Array, deg as Numeric, ox as Numeric, oy as Numeric) as Array<Graphics.Point2D> {
        var a = Math.toRadians(deg);
        var co = Math.cos(a);
        var si = Math.sin(a);
        var out = [] as Array<Graphics.Point2D>;
        for (var i = 0; i < pts.size(); i++) {
            var pt = pts[i] as Array;
            var px = (pt[0] as Numeric) * g.s;
            var py = (pt[1] as Numeric) * g.s;
            out.add([(ox + px * co - py * si).toNumber(), (oy + px * si + py * co).toNumber()]);
        }
        return out;
    }

    function poly(g as Geo, pts as Array) as Array<Graphics.Point2D> {
        var out = [] as Array<Graphics.Point2D>;
        for (var i = 0; i < pts.size(); i++) {
            var pt = pts[i] as Array;
            out.add([g.p(pt[0] as Numeric), g.p(pt[1] as Numeric)]);
        }
        return out;
    }

    // ---------- icônes (x = bord gauche, y = centre vertical, sz = taille px) ----------
    function iconW(kind as Number, sz as Number) as Number {
        return kind == K_BATT ? (sz * 1.7).toNumber() : sz;
    }

    function heart(dc as Graphics.Dc, x as Number, y as Number, sz as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var r = sz / 4.0;
        var top = y - r * 0.6;
        dc.fillCircle((x + r).toNumber(), top.toNumber(), r.toNumber() + 1);
        dc.fillCircle((x + 3 * r).toNumber(), top.toNumber(), r.toNumber() + 1);
        dc.fillPolygon([[x, top.toNumber()], [x + sz, top.toNumber()], [(x + 2 * r).toNumber(), (y + sz / 2.0).toNumber()]]);
    }

    function mountain(dc as Graphics.Dc, x as Number, y as Number, sz as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var b = y + sz / 2;
        dc.fillPolygon([[x, b], [x + sz * 4 / 10, y - sz / 2], [x + sz * 6 / 10, y - sz / 10], [x + sz * 3 / 4, y - sz * 3 / 10], [x + sz, b]]);
    }

    function battery(dc as Graphics.Dc, x as Number, y as Number, sz as Number, color as Number, fill as Number, pct as Number?) as Void {
        var bw = (sz * 1.5).toNumber();
        var bh = (sz * 0.8).toNumber();
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(sz > 20 ? 2 : 1);
        dc.drawRoundedRectangle(x, y - bh / 2, bw, bh, 2);
        dc.setPenWidth(1);
        dc.fillRectangle(x + bw, y - bh / 5, (sz * 0.15).toNumber() + 1, bh * 2 / 5);
        var p = pct == null ? 0 : pct;
        var iw = ((bw - 6) * p / 100);
        dc.setColor(fill, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 3, y - bh / 2 + 3, iw, bh - 6);
    }

    function wind(dc as Graphics.Dc, x as Number, y as Number, sz as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(sz > 20 ? 2 : 1);
        dc.drawLine(x, y - sz / 4, x + sz * 3 / 4, y - sz / 4);
        dc.drawLine(x, y, x + sz, y);
        dc.drawLine(x, y + sz / 4, x + sz / 2, y + sz / 4);
        dc.setPenWidth(1);
    }

    function weather(dc as Graphics.Dc, x as Number, y as Number, sz as Number, color as Number, cond as Number?) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var sunny = cond != null && (cond == Weather.CONDITION_CLEAR || cond == Weather.CONDITION_MOSTLY_CLEAR || cond == Weather.CONDITION_FAIR);
        var rainy = cond != null && (cond == Weather.CONDITION_RAIN || cond == Weather.CONDITION_LIGHT_RAIN || cond == Weather.CONDITION_HEAVY_RAIN
            || cond == Weather.CONDITION_SHOWERS || cond == Weather.CONDITION_SCATTERED_SHOWERS || cond == Weather.CONDITION_LIGHT_SHOWERS
            || cond == Weather.CONDITION_DRIZZLE || cond == Weather.CONDITION_THUNDERSTORMS);
        if (sunny) {
            var c = x + sz / 2;
            var r = sz / 4;
            dc.fillCircle(c, y, r);
            for (var i = 0; i < 8; i++) {
                var a = polar(c, y, r + 2, i * 45);
                var b = polar(c, y, sz / 2, i * 45);
                dc.drawLine(a[0], a[1], b[0], b[1]);
            }
            return;
        }
        var cyy = rainy ? y - sz / 8 : y;
        dc.fillCircle(x + sz * 3 / 10, cyy + sz / 10, sz / 5);
        dc.fillCircle(x + sz * 6 / 10, cyy - sz / 12, sz * 3 / 10);
        dc.fillRectangle(x + sz * 3 / 10, cyy + sz / 10, sz * 6 / 10, sz / 5);
        if (rainy) {
            for (var i = 0; i < 3; i++) {
                var dx = x + sz * (3 + 2 * i) / 10;
                dc.drawLine(dx, cyy + sz * 4 / 10, dx - 2, cyy + sz * 6 / 10);
            }
        }
    }

    // ---------- rangée composée : [type, valeur, police, couleur] ----------
    function row(dc as Graphics.Dc, x as Number, y as Number, items as Array, align as Number) as Void {
        var widths = [];
        var total = 0;
        for (var i = 0; i < items.size(); i++) {
            var it = items[i] as Array;
            var k = it[0] as Number;
            var wd = 0;
            if (k == K_TEXT) {
                wd = dc.getTextWidthInPixels(it[1] as String, it[2] as Graphics.FontType);
            } else if (k == K_GAP) {
                wd = it[1] as Number;
            } else {
                wd = iconW(k, iconSize(dc, it[2] as Graphics.FontType));
            }
            widths.add(wd);
            total += wd;
        }
        var cur = x;
        if (align == CENTER) {
            cur = x - total / 2;
        } else if (align == RIGHT) {
            cur = x - total;
        }
        for (var i = 0; i < items.size(); i++) {
            var it = items[i] as Array;
            var k = it[0] as Number;
            var col = it.size() > 3 ? it[3] as Number : Graphics.COLOR_WHITE;
            if (k == K_TEXT) {
                txt(dc, cur, y, it[2] as Graphics.FontType, col, it[1] as String, LEFT);
            } else if (k != K_GAP) {
                var sz = iconSize(dc, it[2] as Graphics.FontType);
                if (k == K_HEART) {
                    heart(dc, cur, y, sz, col);
                } else if (k == K_MOUNT) {
                    mountain(dc, cur, y, sz, col);
                } else if (k == K_BATT) {
                    battery(dc, cur, y, sz, col, it.size() > 4 ? it[4] as Number : col, it[1] as Number?);
                } else if (k == K_WEATHER) {
                    weather(dc, cur, y, sz, col, it[1] as Number?);
                } else if (k == K_WIND) {
                    wind(dc, cur, y, sz, col);
                }
            }
            cur += widths[i] as Number;
        }
    }

    function iconSize(dc as Graphics.Dc, font as Graphics.FontType) as Number {
        return (dc.getFontHeight(font) * 0.55).toNumber();
    }
}
