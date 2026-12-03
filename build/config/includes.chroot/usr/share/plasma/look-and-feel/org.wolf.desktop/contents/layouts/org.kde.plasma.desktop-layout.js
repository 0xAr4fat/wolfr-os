// WOLF 1.0.1 default Plasma layout.
// GNOME-inspired: slim top bar carrying the WOLF menu, a floating bottom dock,
// and the animated WOLF wallpaper on every desktop and activity.
//
// This file runs every time the look and feel is applied. It is safe to run
// again: the bottom dock's launcher list is written only here, so if a task
// bar already carries it the panels are left exactly as they are.

function wolfLayoutIsPresent() {
    var ps = panelIds();
    for (var i = 0; i < ps.length; i++) {
        if (panelById(ps[i]).widgetIds("org.kde.plasma.icontasks").length > 0) {
            return true;
        }
    }
    return false;
}

if (!wolfLayoutIsPresent()) {
    // The desktop entry carries Plasma's own panel template. It is what the
    // shell applies before this script runs, so it is used first and only a
    // minimal Plasma install without it gets panels built by hand. The check
    // reads the same setting the shell writes, so a template that is present
    // is never followed by deleting the panels it just created.
    var stockLayout = [];
    try {
        stockLayout = KConfigGroup.file("plasma-org.kde.plasma.desktop-appletsrc", "ActionPlugins")
            .readEntry("defaultWidgetLayout", []);
    } catch (e) {
        stockLayout = [];
    }
    if (stockLayout.length === 0 && typeof loadTemplate === "function") {
        try {
            loadTemplate("org.kde.plasma.desktop.defaultPanel");
        } catch (e) {
            print("WOLF layout: defaultPanel template unavailable: " + e);
        }
    }

    // Start from a clean desktop, but only when the stock template did not
    // just lay one out.
    if (stockLayout.length === 0) {
        var stale = panelIds();
        for (var p = 0; p < stale.length; p++) {
            panelById(stale[p]).remove();
        }
    }

    // --- top bar -----------------------------------------------------------
    var topBar = new Panel;
    topBar.location = "top";
    topBar.height = Math.round(gridUnit * 2.55);
    topBar.lengthMode = "fill";
    topBar.opacity = "adaptive";
    topBar.hiding = "none";
    topBar.floating = false;

    // The WOLF mark is the menu button. compact = true draws the applet icon
    // alone, full size, instead of a small icon with an "Applications" caption.
    // Both spellings of the icon name are written - the one the Panel model
    // stores and the one older builds read - so the button can never fall back
    // to the stock launcher glyph.
    var launcher = topBar.addWidget("org.kde.plasma.kickoff");
    launcher.currentConfigGroup = Array("General");
    launcher.writeConfig("Icon", "wolf-os");
    launcher.writeConfig("icon", "wolf-os");
    launcher.writeConfig("compact", true);
    launcher.writeConfig("useCustomButtonImage", false);

    topBar.addWidget("org.kde.plasma.appmenu");
    topBar.addWidget("org.kde.plasma.systemtray");
    topBar.addWidget("org.kde.plasma.digitalclock");
    topBar.addWidget("org.kde.plasma.showdesktop");

    // --- bottom dock -------------------------------------------------------
    var dock = new Panel;
    dock.location = "bottom";
    dock.height = Math.round(gridUnit * 3.15);
    dock.lengthMode = "fit";
    dock.alignment = "center";
    dock.opacity = "adaptive";
    dock.hiding = "none";
    dock.floating = true;

    var tasks = dock.addWidget("org.kde.plasma.icontasks");
    tasks.currentConfigGroup = Array("General");
    tasks.writeConfig("launchers", ["preferred://filemanager","applications:wolf-terminal.desktop","applications:firefox-esr.desktop","applications:wolf-files.desktop","applications:wolf-settings.desktop","applications:org.kde.systemsettings.desktop"]);
    tasks.writeConfig("groupingStrategy", 0);
    tasks.writeConfig("separateLaunchers", true);
    tasks.writeConfig("showOnlyCurrentScreen", true);
    tasks.writeConfig("indicateAudioStreams", false);
    tasks.writeConfig("wheelEnabled", true);
}

// Animated WOLF wallpaper on every desktop and activity, each time the look
// and feel is applied - not only on first login. desktopsForActivity() is the
// call Plasma's own layout scripts use; the try keeps a broken plugin from
// stopping the rest of the layout from being applied.
var ds = desktopsForActivity(currentActivity());
for (var i = 0; i < ds.length; i++) {
    var d = ds[i];
    try {
        d.wallpaperPlugin = "org.wolf.roaring";
        d.currentConfigGroup = Array("Wallpaper", "org.wolf.roaring", "General");
        d.writeConfig("FillMode", 2);
    } catch (e) {
        print("WOLF wallpaper not applied: " + e);
    }
}
