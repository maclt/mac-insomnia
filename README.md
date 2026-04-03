# mac-insomnia

A lightweight CLI tool to keep your Mac awake, even when MDM policies (e.g. Intune) enforce idle sleep.

## How it works

Two-pronged approach to defeat sleep:

| Layer | Mechanism |
|-------|-----------|
| `caffeinate -dims` | IOKit power assertions preventing system, display, disk, and idle sleep |
| Mouse jiggle | Moves the cursor 1px and back every 60 seconds, simulating real user activity |

`caffeinate` alone may not be enough when IT policies detect idle time based on user input rather than system sleep state. The mouse jiggle ensures the system sees continuous user activity.

## Requirements

- macOS
- Xcode Command Line Tools (`xcode-select --install`)

## Build & Install

```sh
make build     # compile the binary
make install   # install to ~/.local/bin (override with PREFIX=/your/path)
```

## Usage

```sh
awake start    # start keeping the Mac awake
awake status   # check if running
awake stop     # stop
```

## Uninstall

```sh
awake stop
make uninstall
make clean
```

## Permissions

On first run, macOS may prompt for **Accessibility** permission (System Settings > Privacy & Security > Accessibility) for the mouse jiggle. If denied, `caffeinate` still provides sleep prevention -- the mouse jiggle is an additional layer for idle detection policies.
