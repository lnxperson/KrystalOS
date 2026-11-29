#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
#
# Runs inside the mkarchiso chroot after packages are installed and
# airootfs/ has been copied. OpenFlow is a distribution: the desktop is
# installed into the image, not launched from a stock Arch login session.
set -euo pipefail

desktop_src="/root/openflow-desktop"

# A real, unprivileged user is required by SDDM autologin. The password is
# only for the live ISO; the OpenFlow-owned lock screen will replace the
# need for a KDE greeter later.
for group in wheel audio video input seat render storage network power \
             systemd-journal kvm; do
    getent group "${group}" >/dev/null || groupadd "${group}"
done

if ! getent passwd openflow >/dev/null; then
    useradd -m -u 1000 -g users \
        -G wheel,audio,video,input,seat,render,storage,network,power,systemd-journal,kvm \
        -s /bin/bash openflow
    printf '%s\n' 'openflow:openflow' | chpasswd
fi

install -d -o openflow -g users -m 700 /home/openflow/.config/openflow
printf 'normal\n' >/home/openflow/.config/openflow/mode
chown openflow:users /home/openflow/.config/openflow/mode
chmod 600 /home/openflow/.config/openflow/mode

# Install the desktop from the source staged by build.sh.
bash "${desktop_src}/install.sh"

# Boot into SDDM, which autologins into the OpenFlow session.
systemctl set-default graphical.target
systemctl enable sddm.service
