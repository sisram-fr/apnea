import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

// Couche données : tout passe d'abord par les complications Garmin,
// avec repli sur les API directes quand une complication est absente.
class Snapshot {

    var bb as Number? = null;        // Body Battery 0-100
    var rec as Number? = null;       // temps de récupération, minutes
    var batPct as Number? = null;
    var batDays as Float? = null;
    var steps as Number? = null;
    var stepGoal as Number? = null;
    var hr as Number? = null;
    var vo2 as Number? = null;
    var alt as Number? = null;
    var temp as Number? = null;
    var cond as Number? = null;
    var wind as Number? = null;      // km/h
    var windDir as String? = null;

    var hour as Number = 0;
    var min as Number = 0;
    var sec as Number = 0;
    var dow as String = "";
    var day as Number = 0;
    var mon as String = "";
    var monNum as Number = 0;

    function initialize() {
    }

    function read() as Void {
        if (Demo.ON) {
            demo();
            return;
        }
        bb = num(comp(Complications.COMPLICATION_TYPE_BODY_BATTERY));
        rec = num(comp(Complications.COMPLICATION_TYPE_RECOVERY_TIME));
        batPct = num(comp(Complications.COMPLICATION_TYPE_BATTERY));
        steps = num(comp(Complications.COMPLICATION_TYPE_STEPS));
        hr = num(comp(Complications.COMPLICATION_TYPE_HEART_RATE));
        vo2 = num(comp(Complications.COMPLICATION_TYPE_VO2MAX_RUN));
        alt = num(comp(Complications.COMPLICATION_TYPE_ALTITUDE));
        temp = num(comp(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE));
        cond = num(comp(Complications.COMPLICATION_TYPE_CURRENT_WEATHER));

        var st = System.getSystemStats();
        if (batPct == null) {
            batPct = st.battery.toNumber();
        }
        if (st has :batteryInDays) {
            batDays = st.batteryInDays;
        }

        var am = ActivityMonitor.getInfo();
        if (am != null) {
            if (steps == null) {
                steps = am.steps;
            }
            stepGoal = am.stepGoal;
        }

        if (hr == null) {
            var ai = Activity.getActivityInfo();
            if (ai != null && ai.currentHeartRate != null) {
                hr = ai.currentHeartRate;
            }
        }

        try {
            var w = Weather.getCurrentConditions();
            if (w != null) {
                if (temp == null && w.temperature != null) {
                    temp = num(w.temperature);
                }
                if (cond == null) {
                    cond = w.condition;
                }
                if (w.windSpeed != null) {
                    wind = ((w.windSpeed as Float) * 3.6).toNumber();
                }
                if (w.windBearing != null) {
                    var b = (w.windBearing as Number).toFloat();
                    windDir = Lbl.compass[((b + 22.5) / 45.0).toNumber() % 8];
                }
            }
        } catch (e) {
            // météo indisponible (pas de téléphone connecté)
        }
    }

    function tick() as Void {
        var ct = System.getClockTime();
        hour = ct.hour;
        min = ct.min;
        sec = ct.sec;
        if (Demo.ON) {
            hour = 10;
            min = 9;
            sec = 36;
        }
        // jour / mois dans la langue de la montre
        var now = Time.now();
        var med = Gregorian.info(now, Time.FORMAT_MEDIUM);
        var sh = Gregorian.info(now, Time.FORMAT_SHORT);
        dow = Lbl.clean(med.day_of_week);
        mon = Lbl.clean(med.month);
        day = sh.day;
        monNum = sh.month as Number;
    }

    // valeurs de démonstration pour les captures du Store
    function demo() as Void {
        bb = 78;
        rec = 18 * 60;
        batPct = 62;
        batDays = 9.17;
        steps = 8412;
        stepGoal = 10000;
        hr = 54;
        vo2 = 56;
        alt = 12;
        temp = 19;
        cond = Weather.CONDITION_PARTLY_CLOUDY;
        wind = 12;
        windDir = Lbl.compass[7];
    }

