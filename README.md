# Quickshell bar

This is the default Quickshell configuration for this user. It provides one compact Hyprland bar and one persistent, keyboard-first launcher.

## Layout

- Left: occupied workspaces. The current workspace is larger and brighter.
- Center: current time.
- Right: Wi-Fi, Bluetooth, battery, and volume.

Click Wi-Fi, Bluetooth, or volume to open the same launcher in that mode. The bar itself has no large popups.

## Launcher

`Super + Space` opens the launcher. Use Up/Down and Enter to choose a result; Escape closes it.

| Input | Provider |
| --- | --- |
| `firefox` | Applications (or Google fallback when no app matches) |
| `:w` / `wifi` | Wi-Fi |
| `:b` / `bluetooth` | Bluetooth |
| `:v` / `volume` | Audio output / mute |
| `:c` / `clipboard` | Current clipboard text |
| `:win` / `windows` | Hyprland windows |
| `:p` / `power` | Power actions |
| `:calc 12 * 8` / `=12 * 8` | Calculator |

Reboot, shutdown, and logout require pressing Enter a second time to confirm.
Selecting a new Wi-Fi network changes the search field into a masked password input; press Enter to connect.

## Files

```text
~/.config/quickshell/
├── shell.qml                     # Bar window and layout
├── README.md                     # This guide
├── bar/                           # Small display-only widgets
├── launcher/                      # Persistent search UI
├── services/                      # App, network, Bluetooth, audio, etc.
└── ipc/                           # Reserved IPC component location
```

## Run it

Start the default configuration:

```bash
quickshell --daemonize
```

Reload happens automatically when a QML file is saved. To stop it:

```bash
quickshell kill
```

## Common changes

- Bar layout and colors: `bar/Bar.qml`
- Workspace appearance: `bar/Workspaces.qml`
- Clock format and size: `bar/Clock.qml`
- Launcher layout and colors: `launcher/Launcher.qml`
- Provider behavior: `services/*.qml`
