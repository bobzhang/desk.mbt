# Sharing a Mac

`host/main` lets others see and control this Mac, through a RustDesk server or by its address. It has shared a real screen, mouse and keyboard with our own viewer on the same Mac. Sound, the clipboard and files work in tests only. It has not been tried with the RustDesk app, over a network, or on a Retina or second display.

It needs an Apple silicon Mac, MoonBit and Homebrew's `libvpx`. From the repository root:

```bash
moon run --release host/main -- --ask --server <address> --key <the server's public key>
```

It shows this Mac's ID and a password that is good for one login, after which it shows the next one. Without the password, a viewer can ask to be let in. While it runs, type:

- `yes <n>` to let viewer n in,
- `no <n>` to turn viewer n away or to end its session,
- `password <text>` to also let in whoever knows this password, now and in later runs. It needs 8 characters with a capital letter, a small letter and a digit, as in RustDesk. `password off` removes it. The terminal shows what you type.
- `quit` to stop sharing.

The server, its key and the ID are kept in `~/Library/Application Support/desk/host.json`, which only you can read, so later runs need no options. Whoever has that file can pose as this Mac. `host-password.json` next to it holds the hash of the fixed password, and whoever has that can log in.

A viewer connects straight to this Mac if it can, encrypted like all others: in the same network, or through the routers on both sides. When the server says that one is coming, a port opens for it for some seconds, and only someone who goes through the handshake and logs in gets further. macOS's firewall may ask about that. A viewer that cannot get through takes the relay.

## Without a server

With `--direct`, viewers can also connect to this Mac's address, as with RustDesk's "direct IP access". No server is needed then:

```bash
moon run --release host/main -- --ask --direct
```

It shows the address to type into RustDesk or our viewer, and uses port 21118 unless `--port` names another. If the server and key are known, both ways work at once.

While it runs, this Mac also answers viewers that look for machines in the network, ours and RustDesk's, with its name and address, so nobody has to type them. Only one program can do that: where the RustDesk app runs, that one answers instead. macOS may ask whether the program may find devices in the local network; without that, others may not find this Mac.

**These connections are not encrypted**, because RustDesk's viewers do not encrypt them. Others in the same network could read and change everything, what is typed included. The password itself is not sent, but a weak one could be guessed from what is. So this is off unless you ask for it each time, and it belongs only in a network you trust. Do not forward the port from the Internet.

To encrypt it, let only this Mac connect and come through SSH, which "Remote Login" allows:

```bash
moon run --release host/main -- --ask --direct --only-here
```

On the other computer, start `ssh -N -L 21118:127.0.0.1:21118 <user>@<this Mac>` and connect to `127.0.0.1`.

## Permissions

macOS must allow the program that runs this, such as Terminal, two things under System Settings, Privacy & Security:

- **Screen Recording**, without which it does not start.
- **Accessibility**, without which viewers can only watch.

With `--ask` macOS asks about those that are missing. After allowing Screen Recording, start the program again. Accessibility counts within a second, also when it is taken away while someone watches: viewers can then only watch.

A terminal that is allowed this passes it on to everything that runs in it. To allow the host alone, pack it as an app with `host/bundle.sh` and start that:

```bash
open -n --stdout ~/Library/desk-host.txt "host/dist/Desk Host.app" --args --ask --server <address> --key <the server's public key>
```

The ID and password are then in that file, and there is nowhere to type `yes` or `quit`: end it in Activity Monitor. After each change to the program macOS wants it allowed again.

Once it is packed and allowed, `host/share.sh --server <address> --key <key>` runs it from a terminal: it shows the ID and password, takes `yes 1`, `no 1` and `quit`, and stops after half an hour. `SHARE_MINUTES=10` in front of it changes that.

## The clipboard

What is copied on this Mac while someone is connected goes to every viewer that wants it, and what a viewer copies arrives here: text, HTML, RTF and images, but not files. Viewers on Windows get images as plain pixels, too, because most programs there cannot paste a PNG. What was copied before they came stays here, as does what a password manager marks as private.

## Sound and files

Viewers hear what this Mac plays, but not a microphone. macOS counts this as recording the screen.

A viewer can also log in to copy files, as RustDesk's "Transfer file" does. It then reaches everything this user can, reads and changes it, as in RustDesk. macOS may ask whether the program may open Desktop, Documents or Downloads. Without the permission for Accessibility, viewers can only watch, and get no files either.

## Without sharing anything

`--pattern` shows viewers a moving pattern and only prints what they do. It needs no permission.

## Not there yet

Copying files through the clipboard, and switching resolutions. [The app](../app/README.md#sharing-this-mac) has a window that asks about viewers; this program asks in the terminal. With several displays, each is sent in points, not in all the pixels of a Retina display. When everything on the screen moves at once, the picture gets soft to keep moving, and sharpens again within a second or two after it stops.
