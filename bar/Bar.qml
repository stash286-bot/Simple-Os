import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Networking
import Quickshell.Bluetooth

PanelWindow {
    id: root
    required property var launcher
    anchors { top: true; left: true; right: true }
    implicitHeight: 30
    color: "#2b2b2b"

    Workspaces {
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
    }

    Clock { anchors.centerIn: parent }

    Row {
        id: statusRow
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        height: 22
        spacing: 8

        Text {
            width: 24
            height: parent.height
            text: Networking.wifiEnabled ? "󰖩" : "󰖪"
            color: "#e0e0e0"
            font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.launcher.openMode("wifi") }
        }

        Text {
            width: 24
            height: parent.height
            text: Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled ? "󰂯" : "󰂲"
            color: "#e0e0e0"
            font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.launcher.openMode("bluetooth") }
        }

        Text {
            visible: UPower.displayDevice && UPower.displayDevice.isPresent
            width: 40
            height: parent.height
            text: Math.round((UPower.displayDevice ? UPower.displayDevice.percentage : 0) * 100) + "%"
            color: "#e0e0e0"
            font.pixelSize: 12
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            readonly property var sink: Pipewire.defaultAudioSink
            width: 24
            height: parent.height
            text: sink && sink.audio && sink.audio.muted ? "󰝟" : "󰕾"
            color: "#e0e0e0"
            font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.launcher.openMode("volume") }
        }
    }
}
