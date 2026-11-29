/*
 * Xiaomi offline charging handoff for annibale.
 *
 * This device's ABL does not implement the Android charger boot mode: with the
 * charger_partition flag cleared it always boots Android, both when shutting
 * down with the charger attached and when the charger is plugged into a
 * powered-off phone. Keeping the flag at 1 lets the bootloader show the offline
 * charging screen in both cases, while a power-key boot still starts the system
 * normally. The bootloader rewrites the flag once it has shown the screen.
 *
 * The node is opened write-only without O_CREAT on purpose: any open that can
 * create the file also needs directory write/add_name on sysfs_type, which is
 * neverallowed (system/sepolicy/private/domain.te). Shell redirection and even
 * `exec 3<>` pass O_CREAT, so this has to be a tiny binary.
 */
#include <fcntl.h>
#include <unistd.h>

namespace {

constexpr char kFlagPath[] =
        "/sys/devices/platform/soc/soc:charger_partition/charger_partition_poweroffmode";
constexpr char kFlagValue[] = "1";

}  // namespace

int main() {
    int fd = open(kFlagPath, O_WRONLY | O_CLOEXEC);
    if (fd < 0) return 1;

    const ssize_t written = write(fd, kFlagValue, sizeof(kFlagValue) - 1);
    close(fd);
    return written == static_cast<ssize_t>(sizeof(kFlagValue) - 1) ? 0 : 1;
}
