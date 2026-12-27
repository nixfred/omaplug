pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons

// Work with the full filtered model. Absolute indexes are also used by bar drops.
Item {
  id: view
  required property var model
  required property Component delegate
  required property int rowHeight
  property int columns: 1
  readonly property int cellWidth: Math.floor((width - spacing * (columns - 1)) / columns)
  property int spacing: Style.space(4)
  property int pageNumber: 0
  property bool compact: false
  readonly property int count: model.length
  readonly property int step: rowHeight + spacing
  readonly property int capacity: columns * Math.max(1, Math.floor((height - (Math.ceil(count / columns) * step > height ? nav.height : 0)) / step))
  readonly property int pages: Math.max(1, Math.ceil(count / capacity))
  readonly property int first: Math.max(0, Math.min(pageNumber, pages - 1)) * capacity
  readonly property int end: Math.min(first + capacity, count)
  onPagesChanged: if (pageNumber >= pages) pageNumber = pages - 1

  function indexAt(x, y) {
    return Math.min(end, first + Math.floor(Math.max(0, y) / step))
  }

  Grid {
    columns: view.columns
    anchors.left: parent.left
    anchors.right: parent.right
    spacing: view.spacing
    Repeater {
      model: view.model.slice(view.first, view.end)
      delegate: view.delegate
    }
  }
  RowLayout {
    id: nav
    visible: view.pages > 1
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    height: Style.space(32)
    spacing: Style.space(view.compact ? 4 : 10)
    Command {
      text: view.compact ? "‹" : "‹ Previous"
      hint: "Previous page"
      enabled: view.first > 0
      padding: Style.space(view.compact ? 6 : 10)
      implicitHeight: Style.space(27)
      onClicked: view.pageNumber--
    }
    Text {
      text: (view.pageNumber + 1) + " / " + view.pages
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
      color: Commons.Color.foreground
    }
    Command {
      text: view.compact ? "›" : "Next ›"
      hint: "Next page"
      enabled: view.end < view.count
      padding: Style.space(view.compact ? 6 : 10)
      implicitHeight: Style.space(27)
      onClicked: view.pageNumber++
    }
  }
}
