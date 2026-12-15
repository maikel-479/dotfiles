# Shell

## Bash is the login shell, nushell is interactive

`configuration.nix` sets:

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

## SSH agent and passphrase reuse

`configuration.nix` sets `programs.ssh.startAgent = true`. On current
nixpkgs this is a systemd user service: the agent runs for the whole
session and listens on `$XDG_RUNTIME_DIR/ssh-agent.socket`.

The socket alone is not enough. The variable `SSH_AUTH_SOCK` is what
`ssh`, `git` and `ssh-add` read, and shells started outside the
graphical session do not inherit it. `config/global/bashrc` therefore
exports it when it is unset and the socket exists:

```bash
if [ -z "$SSH_AUTH_SOCK" ] && [ -S "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/ssh-agent.socket" ]; then
  export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/ssh-agent.socket"
fi
```

Add a key once per boot, then git pushes do not ask for the passphrase
again:

```bash
ssh-add ~/.ssh/id_mldsa44_ed25519
```

The key is only cached while the agent lives (until logout or reboot).

## Nix manages the nushell configuration

`~/.config/nushell/config.nu` comes from `home.nix`:

```nix
xdg.configFile = {
  "nushell/config.nu".source = ./config/nushell/config.nu;
  "nushell/env.nu".source = ./config/nushell/env.nu;
};
```

With a syntax error in this file, nushell does not start. Under Nix
management, `nix flake check` finds the error before activation, and
`nixos-rebuild switch --rollback` restores a version that works.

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

`config/starship.toml` is managed from `home.nix` like the other shell
dotfiles. It is comment-free; the key intent is:

- `command_timeout = 500` — modules must resolve quickly or they are
  skipped. Starship is installed with `cargo install` for the timeout
  fix, which is not in nixpkgs (see `docs/system/apps.md`).
- `palette = "aion"` maps six names (`cosmic`, `amber`, `gold`, `teal`,
  `violet`, `dim`) to ANSI colors so the prompt follows the terminal
  theme; replace them with hex values only to pin exact colors.
- Glyph values such as `nf-cod-terminal_bash` and `nf-linux-nixos`
  require a Nerd Font (installed system-wide — see
  `docs/system/desktop.md`); plain fonts render them as tofu boxes.
- `nix_shell` uses `heuristic = false` because `/nix/store` is always in
  `PATH` on NixOS, which would make the heuristic fire in every shell.
  It reads `IN_NIX_SHELL`, so ad-hoc `nix shell nixpkgs#x` is not shown.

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

That line belongs in `config/global/bashrc`.
`home.nix` manages `~/.bashrc` from that file (`home.file.".bashrc"`).
The file then cannot differ from your configuration.
