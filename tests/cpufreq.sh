#!/bin/sh
set -eu
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
helper=/usr/lib/udev/pocketchip-cpufreq
rule=/usr/lib/udev/rules.d/80-pocketchip-cpufreq.rules
grep -Fq "$helper /sys/devices/system/cpu/cpufreq" "$rule"
governor=$root/policy0/scaling_governor
factor=$root/ondemand/sampling_down_factor

echo '[1/4] Missing policy'
"$helper" "$root"
test ! -e "$governor"

echo '[2/4] Local governor choice'
mkdir "$root/policy0" "$root/ondemand"
echo performance >"$governor"
echo 1 >"$factor"
"$helper" "$root"
test "$(cat "$governor")" = performance
test "$(cat "$factor")" = 1

echo '[3/4] Boost covers a PAL frame'
for rate in 8000 10000 32000; do
    echo schedutil >"$governor"
    echo "$rate" >"$root/ondemand/sampling_rate"
    "$helper" "$root"
    test "$(cat "$governor")" = ondemand
    intervals=$(cat "$factor")
    test "$((intervals * rate))" -ge 20000
    test "$(((intervals - 1) * rate))" -lt 20000
done

echo '[4/4] Repeated event preserves local settings'
echo 7 >"$factor"
"$helper" "$root"
test "$(cat "$factor")" = 7
