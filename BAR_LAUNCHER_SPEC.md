# Minimal Bar + Spotlight Launcher

## Goal

Build a **very fast, minimal desktop bar and launcher** for a Hyprland-based Linux desktop.

The system should feel instant.

Core idea:

- **Bar** = only displays important information
- **Launcher** = all interaction
- **Services** = system state and commands
- **IPC** = open/toggle launcher from keybinds or other components

Avoid building many separate popups.

---

# 1. Design Principles

## Performance

The UI must feel instant.

Rules:

- Keep the launcher loaded and hidden instead of recreating it every time.
- Avoid spawning shell commands every time the launcher opens.
- Cache application data.
- Prefer event-driven updates.
- Avoid polling unless necessary.
- Keep animations very short or disable them.
- Avoid unnecessary blur, shadows, graphs, and heavy effects.
- Load expensive providers only when needed.
- Keep search results limited.

Target launcher behavior:

```text
SUPER + SPACE
     ↓
launcher.toggle()
     ↓
focus search input
     ↓
ready to type
```

---

# 2. Bar

The bar should be extremely simple.

Example:

```text
┌──────────────────────────────────────────────────────────────────────┐
│  1  2  3                        22:17           WiFi  BT  73%  VOL   │
└──────────────────────────────────────────────────────────────────────┘
```

## Left

Show:

- Hyprland workspaces

Example:

```text
1  2  3  4
```

The active workspace should be visually different.

---

## Center

Show:

- Clock

Example:

```text
22:17
```

Optional later:

```text
Fri 22:17
```

Do not add date initially unless needed.

---

## Right

Show:

- Wi-Fi
- Bluetooth
- Battery
- Volume

Example:

```text
󰖩  󰂯  73%  󰕾
```

The bar should not contain large menus.

Clicking a module should open the launcher in the correct mode.

Examples:

```text
Click Wi-Fi
    ↓
Launcher opens
    ↓
Wi-Fi provider active
```

```text
Click Bluetooth
    ↓
Launcher opens
    ↓
Bluetooth provider active
```

---

# 3. Launcher

The launcher is the main interaction UI.

Default state:

```text
┌───────────────────────────────────┐
│    Search...                     │
└───────────────────────────────────┘
```

When typing:

```text
┌───────────────────────────────────┐
│    fire                          │
├───────────────────────────────────┤
│    Firefox                       │
│    Firefox Developer Edition     │
│    Firefox Profile Manager       │
└───────────────────────────────────┘
```

Maximum visible results:

```text
5-7
```

Navigation:

```text
Up / Down
Enter
Escape
```

Behavior:

```text
Escape
→ close launcher

Enter
→ execute selected result

Ctrl+J / Ctrl+K
→ optional navigation

Tab
→ optional provider actions
```

---

# 4. Launcher Modes

The launcher should support providers.

Initial providers:

```text
apps
wifi
bluetooth
volume
clipboard
windows
power
calculator
```

Later:

```text
files
docker
git
ssh
processes
commands
AI actions
```

---

# 5. Prefix Commands

Support short prefixes.

```text
:w
```

Wi-Fi

```text
:b
```

Bluetooth

```text
:c
```

Clipboard

```text
:v
```

Volume

```text
:p
```

Power

```text
:f
```

Files

Optional full commands:

```text
wifi
bluetooth
clipboard
volume
power
files
```

---

# 6. Example Wi-Fi Mode

Input:

```text
:w
```

UI:

```text
┌───────────────────────────────────┐
│    :w                            │
├───────────────────────────────────┤
│  󰖩 HomeWifi               Connected│
│  󰖩 JioFiber                       │
│  󰖩 Galaxy Hotspot                 │
└───────────────────────────────────┘
```

Actions:

```text
Enter
→ connect

Enter on connected network
→ optional disconnect

Escape
→ close
```

---

# 7. Example Bluetooth Mode

Input:

```text
:b
```

UI:

```text
┌───────────────────────────────────┐
│    :b                            │
├───────────────────────────────────┤
│  Headphones              Connected│
│  Keyboard                         │
│  Phone                            │
└───────────────────────────────────┘
```

