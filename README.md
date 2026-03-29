# MIDI to Keyboard

`MIDI to Keyboard` is a macOS app that converts MIDI note input into keyboard key presses.

It was built for games and apps that support only standard keyboard input, but are much easier to play with a real MIDI keyboard. A typical use case is virtual piano gameplay in Roblox or similar music experiences.

## What The App Does

- Reads note events from a connected MIDI device.
- Maps MIDI notes to keyboard characters.
- Sends keyboard input to a selected target application.
- Can optionally block all input unless the selected app is frontmost.

## Main Features

- MIDI input device selection.
- Editable note-to-key mapping.
- Built-in Roblox preset.
- Accessibility permission onboarding.
- Target app selection from running applications.
- Manual bundle identifier entry for the target app.
- Activity log for connection and input state.

## Installation

1. Download the latest release from GitHub.
2. Move the app to `Applications` if you want.
3. Open it.
4. If macOS warns about an app downloaded from the internet, allow it in System Settings or open it via Finder with `Open`.

## First-Time Setup

1. Launch `MIDI to Keyboard`.
2. In the `Permissions` section, click `Request Access`.
3. Grant `Accessibility` access in macOS.
4. Return to the app and confirm that access is enabled.
5. In `MIDI Input`, choose your MIDI keyboard or interface.
6. In `Target Application`, select the app you want to control.
7. Leave `Send keystrokes only to the selected application` enabled for safer behavior.
8. Leave `Require the selected application to be frontmost` enabled if you want to prevent accidental input to other apps.

## How To Use

1. Start the target application, for example Roblox.
2. Open `MIDI to Keyboard`.
3. Pick your MIDI device.
4. Choose the target application from the running apps list, or click `Use Frontmost App` while the target app is active.
5. Set up the note mapping:
   - Use `Apply Roblox Preset` for the built-in Roblox piano mapping.
   - Or edit the mapping manually in `Keyboard Mapping`.
6. Bring the target app to the front.
7. Play notes on your MIDI keyboard.

## Target Application Settings

The app can work in two modes:

- `Send keystrokes only to the selected application`
  Sends events only to the configured target process instead of broadcasting them globally.

- `Require the selected application to be frontmost`
  Adds another layer of protection and blocks output when a different app is currently active.

If you disable both protections, the app may behave more like a global keyboard injector.

## Troubleshooting

### No keys are being sent

- Make sure Accessibility permission is enabled.
- Make sure the correct MIDI device is selected.
- Make sure the target application is running.
- If frontmost protection is enabled, make sure the target app is the active window.

### The target application does not react

- Some games or apps ignore synthetic keyboard events.
- Try making sure the game window is focused.
- Try selecting the target app again or using `Use Frontmost App`.

### Wrong notes or wrong keys

- Check the note-to-key mapping in `Keyboard Mapping`.
- If you are using Roblox piano controls, try the built-in preset.

## Important Notes

- This project is intended for direct distribution outside the Mac App Store.
- Some games may still handle keyboard input in a way that limits compatibility.
- Use the targeted-app mode unless you explicitly need global behavior.

## For Developers

Open `MIDI to Keyboard.xcodeproj` in Xcode and build the `MIDI to Keyboard` target.
