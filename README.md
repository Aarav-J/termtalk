# e ultra

`e` lets you use the Linux terminal in plain English. Type what you want, and `e` shows the command it will run with a one-line explanation. It asks first before anything that installs, deletes, closes programs or restarts.

It's meant for people who are new to the terminal, and for anyone who forgets the flags for `find`.

## Install

```sh
git clone https://github.com/kalshux/e-ultra-.git
cd e-ultra-
./install.sh            # just you, ~/.local/bin/e
sudo ./install.sh       # everyone, /usr/local/bin/e
```

If `e` isn't found after a user install, add `~/.local/bin` to your `PATH` and open a new terminal.

## Usage

```
$ e what's eating my ram
   → ps aux --sort=-%mem | awk 'NR==1 || (NR>1 && NR<=11)'
     Lists the programs using the most memory.

$ e find pdfs bigger than 5mb in downloads
   → find /home/sam/Downloads -type f \( -name "*.pdf" \) -size +5M -not -path '*/.*' 2>/dev/null | head -200
     Searches ~/Downloads for matching files (hidden files skipped).

$ e install vlc and gimp
   → sudo apt-get install -y vlc gimp
     Downloads and installs vlc gimp.
   Run it? [y/N]

$ e close firefox
   → pkill -x firefox
     Closes every running firefox, the same as clicking its X.
   Run it? [y/N]

$ e delete log files older than 30 days in downloads
  3 file(s) match:
    /home/sam/Downloads/old.log
    ...
```

Some other things it understands:

```
e how much space do i have      e am i online
e battery                       e restart wifi
e about this computer           e update everything
e is git installed              e shut down in 30 minutes
e extract backup.tar.gz         e open report.pdf
e move notes.txt to documents   e remove vlc
```

Run `e` on its own for a menu, or `e help` for more examples. Add `-n` to see the command without running it (`e -n restart bluetooth`). `e --history` lists what you ran before.

When `gio` or `trash-put` is installed, deleting a single file or folder moves it to the trash. `e` refuses to delete `/`, your home folder or system directories.

## Uninstall

```sh
./uninstall.sh          # user install
sudo ./uninstall.sh     # system install
```

This removes the `e` command and its files. It asks before deleting the cache in `~/.cache/e-ultra`. It won't touch an `e` that some other program installed.

## Compatibility

`e` needs bash 4 or newer. It detects the package manager (apt, pacman, dnf, zypper, xbps, apk, nix or Termux `pkg`) and the init system (systemd, OpenRC, runit or SysV). The test suite passes on Ubuntu 24.04, Debian 12, Arch, Fedora 41 and openSUSE Tumbleweed. Alpine and Void should work but haven't been tested.

When you run it as root, it leaves out `sudo`. If `sudo` is missing and `doas` is installed, it uses `doas`. Menus use `dialog` or `whiptail` when available, and plain text otherwise.

To add your own phrases, point `E_HOOK` at a script (see `hooks.example.sh`). `E_PKG_MGR`, `E_SVC_MGR` and `E_OPEN_CMD` override detection.

## Tests

```sh
tests/run.sh
```

The tests use `e -n`, so they never run anything.

## License

MIT. Written by kalshux.
