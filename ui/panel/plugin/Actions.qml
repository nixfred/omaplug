pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import ".." as Parts

ColumnLayout {
  id: actions

  required property var plugin
  required property bool pluginEnabled
  required property bool repoKnown
  required property string updateState
  required property bool updateRunning
  required property bool isManager
  required property color foreground
  required property string fontFamily

  signal enabledChangeRequested(bool enabled)
  signal openPanelRequested(string pluginId)
  signal sourceRequested(string sourceKey)
  signal updateRequested(string sourceKey)
  signal menuRequested(var sourceItem, real x, real y)

  property bool compact: false
  signal shortcutRequested()
  readonly property var kinds: String(plugin.kinds || "").split(/,\s*/)
  readonly property bool openable: canBind && !isManager
  readonly property bool canBind: pluginEnabled && kinds.some(k => ["panel", "menu", "overlay", "bar-widget"].indexOf(k) >= 0)
  readonly property bool canUpdate: plugin.updatable && repoKnown && updateState === "UPDATE"
  spacing: Style.space(6)

  component Action: Parts.Command {
    Layout.fillWidth: true
    padding: Style.space(7)
    foreground: actions.foreground
    fontFamily: actions.fontFamily
    implicitHeight: Style.space(actions.compact ? 24 : 30)
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: Style.space(6)
    Action {
      text: actions.pluginEnabled ? (actions.plugin.canDisable ? "Disable" : "Active bar") : "Enable"
      primary: !actions.pluginEnabled
      enabled: actions.plugin.canDisable || !actions.pluginEnabled
      onClicked: actions.enabledChangeRequested(!actions.pluginEnabled)
    }
    Action {
      visible: actions.openable
      text: "Open"
      primary: true
      onClicked: actions.openPanelRequested(actions.plugin.id)
    }
    Action {
      id: more
      text: "More  ⋯"
      hint: "Placement, shortcut, update and removal options"
      onClicked: actions.menuRequested(more, 0, more.height)
    }
  }
  RowLayout {
    Layout.fillWidth: true
    visible: actions.canBind || actions.repoKnown || actions.canUpdate
    spacing: Style.space(6)
    Action { visible: actions.canBind; text: "Shortcut"; onClicked: actions.shortcutRequested() }
    Action { visible: actions.repoKnown; text: "Source ↗"; onClicked: actions.sourceRequested(actions.plugin.sourceKey) }
    Action {
      visible: actions.canUpdate
      text: "Update"
      enabled: !actions.updateRunning
      onClicked: actions.updateRequested(actions.plugin.sourceKey)
    }
  }
}
