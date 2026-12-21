# battery-charge-limit

Keeps a Dell laptop's battery between two levels while the charger stays
plugged in: charging stops at the upper level and resumes at the lower one.
The Dell embedded controller enforces it, so no daemon needs to poll.

Defaults: stop at **100%**, resume at **95%**.

## Supported hardware

A Dell laptop whose firmware exposes the charge attributes below. On this
machine they live under:

```
/sys/class/firmware-attributes/dell-wmi-sysman/attributes/
  PrimaryBattChargeCfg   Adaptive;Standard;Express;PrimAcUse;Custom
  CustomChargeStart      integer, 50..95
  CustomChargeStop       integer, 55..100
```

If that directory does not exist, the script exits with an error and this
program cannot control charging on your machine.

## Install

### NixOS (this machine)

NixOS manages `/etc/systemd/system` declaratively, so use the NixOS module.

1. Keep this directory somewhere stable, for example `~/battery-charge-limit`.
2. Add the module to `configuration.nix`:

   ```nix
   imports = [
     /home/maikel/battery-charge-limit/nixos-module.nix
   ];
   ```

   (If you copy the directory into `/etc/nixos`, use a relative path such as
   `./battery-charge-limit/nixos-module.nix`.)

3. Rebuild:

   ```sh
   sudo nixos-rebuild switch
   ```

The module installs the `battery-charge-limit` command and a oneshot systemd
service that applies the 95/100 thresholds at boot.

If you previously ran `install.sh` on NixOS, it may have left an unmanaged copy
at `/usr/local/bin/battery-charge-limit`. Remove it after switching:

```sh
sudo rm -f /usr/local/bin/battery-charge-limit
```

### Other Linux distributions

```sh
./install.sh
```

The installer copies the script to `/usr/local/bin`, installs the systemd unit
to `/etc/systemd/system`, enables it and runs it once.

## Usage

```sh
sudo battery-charge-limit status          # current mode, thresholds, battery state
sudo battery-charge-limit apply           # use the defaults: resume 95, stop 100
sudo battery-charge-limit apply 75 80     # resume 75, stop 80
sudo battery-charge-limit reset           # restore the BIOS default mode (Adaptive)
```

The first number is where charging **resumes**, the second is where it
**stops**. They must satisfy `START < STOP`, with START at most 95 and STOP at
most 100. `status` needs root only to read the firmware values; battery level
and charging state are readable by anyone.

The firmware setting persists across reboots and power loss. The systemd unit
only re-applies it at boot, for example after a BIOS update or settings reset.

## How it works

The script sets `PrimaryBattChargeCfg=Custom`, then `CustomChargeStop` and
`CustomChargeStart`. Dell makes the two thresholds read-only unless the mode is
already `Custom`, so the order matters; the script handles that, verifies the
values by reading them back, and restores the previous settings if a write
fails.

## Uninstall

Revert the firmware setting first, while the command still exists:

```sh
sudo battery-charge-limit reset
```

### NixOS

Remove the `imports` entry from `configuration.nix`, then:

```sh
sudo nixos-rebuild switch
sudo rm -f /usr/local/bin/battery-charge-limit   # only if install.sh left one
```

### Other Linux distributions

```sh
sudo systemctl disable --now battery-charge-limit.service
sudo rm /etc/systemd/system/battery-charge-limit.service
sudo rm /usr/local/bin/battery-charge-limit
sudo systemctl daemon-reload
```

Uninstalling the service does not change the firmware setting; `reset` does.

## Files

- `battery-charge-limit` - the script (`apply`, `status`, `reset`)
- `nixos-module.nix` - NixOS module for this machine
- `battery-charge-limit.service` - oneshot unit for non-NixOS systems
- `install.sh` - generic installer; points NixOS users to the module
- `README.md` - this file

## Troubleshooting

- **`Read-only file system` when installing** - you are on NixOS. Use the
  NixOS module instead of `install.sh`.
- **`Permission denied` reading `current_value`** - run the command with
  `sudo`; the firmware values are root-only.
- **No firmware attributes found** - the laptop does not expose Dell charge
  control; the program cannot help there.
- **Write fails with a password error** - a BIOS admin password is set. The
  firmware interface then requires authentication before changing settings.
- **Battery still reaches 100%** - that is expected: 100 is the stop level.
  Charging resumes at 95. For less wear, use a lower pair such as `75 80`.
