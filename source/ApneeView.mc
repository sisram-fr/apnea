import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class ApneeView extends WatchUi.WatchFace {

    private var _style as Number = 0;
    private var _sleeping as Boolean = false;
    private var _geo as Geo?;
    private var _snap as Snapshot = new Snapshot();
    private var _lastRead as Number = -1000;
    private var _hist as Array<Number> = [] as Array<Number>;
    private var _lastHist as Number = -1000;

    function initialize() {
        WatchFace.initialize();
        Lbl.load();
        loadSettings();
        if (Demo.ON) {
            System.println("LANG " + Gregorian.info(Time.now(), Time.FORMAT_MEDIUM).day_of_week + " " + Lbl.steps);
        }
    }

    function loadSettings() as Void {
        _style = Settings.style();
        _lastHist = -1000;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _geo = new Geo(dc);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        if (_geo == null) {
            _geo = new Geo(dc);
        }
        var g = _geo as Geo;
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        // capteurs relus toutes les 30 s max (onUpdate peut tourner chaque seconde)
        var now = Time.now().value();
        if (now - _lastRead >= 30) {
            _snap.read();
            _lastRead = now;
        }
        _snap.tick();

        // build démo : style 9 = écran magenta pour repérer l'écran dans la fenêtre du simulateur
        if (Demo.ON && _style == 9) {
            dc.setColor(0xFF00FF, 0xFF00FF);
            dc.clear();
            return;
        }

        if (_sleeping && g.amoled) {
            Aod.draw(dc, g, _snap, _style);
            return;
        }

        if (_style == Settings.STYLE_ORDI) {
            Ordinateur.draw(dc, g, _snap);
        } else if (_style == Settings.STYLE_BATHY) {
            if (now - _lastHist >= 300) {
                _hist = Snapshot.bbHistory(40);
                _lastHist = now;
            }
            Bathymetrie.draw(dc, g, _snap, _hist);
        } else if (_style == Settings.STYLE_PRESTIGE) {
            Prestige.draw(dc, g, _snap, !_sleeping);
        } else {
            Abysse.draw(dc, g, _snap);
        }
    }

    function onEnterSleep() as Void {
        _sleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _sleeping = false;
        _lastRead = -1000;
        WatchUi.requestUpdate();
    }
}
