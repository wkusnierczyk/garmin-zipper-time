using Toybox.Application;
using Toybox.WatchUi;

import Toybox.Lang;


class App extends Application.AppBase {

    private var _face as Face? = null;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var face = new Face(Options.settings(Edition.isPremium()));
        _face = face;
        return [face];
    }

    // The face's own settings on the watch, from the Customize menu.
    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        var premium = Edition.isPremium();
        var menu = new SettingsMenu(premium);
        return [menu, new SettingsMenuDelegate(menu, premium)];
    }

    // A setting changed, on the phone or in the menu above.
    function onSettingsChanged() as Void {
        var face = _face;
        if (face != null) {
            face.use(Options.settings(Edition.isPremium()));
        }
        WatchUi.requestUpdate();
    }

}
