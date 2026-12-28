# Release notes

## 2.0.2 · 2026-12-28

- Replaced pagination (`< Prev  1 / N  Next >`) with smooth in-place scrolling lists across the plugin library, updates, shortcuts, and bar layout tabs while keeping headers, filters, inspector, and footer fixed.

## 2.0.1 · 2026-12-26

- The widget and panel now load from a dedicated UI directory. The shell can pick up the redesign on a rescan even when its QML cache still holds the old manager.

## 2.0.0 · 2026-12-26

[Source snapshot](https://github.com/nixfred/omaplug/tree/milestone/omaplug-2026-12-26) · Based on upstream 1.7.15.

- The Library opens with confirmed running plugins and shows the live signal for the selection. A separate filter tracks enabled plugins the shell cannot confirm.
- Search works across the whole installation. Filter by origin or type and use the keyboard to move between results.
- Plugin actions, version, source, and verification are grouped next to the results.
- Updates and shortcuts use a paged grid. Bar layout keeps absolute positions across pages. Settings groups shell integration and update policy.
- Review dialogs and action results support long messages without scrolling the panel.
- The existing plugin ID, update policies, bounded paste and shortcut storage are retained.
