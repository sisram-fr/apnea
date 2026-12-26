import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class ApneeApp extends Application.AppBase {

    private var _view as ApneeView?;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        _view = new ApneeView();
        return [_view];
    }

    // Réglage modifié depuis Garmin Connect (téléphone) ou le menu de la montre.
    function onSettingsChanged() as Void {
        if (_view != null) {
            (_view as ApneeView).loadSettings();
        }
        WatchUi.requestUpdate();
    }

    // Menu « Personnaliser » directement sur la montre.
    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        return StyleMenu.build();
    }
}

function getApp() as ApneeApp {
    return Application.getApp() as ApneeApp;
}

module Settings {
    const STYLE_ABYSSE = 0;
    const STYLE_ORDI = 1;
    const STYLE_BATHY = 2;
    const STYLE_PRESTIGE = 3;

    function style() as Number {
        var v = null;
        try {
            v = Application.Properties.getValue("Style");
        } catch (e) {
            v = null;
        }
        if (v instanceof Number && ((v >= 0 && v <= 3) || (Demo.ON && v == 9))) {
            return v;
        }
        return STYLE_ABYSSE;
    }
}
