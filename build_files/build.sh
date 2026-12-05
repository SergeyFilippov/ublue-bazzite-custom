#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# Register Cosign signature verification policy without replacing base image policy
jq '.transports.docker["ghcr.io/sergeyfilippov/ublue-bazzite-custom"] = [
    {
        "type": "sigstoreSigned",
        "keyPath": "/etc/pki/containers/ublue-bazzite-custom.pub",
        "signedIdentity": {
            "type": "matchRepository"
        }
    }
]' /etc/containers/policy.json >/tmp/policy.json
install -m 0644 /tmp/policy.json /etc/containers/policy.json
rm -f /tmp/policy.json

# remove packages
dnf5 remove -y code || true

# this installs a package from fedora repos
dnf5 install -y keepassxc peazip git git-lfs \
        qemu libvirt virt-manager guestfs-tools \
        podman-compose ffmpeg bc \
        glibc libgcc ca-certificates openssl-libs libstdc++ libicu tzdata krb5-libs zlib dotnet-sdk-10.0

dnf5 install -y --setopt=tsflags=noscripts netbird
dnf5 install -y zerotier-one

# add required users for virtualization and zerotier
systemd-sysusers qemu.conf
systemd-sysusers zerotier-one.conf

# enable services
systemctl enable libvirtd
systemctl enable podman.socket

dnf5 -y --setopt=install_weak_deps=False install \
        rocm-smi

# Clean package caches and runtime state once at the end of the build
/ctx/clean.sh

# Prepa for future upgrades
# dnf5 versionlock add gamescope
