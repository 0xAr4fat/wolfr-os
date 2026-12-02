// WOLF 1.0.1 default Plasma layout.
// GNOME-inspired: slim top bar + floating bottom dock + animated WOLF wallpaper.
// Safe to re-run: it only rebuilds panels when fewer than two exist.

if (panels().length < 2) {
    var old = panels();
    for (var p = 0; p < old.length; p++) {
        old[p].remove();
    }

    var topBar = new Panel;
    topBar.location = "top";
    topBar.height = Math.round(gridUnit * 2.55);
    topBar.lengthMode = "fill";
    topBar.opacity = "adaptive";
    topBar.hiding = "none";
    topBar.floating = false;

    var launcher = topBar.addWidget("org.kde.plasma.kickoff");
    launcher.currentConfigGroup = ["General"];
    launcher.writeConfig("icon", "wolf-os");
    launcher.writeConfig("compact", false);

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
    tasks.currentConfigGroup = ["General"];
    tasks.writeConfig("launchers", [
        "preferred://filemanager",
        "applications:wolf-terminal.desktop",
        "applications:firefox-esr.desktop",
        "applications:org.kde.systemsettings.desktop",
        "applications:wolf-settings.desktop"
    ]);
    tasks.writeConfig("groupingStrategy", 0);
    tasks.writeConfig("separateLaunchers", true);
    tasks.writeConfig("showOnlyCurrentScreen", true);
    tasks.writeConfig("indicateAudioStreams", false);
    tasks.writeConfig("wheelEnabled", true);
}

// Animated WOLF wallpaper on every desktop / activity.
var ds = desktops();
for (var i = 0; i < ds.length; i++) {
    var d = ds[i];
    d.wallpaperPlugin = "org.wolf.roaring";
    d.currentConfigGroup = Array("Wallpaper", "org.wolf.roaring", "General");
    d.writeConfig("FillMode", 2);
}
