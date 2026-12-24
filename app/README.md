# The app

The desk viewer in a window, on [Proton](https://github.com/moonbit-community/proton). It is a module of its own, so that the core does not depend on Proton.

| Directory | Contents |
|---|---|
| `main/` | The window and the command line |
| `host/` | Serves the page to that window alone, runs the session, keeps the settings |
| `page/` | The page, in MoonBit with Rabbita: forms, video decoding, mouse and keyboard |
| `page/logic/` | The parts of the page that need no browser |
| `link/` | The messages between `host/` and `page/` |
| `drive/` | Uses the real window as a person would and checks the result |

## Running

This needs Homebrew's `libsodium` and the runtime of Proton 0.12.0, which `proton_cli setup` installs into `~/.proton`. From the repository root:

```bash
app/run.sh
```

The form asks for the address and public key of a RustDesk server and the ID of the machine. Without a password, the app asks for one later, or someone at the machine can accept. "By address" connects straight to a machine that allows direct IP access, without a server. RustDesk does not encrypt such connections, and the form says so. A connection to the machine the app runs on starts in view only, because with control the pointer would chase its own picture.

Everything but passwords is remembered in `settings.json` in the app's data folder.

In a session, all keys go to the machine. Ctrl+Alt+Shift+Escape moves the keyboard back to the toolbar.

## Testing

```bash
moon -C app test page/logic link --target js
```

```bash
moon -C app test host link --target native
```

With the test machine built (see [oracle/README.md](../oracle/README.md)), this opens the window for about 20 seconds and drives it with Chromium's own mouse and keyboard events:

```bash
app/run.sh --test
```

## Not there yet

Clipboard, sound, file transfer and reconnecting after a drop. Codecs are VP8, VP9 and AV1, because Proton's Chromium has no decoder for H.264 and H.265.
