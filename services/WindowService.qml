import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root
    property var windows: []
    property bool loaded: false

    function refresh() {
        if (!loaded && !clientScan.running) clientScan.running = true
    }
    function search(query) {
        refresh()
        var needle = String(query || "").toLowerCase()
        return windows.filter(function(item) {
            return !needle || item.title.toLowerCase().indexOf(needle) !== -1 || item.subtitle.toLowerCase().indexOf(needle) !== -1
        }).slice(0, 7)
    }

    function activate(result) {
        if (result && result.address) Quickshell.execDetached(["hyprctl", "dispatch", "focuswindow", "address:" + result.address])
    }
    property var clientScan: Process {
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var clients = JSON.parse(text)
                    root.windows = clients.map(function(client) {
                        return { id: client.address, address: client.address, title: client.title || "Untitled", subtitle: client.class || "Window", provider: "windows" }
                    })
                    root.loaded = true
                } catch (error) { root.windows = []; root.loaded = true }
            }
        }
    }

}
