import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

module StyleMenu {
    function build() as [WatchUi.Views, WatchUi.InputDelegates] {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.StyleTitle});
        var names = [Rez.Strings.StyleAbysse, Rez.Strings.StyleOrdi, Rez.Strings.StyleBathy, Rez.Strings.StylePrestige];
        var cur = Settings.style();
        for (var i = 0; i < names.size(); i++) {
            var sub = (i == cur) ? WatchUi.loadResource(Rez.Strings.Selected) as String : null;
            menu.addItem(new WatchUi.MenuItem(names[i], sub, i, null));
        }
        return [menu, new StyleMenuDelegate()];
    }
}

class StyleMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        Application.Properties.setValue("Style", item.getId() as Number);
        getApp().onSettingsChanged();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
