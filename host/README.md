# Sharing a Mac

`host/main` lets others see and control this Mac through a RustDesk server. **It has not shared a real screen yet**; it has been tested with a generated picture.

It needs an Apple silicon Mac, MoonBit and Homebrew's `libvpx`. From the repository root:

```bash
moon run --release host/main -- --ask --server <address> --key <the server's public key>
```

It shows this Mac's ID and a password that is good for one login, after which it shows the next one. Without the password, a viewer can ask to be let in. While it runs, type:

- `yes <n>` to let viewer n in,
- `no <n>` to turn viewer n away or to end its session,
- `quit` to stop sharing.

The server, its key and the ID are kept in `~/Library/Application Support/desk/host.json`, which only you can read, so later runs need no options. Whoever has that file can pose as this Mac.

## Permissions

macOS must allow the program that runs this, such as Terminal, two things under System Settings, Privacy & Security:

- **Screen Recording**, without which it does not start.
- **Accessibility**, without which viewers can only watch.

With `--ask` macOS asks about those that are missing. Start the program again after allowing them.

## Without sharing anything

`--pattern` shows viewers a moving pattern and only prints what they do. It needs no permission.

## Not there yet

Sound, the clipboard, files, a fixed password, a window for approval, connecting without a server, and switching resolutions. With several displays, each is sent in points, not in all the pixels of a Retina display. When everything on the screen moves at once, video slows to a few frames a second, because the encoder keeps to RustDesk's bitrates.
