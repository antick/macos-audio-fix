# macos-audio-fix

`fixaudio` un-sticks macOS monitor audio (DisplayPort/HDMI) when it hangs and
takes video playback down with it.

## The problem

After a macOS update, sleep, or replugging a monitor:

- Videos will not play in any browser (YouTube, Netflix, X). They sit on the
  first frame or spin forever.
- System sounds do not play.
- Your sound output is a monitor connected over DisplayPort, HDMI or
  Thunderbolt.
- Switching the output to the built-in speakers makes everything work again.

The monitor's audio stream is stuck: macOS reports that it started, but it
never runs. Browsers sync video to the audio clock, so video stalls too.
Restarting `coreaudiod` does not clear it.

## Install

You need the Xcode Command Line Tools for the Swift compiler. If `swift --version`
fails, run `xcode-select --install` first.

```sh
git clone https://github.com/antick/macos-audio-fix.git
cd macos-audio-fix
./scripts/install.sh
```

This builds the tool and copies it to `~/.local/bin/fixaudio`. If that folder
is not on your `PATH`, the installer prints the line to add to `~/.zshrc`.

To also get a double-clickable shortcut on the Desktop:

```sh
./scripts/install.sh --shortcut
```

## Use

```sh
fixaudio
```

Or double-click **Fix Monitor Audio** on the Desktop. Then reload the video tab.

Expected output:

```
DELL U4025QW: reset
LG HDR 4K: reset
LG ULTRAWIDE: reset
Done. Reload the video tab.
```

It takes about a second per monitor and needs no password.

## What it does

For every audio output that is a DisplayPort or HDMI device, it switches the
audio format to another supported value and then back to the original. That
makes macOS rebuild the audio stream to the monitor.

It does not change your selected output device, and each monitor ends on the
same format it started with. Built-in speakers, Bluetooth and USB devices are
not touched. Audio playing through a monitor cuts out briefly while it is reset.

## Check that this is your problem

Play a system sound with a monitor selected as the output:

```sh
afplay /System/Library/Sounds/Tink.aiff
```

If it hangs instead of finishing in about a second, check the log:

```sh
/usr/bin/log show --last 2m --predicate 'process == "coreaudiod"' | grep "IO thread failed to start"
```

Lines like `StartIOThread: the IO thread failed to start` confirm it.

## Fix it by hand

1. Open **Audio MIDI Setup**.
2. Select the monitor in the list on the left.
3. Change **Format** to any other value, then change it back.

## Update or uninstall

Update: `git pull`, then run `./scripts/install.sh` again.

Uninstall:

```sh
rm ~/.local/bin/fixaudio
rm -f ~/Desktop/"Fix Monitor Audio.command"
```

## Tested on

macOS 27.2.1 on an M1 Max MacBook Pro, with a Dell U4025QW (Thunderbolt) and an
LG Ultrawide (HDMI). Other Macs, monitors and macOS versions are untested.

## License

MIT
