#!/vendor/bin/sh
#
# Xiaomi offline-charging hand-off.
#
# The bootloader reads charger_partition_poweroffmode from the `charger`
# partition on the next power-on. When it is 1 it draws the offline charging
# screen instead of booting Android. Without it the PMIC powering up on VBUS
# simply boots the system again ("phone turns itself on while charging").
#
# This runs from init on sys.shutdown.requested, so only a real shutdown with
# a cable attached sets the flag.

node=/sys/devices/platform/soc/soc:charger_partition/charger_partition_poweroffmode

[ -e "$node" ] || exit 0

plugged=0
for supply in usb wireless; do
    online=$(cat /sys/class/power_supply/$supply/online 2>/dev/null)
    [ "$online" = "1" ] && plugged=1
done

[ "$plugged" = "1" ] || exit 0

echo 1 > "$node"
