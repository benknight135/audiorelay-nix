# AudioRelay Nix package

This repository packages the working [AudioRelay](https://audiorelay.net/)
`1.0.0-alpha09` Linux release
for `x86_64-linux`.

## Important limitations

AudioRelay is proprietary and the upstream project does not publish source code
or a public license granting redistribution. The package is therefore marked
`unfree`, not `unfreeRedistributable`. The existence of the
[Flathub package](https://github.com/flathub/net.audiorelay.AudioRelay) does
not establish redistribution permission because it uses Flatpak `extra-data`.

This repository is not currently suitable for submission to Nixpkgs unless
upstream licensing or redistribution permission changes. See
[issue #6](https://github.com/benknight135/audiorelay-nix/issues/6) for the
metadata and licensing rationale.

The package intentionally targets `1.0.0-alpha09`, which is the working
release used here. It does not target the older `0.27.5` archive.

## Requirements

- Nix with flakes enabled
- `x86_64-linux`
- A graphical X11 session
- A working PulseAudio-compatible audio environment
- An AudioRelay-compatible phone/device for audio streaming

The flake enables `allowUnfree` for its own package evaluation. If you reuse
the derivation from another Nix configuration, that configuration must also
allow unfree packages.

## Usage

Run directly from this checkout:

```console
nix run .#audiorelay
```

Build the package:

```console
nix build .#audiorelay --print-build-logs
```

Install it into a user profile:

```console
nix profile install .#audiorelay
```

The installed command is:

```console
audiorelay
```

The launcher is independent of the current working directory and keeps the
bundled Java runtime and application resources private to the package.

## Validation

Run the reproducible flake checks and package build:

```console
nix flake check --all-systems --no-update-lock-file
nix build .#audiorelay --no-link --print-build-logs
```

The flake check validates the generated desktop file, including its executable
and icon names and the absence of build-directory paths. CI runs both the flake
checks and the package build for relevant pull requests.

The following runtime checks require a graphical/audio environment and are
manual:

1. Start `audiorelay` from an unrelated working directory.
2. Confirm the application opens and its tray/menu integration is present.
3. Confirm the phone/device is discovered.
4. Test playback from the computer to the phone.
5. Test capture/streaming from the phone to the computer.
6. Confirm the application still works when package paths are read-only.

There is no verified noninteractive `--version` or `--help` mode for this alpha
launcher, so CI does not pretend to perform those GUI and device checks.

## Updating the package

When updating the upstream archive:

1. Confirm the replacement release works on Linux before changing the package.
2. Update `version` and the archive URL in `package.nix`.
3. Fetch the new archive hash and store it in SRI format.
4. Inspect every bundled ELF executable and shared object.
5. Recheck `buildInputs`, `runtimeDependencies`, bundled native libraries,
   Java runtime paths, and the launcher working-directory behavior.
6. Check the generated desktop file and icon installation.
7. Run the flake checks and package build.
8. Repeat the manual X11, PulseAudio, discovery, playback, and capture tests.
9. Update this README when the supported release or runtime assumptions change.

The current source archive is:

```text
https://dl.audiorelay.net/setups/linux/audiorelay-1.0.0-alpha09-x64.tar.gz
```

Its recorded hash is:

```text
sha256-p5t47OHyVv7xfnbU8qYl5TCof4tcQDaiiuvLNV7GhUc=
```

## Future Nixpkgs migration

Before proposing this package to Nixpkgs:

- Obtain authoritative license or redistribution permission from upstream.
- Recheck whether the package may be distributed by Nixpkgs.
- Move the derivation into the appropriate Nixpkgs package location.
- Replace the repository maintainer metadata with a Nixpkgs maintainer entry.
- Follow current Nixpkgs binary-package and unfree-package conventions.
- Re-run dependency, desktop, build, and manual runtime validation.

Until the licensing limitation is resolved, this repository is intended for
personal or otherwise authorized use rather than Nixpkgs distribution.
