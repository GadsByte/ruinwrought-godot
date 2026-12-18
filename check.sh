#!/bin/bash
set -eu
timeout 10 godot --headless -- --host --probe >/tmp/rwh 2>&1 &
pid=$!
sleep 1
timeout 10 godot --headless -- --join --probe >/tmp/rwj 2>&1
wait "$pid"
grep '^SYNC 4 ' /tmp/rwh
grep '^SYNC 4 ' /tmp/rwj
diff <(grep SYNC /tmp/rwh) <(grep SYNC /tmp/rwj)
