pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons

// The same control works as a tab, a filter or a plain action.
Rectangle {
  id: control
  property string text: ""
  property string iconText: ""
  property string hint: ""
  property bool selected: false
  property bool primary: false
  property bool flat: false
  property color accent: Commons.Color.accent
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family
  property int padding: Style.space(12)
  readonly property bool hot: mouse.containsMouse || activeFocus
  signal clicked()

  implicitHeight: Style.space(33)
  implicitWidth: label.implicitWidth + padding * 2
  radius: Style.space(6)
  opacity: enabled ? 1 : 0.48
  color: primary ? accent : selected || hot ? Util.alpha(accent, selected ? 0.17 : 0.1)
    : flat ? "transparent" : Util.alpha(foreground, 0.045)
  border.width: activeFocus ? 2 : 1
  border.color: hot || selected ? accent : flat || primary ? "transparent" : Util.alpha(foreground, 0.18)
  Behavior on color { ColorAnimation { duration: 100 } }
  activeFocusOnTab: enabled
  Accessible.name: text || hint
  Accessible.role: Accessible.Button
  Accessible.description: hint
  Accessible.onPressAction: if (enabled) clicked()
  Keys.onReturnPressed: clicked()
  Keys.onEnterPressed: clicked()
  Keys.onSpacePressed: clicked()
  ToolTip.text: hint
  ToolTip.visible: hint !== "" && mouse.containsMouse
  ToolTip.delay: 450

  Text {
    id: label
    anchors.centerIn: parent
    font.family: control.fontFamily
    font.pixelSize: Style.font.bodySmall
    font.bold: control.selected || control.primary
    textFormat: Text.PlainText
    color: control.primary ? (control.accent.hslLightness > 0.55 ? "#101315" : "#ffffff")
      : control.selected || control.hot ? control.accent : control.foreground
    text: (control.iconText ? control.iconText + (control.text ? "  " : "") : "") + control.text
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    onClicked: control.clicked()
  }
}
