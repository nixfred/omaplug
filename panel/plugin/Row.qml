pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import ".." as Parts
import "../Presentation.js" as Presentation

Item {
  id: pluginRow

  required property var modelData
  required property string stateLabel
  required property var evidence
  required property color liveColor
  required property bool checked
  signal shortcutRequested()
  required property var marketplaceEntry
  required property bool marketplaceUnavailable
  required property string localCommit
  required property bool localDirty
  required property string repoUrl
  required property bool repoKnown
  required property string updateState
  required property string updateDetail
  required property bool removeSelectMode
  required property bool selectedForRemoval
  required property bool removingPlugin
  required property bool pluginEnabled
  required property bool updateRunning
  required property bool isManager
  required property string icon
  required property string iconFile
  required property var knownKinds
  required property color foreground
  required property string fontFamily

  signal removalSelectionRequested(string pluginId)
  signal enabledChangeRequested(string pluginId, bool enabled)
  signal openPanelRequested(string pluginId)
  signal openUrlRequested(string url)
  signal sourceRequested(string sourceKey)
  signal updateRequested(string sourceKey)
  signal menuRequested(string pluginId, var sourceItem, real x, real y)

  readonly property bool listed: marketplaceEntry !== null
  readonly property string snapshotCommit: listed ? String(marketplaceEntry.snapshotCommit || "") : ""
  readonly property bool commitKnown: snapshotCommit !== "" && localCommit !== ""
  readonly property bool commitMatches: commitKnown && snapshotCommit === localCommit
  readonly property bool verified: listed && marketplaceEntry.verified === true && commitMatches
    && !localDirty && updateState !== "LOCAL_CHANGES"
  readonly property bool modified: listed && marketplaceEntry.verified === true && commitMatches
    && (localDirty || updateState === "LOCAL_CHANGES")
  readonly property bool updateUnverified: listed && (
    (!verified && !modified && marketplaceEntry.snapshotStatus === "update-unverified")
    || (marketplaceEntry.verified === true && commitKnown && !commitMatches))
  readonly property string authorUrl: modelData.firstParty ? "" : Presentation.authorUrl(repoUrl)
  readonly property string basedOnAuthor: String(modelData.basedOnAuthor || "")
  readonly property string basedOnUrl: modelData.firstParty ? ""
    : Presentation.normalizedGitHubUrl(modelData.basedOnUrl)
  readonly property string kindLabel: Presentation.kindLabel(modelData.kinds, knownKinds)

  readonly property color muted: Util.alpha(foreground, 0.76)
  readonly property color accent: Commons.Color.accent
  readonly property bool compact: height < Style.space(330)
  readonly property string trust: modelData.firstParty ? "Built into Omarchy"
    : marketplaceUnavailable ? "Marketplace unavailable"
    : verified ? "Verified commit" : pluginRow.modified ? "Modified"
    : updateUnverified ? "Unverified update" : listed ? "Listed, unverified" : "Unlisted"

  component Caption: Text {
    textFormat: Text.PlainText
    color: pluginRow.foreground
    font.family: pluginRow.fontFamily
    font.pixelSize: Style.font.bodySmall
  }
  component Rule: Rectangle {
    Layout.fillWidth: true
    implicitHeight: 1
    color: Util.alpha(pluginRow.foreground, 0.16)
  }
  component Detail: Parts.Readout {
    Layout.fillWidth: true
    foreground: pluginRow.muted
    fontFamily: pluginRow.fontFamily
  }
  component Credit: Caption {
    property string url
    color: url ? pluginRow.accent : pluginRow.muted
    activeFocusOnTab: !!url
    font.underline: activeFocus || hit.containsMouse
    Accessible.role: url ? Accessible.Link : Accessible.StaticText
    Accessible.name: text
    Keys.onReturnPressed: if (url) pluginRow.openUrlRequested(url)
    MouseArea {
      id: hit
      anchors.fill: parent
      enabled: !!parent.url
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: pluginRow.openUrlRequested(parent.url)
    }
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: pluginRow.compact ? 3 : Style.space(7)
    RowLayout {
      spacing: Style.space(10)
      Rectangle {
        Layout.preferredWidth: Style.space(pluginRow.compact ? 36 : 46)
        Layout.preferredHeight: width
        radius: Style.space(9)
        color: Presentation.iconColor(pluginRow.modelData.name)
        IconGlyph {
          visible: !ownIcon.visible
          text: pluginRow.icon || pluginRow.modelData.name.charAt(0).toUpperCase()
          font.family: pluginRow.fontFamily
          font.pixelSize: Style.space(21)
        }
        IconImage { id: ownIcon; path: pluginRow.iconFile }
      }
      ColumnLayout {
        Layout.fillWidth: true
        spacing: Style.space(2)
        Caption {
          Layout.fillWidth: true
          Layout.minimumWidth: 0
          text: pluginRow.modelData.name
          font.pixelSize: Style.space(pluginRow.compact ? 17 : 20)
          font.bold: true
          elide: Text.ElideRight
          ToolTip.visible: truncated && nameHover.hovered
          ToolTip.text: text
          HoverHandler { id: nameHover }
        }
        Detail {
          text: [pluginRow.kindLabel, pluginRow.modelData.version && pluginRow.modelData.version !== "unknown"
            ? "v" + pluginRow.modelData.version : "", pluginRow.modelData.firstParty ? "Omarchy" : "Third-party"].filter(Boolean).join("  ·  ")
        }
      }
    }
    Detail { text: pluginRow.modelData.id; foreground: pluginRow.accent }
    Rule {}
    RowLayout {
      Layout.fillWidth: true
      Caption {
        text: (pluginRow.evidence.length ? "● " : "○ ") + pluginRow.stateLabel
        color: pluginRow.evidence.length ? pluginRow.liveColor : pluginRow.foreground
        font.bold: true
      }
      Item { Layout.fillWidth: true }
      Caption {
        text: pluginRow.pluginEnabled ? "Enabled" : "Disabled"
        color: pluginRow.muted
      }
    }
    Detail {
      text: pluginRow.evidence.length ? pluginRow.evidence.join("   +   ")
        : !pluginRow.checked ? "Live status unavailable"
        : pluginRow.pluginEnabled ? "No live signal. May load on demand." : "Disabled in the shell configuration."
    }
    Detail {
      lines: pluginRow.compact ? 2 : Math.max(3, Math.min(6, Math.floor((pluginRow.height - Style.space(285)) / Style.space(15))))
      text: pluginRow.modelData.description || "No description supplied."
      foreground: pluginRow.foreground
    }
    RowLayout {
      visible: !!pluginRow.modelData.author || !!pluginRow.basedOnAuthor
      Credit {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        visible: !!pluginRow.modelData.author
        text: String(pluginRow.modelData.author || "") + (url ? " ↗" : "")
        url: pluginRow.authorUrl
        elide: Text.ElideRight
      }
      Credit {
        visible: !!pluginRow.basedOnAuthor
        text: "Based on " + pluginRow.basedOnAuthor + (url ? " ↗" : "")
        url: pluginRow.basedOnUrl
        Layout.minimumWidth: 0
        elide: Text.ElideRight
      }
    }
    Item { Layout.fillHeight: true }
    Rule {}
    Detail {
      foreground: pluginRow.verified ? pluginRow.liveColor : pluginRow.foreground
      text: [pluginRow.trust, pluginRow.updateState.replace(/_/g, " "), pluginRow.updateDetail.replace(/-/g, " ")].filter(Boolean).join("  ·  ")
    }
    ListingLinks {
      visible: pluginRow.listed
      pluginId: pluginRow.modelData.id
      entry: pluginRow.marketplaceEntry
      localCommit: pluginRow.localCommit
      repoUrl: pluginRow.repoUrl
      foreground: pluginRow.foreground
      fontFamily: pluginRow.fontFamily
      onOpenUrlRequested: function(url) { pluginRow.openUrlRequested(url) }
    }
    Parts.Command {
      Layout.fillWidth: true
      visible: pluginRow.removeSelectMode
      enabled: !pluginRow.removingPlugin
      selected: pluginRow.selectedForRemoval
      text: selected ? "Deselect this plugin" : "Select for removal"
      onClicked: pluginRow.removalSelectionRequested(pluginRow.modelData.id)
    }
    Actions {
      visible: !pluginRow.removeSelectMode
      Layout.fillWidth: true
      compact: pluginRow.compact
      plugin: pluginRow.modelData
      pluginEnabled: pluginRow.pluginEnabled
      repoKnown: pluginRow.repoKnown
      updateState: pluginRow.updateState
      updateRunning: pluginRow.updateRunning
      isManager: pluginRow.isManager
      foreground: pluginRow.foreground
      fontFamily: pluginRow.fontFamily
      onEnabledChangeRequested: value => pluginRow.enabledChangeRequested(pluginRow.modelData.id, value)
      onOpenPanelRequested: id => pluginRow.openPanelRequested(id)
      onSourceRequested: key => pluginRow.sourceRequested(key)
      onUpdateRequested: key => pluginRow.updateRequested(key)
      onMenuRequested: (source, x, y) => pluginRow.menuRequested(pluginRow.modelData.id, source, x, y)
      onShortcutRequested: pluginRow.shortcutRequested()
    }
  }
}
