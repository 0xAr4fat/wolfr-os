// WOLFR OS default Plasma layout (runs on first login).
// Adds a branded bottom panel and sets the default wallpaper.
var panel = new Panel;
panel.location = "bottom";
panel.height = Math.round(gridUnit * 2.8);

var kickoff = panel.addWidget("org.kde.plasma.kickoff");
kickoff.currentConfigGroup = ["Shortcuts"];
kickoff.writeConfig("global", "Alt+F1");

var taskManager = panel.addWidget("org.kde.plasma.taskmanager");
taskManager.currentConfigGroup = ["General"];
taskManager.writeConfig("launchers", [
    "preferred://filemanager",
    "applications:wolfr-terminal.desktop",
    "applications:firefox-esr.desktop",
    "applications:org.kde.systemsettings.desktop",
    "applications:wolfr-settings.desktop"
]);
taskManager.writeConfig("groupingStrategy", 0);
taskManager.writeConfig("separateLaunchers", true);

panel.addWidget("org.kde.plasma.marginsseparator");
panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("org.kde.plasma.digitalclock");
panel.addWidget("org.kde.plasma.showdesktop");

// Apply WOLFR wallpaper to every desktop.
var desktops = desktops();
for (var i = 0; i < desktops.length; i++) {
    var d = desktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = Array("Wallpaper", "org.kde.image", "General");
    d.writeConfig("Image", "file:///usr/share/wallpapers/wolfr-dark/contents/images/1920x1080.png");
    d.writeConfig("FillMode", 2);
}
