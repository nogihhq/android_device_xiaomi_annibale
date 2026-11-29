#!/vendor/bin/sh
#
# Xiaomi offline charging handoff for annibale.
#
# This device's ABL does not implement the Android charger boot mode: with the
# charger_partition flag cleared it always boots Android, both when shutting
# down with the charger attached and when the charger is plugged into a
# powered-off phone. Keeping the flag at 1 lets the bootloader show the offline
# charging screen in both cases, while a power-key boot still starts the system
# normally.
#
# The flag lives in the raw `charger` partition (charger_partition.ko), so it
# survives power loss; the bootloader rewrites it once it has shown the screen.
#
# The node is opened read-write (no O_CREAT) on purpose: `echo > node` would
# create the file and therefore need directory write access, which SELinux
# neverallows on sysfs_type (system/sepolicy/private/domain.te).

node=/sys/devices/platform/soc/soc:charger_partition/charger_partition_poweroffmode

[ -e "$node" ] || exit 0

exec 3<> "$node" || exit 1
printf '1' >&3
exec 3>&-
