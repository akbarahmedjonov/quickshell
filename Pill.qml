import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property string icon: ""
    property string label: ""
    property color iconColor: "#8ec07c"
    property int maxLabelWidth: 400
    property string fontFamily: "JetBrainsMono Nerd Font Propo"
    property int fontSize: 16

    implicitWidth: row.implicitWidth + 22
    implicitHeight: 30
    radius: height / 2
    color: "#282828"

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 7

        Text {
            text: root.icon
            color: root.iconColor
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            font.bold: true
        }

        Text {
            text: root.label
            color: "#ebdbb2"
            font.family: root.fontFamily
            font.pixelSize: root.fontSize
            elide: Text.ElideRight
            Layout.maximumWidth: root.maxLabelWidth
            visible: root.label !== ""
            font.bold: true
        }
    }
}
