import QtQuick
import Quickshell
import Quickshell.Io
import "bar"
import "launcher"
import "services"

ShellRoot {
    id: shell

    AppService { id: apps }
    NetworkService { id: network }
    BluetoothService { id: bluetooth }
    AudioService { id: audio }
    ClipboardService { id: clipboard }
    WindowService { id: windows }
    PowerService { id: power }
    CalculatorService { id: calculator }
    Launcher {
        id: launcher
        appService: apps
        networkService: network
        bluetoothService: bluetooth
        audioService: audio
        clipboardService: clipboard
        windowService: windows
        powerService: power
        calculatorService: calculator
    }
    Bar { launcher: launcher }
    IpcHandler {
        target: "launcher"
        function toggle(): void { launcher.toggle() }
        function toggleMode(mode: string): void { launcher.toggleMode(mode) }
        function open() { launcher.show() }
        function close() { launcher.close() }
    }
}
