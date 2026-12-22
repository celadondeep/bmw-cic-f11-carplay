#!/bin/sh
set -eu
export TARGET=sh-unknown-nto-qnx6.3.0 SYSROOT=/opt/qnx6-sh4/sysroot
python3 /toolsrc/tools/check_abi.py > /output/abi.log 2>&1
echo "abi $?"
OUT=/tmp/qnx-test sh /toolsrc/test/run.sh > /output/tooltest.log 2>&1
echo "tooltest $?"
tail -c 380 /output/tooltest.log
tail -c 380 /output/abi.log

set -eu
d=/output
inc=-Icpl/src/cic

{
 qnx6-sh4-gcc -std=gnu99 -Os $inc regression/video.c cpl/src/cic/dsp_h264.c -o /tmp/video
 qnx6-sh4-gcc -std=gnu99 -Os $inc regression/spans.c cpl/src/cic/dsp_h264.c -o /tmp/spans
 qnx6-sh4-g++ -std=gnu++98 -fno-exceptions -fno-rtti -Os $inc -c regression/usb.cpp -o /tmp/usb.o
 qnx6-sh4-gcc /tmp/usb.o -o /tmp/usb
 qnx6-sh4-gcc -std=gnu99 -Os $inc regression/counter.c -o /tmp/counter
 qnx6-sh4-gcc -std=gnu99 -Os $inc regression/pcm.c -o /tmp/pcm
 glibc=/usr/sh4-linux-gnu/lib
 for t in video spans usb counter pcm; do
 echo TEST $t
 qemu-sh4 -cpu sh7751r "$glibc/ld-linux.so.2" --library-path "/tmp/qnx-test/shim:$glibc" /tmp/$t
 done
 echo OK
} >/output/regression.log 2>&1
cat /output/regression.log

