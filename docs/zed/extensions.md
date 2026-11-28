# Zed extensions

Extensions are not part of the Nix store. Zed installs them into its own data
directory, so no module here manages them and no rebuild touches them.

Two things live on disk:

- `~/.local/share/zed/extensions/` — installed extensions, the work dir, and
  `build/wasi-sdk/`.
- `~/.config/zed/settings.json` — where `lsp` entries that pass arguments to
  a language server live, keyed by server id; this system pins
  `rust-analyzer` and `canc` and configures `nil` there.

## Installing

`zed: install dev extension` then pick a directory containing
`extension.toml`. Zed compiles the extension in place and rewrites
`extension.wasm` on every run, so re-running the command after a pull is
enough to pick up changes.

Extensions in the gallery install from `zed: install extension`. An extension
that is only in a Git repository is not installable that way — Zed reads the
gallery registry, not arbitrary remotes.

## Grammar builds fail: `libtinfo.so.6`

```
Failed to install dev extension: compiling grammar 'qmljs'
failed to compile qmljs parser with clang:
  ~/.local/share/zed/extensions/build/wasi-sdk/bin/clang:
  error while loading shared libraries: libtinfo.so.6: cannot open shared
  object file: No such file or directory
```

Zed downloads a WASI SDK into
`~/.local/share/zed/extensions/build/wasi-sdk` on first use and builds
tree-sitter grammars with its bundled `clang`. That `clang` is an upstream
binary, not a Nix-patched one, so the dynamic loader cannot find
`libstdc++.so.6` or `libtinfo.so.6`. Zed itself is fine — it is a Nix package
with a correct RPATH. This hits any extension that ships a grammar.

**Scope.** This is a NixOS-wide Zed problem, not a `quickshell-qml` one. The
extension README carries the same fix for other NixOS users, and that is the
public copy. The copy here is this system's working notes; keep the symptom
and the diagnosis in both.

**`LD_LIBRARY_PATH` does not fix it.** Zed's launcher clears the variable
before starting the server, so the extension host spawns `clang` with an
empty environment. A wrapper that exports it looks correct and does nothing;
confirm with `tr '\0' '\n' < /proc/$(pgrep -f zed-editor | head -1)/environ |
grep LD_LIBRARY_PATH`, which prints an empty value. A wrapper in
`modules/zed.nix` was tried and reverted for this reason; check here before
reintroducing one.

Give the SDK binaries an RPATH instead. It is baked into the binary and
survives any environment:

```bash
SDK=~/.local/share/zed/extensions/build/wasi-sdk
EXTRA=$(nix eval --raw nixpkgs#ncurses)/lib:$(nix eval --raw nixpkgs#stdenv.cc.cc.lib)/lib

nix shell nixpkgs#patchelf -c bash <<'EOF'
for f in "$SDK"/bin/*; do
    [ -L "$f" ] || [ -f "$f" ] || continue
    head -c 4 "$f" | grep -q ELF || continue
    [ "$(env -i ldd "$f" 2>/dev/null | grep -c 'not found')" -eq 0 ] && continue
    cur=$(patchelf --print-rpath "$f")
    patchelf --force-rpath --set-rpath "${cur:+$cur:}$EXTRA" "$f" && echo "patched $(basename "$f")"
done
EOF
```

Three things this gets wrong if copied carelessly:

- **`--force-rpath` is required.** Plain `--set-rpath` writes `DT_RUNPATH`,
  which is not inherited by transitive dependencies. `libtinfo` is needed by a
  library deeper in the chain, so `RUNPATH` alone changes nothing.
- **Keep the existing rpath.** It is
  `$ORIGIN/../lib:$ORIGIN/../lib/wasm32-wasip1` and resolves `libLLVM.so` and
  `libclang-cpp.so`. Replacing it breaks those instead.
- **`nix eval --raw` already prints a full store path.** Do not prefix
  `/nix/store/`; the result silently contains a nonexistent directory and
  the patch appears to succeed.

In nixpkgs 26.11 `pkgs.stdenv.cc.lib` evaluates to `null` — the C++ runtime is
on the unwrapped compiler, `pkgs.stdenv.cc.cc.lib`.

Verify without an environment:

```bash
env -i ~/.local/share/zed/extensions/build/wasi-sdk/bin/clang --version
```

### Not permanent

Zed re-downloads the SDK when it bundles a newer version, which discards the
patched binaries and brings the error back. Re-run the snippet. Zed has no
environment variable for the SDK path — the only `ZED_*` variables it reads are
`ZED_TERM`, `ZED_HEAD`, `ZED_ENVI`, `ZED_DEVICE_ID`, and
`ZED_EXPERIMENTAL_A11Y`.

## Language servers

A language server must be on `$PATH`; Zed does not install it. `qmlls` is
already present via `qt6.qtdeclarative` in
[modules/desktop/hyprland.nix](../../modules/desktop/hyprland.nix) — see
[system/desktop.md](../system/desktop.md). An extension that needs a server
this system does not provide fails at language-server start, not at install.

If a server needs extra arguments, set them in `~/.config/zed/settings.json`
under `lsp`, keyed by the server id declared in the extension's
`extension.toml` (`[language_servers.<id>]`). Do not add them to
`modules/zed.nix`; the extension constructs its own command line and a
package-level wrapper cannot reach it.