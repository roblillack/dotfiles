// Linked into every Firefox profile by ../install.
// Prefs set here are re-applied on every start and override changes made in
// the UI (about:config / settings).

// Use the system titlebar instead of putting the tabs into it
user_pref("browser.tabs.inTitlebar", 0);

// Find bar: match whole words only
user_pref("findbar.entireword", true);

// Don't focus the (hidden) menu bar when pressing Alt
user_pref("ui.key.menuAccessKeyFocuses", false);

// No sidebar
user_pref("sidebar.visibility", "hide-sidebar");
