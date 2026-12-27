pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import "../Presentation.js" as Presentation

RowLayout {
  id: links

  required property string pluginId
  required property var entry
  required property string localCommit
  required property string repoUrl
  required property color foreground
  required property string fontFamily

  signal openUrlRequested(string url)

  readonly property string snapshotCommit: entry && typeof entry.snapshotCommit === "string"
    ? entry.snapshotCommit : ""
  readonly property bool commitKnown: snapshotCommit !== "" && localCommit !== ""
  readonly property bool commitMatches: commitKnown && snapshotCommit === localCommit
  readonly property string compareUrl: Presentation.compareUrl(repoUrl, snapshotCommit, localCommit)
  readonly property string snapshotUrl: Presentation.commitUrl(repoUrl, snapshotCommit)
  readonly property string localUrl: Presentation.commitUrl(repoUrl, localCommit)
  readonly property string marketplaceUrl: Presentation.marketplaceUrl(pluginId)
  readonly property string checksUrl: Presentation.listingChecksUrl(pluginId)

  spacing: Style.space(9)
  Layout.fillWidth: true

  component Link: Text {
    required property string url
    visible: url !== ""
    textFormat: Text.PlainText
    font.family: links.fontFamily
    font.pixelSize: Style.font.bodySmall
    color: Commons.Color.accent
    font.underline: mouse.containsMouse || activeFocus
    activeFocusOnTab: visible
    Accessible.role: Accessible.Link
    Accessible.name: text
    Accessible.onPressAction: links.openUrlRequested(url)
    ToolTip.text: url
    ToolTip.visible: mouse.containsMouse
    Keys.onReturnPressed: links.openUrlRequested(url)
    Keys.onSpacePressed: links.openUrlRequested(url)
    MouseArea {
      id: mouse
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      hoverEnabled: true
      onClicked: links.openUrlRequested(parent.url)
    }
  }
  Link { text: "Listing"; url: links.marketplaceUrl }
  Link { text: "Checks"; url: links.checksUrl }
  Link { text: Presentation.shortSha(links.snapshotCommit); url: links.snapshotUrl }
  Link { text: Presentation.shortSha(links.localCommit); url: links.commitMatches ? "" : links.localUrl }
  Link { text: "Diff"; url: links.commitMatches ? "" : links.compareUrl }
}