Actions:

```text
Enter
→ connect/disconnect
```

---

# 8. Example Volume Mode

Input:

```text
:v
```

Possible UI:

```text
┌───────────────────────────────────┐
│    :v                            │
├───────────────────────────────────┤
│  Speakers                  65%    │
│  Headphones                45%    │
│  HDMI Audio                        │
└───────────────────────────────────┘
```

Possible actions later:

```text
Left / Right
→ change volume

Enter
→ select output device
```

---

# 9. Example Clipboard Mode

Input:

```text
:c hello
```

Results:

```text
Hello world
hello@example.com
Hello from clipboard
```

Enter:

```text
copy selected item
```

Optional:

```text
close launcher after copying
```

---

# 10. Example Power Mode

Input:

```text
:p
```

Results:

```text
Lock
Logout
Suspend
Reboot
Shutdown
```

Require confirmation for dangerous actions:

```text
Shutdown
Reboot
Logout
```

---

# 11. Application Search

Application provider should be the default provider.

Search:

```text
fire
```

Results:

```text
Firefox
Firefox Developer Edition
```

Application metadata should be cached.

Do not rescan `.desktop` files every time the launcher opens.

Possible initial scan locations:

```text
/usr/share/applications
~/.local/share/applications
```

Store:

```text
name
exec
icon
desktop file
keywords
```

---

# 12. Architecture

Use a simple architecture:

```text
System
  │
  ├── Network
  ├── Bluetooth
  ├── Audio
  ├── Clipboard
  └── Hyprland
       │
       ↓
   Services
       │
       ↓
  shared state
       │
   ┌───┴────┐
   ↓        ↓
  Bar    Launcher
```

Responsibilities:

## Bar

Only display current state.

Do not put business logic inside bar components.

## Launcher

Display results and execute actions.

## Services

Own system integration and state.

## IPC

Expose actions such as:

```text
launcher.toggle
launcher.open
launcher.close
launcher.openWifi
launcher.openBluetooth
launcher.openClipboard
```

---

# 13. Suggested Project Structure

```text
shell/
├── shell.qml
│
├── bar/
│   ├── Bar.qml
│   ├── Workspaces.qml
│   ├── Clock.qml
│   ├── WifiIndicator.qml
│   ├── BluetoothIndicator.qml
│   ├── BatteryIndicator.qml
│   └── VolumeIndicator.qml
│
├── launcher/
│   ├── Launcher.qml
│   ├── SearchInput.qml
│   ├── ResultList.qml
│   └── ResultItem.qml
│
├── providers/
│   ├── AppProvider.qml
│   ├── WifiProvider.qml
│   ├── BluetoothProvider.qml
│   ├── AudioProvider.qml
│   ├── ClipboardProvider.qml
│   ├── WindowProvider.qml
│   ├── PowerProvider.qml
│   └── CalculatorProvider.qml
│
├── services/
│   ├── HyprlandService.qml
│   ├── NetworkService.qml
│   ├── BluetoothService.qml
│   ├── AudioService.qml
│   ├── ClipboardService.qml
│   └── AppService.qml
│
├── ipc/
│   └── Ipc.qml
│
└── components/
    ├── Icon.qml
    ├── Text.qml
    └── Separator.qml
```

Keep components small.

Do not create abstractions before they are needed.

---

# 14. Launcher Data Model

Every result should use the same shape.

Example:

```text
Result
{
    id
    title
    subtitle
    icon
    provider
    score
    action
}
```

Example application:

```text
{
    id: "firefox.desktop",
    title: "Firefox",
    subtitle: "Web Browser",
    icon: "firefox",
    provider: "apps"
}
```

Example Wi-Fi network:

```text
{
    id: "HomeWifi",
    title: "HomeWifi",
    subtitle: "Connected",
    icon: "network-wireless",
    provider: "wifi"
}
```

The launcher UI should not care where a result came from.

---

# 15. Search Flow

