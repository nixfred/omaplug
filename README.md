# OmaPlug 2.0

Manage Omarchy plugins from the bar. The Library opens on **Running now**. Select a plugin to see what the shell detected, its version, source and verification status. Enable it, open its panel or assign a shortcut from the same view.

![OmaPlug Library showing Running now with a sample inventory](preview/library-v2.png)

This fork builds on [Fross's OmaPlug 1.7.15](https://github.com/fross100/omaplug/tree/aae9da29895e6c7f9c198d16b8b296aa62d3f4bb). It shares the upstream plugin ID. Install only one copy. Marketplace verification of an upstream commit does not cover this fork.

## Find a plugin

| Filter | What it includes |
| --- | --- |
| Running now | A loaded widget, an active bar or a live IPC handler attributable to one enabled plugin |
| All plugins | The entire installed inventory |
| Enabled | Plugins configured for use, including nested widgets |
| Unconfirmed | Enabled plugins with no observable live signal, including some on-demand panels |
| Disabled | Plugins disabled in the shell with no live signal |

The shell is checked every five seconds while the window is open. **Partial** means one of the two runtime sources could not be confirmed. **Refresh** also reloads metadata and bar placement. If the shell is unavailable, the last running count is discarded. A plugin with a custom IPC name and no loaded widget may be unconfirmed.

Type a name, ID, description, author or type. Combine search with the source and type selectors. Filtering happens before paging. Use the arrow keys to move, Page Up and Page Down for another page, and Escape to clear search or close. **Reset** returns to the full library. Results and long messages use page controls.

Open directly to the running list with the following command.

```bash
omarchy-shell io.github.fross100.omaplug running
```

For a read-only check, call `inspect`, then `status` on the same target after the check finishes. Neither opens the window.

## Manage the library

- **Updates** groups available updates and sources that need review. Check all repositories or update one. The bulk action follows your policy in Settings. Review unverified changes before installing them.
- **Install** accepts a repository URL. Check the author, source, version and Marketplace information before confirming. Plugins run inside the shell, with your permissions.
- **Select** lets you mark third-party plugins for removal across pages. Review the selected IDs before confirming.
- **More** opens the selected plugin's actions. You can also right-click a row.
- **Bar layout** organizes widgets across sections. **Shortcuts** searches enabled plugins and assigned key combinations.
- **Settings** controls menu integration, automatic checks, check intervals and bulk updates.
- **Restart shell** asks for confirmation and closes unsaved panels.

## Bar plugin folder

Open OmaPlug from the bar and choose **Bar layout**. Drag any bar widget into the **Plugin Folder** column to move its icon into the dropdown at the right end of the bar. Its panel and service, if present, stay available to launchers and shortcuts. Drag it back to a bar section to restore its standalone icon. The dropdown itself requires a bar implementation that reads `bar.pluginFolder.widgets` from `shell.json`. If a widget moved there with an older OmaPlug release stopped opening, move it back to the bar and then into the folder again.

## Fork attribution

Forks that keep their own repository URL can still credit the upstream project. Add an optional `basedOn` object to the plugin's `manifest.json`:

```json
"author": "Mystical89",
"basedOn": {
  "author": "AlexMedela",
  "url": "https://github.com/AlexMedela/simple-sysstats"
}
```

The plugin details link to the fork owner on GitHub and credit the upstream repository. `basedOn.url` is only linkified when it is an `https://github.com/<owner>/<repo>` URL. Without `basedOn`, the row is unchanged.

## Plugin icons

A plugin can choose its own icon in OmaPlug's lists. Add an optional `icon` to its `manifest.json`, either one Nerd Font glyph or an `.svg` / `.png` inside the plugin folder:

```json
"icon": ""
```

```json
"icon": "assets/logo.svg"
```

Without `icon`, OmaPlug uses the first of `icon.svg`, `icon.png`, `assets/icon.svg` or `assets/icon.png` it finds in the plugin folder. An image must stay inside the plugin folder and be at most 256 KiB. Plugins with neither keep OmaPlug's built-in icon or their initial.

## Install

```bash
omarchy plugin add https://github.com/nixfred/omaplug --enable
```

## Upgrading from the old `omaplug` ID

Marketplace IDs are permanent, and the previous `omaplug` ID was retired. This release uses `io.github.fross100.omaplug`. An existing install keeps working, but the marketplace no longer updates it, and updating in place leaves the plugin folder under its old name while the manifest id changes.

OmaPlug migrates this automatically once it is running: when the plugin folder name differs from its manifest id, it renames the folder, keeps the widget's bar placement and settings, updates the optional menu action, and reloads the shell. Until the folder is renamed, update results still attach to the installed plugin using its folder name.

If the widget cannot load because `shell.json` still points at the old ID, run the included migration once manually:

```bash
python3 ~/.config/omarchy/plugins/omaplug/migrate-relist.py
```

For a different relisted ID, pass `--from <old-folder-id> --to <manifest-id>`. If you prefer not to use the script, remove the old plugin first and install again:

```bash
omarchy plugin remove omaplug
omarchy plugin add https://github.com/nixfred/omaplug --enable
```

New installs need no migration.

## Settings

Open **Settings**. **Show in Omarchy menu** adds a searchable menu entry when switched on, and removes it when switched off. It is off by default and preserves your other menu entries and comments. OmaPlug must remain enabled and available on the bar for this shortcut to open its popup.

Settings also provides the automatic update check switch and interval.

**Bulk updates** offers three policies including **Verified only**, **Verified + Update Unverified**, or **All plugins** (the default). The bulk-update button changes its label to match. Individual updates remain available regardless of the scope. For a repository containing several plugins, all must match the selected scope for a bulk update.

## Plugin keyboard shortcuts

Choose **Shortcut** from the plugin details, then press your desired combination, such as `Super + Ctrl + Alt + P`. OmaPlug checks live Hyprland bindings and saves automatically if the combination is free. If it is taken, the existing shortcut stays unchanged and you can press another combination. **Remove shortcut** removes only that plugin's OmaPlug-managed binding. **Done** or Escape closes the recorder.

This editor uses Omarchy's `~/.config/hypr/bindings.lua`, preserves existing bindings, and reloads Hyprland after a change. It refuses conflicting or unresolved physical-key combinations. **Test** summons the plugin from the recorder to check it opens. Plugins must remain enabled; bar widgets must stay on the bar and expose a working popup. Hiding bar icons is not part of this feature.

## Update

Update OmaPlug with Omarchy's plugin command:

```bash
omarchy plugin update io.github.fross100.omaplug
```

Review the changes when prompted, then confirm the update. To accept it automatically, add `--yes`:

```bash
omarchy plugin update io.github.fross100.omaplug --yes
```

## Remove

If you enabled the menu shortcut, first turn off **Settings → Show in Omarchy menu**.
Remove any keyboard shortcuts assigned through OmaPlug before uninstalling their plugins.

```bash
omarchy plugin remove io.github.fross100.omaplug
```

## Remove manually

No terminal? No problem — or maybe you just like doing things the hands-on way. Here's how to remove it by hand:

1. Delete the plugin folder:

```bash
rm -rf ~/.config/omarchy/plugins/io.github.fross100.omaplug
```

2. Remove the `"id": "io.github.fross100.omaplug"` entry from the bar layout in `~/.config/omarchy/shell.json`.

3. Restart the shell to apply:

```bash
omarchy-restart-shell
```

## Requirements

- Omarchy 4.x
- Quickshell
- `git`, `jq`, `python3`, and the `omarchy` CLI
- Standard coreutils (`setsid`, `nohup`, `timeout`, `sed`)

## License

[MIT](LICENSE) © 2026 Fross
