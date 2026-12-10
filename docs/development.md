# Development

macOS and Linux. The Connect IQ SDK comes from Garmin's SDK manager; the `Makefile` reads the one
selected there, or takes `SDK_BIN=/path/to/sdk/bin`. Clone with [Git LFS](https://git-lfs.com)
installed: the images and the typeface are LFS objects, and a clone without it builds a face with a
broken icon.

```sh
make help                        # every target and variable
make build                       # ZipperTime.prg, Lite, for the epix Pro (Gen 2) 47 mm
make build EDITION=premium DEVICE=fenix7x
make run                         # build and load into the simulator
make test                        # the unit tests, in the simulator; one EDITION at a time
make sideload                    # build for the watch connected by USB and copy it over
make export EDITION=premium      # the store bundle, export/ZipperTimePremium-<version>.iq
make check                       # every consistency check that needs no SDK
```

Every build is signed. `DEV_KEY` defaults to `../garmin-keys/developer_key`, beside the checkout; the
SDK's documentation says how to make one. The key never enters the repository.

## Tests

The unit tests (`source/tests/`) run in the simulator. The mockup is the face's reference
implementation, so `make golden` runs the mockup's own functions in Node and writes what they compute
into `source/tests/Golden.mc`: every square of every second of every mode, and every number's place. The
tests hold the watch to it, and `make check-golden` fails when the mockup has moved on. Change the
design there first, then the face.

## CI

`.github/workflows/build.yml` runs on every push to `main` and `dev-*` and on every pull request: the
checks, both editions for every screen size, both store bundles, and each edition's tests on four
watches. It runs in `ghcr.io/wkusnierczyk/connectiq-tester`, a private image with the SDK and the device
definitions, which has to grant this repository read access.

## Releases

A `v*` tag on `main` makes a draft GitHub release with both editions' signed bundles
(`.github/workflows/release.yml`). Before tagging:

1. Give each edition that changed its new version in its manifest, and write
   `store/<edition>/whats-new-<version>.txt` for it.
2. Give `CHANGELOG.md` a `## X.Y.Z -- YYYY-MM-DD` section.
3. `make check-release VERSION=X.Y.Z` says what is still missing.

The signing key is to be the `DEVELOPER_KEY` secret of a `release` environment whose only deployment
rule admits `v*` tags; set both up before the first tag. The secret is base64 of the DER key:
`base64 < developer_key | gh secret set DEVELOPER_KEY --env release`.

Uploading a bundle to the Connect IQ store is done by hand, and publishes at once.

## Editions

One source tree builds two apps, each with its own manifest, application id and name.

| | Lite | Premium |
|:--|:--|:--|
| Jungles | `monkey.jungle;lite.jungle` | `monkey.jungle;premium.jungle` |
| Manifest | `manifest.xml` | `manifest-premium.xml` |
| Adds | | `premium/resources-base`: its name, the settings' properties and the phone's screen |

`monkey.jungle` holds what they share and names no manifest, so it does not build alone. Code asks
`Edition.isPremium()`. `make check-manifests` holds the manifests to their pinned ids and to each
other, and `make check-lite` proves that Lite's release build does not depend on any Premium-only
file.

## Settings

`source/utils/Options.mc` is the list: the settings, their order, names, values and defaults. Add one
there, in the spec's table ([`design/DESIGN.md`](../design/DESIGN.md), section 7), in Premium's
`properties.xml` and `settings.xml`, and in `resources/strings`; `make check-settings` fails until they
agree.

## Layout

| Path | What it is |
|:--|:--|
| `design/` | the spec, the discussion behind it, and the browser mockup |
| `source/` | the face; the arithmetic in `source/utils/`, its tests in `source/tests/` |
| `premium/` | what only Premium has |
| `resources/`, `resources-round-*/` | strings, properties, drawables, and the fonts for each screen |
| `store/<edition>/` | the store listing's texts and images |
| `tools/` | the checks and generators `make` runs |
