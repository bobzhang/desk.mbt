# The app

The desk viewer in a window, which can also share this Mac, on [Proton](https://github.com/moonbit-community/proton). It is a module of its own, so that the core does not depend on Proton.

| Directory | Contents |
|---|---|
| `main/` | The window and the command line |
| `host/` | Serves the page to that window alone, runs the session, shares this Mac, keeps the settings |
| `page/` | The page, in MoonBit with Rabbita: forms, video decoding, mouse and keyboard |
| `page/logic/` | The parts of the page that need no browser |
| `link/` | The messages between `host/` and `page/` |
| `drive/` | Uses the real window as a person would and checks the result |

## Running

This needs Homebrew's `libsodium` and `libvpx`, and the runtime of Proton 0.12.0, which `proton_cli setup` installs into `~/.proton`. From the repository root:

```bash
app/run.sh
```

The form asks for the address and public key of a RustDesk server and the ID of the machine. Without a password, the app asks for one later, or someone at the machine can accept. "By address" connects straight to a machine that allows direct IP access, without a server. RustDesk does not encrypt such connections, and the form says so. A connection to the machine the app runs on starts in view only, because with control the pointer would chase its own picture.

Everything but passwords is remembered in `settings.json` in the app's data folder. What sharing keeps is [below](#sharing-this-mac).

In a session, all keys go to the machine. Ctrl+Alt+Shift+Escape moves the keyboard back to the toolbar.

What is copied on one side can be pasted on the other: text, HTML, RTF and images. What the machine copies is put on this computer's clipboard. What is on this computer's clipboard goes to the machine only while the picture has the keyboard, which includes the moment a session starts. Copied files, and what password managers mark as secret, never go. "Share clipboard" in the toolbar turns this off, and "View only" does too. It works on macOS only so far, which may ask whether the app may paste from other apps.

## As an app

```bash
app/bundle.sh
```

This packs `app/packed/Desk.app`, which opens from the Finder, without a terminal and without `~/.proton`. It is for this kind of Mac only (Apple silicon) and takes about 415 MB, nearly all of it Chromium. It keeps its settings in the same place as `app/run.sh`, so use one at a time.

macOS asks for its permissions in the name of Desk: the local network when it first connects straight to a machine or looks for some, and for sharing the two [below](#sharing-this-mac). Nobody has signed the app, so macOS may take each newly packed one for another app and ask again, and other Macs refuse to open it when it was downloaded.

To run the window test with it:

```bash
app/_build/native/debug/build/desk_app/drive/drive.exe "$PWD/app/packed/Desk.app/Contents/MacOS/Desk" "$PWD/app/packed/Desk.app/Contents/Resources/dist" app/_build/window-test
```

## Direct or relayed

While you are connected by ID, the toolbar says "Direct" or "Relayed". It is direct when both computers are in the same network, and when their routers let them through to each other, which not all routers do. Everything else goes through the server's relay, which passes it on but cannot read it. Point at "Relayed" to read why it was not direct. In the same network, macOS has to allow the local network, in System Settings under Privacy & Security. It lists Desk if that is the [packed app](#as-an-app), and otherwise the app that desk was started from: whatever has the terminal in it, unless that is Apple's own Terminal, which needs no permission.

## Machines nearby

"Find machines nearby" in the form asks the local network for three seconds and lists who answers: Macs that share by address with desk, and machines with RustDesk. Picking one fills in the form; nothing connects before you say so. The names are what the machines say themselves, so anyone in the network can claim any name. A machine with RustDesk has to allow "direct IP access" to be reached by address.

Nothing is asked before you press it. The first time, macOS may ask whether the app may find devices in the local network, and without that nothing is found.

## Files

"Files" in the toolbar opens this computer's folders next to the machine's; the picture stays below. Select with the mouse or the keyboard, with Shift and Command as usual, then "Send" or "Receive". Enter opens a folder and Backspace leaves it. A file that is already there is never replaced without asking. A file shows up under its name only once it is complete.

This uses a second connection to the same machine. It logs in with a hash of the password that the session already holds in memory, so nobody has to type it again. If someone accepted the session instead, the panel asks. Hiding the panel lets transfers go on; the connection ends with the last one. If it is lost, the session stays, and "Continue" picks up unfinished files where they stopped.

"New folder", "Rename" (F2) and "Delete…" (Command+Backspace) are above each list. A new name never replaces something that is there.

Before anything is deleted, the panel says what, on which computer, and how many files the folders hold. Return and Escape both leave everything as it is. On this Mac things move to the Trash; on a disk without one, and always on the other machine, they are gone for good, and the question says so. Of a link only the link goes. A folder that got new files between the question and the answer stays, and so does whatever turned into something else. If the connection is lost in the middle, the rest stays and nothing goes on by itself.

## Sharing this Mac

"Share this Mac…" under the form leads to a page with a switch. Sharing is off whenever the app starts, and only that switch turns it on. Unless viewers connect by address, it needs the address and key of a RustDesk server the first time, and offers those of the form. While it is on, the page shows this Mac's ID, a one-time password and who is connected.

- **With the one-time password** a viewer gets in without anybody accepting. It is good for one login, and then a new one shows.
- **Without it** a viewer can ask. A question with its name, ID and address comes up, whatever the window shows, and the window stays in front of others until it is answered. Only the address is not the viewer's own claim. "Accept" works after one second, and no key presses it unless it was chosen with Tab.
- **With a fixed password**, which is optional, someone can connect whenever sharing is on. It needs 8 characters with a capital letter, a small letter and a digit, as in RustDesk. Changing or removing it does not end sessions.

**By address:** with "Let viewers connect by this Mac's address, too", no server is needed, and the fields for it can stay empty. Such connections are not encrypted, so only use this in a network you trust; [host/README.md](../host/README.md#without-a-server) says more. The app never keeps this choice.

Whoever gets in sees the screen, uses the mouse and keyboard, hears what this Mac plays and shares its clipboard. A viewer can also come for files, and the question says so; it can then read and change everything you can. More is in [host/README.md](../host/README.md).

While anyone is connected, a red bar at the top says who and has the button "Stop sharing". The window's title and the icon in the Dock show how many. Turning sharing off, closing the window and quitting all end every session.

macOS has to allow the app two things. The page says which is missing, and only its button "Have macOS ask" makes macOS ask:

- **Screen Recording**, without which sharing does not start.
- **Accessibility**, without which viewers can only watch. If that changes while someone watches, it counts within a second.

Started from a terminal, as `app/run.sh` does, the permissions are those of the terminal. [As an app](#as-an-app), they are its own.

Next to `settings.json`, `share.json` holds the server, the ID and the key that proves it, and `share-password.json` the hash of the fixed password. Only you can read them. Whoever has the first can pose as this Mac, and whoever has the second can log in. This is not the ID of the [program in `host/`](../host/README.md), which has a file of its own.

`app/run.sh --trace-mouse` prints every mouse event that goes to the other machine, and that machine's RustDesk version, to find out where a click gets lost, and why a connection was not direct. It never prints what you type.

`app/run.sh --pattern` shares a moving pattern instead of the screen, and only prints what viewers do. It needs no permission.

## Testing

```bash
moon -C app test page/logic link --target js
```

```bash
moon -C app test host link --target native
```

With the test machine built (see [oracle/README.md](../oracle/README.md)), this opens the window for about 40 seconds and drives it with Chromium's own mouse and keyboard events:

```bash
app/run.sh --test
```

`app/run.sh --test share` only tries sharing this Mac, in about 15 seconds. Both share the pattern, never the screen, and visit it with our own viewer through a server on this Mac. `DESK_DENY="recording control"` makes the app behave as if macOS did not allow these, until asked; it only works with `--pattern`.

The test uses a clipboard of its own, which `--clipboard <name>` selects, and never the user's. It also copies files between temporary folders only: `--files <folder>` shows that folder instead of the user's own, and `--trash <folder>` takes what is deleted there instead of the user's Trash. Use both together.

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

<<<<<<< HEAD
Removing and renaming files. Codecs are VP8, VP9 and AV1, because Proton's Chromium has no decoder for H.264 and H.265.
=======
Sharing this Mac without a server, and with sound, clipboard and files. Codecs are VP8, VP9 and AV1, because Proton's Chromium has no decoder for H.264 and H.265.
>>>>>>> worktree-agent-aa3365e935858eba5
