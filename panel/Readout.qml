pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons

// Plain, bounded pages for descriptions and potentially long command results.
// Measure with the actual font. Never discard a long URL or a diagnostic.
RowLayout {
  id: output
  required property string text
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family
  property int lines: 1
  property int page: 0
  readonly property int pageCount: Math.max(1, Math.ceil(parts.length / lines))
  readonly property var whole: wrap(width, metrics.font)
  readonly property var parts: whole.length <= lines ? whole : wrap(width - pager.implicitWidth - spacing, metrics.font)
  onTextChanged: page = 0
  onPageCountChanged: page = Math.min(page, pageCount - 1)
  spacing: Style.space(6)

  function wrap(limit, currentFont) {
    if (!currentFont || limit < 10) return []
    const result = []
    for (let rest of text.split("\n")) {
      while (rest.length) {
        let low = 1, high = Math.min(rest.length, 512)
        while (low < high) {
          const mid = Math.ceil((low + high) / 2)
          if (metrics.advanceWidth(rest.slice(0, mid)) <= limit - 6) low = mid
          else high = mid - 1
        }
        if (low < rest.length) {
          const space = rest.lastIndexOf(" ", low)
          if (space > low * 0.55) low = space
          if (/[\uD800-\uDBFF]/.test(rest[low - 1])) low += low === 1 ? 1 : -1
        }
        result.push(rest.slice(0, low))
        rest = rest.slice(low).replace(/^\s+/, "")
      }
    }
    return result
  }

  FontMetrics { id: metrics; font: message.font }
  Text {
    id: message
    Layout.fillWidth: true
    Layout.minimumWidth: 0
    Layout.preferredWidth: 1
    text: output.parts.slice(output.page * output.lines, (output.page + 1) * output.lines).join("\n")
    textFormat: Text.PlainText
    font.family: output.fontFamily
    font.pixelSize: Style.font.bodySmall
    color: output.foreground
  }
  Command {
    id: pager
    visible: output.pageCount > 1
    padding: Style.space(5)
    implicitHeight: Style.space(24)
    implicitWidth: Style.space(54)
    text: (output.page + 1) + "/" + output.pageCount
    hint: "Next part of the message"
    onClicked: output.page = (output.page + 1) % output.pageCount
  }
}
