# BMW CIC HIGH CarPlay for F11 | rapid

**Experimental SH-4 build.** No on-car tests yet. The [25 fps package](build/rapid/CIC-F11-RAPID-25fps-TEST.zip) is the comparison build. The [30 fps package](build/rapid/CIC-F11-RAPID-30fps-TEST.zip) raises the requested frame cap. Actual throughput depends on the phone and CIC. Neither package includes an MFi identity. Check the [compatibility notes](build/README-FIRST.md) before considering installation.

## What changed in rapid

When the retained H.264 units form a single contiguous region, the [parser](project/cpl/src/cic/dsp_h264.c) can return a view into the input. [Video submission](project/cpl/src/cic/video_dsp.c) passes this view directly to the synchronous ring writer. This also handles a frame with parameter sets at the start or reserved units at the end. A gap in the middle still uses the original copy filter. The final ring copy, DSP binaries and Annex B conversion are unchanged.

- [SH-4 emulation](build/rapid/logs/regression.log) passed 18 video and 14 USB checks. All 37,448 synthetic length-prefixed sequences matched the reference filter. The parser rejected 74,896 incomplete inputs. Counter and PCM checks also passed.
- The [PC benchmark](build/rapid/logs/bench-spans.txt) tested a 16 KiB synthetic frame. Median processing time fell from 211 to 99 ns with leading SPS/PPS. The plain frame was almost unchanged. With a gap in the middle the median rose from 218 to 223 ns. This measures memory operations on x64. Frequency of each layout on a real phone is unknown.
- The 25 fps ZIP differs from [main at dd348d0](https://github.com/celadondeep/bmw-cic-f11-carplay/tree/dd348d001d443341541c11cf8aa79c5cef5f8119) only in CPL/libcicplay.so after extraction. The two rapid packages differ only in CPLSET/maxfps.txt. Both carry the upstream menu version 2026.12.16. Use the [checksums](build/rapid/SHA256SUMS.txt) to identify them.

## Comparing the profiles

For a compatible test unit, compare main and rapid at 25 first. Then compare rapid at 25 and 30 with the same phone, cable and map movements. Check the logged maxFPS offer, ring backlog, dropped frames, slow flips and arrival-to-flip times. A higher requested frame rate may increase latency or stutter on a busy decoder. No measured improvement on CIC is claimed.

Use the [source tree](project/) and [build notes](project/REBUILD.md) for rapid. The ZIP files directly under build/ and the notes below describe the main baseline. All rapid artifacts are under build/rapid/.

## Original baseline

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

