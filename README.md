# volundr

This is the NixOS configuration for this machine, written as a flake.

If you're here because something broke and you need to fix it, this is the
whole thing:

```bash
cd ~/.config/system
sudo nixos-rebuild switch --flake .#volundr
```

That builds the configuration in `configuration.nix` and switches the running
system to it. To undo:

```bash
sudo nixos-rebuild switch --rollback
```

The `--flake .#volundr` part isn't optional. Without it `nixos-rebuild` ignores
this directory completely and goes looking for a config in `/etc/nixos`, then
fails. You'll see it complain about `nixos-config` not being in the search
path.

## The files

**`flake.nix`** is where it all starts. It names the inputs (nixpkgs, Home
Manager, Zed, Zen Browser), defines a system called `volundr`, and lists the
files that make it up. If you add a new file, wire it in here or from another
module — otherwise nothing will read it.

**`configuration.nix`** is the system itself: bootloader, networking, Plasma,
audio, your user account, fonts, and your login shell. It imports
`hardware-configuration.nix` and `pkgs.nix`.

**`pkgs.nix`** holds every package that gets installed system-wide. It lives
in its own file because it needs Zed and Zen Browser from the flake inputs,
which only works if the file declares `inputs` in its argument list — a
subtle trap that cost an afternoon once.

**`home.nix`** is Home Manager's half: your dotfiles, session variables, and
your nushell config. It's deliberately *not* where packages live. If this file
breaks, anything in `home.packages` vanishes at once — including your shell.
System packages survive that, so a mistake here is annoying instead of fatal.

**`hardware-configuration.nix`** was written by the installer. Don't edit it.
It describes the actual CPU, graphics card and disks.

**`flake.lock`** pins exact versions of every input. Commit it, never edit it.
It's the reason two people running this config get the same system.

## Your shell

Login shell is bash. Nushell is installed for interactive use (`programs.nushell`).
Its config is still managed through `home.nix`, but it is not the login shell:
nushell as login broke Plasma startup after SDDM login.

## More detail

| | |
|---|---|
| [docs/rebuilding.md](docs/rebuilding.md) | Rebuild, dry-run, rollback, updating, formatting |
| [docs/packages.md](docs/packages.md) | Where packages go and why |
| [docs/shell.md](docs/shell.md) | Nushell setup, lockout recovery, why bash aliases didn't work |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Errors you might hit, and what actually fixes them |

The troubleshooting doc is the useful one. Every error that came up while
setting this up is in there, including a couple of fixes that looked right and
weren't.

## Notes on the odd bits

There's a `nixConfig` block in `flake.nix` registering Zed's binary cache.
Nix only reads that from the flake you invoke, never from its inputs, so
without it Zed gets compiled from source — hours instead of seconds.

`configuration.nix` sets `GIT_LFS_SKIP_SMUDGE`. One of Zed's dependencies
stores example audio files in Git LFS, and Nix tries to download them while
evaluating the flake. The files aren't needed to build anything, so skipping
them is safe.

Neither of those is obvious. Both are commented in place, and both are written
up in the troubleshooting doc.