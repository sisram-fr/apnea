import Toybox.Lang;
import Toybox.WatchUi;

// Libellés traduits (anglais par défaut, resources-fre, resources-ita), chargés une seule fois.
module Lbl {
    var body as String = "BODY";
    var bodyBatt as String = "BODY BATT.";
    var bb as String = "BB";
    var recH as String = "RECOV. h";
    var rec as String = "RECOV.";
    var recShort as String = "REC";
    var steps as String = "STEPS";
    var hr as String = "HR";
    var wind as String = "WIND";
    var altM as String = "ALT m";
    var day as String = "d";
    var compass as Array<String> = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"];

    function load() as Void {
        body = s(Rez.Strings.LBody);
        bodyBatt = s(Rez.Strings.LBodyBatt);
        bb = s(Rez.Strings.LBB);
        recH = s(Rez.Strings.LRecH);
        rec = s(Rez.Strings.LRec);
        recShort = s(Rez.Strings.LRecShort);
        steps = s(Rez.Strings.LSteps);
        hr = s(Rez.Strings.LHr);
        wind = s(Rez.Strings.LWind);
        altM = s(Rez.Strings.LAltM);
        day = s(Rez.Strings.LDay);
        var parts = split(s(Rez.Strings.LCompass), ",");
        if (parts.size() == 8) {
            compass = parts;
        }
    }

    function s(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    function split(str as String, sep as String) as Array<String> {
        var out = [] as Array<String>;
        var rest = str;
        var i = rest.find(sep);
        while (i != null) {
            out.add(rest.substring(0, i) as String);
            rest = rest.substring(i + sep.length(), rest.length()) as String;
            i = rest.find(sep);
        }
        out.add(rest);
        return out;
    }

    // « ven. » → « VEN », « Nov » → « NOV »
    function clean(v as Object) as String {
        var str = v.toString().toUpper();
        var i = str.find(".");
        while (i != null) {
            str = (str.substring(0, i) as String) + (str.substring(i + 1, str.length()) as String);
            i = str.find(".");
        }
        return str;
    }
}
