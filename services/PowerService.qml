import QtQuick
import Quickshell

QtObject {
    property var actions: [
        { id: "lock", title: "Lock", subtitle: "Lock this session", provider: "power" },
        { id: "suspend", title: "Suspend", subtitle: "Sleep this computer", provider: "power" },
        { id: "logout", title: "Logout", subtitle: "Exit Hyprland", provider: "power", dangerous: true },
        { id: "reboot", title: "Reboot", subtitle: "Restart this computer", provider: "power", dangerous: true },
        { id: "shutdown", title: "Shutdown", subtitle: "Power off this computer", provider: "power", dangerous: true }
    ]

    function search(query) {
        var needle = String(query || "").toLowerCase()
        return actions.filter(function(action) { return !needle || action.title.toLowerCase().indexOf(needle) !== -1 })
    }

    function activate(result) {
        if (!result) return
        if (result.id === "lock") Quickshell.execDetached(["loginctl", "lock-session"])
        else if (result.id === "suspend") Quickshell.execDetached(["systemctl", "suspend"])
        else if (result.id === "logout") Quickshell.execDetached(["hyprctl", "dispatch", "exit"])
        else if (result.id === "reboot") Quickshell.execDetached(["systemctl", "reboot"])
        else if (result.id === "shutdown") Quickshell.execDetached(["systemctl", "poweroff"])
    }
}
