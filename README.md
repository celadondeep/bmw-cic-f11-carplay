# BMW CIC HIGH CarPlay for F11

Experimental wired CarPlay build for the BMW CIC HIGH, targeting QNX on SH-4. Based on [wdijahah/bmw-cic-mmi at 0c9c3b1](https://github.com/wdijahah/bmw-cic-mmi/tree/0c9c3b160d7c8b5ddc32083ad2b8d2b08844048f) and the [2026.12.16 menu release](https://github.com/wdijahah/bmw-cic-mmi/releases/tag/2026.12.16).

**Bench testing only.** No physical CIC or iPhone was tested. Confirm the head unit, HmiMain build, DSP image and REMOTE_HMI setting before installation. The package does not include an MFi identity. See the [compatibility notes](build/README-FIRST.md).

## Build and source

- [Compiled menu package](build/CIC-F11-CarPlay-SH4-TEST.zip) with automatic opening enabled by default and a 25 fps cap.
- [Editable source](project/) with the [four local patches](project/review/) already applied. Third-party dependencies are included at the [recorded revisions](project/versions.txt).
- [Original source archive](build/CIC-F11-SH4-source.zip), [rebuild instructions](project/REBUILD.md) and [SHA-256 checksums](build/SHA256SUMS.txt). Verify the checksums from the build directory.

## Changes and tests

The changes address video recovery, retry after a USB service restart, PCM buffer writes and concurrent video drop accounting. SH-4 emulation passed 13 video cases and 14 USB cases. The counter reported 98 for 100 submissions and 2 drops. All 1,280 PCM buffer comparisons matched. The emulated tests exercise selected functions with hardware substitutes. Actual frame rate, sound and startup behavior still need testing on a compatible unit.

See the [regression output](build/logs/regression.log), [compiler warnings](build/logs/build.log), and [other verification logs](build/logs/).

## Licensing

The upstream components have different licenses, including noncommercial restrictions on some helpers. See the [upstream notices](project/NOTICE), [CarPlay license](project/cpl/LICENSE), and the license files packaged with the respective components.

