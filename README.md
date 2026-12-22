# BMW CIC HIGH CarPlay for F11 | rapid

**Experimental SH-4 build.** No on-car tests yet. The [25 fps package](build/rapid/CIC-F11-RAPID-25fps-TEST.zip) is the comparison build. The [30 fps package](build/rapid/CIC-F11-RAPID-30fps-TEST.zip) raises the requested frame cap. Actual throughput depends on the phone and CIC. Neither package includes an MFi identity. Check the [compatibility notes](build/README-FIRST.md) before considering installation.

## What changed in rapid

The [H.264 parser](project/cpl/src/cic/dsp_h264.c) can now borrow one or two spans of a length-prefixed frame. When parameter sets or reserved units separate two useful regions, [video submission](project/cpl/src/cic/video_dsp.c) sends both to the [ring writer](project/cpl/src/cic/dsp_ring.c) without building a temporary frame. The writer copies the optional bootstrap prefix and both regions into a single record before publishing it. Three or more regions still use the copy filter. The shared memory layout, DSP binaries and Annex B conversion are unchanged.

### Measured results

The [x64 benchmark](build/rapid/logs/bench-spans.txt) compares the parser and memory copies for synthetic 16 KiB frames. Values are median nanoseconds over 15 runs per version. The first rapid revision is [31f4769](https://github.com/celadondeep/bmw-cic-f11-carplay/commit/31f476972740962b2e32190a09038c5f84c6719a).

| Input | main | First rapid | Current rapid |
|---|---:|---:|---:|
| IDR | 106.28 | 105.03 | 105.19 |
| SPS + PPS + IDR | 233.03 | 109.02 | 107.48 |
| SEI + SPS + PPS + IDR | 238.55 | 246.53 | 112.86 |

The two-span case took about 54% less time than in the first rapid revision. Actual frame mix and on-car display latency are unknown. The benchmark excludes decoding and device I/O.

- [SH-4 emulation](build/rapid/logs/regression.log) passed 23 video checks, 37,448 synthetic layouts, 74,896 incomplete inputs, and 13,824 ring layouts plus three invalid submissions at both `-Os` and `-O2`. USB, frame counter and PCM checks also passed.
- The combined text size for three SH-4 video object files increased from 12,519 to 13,955 bytes at `-O2`. Both packages retain `-Os` for these files until real hardware timings justify changing the compiler options.
- The 25 fps ZIP differs from [main at dd348d0](https://github.com/celadondeep/bmw-cic-f11-carplay/tree/dd348d001d443341541c11cf8aa79c5cef5f8119) only in CPL/libcicplay.so after extraction. The two rapid packages differ only in CPLSET/maxfps.txt. Both carry the upstream menu version 2026.12.16. Use the [checksums](build/rapid/SHA256SUMS.txt) to identify them.

## Comparing the profiles

For a compatible test unit, compare main and rapid at 25 first. Then compare rapid at 25 and 30 with the same phone, cable and map movements. Check the logged maxFPS offer, ring backlog, dropped frames, slow flips and arrival-to-flip times. The five-second timing line adds counts for successful writes. `trimmed` means one span after edge removal, `split` means two spans, and `copied` means a temporary buffer was used (including Annex B conversion). The remaining successful writes passed through intact. These counts indicate how often each optimization could matter. A higher requested frame rate may increase latency or stutter on a busy decoder. No measured improvement on CIC is claimed.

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

