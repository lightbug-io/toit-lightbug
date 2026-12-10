# Build

Scripts and artifacts related to building useful outputs from this repository.

CI tests and C6 release artifacts use Toit `v2.0.0-alpha.198`.
The C6 variants are `ble-cert-test`, `base`, and `base-vending`, all using
the `.198` envelope profile. The `base` variant includes the Apps functionality.
The alpha.191 profiles and legacy entrypoints have been retired.

## Experimental ESP32-S31 base

S31 assets are published alongside C6/S3 assets in normal `toit-envelopes`
releases, with `alpha.esp32s31-*` names marking their experimental status.
Public release downloads need no extra token or repository secret.

1. Publish `lightbug-io/toit-envelopes` release `lb.20261117-1` containing
   the `alpha.esp32s31-*` envelope, matching SDK, metadata, and checksums.
2. Push a normal firmware release tag (`vMAJOR.MINOR.PATCH`) here.

The existing Build workflow includes `alpha.esp32s31-base` in its normal
push/PR/release matrix; no manual dispatch is needed. Its profile in
`.github/variants.json` pins the envelope release and exact experimental SDK
commit. Publish that envelope release before running this matrix.

CI downloads the envelope and matching Linux x64 SDK, verifies checksums and
the pinned commit, and compiles `examples/containers/base.toit` unchanged.
Normal firmware releases include `alpha.esp32s31-base.4mb.snapshot`,
`alpha.esp32s31-base.4mb.envelope`, and the full
`alpha.esp32s31-base.4mb.image.bin`, plus source metadata and checksums.
The `alpha` asset prefix marks experimental firmware, not a prerelease.
CI checks the image is exactly 4 MiB and that both
bootloader and application headers identify S31 with a 4 MiB flash configuration.
C6 build profiles and asset names are unchanged.

The target module is **ESP32-S31-WROOM-3-N16R16V** (16 MiB flash, 16 MiB octal
PSRAM). PSRAM is enabled; the initial flash layout deliberately uses only 4 MiB,
with one OTA slot. This is a build/bring-up artifact, not hardware-qualified
firmware: the base app still expects Lightbug peripheral wiring and may require
board-specific pin changes before it runs on an S31 board.

Flash the complete image at address **0x0**, not at the S31 bootloader offset
(the image already places that bootloader at 0x2000). Use an S31-capable
**esptool 5.5 or newer** with ROM-only flashing:

```sh
esptool --chip esp32s31 --port /dev/ttyACM0 --no-stub \
  write-flash 0x0 alpha.esp32s31-base.4mb.image.bin
```

Alternatively, flash the envelope with the experimental SDK's firmware tool,
which selects the matching S31 esptool and ROM-only mode. Do not use the legacy
`flash_image.sh` / installed Jaguar tooling for this experimental target.

### RTKZERO peripheral check

The [peripheral test](../examples/containers/rtkzero-peripheral-test.toit) reads
the accelerometer/gyro, magnetometer, and SPI flash IDs once at boot, then
starts the base application. It uses the `lb-s31-chip` branch of the
[addshore/toit fork](https://github.com/addshore/toit/tree/lb-s31-chip).
Install that fork's build prerequisites, then run these commands from the
`toit-lightbug` repository root. The clone goes alongside `toit-lightbug`.

```sh
git clone --recurse-submodules --branch lb-s31-chip https://github.com/addshore/toit.git ../toit
(
  cd ../toit && ./tools/setup-idf-s31.sh --install && make esp32s31
)
```

Build the test from the `toit-lightbug` root using the SDK and envelope from
that same checkout.

```sh
TOIT_S31_REPO="$(cd ../toit && pwd)"
export PATH="$TOIT_S31_REPO/build/host/sdk/bin:$PATH"
LIGHTBUG_ENVELOPE_FILE="$TOIT_S31_REPO/build/esp32s31/firmware.envelope" \
  ./build/build.sh rtkzero-peripheral-test \
    ./examples/containers/rtkzero-peripheral-test.toit "$(toit --version)" esp32s31
```

The flashable envelope is
`build/out/rtkzero-peripheral-test/rtkzero-peripheral-test.envelope`.

## Scripts

 - `build.sh`: A shell script that builds an application into its various artifacts.
 - `flash_envelope.sh`: A shell script that flashes a built `.envelope` file to a connected Lightbug device, using `jag`.
 - `flash_image.sh`: A shell script that flashes a built `.image.bin` file to a connected ESP32 device, using `esptool.py` via `jag`.

Example usage:

```sh
./build/build.sh base ./examples/containers/base.toit v2.0.0-alpha.198 esp32c6
```

## Dockerized builds

If you want to keep your host Jaguar / Toit SDK setup untouched, use the Docker wrapper.
It builds a small image with a pinned Jaguar release, runs `jag setup` inside the
container, installs package dependencies, and then calls the same `build/build.sh`
workflow used by CI.

Example for an application in a different repository:

```sh
./build/build_in_docker.sh \
	example-kiosk-app \
	/workspace/external-app/src/main.toit \
	esp32c6 \
	v2.0.0-alpha.198
```

This writes artifacts to:

```text
build/out/example-kiosk-app/
```

Useful environment overrides:

```sh
JAG_VERSION=v1.71.0
LIGHTBUG_FIRMWARE_VARIANT=base
LIGHTBUG_ENVELOPE_RELEASE_TAG=lb.20260819-1
LIGHTBUG_ENVELOPE_ASSET=esp32c6-single-ota.198.envelope
LIGHTBUG_ENVELOPE_URL=https://.../firmware.envelope
LIGHTBUG_ENVELOPE_FILE=/absolute/path/to/firmware.envelope
LIGHTBUG_FIRMWARE_VERSION=0.18.0
```

If you already have a local envelope built elsewhere, `LIGHTBUG_ENVELOPE_FILE` is the
most reliable way to avoid SDK / envelope version mismatches.

### Using a custom local envelope (manual firmware build)

If you need to build against a local envelope instead of a released `toit-envelopes` artifact,
set `LIGHTBUG_ENVELOPE_FILE` to the local file path.

The envelope source precedence in `build.sh` is:
1. `LIGHTBUG_ENVELOPE_FILE` (local file path)
2. `LIGHTBUG_ENVELOPE_URL` (remote URL)
3. `LIGHTBUG_ENVELOPE_RELEASE_TAG` plus `LIGHTBUG_ENVELOPE_ASSET`
4. `LIGHTBUG_ENVELOPE_VERSION` (legacy release suffix + auto-download)

Example for `base-vending` with your manual envelope:

```sh
LIGHTBUG_ENVELOPE_FILE=/path/to/toit-envelopes/dist/esp32c6-single-ota.198.envelope \
./build/build.sh base-vending.198 ./examples/containers/base-vending.toit v2.0.0-alpha.198 esp32c6
```

This avoids SDK mismatch errors like:
`Snapshot was built by SDK ... but envelope is for SDK ...`.

## Artifacts

The` out/` directory contains build artifacts that are generated during the build process.

For each application these will be:
 - A `.snapshot` file containing the Toit snapshot of the application.
 - A `.envelope` file containing the Toit firmware, including the application snapshot.
 - A `.image.bin` file containing the binary image that can be flashed directly to an ESP32 device.

Example usage:

```sh
./build/flash_envelope.sh ./build/out/basic-ble-cert-test/basic-ble-cert-test.envelope COM14
```

```sh
./build/flash_image.sh build/out/basic-ble-cert-test/basic-ble-cert-test.image.bin COM14
```