    // ---- historique Body Battery (24 h) pour le cadran Bathymétrie ----
    static function bbHistory(maxPts as Number) as Array<Number> {
        var raw = [] as Array<Number>;
        if (Demo.ON) {
            // journée type : session d'apnée le matin, décharge, recharge nocturne
            return [88, 85, 80, 70, 62, 60, 58, 55, 52, 50, 47, 44, 40, 36, 33, 30, 28, 26, 27, 32, 38, 45, 52, 58, 63, 68, 72, 75, 78] as Array<Number>;
        }
        if (!(Toybox has :SensorHistory) || !(SensorHistory has :getBodyBatteryHistory)) {
            return raw;
        }
        try {
            var it = SensorHistory.getBodyBatteryHistory({
                :period => new Time.Duration(24 * 3600),
                :order => SensorHistory.ORDER_OLDEST_FIRST
            });
            var smp = it.next();
            while (smp != null) {
                var v = Snapshot.num(smp.data);
                if (v != null) {
                    raw.add(v);
                }
                smp = it.next();
            }
        } catch (e) {
            return raw;
        }
        var n = raw.size();
        if (n <= maxPts) {
            return raw;
        }
        var out = [] as Array<Number>;
        for (var i = 0; i < maxPts; i++) {
            out.add(raw[(i * (n - 1)) / (maxPts - 1)]);
        }
        return out;
    }

    // ---- utilitaires ----
    static function comp(t as Complications.Type) as Object? {
        try {
            return Complications.getComplication(new Complications.Id(t)).value;
        } catch (e) {
            return null;
        }
    }

    static function num(v as Object?) as Number? {
        if (v == null) {
            return null;
        }
        if (v instanceof Number) {
            return v;
        }
        if (v instanceof Float) {
            return (v as Float).toNumber();
        }
        if (v instanceof Double) {
            return (v as Double).toNumber();
        }
        if (v instanceof Long) {
            return (v as Long).toNumber();
        }
        return null;
    }

    // ---- formatage ----
    function timeStr() as String {
        var h = hour;
        if (!System.getDeviceSettings().is24Hour) {
            h = h % 12;
            if (h == 0) {
                h = 12;
            }
        }
        return h.format("%02d") + ":" + min.format("%02d");
    }

    function dateStr() as String {
        return dow + " " + day + " " + mon;
    }

    function n(v as Number?) as String {
        return v == null ? "--" : v.toString();
    }

    function stepsStr() as String {
        if (steps == null) {
            return "--";
        }
        var s = steps as Number;
        if (s < 1000) {
            return s.toString();
        }
        return (s / 1000).toString() + " " + (s % 1000).format("%03d");
    }

    function stepsCompact() as String {
        return steps == null ? "--" : (steps as Number).toString();
    }

    function stepRatio() as Float {
        if (steps == null || stepGoal == null || stepGoal == 0) {
            return 0.0;
        }
        var r = (steps as Number).toFloat() / (stepGoal as Number);
        return r > 1.0 ? 1.0 : r;
    }

    // récupération en heures (arrondi au supérieur)
    function recH() as String {
        return rec == null ? "--" : (((rec as Number) + 59) / 60).toString();
    }

    // part de la jauge récupération (72 h = plein)
    function recRatio() as Float {
        if (rec == null) {
            return 0.0;
        }
        var r = (rec as Number).toFloat() / (72 * 60);
        return r > 1.0 ? 1.0 : r;
    }

    function batStr() as String {
        if (batDays != null) {
            var bd = batDays as Float;
            var d = bd.toNumber();
            var h = ((bd - d) * 24).toNumber();
            return d + " " + Lbl.day + " " + h + " h";
        }
        return n(batPct) + " %";
    }

    function tempStr() as String {
        return temp == null ? "--°" : temp.toString() + "°";
    }

    function windStr() as String {
        if (wind == null) {
            return "";
        }
        return (windDir == null ? "" : windDir + " ") + wind.toString();
    }
}
