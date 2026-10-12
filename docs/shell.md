# Shell

## bash is the login shell, nushell is interactive

`configuration.nix` sets:

```nix
users.users.maikel.shell = pkgs.bash;
programs.nushell.enable = true;
environment.shells = with pkgs; [ nushell bash ];
```

Nushell was the login shell briefly and broke Plasma session startup after
SDDM login, so it was reverted. Non-POSIX login shells also break
`ssh host command` and tooling that assumes sh.

`environment.shells` is what tools consult when they need to find a shell
(editor integrations, git hooks, some build scripts).

## Its config is managed by Nix

`~/.config/nushell/config.nu` is defined in `home.nix` via:

```nix
xdg.configFile."nushell/config.nu".text = ''
  ...
'';
```

This is the important part. If you hand-managed that file and it developed a
syntax error, nushell would refuse to start — and because it is your **login**
shell, you would have no shell at all.

Managed through Nix, `nix flake check` catches the error before activation, and
`nixos-rebuild switch --rollback` restores a known-good version.

Never edit `config.nu` directly. It is a symlink into `/nix/store`; edits are
silently discarded on the next activation. Edit `home.nix` instead.

## Lockout recovery

If you ever end up at a TTY with no working shell (`Ctrl+Alt+F2`):

```bash
sudo chsh -s /run/current-system/sw/bin/bash maikel
```

Then log out and back in, or reopen your terminal.

## Bash aliases do not work in terminals

A previous `shell.nix` set:

```nix
programs.bash.shellAliases = { ll = "ls -l"; ".." = "cd ../"; };
```

The option is valid and the aliases merged correctly with NixOS's defaults
(`l`, `ls`). But they never appeared in a terminal window.

The reason is where NixOS puts them — **`/etc/bashrc`**, not
`/etc/profile.d`:

```
login shell (ssh, Ctrl+Alt+F2)
  → /etc/profile → ". /etc/bashrc"      ✓ aliases load

terminal from Plasma (kitty, konsole)
  → ~/.bashrc                            ✗ /etc/bashrc never sourced
```

`/etc/profile` is read only by login shells. A terminal emulator starts a
non-login interactive shell, which reads `~/.bashrc`. Since `~/.bashrc` does
not source `/etc/bashrc`, the aliases are never loaded.

Two consequences:

- NixOS bash aliases only work over `ssh` or on a raw TTY.
- nushell ignores `/etc/bashrc` entirely, so they could never apply there.

That file was deleted. Use nushell aliases in `home.nix` instead.

If you want bash aliases to work in terminals, the `~/.bashrc` needs:

```bash
[ -f /etc/bashrc ] && . /etc/bashrc
```

Better to manage that `~/.bashrc` through Home Manager too, so it cannot drift
from your config.