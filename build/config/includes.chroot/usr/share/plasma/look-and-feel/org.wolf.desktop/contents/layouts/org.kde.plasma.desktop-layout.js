// WOLF 1.0.1 default Plasma layout.
// GNOME-inspired: slim top bar with a WOLF menu, floating bottom dock, and the
// animated WOLF wallpaper on every desktop and activity.
//
// This file runs when the look and feel is applied. It is cheap and safe to
// run again: the bottom panel's task manager carries a launcher list only the
// WOLF layout writes, so its presence tells the script the layout is done.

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
    var old = panelIds();
    for (var p = 0; p < old.length; p++) {
        panelById(old[p]).remove();
    }

    var topBar = new Panel;
    topBar.location = "top";
    topBar.height = Math.round(gridUnit * 2.55);
    topBar.lengthMode = "fill";
    topBar.opacity = "adaptive";
    topBar.hiding = "none";
    topBar.floating = false;

    // The WOLF mark is the menu button: compact = true draws the applet icon
    // alone, full size, instead of a small icon with an "Applications" caption.
    var launcher = topBar.addWidget("org.kde.plasma.kickoff");
    launcher.currentConfigGroup = Array("General");
    launcher.writeConfig("icon", "wolf-os");
    launcher.writeConfig("compact", true);
    launcher.writeConfig("useCustomButtonImage", false);

    topBar.addWidget("org.kde.plasma.appmenu");
    topBar.addWidget("org.kde.plasma.systemtray");
    topBar.addWidget("org.kde.plasma.digitalclock");
    topBar.addWidget("org.kde.plasma.showdesktop");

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
    tasks.writeConfig("launchers", [
        "preferred://filemanager",
        "applications:wolf-terminal.desktop",
        "applications:firefox-esr.desktop",
        "applications:wolf-files.desktop",
        "applications:wolf-settings.desktop",
        "applications:org.kde.systemsettings.desktop"
    ]);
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
