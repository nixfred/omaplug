pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons

// Scrollable in-place list/grid over the full filtered model. Absolute indexes
// are preserved for bar-layout drag-and-drop.
Item {
  id: view
  required property var model
  required property Component delegate
  required property int rowHeight
  property int columns: 1
  property int spacing: Style.space(4)
  property int pageNumber: 0
  property bool compact: false
  readonly property int count: model.length
  readonly property int step: rowHeight + spacing
  readonly property int first: 0
  readonly property int end: count
  readonly property real scrollReserve: vbar.visible ? vbar.width + Style.space(4) : 0
  readonly property int cellWidth: Math.max(1, Math.floor((width - scrollReserve - spacing * (columns - 1)) / columns))

  onPageNumberChanged: flick.contentY = 0

  function indexAt(x, y) {
    return Math.min(count, Math.floor(Math.max(0, y + flick.contentY) / step))
  }

  Flickable {
    id: flick
    anchors.fill: parent
    clip: true
    contentWidth: width
    contentHeight: grid.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    flickDeceleration: 3000

    onContentHeightChanged: {
      const maxY = Math.max(0, contentHeight - height)
      if (contentY > maxY) contentY = maxY
    }

    ScrollBar.vertical: ScrollBar {
      id: vbar
      policy: flick.contentHeight > flick.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
      width: Style.space(7)
      contentItem: Rectangle {
        implicitWidth: Style.space(5)
        radius: width / 2
        color: vbar.pressed ? Commons.Color.accent
          : vbar.hovered ? Util.alpha(Commons.Color.foreground, 0.45)
          : Util.alpha(Commons.Color.foreground, 0.24)
      }
      background: Rectangle {
        implicitWidth: Style.space(5)
        radius: width / 2
        color: Util.alpha(Commons.Color.foreground, 0.06)
      }
    }

    Grid {
      id: grid
      columns: view.columns
      width: flick.width - view.scrollReserve
      spacing: view.spacing
      Repeater {
        model: view.model
        delegate: view.delegate
      }
    }
  }
}
