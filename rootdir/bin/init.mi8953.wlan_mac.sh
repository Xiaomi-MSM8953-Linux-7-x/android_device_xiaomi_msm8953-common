#! /vendor/bin/sh
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# wcn36xx leaves the MAC address zero unless the bootloader passes one in
# the device tree, which the Xiaomi aboot does not. The factory address is
# the first of the binary wlan_mac.bin on persist.

for i in $(seq 1 60); do
    [ -e /sys/class/net/wlan0/address ] && break
    sleep 0.5
done

[ "$(cat /sys/class/net/wlan0/address)" = "00:00:00:00:00:00" ] || exit 0

mac=$(xxd -p -l 6 /mnt/vendor/persist/wlan_mac.bin | sed "s/\(..\)/\1:/g; s/:$//")
if [ ${#mac} -ne 17 ] || [ "$mac" = "00:00:00:00:00:00" ]; then
    # No factory address: a stable, locally administered one from the serial
    serial=$(sed -n "s/.*androidboot\.serialno=\([^ ]*\).*/\1/p" /proc/cmdline)
    mac=$(printf "02%010s" "$serial" | tr " " "0" | cut -c1-12 | sed "s/\(..\)/\1:/g; s/:$//")
fi

ifconfig wlan0 down
ifconfig wlan0 hw ether "$mac"
