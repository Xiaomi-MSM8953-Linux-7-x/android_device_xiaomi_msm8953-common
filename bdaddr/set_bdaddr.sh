#! /vendor/bin/sh
# Set Bluetooth address (BT_ADDR).

#
# Copyright (C) 2023 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Check if a vendor provided address is available

BTPATH=`getprop ro.vendor.bt.bdaddr_path`
if [ -f "${BTPATH}" ]
then
  BTADDR=$(cat "${BTPATH}")
fi

# Take the last ten hex digits of the board serial number from
# /proc/cmdline and prepend "C0" as MSB to prepare a 6 byte Bluetooth
# Random Static Address. Reference:
# https://www.bluetooth.com/wp-content/uploads/2022/05/Bluetooth_LE_Primer_Paper.pdf [Page 23]
#
# Format the output in xx:xx:xx:xx:xx:xx format for the
# "bdaddr" command to work.

if [ -z "${BTADDR}" ]
then
  SERIAL=`/vendor/bin/sed -n "s/.*androidboot\.serialno=\([^ ]*\).*/\1/p" /proc/cmdline |\
	  /vendor/bin/tr -c -d "0-9a-fA-F"`
  BTADDR=`/vendor/bin/printf "c0%010s" "${SERIAL}" | /vendor/bin/tr " " "0" |\
	  /vendor/bin/sed "s/^c0.*\(..........\)$/c0\1/" |\
	  /vendor/bin/sed "s/\(..\)/\1:/g" | /vendor/bin/sed "s/:$//"`
fi

# The controller only shows up once the WCNSS has booted
for i in $(/vendor/bin/seq 1 60); do
  [ -e /sys/class/bluetooth/hci0 ] && break
  /vendor/bin/sleep 0.5
done

/vendor/bin/hw/bdaddr "${BTADDR}"
