#!/bin/sh
set -eu

community_repo=$(awk '$1 ~ /\/main$/ {sub(/\/main$/, "/community"); print; exit}' /etc/apk/repositories)
if [ -z "$community_repo" ]; then
    echo "Could not determine Alpine community repository." >&2
    exit 1
fi
if ! grep -Fqx "$community_repo" /etc/apk/repositories; then
    printf '%s\n' "$community_repo" >> /etc/apk/repositories
fi

apk update
apk add --no-cache sudo virtualbox-guest-additions

printf 'vagrant:vagrant\n' | chpasswd
printf 'root:vagrant\n' | chpasswd

install -d -m 0750 /etc/sudoers.d
printf 'vagrant ALL=(ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/vagrant
chmod 0440 /etc/sudoers.d/vagrant

rc-update add virtualbox-guest-additions default

install -d -m 0700 /home/vagrant/.ssh
cat /tmp/vagrant.pub > /home/vagrant/.ssh/authorized_keys
chmod 0600 /home/vagrant/.ssh/authorized_keys
chown -R vagrant:vagrant /home/vagrant/.ssh
rm -f /tmp/vagrant.pub

rm -rf /var/cache/apk/*
