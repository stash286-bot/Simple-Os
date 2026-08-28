import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Bluetooth

PanelWindow {
    id: root
    required property var appService
    required property var networkService
    required property var bluetoothService
    required property var audioService
    required property var clipboardService
    required property var windowService
    required property var powerService
    required property var calculatorService
    property bool open: false
    property string mode: "global"
    property var results: []
    property int selectedIndex: 0
    property string pendingDangerousId: ""
    property string statusMessage: ""
    property var pendingWifi: null
    property bool passwordMode: false
    property bool wifiConnecting: false
    property bool wifiDetailsMode: false
    property var pendingBluetooth: null
    property bool bluetoothConnecting: false
    property string bluetoothState: ""
    property bool bluetoothDetailsMode: false

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    color: "transparent"
    // A hidden full-screen layer surface still intercepts pointer input on
    // Hyprland, so it must be unmapped whenever the launcher is closed.
    visible: open

    function toggle() { open ? close() : show() }
    function toggleMode(nextMode) {
        if (open && mode === nextMode) close()
        else openMode(nextMode)
    }
    function resetTransientState() {
        passwordMode = false
        wifiDetailsMode = false
        pendingWifi = null
        wifiConnecting = false
        pendingBluetooth = null
        bluetoothConnecting = false
        bluetoothState = ""
        bluetoothDetailsMode = false
        bluetoothTimeout.stop()
    }
    function show() {
        open = true
        resetTransientState()
        query.text = ""
        updateResults()
        Qt.callLater(function() { query.forceActiveFocus() })
    }
    function openMode(nextMode) {
        show()
        query.text = ({ wifi: "wifi ", bluetooth: "bluetooth ", volume: ":v", clipboard: "clipboard ", power: ":p", windows: ":win", calculator: ":calc" })[nextMode] || ""
        updateResults()
    }
    function close() {
        open = false
        networkService.stopScanning()
        bluetoothService.stopScanning()
        resetTransientState()
    }
    function prefixMode(text) {
        var value = String(text || "").trim().toLowerCase()
        if (value.indexOf(":w") === 0 || value.indexOf("wifi") === 0) return "wifi"
        if (value.indexOf(":b") === 0 || value.indexOf("bluetooth") === 0) return "bluetooth"
        if (value.indexOf(":v") === 0 || value === "volume") return "volume"
        if (value.indexOf(":c") === 0 || value === "clipboard") return "clipboard"
        if (value.indexOf(":p") === 0 || value === "power") return "power"
        if (value.indexOf(":win") === 0 || value === "windows") return "windows"
        if (value.indexOf(":calc") === 0 || value.indexOf("=") === 0) return "calculator"
        return "global"
    }
    function providerQuery(text) {
        var value = String(text || "").trim()
        return value.replace(/^:(w|b|v|c|p|win|calc)\s*/i, "").replace(/^(wifi|bluetooth|volume|clipboard|power|windows)\s*/i, "").replace(/^=\s*/, "")
    }
    function updateResults() {
        if (passwordMode || wifiDetailsMode || bluetoothDetailsMode) return
        var previousMode = mode
        var nextMode = prefixMode(query.text)
        var modeChanged = nextMode !== previousMode
        if (modeChanged && previousMode === "wifi") networkService.stopScanning()
        else if (modeChanged && previousMode === "bluetooth") bluetoothService.stopScanning()
        mode = nextMode
        if (modeChanged && mode === "wifi") networkService.scan()
        else if (modeChanged && mode === "bluetooth") bluetoothService.scan()
        else if (modeChanged && mode === "clipboard") clipboardService.refresh()
        else if (modeChanged && mode === "windows") windowService.refresh()
        var text = providerQuery(query.text)
        if (mode === "global") results = globalSearch(text)
        else if (mode === "wifi") results = networkService.search(text)
        else if (mode === "bluetooth") results = bluetoothService.search(text)
        else if (mode === "volume") results = audioService.search(text)
        else if (mode === "clipboard") results = clipboardService.search(text)
        else if (mode === "windows") results = windowService.search(text)
        else if (mode === "power") results = powerService.search(text)
        else if (mode === "calculator") results = calculatorService.search(text)
        selectedIndex = 0
        pendingDangerousId = ""
        statusMessage = ""
    }

    function globalSearch(text) {
        var all = []
        all = all.concat(appService.search(text))
        all = all.concat(audioService.search(text))
        all = all.concat(windowService.search(text))
        all = all.concat(powerService.search(text))
        all = all.concat(calculatorService.search(text))
        return all
    }
    function clipboardShortcutsActive() {
        var value = query.text.trim().toLowerCase()
        return mode === "clipboard" && (value === ":c" || value === "clipboard")
    }
    function providerPrefix() {
        if (mode === "wifi") return "wifi "
        if (mode === "bluetooth") return "bluetooth "
        if (mode === "clipboard") return "clipboard "
        return ""
    }
    function clipboardAction(action) {
        if (action === "clear") clipboardService.clear()
        else if (results.length) {
            var result = results[selectedIndex]
            if (action === "delete") clipboardService.remove(result)
            else if (action === "pin") clipboardService.togglePin(result)
        }
    }
    function activate() {
        if (passwordMode) {
            if (wifiConnecting) return
            wifiConnecting = true
            networkService.connectWithPassword(pendingWifi, query.text)
            return
        }
        if (wifiDetailsMode) {
            var action = results[selectedIndex]
            if (action.id === "connect") networkService.activate(pendingWifi)
            else if (action.id === "disconnect") networkService.disconnect(pendingWifi)
            else if (action.id === "forget") networkService.forget(pendingWifi)
            else if (action.id === "share") networkService.share(pendingWifi)
            close()
            return
        }
        if (bluetoothDetailsMode) {
            var bluetoothAction = results[selectedIndex]
            if (bluetoothAction.id === "disconnect") bluetoothService.disconnect(pendingBluetooth)
            else if (bluetoothAction.id === "remove") bluetoothService.forget(pendingBluetooth)
            close()
            return
        }
        if (!results.length) return
        var result = results[selectedIndex]
        if (result.dangerous && pendingDangerousId !== result.id) {
            pendingDangerousId = result.id
            statusMessage = "Press Enter again to confirm " + result.title
            return
        }
        if (result.provider === "apps" || result.provider === "google") appService.launch(result)
        else if (result.provider === "wifi") {
            if (result.native && result.native.connected) {
                pendingWifi = result
                wifiDetailsMode = true
                results = [
                    { id: "disconnect", title: "Disconnect", subtitle: "Disconnect from " + result.title, provider: "wifi-detail" },
                    { id: "forget", title: "Forget network", subtitle: "Remove saved connection", provider: "wifi-detail" },
                    { id: "share", title: "Share network", subtitle: "Show password and QR in terminal", provider: "wifi-detail" }
                ]
                statusMessage = result.title + " is connected"
                return
            }
            if (result.native && result.native.known && networkService.failedNetworkName !== result.id) {
                pendingWifi = result
                wifiDetailsMode = true
                results = [
                    { id: "connect", title: "Connect", subtitle: "Connect to " + result.title, provider: "wifi-detail" },
                    { id: "forget", title: "Forget network", subtitle: "Remove saved connection", provider: "wifi-detail" }
                ]
                statusMessage = result.title + " is saved"
                return
            }
            if (result.native && !result.native.connected
                    && (!result.native.known || networkService.failedNetworkName === result.id)) {
                pendingWifi = result
                passwordMode = true
                wifiConnecting = false
                networkService.connectionState = ""
                query.text = ""
                results = []
                statusMessage = "Password for " + result.title
                Qt.callLater(function() { query.forceActiveFocus() })
                return
            }
            networkService.activate(result)
        }
        else if (result.provider === "bluetooth") {
            if (result.native && result.native.connected) {
                pendingBluetooth = result
                bluetoothDetailsMode = true
                results = [
                    { id: "disconnect", title: "Disconnect", subtitle: "Disconnect from " + result.title, provider: "bluetooth-detail" },
                    { id: "remove", title: "Remove device", subtitle: "Forget this Bluetooth device", provider: "bluetooth-detail" }
                ]
                statusMessage = result.title + " is connected"
                return
            }
            if (result.native && !result.native.connected) {
                pendingBluetooth = result
                bluetoothConnecting = true
                bluetoothState = "Connecting..."
                bluetoothTimeout.restart()
                bluetoothService.connectDevice(result)
                return
            }
            bluetoothService.activate(result)
        }
        else if (result.provider === "volume") audioService.activate(result)
        else if (result.provider === "clipboard") clipboardService.copy(result)
        else if (result.provider === "windows") windowService.activate(result)
        else if (result.provider === "power") powerService.activate(result)
        close()
    }

    Rectangle {
        visible: root.open
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        width: 560
        height: searchRow.height + (root.results.length > 0 ? resultView.height + 8 : 0) + 16
        color: "#303030"
        radius: 5
        border.width: 1
        border.color: "#5a5a5a"

        Column {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 6

            Row {
                id: searchRow
                width: parent.width
                height: 34
                spacing: 0
                TextField {
                    id: query
                    width: parent.width - connectionState.width
                    height: parent.height
                    color: "#e0e0e0"
                    placeholderText: root.passwordMode ? "Enter Wi-Fi password..." : "Search everything, or use :w :b :v :c :p"
                    placeholderTextColor: "#a0a0a0"
                    font.pixelSize: 14
                    echoMode: root.passwordMode ? TextInput.Password : TextInput.Normal
                    readOnly: root.wifiConnecting || root.bluetoothConnecting
                    background: Rectangle {
                        color: "transparent"
                        border.width: 0
                    }
                    onTextChanged: root.updateResults()
                    onAccepted: root.activate()
                    Keys.onPressed: function(event) {
                        if (event.key === Qt.Key_Escape) { root.close(); event.accepted = true }
                        else if (root.providerPrefix() && query.text === root.providerPrefix() && event.key === Qt.Key_Backspace) { query.text = ""; event.accepted = true }
                        else if (root.clipboardShortcutsActive() && (event.modifiers & Qt.AltModifier) && event.key === Qt.Key_D) { root.clipboardAction("delete"); event.accepted = true }
                        else if (root.clipboardShortcutsActive() && (event.modifiers & Qt.AltModifier) && event.key === Qt.Key_P) { root.clipboardAction("pin"); event.accepted = true }
                        else if (root.clipboardShortcutsActive() && (event.modifiers & Qt.AltModifier) && event.key === Qt.Key_C) { root.clipboardAction("clear"); event.accepted = true }
                        else if (event.key === Qt.Key_Down && root.results.length) { root.selectedIndex = Math.min(root.selectedIndex + 1, root.results.length - 1); event.accepted = true }
                        else if (event.key === Qt.Key_Up && root.results.length) { root.selectedIndex = Math.max(root.selectedIndex - 1, 0); event.accepted = true }
                    }
                }

                Text {
                    id: connectionState
                    visible: (root.passwordMode && root.networkService.connectionState !== "") || root.bluetoothState !== ""
                    width: visible ? implicitWidth + 6 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.passwordMode ? root.networkService.connectionState : root.bluetoothState
                    color: text === "Failed" ? "#e0a0a0" : "#a0a0a0"
                    font.pixelSize: 11
                }

            }

            Flickable {
                id: resultView
                width: parent.width
                height: Math.min(resultColumn.height, 287)
                contentHeight: resultColumn.height
                clip: true

                Column {
                    id: resultColumn
                    width: resultView.width
                    spacing: 1
                    Repeater {
                        model: root.results
                        Rectangle {
                            required property var modelData
                            required property int index
                            width: resultColumn.width
                            height: 40
                            color: root.selectedIndex === index ? "#414141" : "transparent"
                            Text { anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 248; text: parent.modelData.title; color: "#e0e0e0"; font.pixelSize: 14; elide: Text.ElideRight }
                            Text { anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.subtitle; color: "#a0a0a0"; font.pixelSize: 11; elide: Text.ElideRight; width: 220; horizontalAlignment: Text.AlignRight }
                            MouseArea { anchors.fill: parent; onClicked: { root.selectedIndex = parent.index; root.activate() } }
                        }
                    }
                }
            }

            Text {
                visible: root.clipboardShortcutsActive()
                text: "Alt+D delete  ·  Alt+P pin  ·  Alt+C clear all"
                color: "#a0a0a0"
                font.pixelSize: 11
            }

            Text {
                visible: root.statusMessage !== ""
                text: root.statusMessage
                color: "#e0e0e0"
                font.pixelSize: 11
            }
        }
    }

    Connections {
        target: root.windowService
        function onWindowsChanged() { if (root.open && root.mode === "windows") root.updateResults() }
    }

    Connections {
        target: root.clipboardService
        function onHistoryChanged() { if (root.open && root.mode === "clipboard") root.updateResults() }
    }

    Connections {
        target: root.networkService
        function onScanUpdated() { if (root.open && root.mode === "wifi") root.updateResults() }
        function onConnectionStateChanged() {
            if (!root.passwordMode) return
            if (root.networkService.connectionState === "Connected") {
                root.wifiConnecting = false
                root.statusMessage = "Connected to " + root.pendingWifi.title
                root.close()
            } else if (root.networkService.connectionState === "Failed") {
                root.wifiConnecting = false
                root.query.text = ""
                root.statusMessage = "Connection failed. Enter the password again."
                Qt.callLater(function() { root.query.forceActiveFocus() })
            }
        }
    }

    Connections {
        target: root.bluetoothService
        function onScanUpdated() { if (root.open && root.mode === "bluetooth") root.updateResults() }
    }

    Connections {
        target: root.pendingBluetooth && root.pendingBluetooth.native ? root.pendingBluetooth.native : null
        function onConnectedChanged() {
            if (target && target.connected) {
                root.bluetoothConnecting = false
                root.bluetoothState = "Connected"
                bluetoothTimeout.stop()
            }
        }
        function onStateChanged() {
            if (!target || !root.bluetoothConnecting) return
            if (target.state === BluetoothDeviceState.Connected) {
                root.bluetoothConnecting = false
                root.bluetoothState = "Connected"
                bluetoothTimeout.stop()
            } else if (target.state === BluetoothDeviceState.Disconnected) {
                root.bluetoothConnecting = false
                root.bluetoothState = "Failed"
                bluetoothTimeout.stop()
            }
        }
    }

    Timer {
        id: bluetoothTimeout
        interval: 15000
        repeat: false
        onTriggered: {
            if (root.bluetoothConnecting) {
                root.bluetoothConnecting = false
                root.bluetoothState = "Failed"
            }
        }
    }
}
