import QtQuick
import Quickshell
import Quickshell.Hyprland

Row {
    id: root
    spacing: 4

    function focused(id) {
        return Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === id
    }

    function visibleWorkspaceIds() {
        var values = Hyprland.workspaces.values
        var ids = []
        for (var i = 0; i < values.length; i++) {
            var item = values[i]
            if (item.id > 0 && (item.toplevels.values.length > 0 || focused(item.id))) ids.push(item.id)
        }
        ids.sort(function(a, b) { return a - b })
        return ids
    }

    Repeater {
        model: root.visibleWorkspaceIds()
        Item {
            required property int modelData
            readonly property int workspaceId: modelData
            width: root.focused(workspaceId) ? 18 : 14
            height: 20
            Text {
                anchors.centerIn: parent
                text: parent.workspaceId === 10 ? "0" : parent.workspaceId
                color: root.focused(parent.workspaceId) ? "#e0e0e0" : "#8a8a8a"
                font.pixelSize: root.focused(parent.workspaceId) ? 14 : 11
            }
            MouseArea {
                anchors.fill: parent
                onClicked: Quickshell.execDetached(["hyprctl", "dispatch", "workspace", String(parent.workspaceId)])
            }
        }
    }
}
