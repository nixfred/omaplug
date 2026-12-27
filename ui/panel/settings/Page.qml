pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import ".." as Parts

Item {
  id: page
  required property bool open
  required property real topInset
  required property color foreground
  required property string fontFamily
  required property string pluginVersion
  required property color panelBackground
  required property bool menuEnabled
  required property bool menuBusy
  required property string menuStatus
  required property bool autoCheckEnabled
  required property real autoCheckIntervalHours
  required property bool settingsBusy
  required property string bulkUpdateScope

  signal closeRequested
  signal menuEnabledRequested(bool value)
  signal autoCheckEnabledRequested(bool value)
  signal autoCheckIntervalRequested(int hours)
  signal bulkUpdateScopeRequested(string value)
  signal openUrlRequested(string url)

  visible: open
  onOpenChanged: if (open) Qt.callLater(page.focusPage)

  function focusPage() {
    if (page.open) settingsKeys.forceActiveFocus()
  }

  MouseArea { anchors.fill: parent }
  PanelKeyCatcher {
    id: settingsKeys
    blocked: updateScopeDropdown.popupOpen
    anchors.fill: parent
    onCloseRequested: page.closeRequested()
  }

  component Section: Rectangle {
    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.preferredWidth: 1
    Layout.minimumWidth: 0
    radius: Style.space(9)
    border.color: Util.alpha(Commons.Color.accent, 0.36)
    color: Util.alpha(Commons.Color.accent, 0.045)
  }
  component Heading: Text {
    color: Commons.Color.accent
    font.family: page.fontFamily
    font.pixelSize: Style.font.title
    font.bold: true
  }
  component Explanation: Text {
    Layout.fillWidth: true
    textFormat: Text.PlainText
    color: Util.alpha(page.foreground, 0.82)
    font.family: page.fontFamily
    font.pixelSize: Style.font.bodySmall
    wrapMode: Text.WordWrap
  }
  RowLayout {
    anchors.fill: parent
    anchors.topMargin: page.topInset
    spacing: Style.space(12)
    Section {
      ColumnLayout {
        anchors.fill: parent
        anchors.margins: Style.space(16)
        spacing: Style.space(12)
        Heading { text: "Shell integration" }
        Toggle {
          Layout.fillWidth: true
          label: "Show in Omarchy menu"
          description: "Add an entry for the Plugin Manager."
          checked: page.menuEnabled
          enabled: !page.menuBusy
          foreground: page.foreground
          accent: Commons.Color.accent
          fontFamily: page.fontFamily
          onClicked: page.menuEnabledRequested(!page.menuEnabled)
        }
        Parts.Readout {
          Layout.fillWidth: true
          lines: 2
          text: page.menuBusy ? "Updating menu setting…" : page.menuStatus
          fontFamily: page.fontFamily
          foreground: page.foreground
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Util.alpha(page.foreground, 0.15) }
        Heading { text: "How live status works" }
        Explanation { text: "Running now shows loaded widgets, active bars and plugins with a live shell command. OmaPlug checks every five seconds while open." }
        Explanation { text: "Unconfirmed means the plugin is enabled but the shell has no visible signal for it. Some plugins load on demand." }
        Item { Layout.fillHeight: true }
        RowLayout {
          Explanation { text: "OmaPlug v" + page.pluginVersion }
          Parts.Command {
            text: "Release notes ↗"
            onClicked: page.openUrlRequested("https://github.com/nixfred/omaplug/blob/main/CHANGELOG.md")
          }
        }
      }
    }
    Section {
      ColumnLayout {
        anchors.fill: parent
        anchors.margins: Style.space(16)
        spacing: Style.space(12)
        Heading { text: "Update policy" }
        Toggle {
          Layout.fillWidth: true
          label: "Check automatically"
          description: "Show an update badge in the bar."
          checked: page.autoCheckEnabled
          enabled: !page.settingsBusy
          foreground: page.foreground
          accent: Commons.Color.accent
          fontFamily: page.fontFamily
          onClicked: page.autoCheckEnabledRequested(!page.autoCheckEnabled)
        }
        Explanation { text: "Check interval" }
        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(5)
          Repeater {
            model: [1, 3, 6, 12, 24]
            Parts.Command {
              required property int modelData
              Layout.fillWidth: true
              text: modelData + "h"
              hint: "Check every " + modelData + " hours"
              selected: page.autoCheckIntervalHours === modelData
              enabled: page.autoCheckEnabled && !page.settingsBusy
              onClicked: page.autoCheckIntervalRequested(modelData)
            }
          }
        }
        Dropdown {
          id: updateScopeDropdown
          Layout.fillWidth: true
          enabled: !page.settingsBusy
          label: "Bulk updates"
          value: page.bulkUpdateScope
          options: [
            { value: "verified", label: "Verified only" },
            { value: "pending", label: "Verified + Update Unverified" },
            { value: "all", label: "All plugins" }
          ]
          foreground: page.foreground
          background: page.panelBackground
          popupBorder: Util.alpha(page.foreground, 0.2)
          accent: Commons.Color.accent
          fontFamily: page.fontFamily
          onChanged: value => page.bulkUpdateScopeRequested(value)
        }
        Explanation {
          text: page.bulkUpdateScope === "verified" ? "Only incoming commits verified by the Marketplace are eligible."
            : page.bulkUpdateScope === "pending" ? "Includes listed updates awaiting verification. Review the code before updating."
            : "Includes all available updates, even unlisted or unverified sources."
        }
        Explanation { text: "You can always update an individual plugin from its details." }
        Item { Layout.fillHeight: true }
        Parts.Command { Layout.alignment: Qt.AlignRight; text: "Back to Library"; onClicked: page.closeRequested() }
      }
    }
  }
}
