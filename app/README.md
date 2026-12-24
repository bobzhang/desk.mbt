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

What is copied on one side can be pasted on the other: text, HTML, RTF and images. What the machine copies is put on this computer's clipboard. What is on this computer's clipboard goes to the machine only while the picture has the keyboard, which includes the moment a session starts. Copied files, and what password managers mark as secret, never go. "Share clipboard" in the toolbar turns this off, and "View only" does too. It works on macOS only so far, which may ask whether the app may paste from other apps.

## Files

"Files" in the toolbar opens this computer's folders next to the machine's; the picture stays below. Select with the mouse or the keyboard, with Shift and Command as usual, then "Send" or "Receive". Enter opens a folder and Backspace leaves it. A file that is already there is never replaced without asking. A file shows up under its name only once it is complete.

This uses a second connection to the same machine. It logs in with a hash of the password that the session already holds in memory, so nobody has to type it again. If someone accepted the session instead, the panel asks. Hiding the panel lets transfers go on; the connection ends with the last one. If it is lost, the session stays, and "Continue" picks up unfinished files where they stopped. Nothing can be removed or renamed from here yet.

## Testing

```bash
moon -C app test page/logic link --target js
```

```bash
moon -C app test host link --target native
```

With the test machine built (see [oracle/README.md](../oracle/README.md)), this opens the window for about 30 seconds and drives it with Chromium's own mouse and keyboard events:

```bash
app/run.sh --test
```

The test uses a clipboard of its own, which `--clipboard <name>` selects, and never the user's. It also copies files between temporary folders only: `--files <folder>` shows that folder instead of the user's own.

## Testing control on a second machine

This needs a person: real keys and a real trackpad, and a machine that is not the one the app runs on. Any computer with RustDesk 1.5.5 on the same trusted network will do.

On that machine, switch on **Enable direct IP access** under Settings → Security. On a Mac, RustDesk also needs Screen Recording and Accessibility. Open an empty text document. The connection is not encrypted, so type nothing secret into it. Then connect by address from the app and go through this list:

| Try | Expect |
|---|---|
| Click the four corners of the screen, then small buttons | The pointer lands exactly there |
| Drag a window, select text, double-click, right-click | As if done there; nothing stays held |
| Scroll with a wheel and with a trackpad, both ways | The direction and speed feel right |
| Side buttons of the mouse, if it has them | Back and forward |
| Type `The quick brown fox, 0123456789 !@#$%^&*()` | The same text, given the same keyboard layout on both |
| Hold a letter, then an arrow key | It repeats and stops on release |
| Copy, paste, undo and select all with that system's own keys | They work there, not here |
| Caps Lock on and off | The case is right both times |
| Hold Shift, switch to another app here, come back and type | Lower case: Shift was let go |
| A second display, if there is one | Clicks land on the display shown |
| Lock, and Ctrl+Alt+Del on Windows | The screen locks; the security screen opens |
| Files: a large folder each way, and pull the network cable in the middle | "Continue" completes it; the files are the same |
| Copy text and a picture on each side and paste it on the other | The same content; macOS may first ask whether this app may paste |
| Copy a password in a password manager here, then paste there | It does not arrive |
| Play a video with sound there | The sound is clean and fits the picture; "Sound" turns it off |
| Switch Wi-Fi off here for 20 seconds, then on | The picture comes back by itself, by ID without a password |
| Put this computer to sleep for a minute | The same |
| View only | Nothing gets through until it is off again |
| Turn off the keyboard and mouse permission there | The toolbar says "View only" and nothing gets through |
| Leave it connected for 30 minutes | Still smooth, still in control |

macOS keeps some shortcuts to itself, such as Cmd+Tab and Cmd+Space; those are not expected to arrive. Ctrl+Alt+Shift+Escape moves the keyboard back to the toolbar at any time. Switch direct IP access off again at the end.

## When the connection is lost

The app connects again by itself, after 1, 2, 4 seconds and so on up to 30, for five minutes. The last picture stays meanwhile, dimmed, with the buttons "Try now" and "Stop". Then everything is as before: the display, the quality, view only, sound and clipboard. The files panel closes; open it again to press "Continue" for what was interrupted. Nothing typed while the connection is known to be lost is sent, and keys and buttons that were down are lifted.

- A goodbye from the machine, a refused login or a machine that cannot prove who it is ends the session instead. So does a first connection that never worked.
- A machine is given up when nothing at all has come from it for 15 seconds. RustDesk sends something every second, even while its screen is still. After this computer wakes up, five seconds are enough.
- The password is not needed again, unless it changed or someone had accepted the connection. The app keeps only a hash of it, in memory, until the session ends, and reconnects with it only to a machine with the same identity.
- By address, the password is needed after each lost connection: such a machine cannot prove who it is, and after a change of network somebody else could answer. If something lets us in without one, the session starts in view only.

## Sound

The machine's sound waits about 60 ms before it plays, so that packets may come unevenly. With what the system adds, it reaches the speakers about 80 ms after it is decoded. That delay adapts: it grows when the network needs more, and shrinks by playing one percent faster when sound piles up. The button "Sound" turns it off, and then the machine stops sending. For the machine the app runs on, sound starts off, because it would echo. After reloading the page, Chromium keeps it silent until the first click or key.

`app/run.sh --test` checks the sound without making a noise: it starts the app with `DESK_MUTE=1`, which mutes the window but not what the page measures.

## Not there yet

Removing and renaming files. Codecs are VP8, VP9 and AV1, because Proton's Chromium has no decoder for H.264 and H.265.
