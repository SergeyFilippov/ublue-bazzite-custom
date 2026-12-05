#!/usr/bin/env bash

set -ouex pipefail

dnf5 clean all
rm -rf /var/cache/* /tmp/* /run/dnf /run/gluster /run/selinux-policy
find /boot -mindepth 1 -delete
rm -rf /var/lib/dnf /var/lib/iscsi /var/lib/libvirt /var/lib/rpm-state /var/lib/swtpm-localca /var/lib/zerotier-one
