# Shell

> This page was written for the NixOS `main` branch. Its first section
> (`environment.shells`, SDDM, `sudo chsh`) describes that system; on
> this branch the login shell is whatever the distro sets and Home
> Manager only manages `~/.bashrc`. Everything about the nushell
> configuration applies unchanged on both branches.

## Bash is the login shell, nushell is interactive

`configuration.nix` (NixOS `main` branch) sets:

```nix
users.users.maikel.shell = pkgs.bash;
programs.nushell.enable = true;
environment.shells = with pkgs; [ nushell bash ];
```

Nushell was the login shell for a short time. Plasma did not start
after SDDM login. The login shell is bash again. Non-POSIX login
shells also break `ssh host command` and tools that expect `sh`.

`environment.shells` is the list that tools consult for a shell
(editor integrations, git hooks, some build scripts).

## Nix manages the nushell configuration

`~/.config/nushell/config.nu` comes from `home/home.nix`:

```nix
xdg.configFile = {
  "nushell/config.nu".source = ../config/nushell/config.nu;
  "nushell/env.nu".source = ../config/nushell/env.nu;
};
```

With a syntax error in this file, nushell does not start. Under Nix
management, `nix flake check` finds the error before activation, and
`nix run home-manager -- switch --flake .#maikel --rollback` restores a
version that works.

Never change `config.nu` directly. It is a link into `/nix/store`.
The next activation discards direct changes. Change `config/nushell/`
instead.

## Recovery without a working shell

If no shell works at a TTY (`Ctrl+Alt+F2`):

```bash
sudo chsh -s /run/current-system/sw/bin/bash maikel
```

Log out and log in again, or reopen the terminal.

## Starship prompt

`config/starship.toml` comes from `home/home.nix` via `xdg.configFile`,
next to the shell dotfiles. It is comment-free; the key intent is:

- `command_timeout = 500` and `command_budget = 2000` bound each module
  and the whole prompt, so a slow module is skipped instead of stalling
  the shell.
- The format is `directory`, `git_branch`, `git_status`, `nix_shell`, a
  line break, then `character`.
- `directory.truncation_length = 3`. `nix_shell` shows the package count
  and nesting level (`L$level`), with package names linked to their store
  paths and at most three packages (`packages_limit = 3`).
- The `nix_shell` symbol is a Nerd Font glyph (`\uf313`). It needs a
  Nerd Font; `home/modules/stylix.nix` installs `nerd-fonts.lilex` and
  `nerd-fonts.geist-mono` in `home.packages` because
  `stylix.fonts.packages` is read-only.

The prompt is initialized in `config/bash/bashrc` (`starship init bash`,
guarded) and in nushell from the vendor autoload (`starship.nu`, see
`docs/system/apps.md`).

## Bash aliases do not work in terminals

A deleted `shell.nix` file set:

```nix
programs.bash.shellAliases = { ll = "ls -l"; ".." = "cd ../"; };
```

The option was valid. The aliases merged correctly with the NixOS
defaults (`l`, `ls`). No terminal window showed them.

NixOS writes these aliases to **`/etc/bashrc`**, not to
`/etc/profile.d`:

```
login shell (ssh, Ctrl+Alt+F2)
  → /etc/profile → ". /etc/bashrc"      ✓ aliases load

terminal from Plasma (kitty, konsole)
  → ~/.bashrc                            ✗ /etc/bashrc never loads
```

`/etc/profile` is read by login shells only. A terminal emulator
starts a non-login interactive shell. That shell reads `~/.bashrc`.
`~/.bashrc` does not read `/etc/bashrc`. The aliases thus never load.

This has two consequences:

- NixOS bash aliases work over `ssh` or on a raw TTY only.
- Nushell ignores `/etc/bashrc` completely. The aliases could never
  apply there.

That file is deleted. Define nushell aliases in
`config/nushell/config.nu` instead.

To use bash aliases in terminals, `~/.bashrc` needs this line:

```bash
[ -f /etc/bashrc ] && . /etc/bashrc
```

That line belongs in `config/bash/bashrc`.
`home/home.nix` manages `~/.bashrc` from that file (`home.file.".bashrc"`).
The file then cannot differ from your configuration.