```text
User types
   │
   ↓
detect prefix
   │
   ├── no prefix → AppProvider
   ├── :w → WifiProvider
   ├── :b → BluetoothProvider
   ├── :c → ClipboardProvider
   ├── :v → AudioProvider
   └── :p → PowerProvider
   │
   ↓
provider.search(query)
   │
   ↓
rank results
   │
   ↓
show first 5-7
```

---

# 16. Ranking

Start simple.

For applications:

Priority:

```text
1. exact match
2. starts with query
3. contains query
4. keyword match
```

Do not implement complicated fuzzy search initially.

Later, optional fuzzy matching can be added.

---

# 17. Visual Style

Keep the visual design minimal.

Launcher:

```text
width: around 500-650px
results: 5-7
small border radius
small padding
no giant shadows
no long animations
```

Avoid:

```text
huge dashboard
multiple cards
graphs
weather cards
large album art
heavy blur
complex transitions
```

Desired feel:

```text
Spotlight
Raycast
minimal desktop command palette
```

---

# 18. Keyboard First

Main keybind:

```text
SUPER + SPACE
```

Action:

```text
launcher.toggle()
```

Optional direct modes:

```text
SUPER + W
→ launcher.open("wifi")

SUPER + B
→ launcher.open("bluetooth")

SUPER + V
→ launcher.open("volume")

SUPER + C
→ launcher.open("clipboard")
```

However, the main workflow should remain:

```text
SUPER + SPACE
```

then type.

---

# 19. Performance Rules

These rules are important.

## Do

```text
cache application list
reuse launcher window
update only changed values
use signals/events
limit results
lazy-load providers
keep component tree small
```

## Avoid

```text
Process {
    command: ["sh", "-c", "..."]
}
```

for every frame or every small state change.

Do not run commands repeatedly just to check state.

Avoid frequent timers such as:

```text
every 100ms
every 500ms
```

unless absolutely necessary.

---

# 20. Startup

On shell startup:

```text
1. create bar
2. create launcher hidden
3. load application cache
4. start required services
5. subscribe to system events
```

Do not load every optional provider immediately.

For example:

```text
Docker provider
Git provider
File search provider
```

can initialize only when first used.

---

# 21. MVP

Build in this order.

## Phase 1

```text
Bar
├── workspaces
├── clock
├── battery
└── volume
```

Launcher:

```text
SUPER + SPACE
application search
keyboard navigation
launch applications
Escape to close
```

Do not add Wi-Fi/Bluetooth yet.

---

## Phase 2

Add:

```text
:w Wi-Fi
:b Bluetooth
:v Volume
:c Clipboard
:p Power
```

---

## Phase 3

Add optional providers:

```text
files
windows
calculator
docker
git
ssh
commands
```

---

# 22. Important Development Rule

Do not build everything at once.

The first usable version should only do:

```text
Bar
+
SUPER + SPACE
+
application search
```

Make that extremely fast first.

Then add providers one by one.

---

# 23. Codex Instructions

When implementing this project:

1. Prefer simple QML.
2. Avoid unnecessary dependencies.
3. Keep services separate from UI.
4. Do not put shell commands directly inside visual components unless unavoidable.
5. Do not create multiple popup windows for Wi-Fi, Bluetooth, volume, clipboard, etc.
6. Reuse the launcher for all actions.
7. Optimize startup and launcher-open latency.
8. Keep code readable and modular.
9. Implement features incrementally.
10. Before adding a new abstraction, verify that it is actually needed.
11. Do not modify unrelated files.
12. Follow existing project conventions when present.
13. Prefer native Quickshell APIs when available.
14. Prefer Hyprland IPC/events over polling.
15. Keep the launcher hidden instead of destroying it after close.

---

# 24. Final Product

The final desktop interaction should feel like:

```text
BAR
────────────────────────────────────────
1  2  3             22:17        WiFi BT 73% VOL
```

Press:

```text
SUPER + SPACE
```

Then:

```text
fire
```

Launch Firefox.

Or:

```text
:w
```

Manage Wi-Fi.

Or:

```text
:c hello
```

Search clipboard.

Or:

```text
:p
```

Power actions.

One bar.

One launcher.

One consistent UI.

Fast.
