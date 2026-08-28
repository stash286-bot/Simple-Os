import QtQuick
import Quickshell.Bluetooth

QtObject {
    id: service
    signal scanUpdated()

    function scan() {
        var adapter = Bluetooth.defaultAdapter
        if (!adapter || !adapter.enabled) return
        adapter.discovering = true
        scanUpdateTimer.restart()
        scanStopTimer.restart()
    }

    function stopScanning() {
        scanUpdateTimer.stop()
        scanStopTimer.stop()
        var adapter = Bluetooth.defaultAdapter
        if (adapter) adapter.discovering = false
    }
    function search(query) {
        var needle = String(query || "").toLowerCase()
        var devices = Bluetooth.devices ? Bluetooth.devices.values : []
        var results = []
        for (var i = 0; i < devices.length; i++) {
            var device = devices[i]
            var name = device.name || device.deviceName || device.address
            if (needle && String(name).toLowerCase().indexOf(needle) === -1) continue
            var state = device.connected ? "Connected" : (device.paired ? "Paired" : "Available")
            var battery = device.batteryAvailable ? Math.round(device.battery * 100) + "%" : ""
            results.push({ id: device.address, title: name, subtitle: battery ? state + " · " + battery : state, provider: "bluetooth", native: device })
        }
        return results.slice(0, 7)
    }

    function activate(result) {
        if (!result || !result.native) return
        result.native.connected = !result.native.connected
    }

    function connectDevice(result) {
        if (result && result.native) result.native.connected = true
    }

    function disconnect(result) {
        if (result && result.native) result.native.connected = false
    }

    function forget(result) {
        if (result && result.native && result.native.forget) result.native.forget()
    }

    property var scanStopTimer: Timer {
        interval: 6000
        repeat: false
        onTriggered: service.stopScanning()
    }

    property var scanUpdateTimer: Timer {
        interval: 1500
        repeat: false
        onTriggered: service.scanUpdated()
    }
}
