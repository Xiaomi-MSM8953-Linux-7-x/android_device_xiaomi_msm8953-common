#!/vendor/bin/sh
#
# Bring-up only: adb while init still waits in post-fs-data, where the first
# boot spends minutes compiling the boot artifacts (odsign) with no way to
# look at the system. init.qcom.usb.rc takes the gadget over at boot.
#

while [ "$(getprop apexd.status)" != "activated" ] && [ "$(getprop apexd.status)" != "ready" ]; do
    sleep 1
done

G=/config/usb_gadget/g1
mkdir -p $G/strings/0x409 $G/configs/b.1/strings/0x409 $G/functions/ffs.adb
echo 0x18d1 > $G/idVendor
echo 0x4ee7 > $G/idProduct
getprop ro.serialno > $G/strings/0x409/serialnumber
getprop ro.product.vendor.manufacturer > $G/strings/0x409/manufacturer
getprop ro.product.vendor.model > $G/strings/0x409/product
echo adb > $G/configs/b.1/strings/0x409/configuration
# Without it the configuration draws CONFIG_USB_GADGET_VBUS_DRAW, 2 mA, which
# the charger takes for the input current limit: it turns the USB input off
echo 500 > $G/configs/b.1/MaxPower

# init services run with umask 077, and adbd looks for ep0 after it has
# dropped to shell
mkdir -p /dev/usb-ffs/adb
chown shell:shell /dev/usb-ffs /dev/usb-ffs/adb
chmod 0775 /dev/usb-ffs
mount -t functionfs -o uid=2000,gid=2000 adb /dev/usb-ffs/adb
ln -s $G/functions/ffs.adb $G/configs/b.1/f1

setprop ctl.start adbd
while [ "$(getprop sys.usb.ffs.ready)" != "1" ]; do
    sleep 1
done
getprop ro.boot.usbcontroller > $G/UDC
