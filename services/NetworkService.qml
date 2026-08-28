import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

QtObject {
    id: service
    signal scanUpdated()
    property string connectionState: ""
    property string pendingNetworkName: ""
    property string failedNetworkName: ""

    function scan() {
        var devices = Networking.devices ? Networking.devices.values : []
        for (var i = 0; i < devices.length; i++) {
            if (devices[i].type === DeviceType.Wifi) devices[i].scannerEnabled = true
        }
        scanUpdateTimer.restart()
        scanStopTimer.restart()
    }

    function stopScanning() {
        var devices = Networking.devices ? Networking.devices.values : []
        for (var i = 0; i < devices.length; i++) {
            if (devices[i].type === DeviceType.Wifi) devices[i].scannerEnabled = false
        }
    }
    function search(query) {
        var needle = String(query || "").toLowerCase()
        var results = []
        var devices = Networking.devices ? Networking.devices.values : []
        for (var i = 0; i < devices.length; i++) {
            var device = devices[i]
            if (device.type !== DeviceType.Wifi || !device.networks) continue
            var networks = device.networks.values
            for (var j = 0; j < networks.length; j++) {
                var network = networks[j]
                if (needle && String(network.name).toLowerCase().indexOf(needle) === -1) continue
                var state = network.connected ? "Connected" : (network.known ? "Saved" : "Available")
                var signal = network.signalStrength !== undefined ? Math.round(network.signalStrength * 100) + "%" : ""
                results.push({ id: network.name, title: network.name || "Hidden network", subtitle: signal ? state + " · " + signal : state, provider: "wifi", native: network })
            }
        }
        return results
    }

    function activate(result) {
        if (!result || !result.native) return
        if (result.native.connected) result.native.disconnect()
        else result.native.connect()
    }

    function disconnect(result) {
        if (result && result.native) result.native.disconnect()
    }

    function forget(result) {
        if (result && result.native) result.native.forget()
    }

    function share(result) {
        if (result && result.native) Quickshell.execDetached(["alacritty", "-e", "nmcli", "device", "wifi", "show-password"])
    }

    function connectWithPassword(result, password) {
        if (!result || !result.native || !password) return
        connectionState = "Connecting..."
        pendingNetworkName = result.native.name
        passwordConnect.exec(["nmcli", "device", "wifi", "connect", result.native.name, "password", password])
    }

    property var scanUpdateTimer: Timer {
        interval: 1500
        repeat: false
        onTriggered: service.scanUpdated()
    }

    property var scanStopTimer: Timer {
        interval: 6000
        repeat: false
        onTriggered: service.stopScanning()
    }

    property var passwordConnect: Process {
        onExited: function(exitCode) {
            service.connectionState = exitCode === 0 ? "Connected" : "Failed"
            service.failedNetworkName = exitCode === 0 ? "" : service.pendingNetworkName
        }
    }
}
