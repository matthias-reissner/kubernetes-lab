#!/bin/sh
set -eu

role=$1
node_ip=$2
cluster_token=${K3S_CLUSTER_TOKEN:?K3S_CLUSTER_TOKEN is required}

apk add --no-cache curl iptables ip6tables ipset iproute2 iputils socat conntrack-tools kmod util-linux

touch /etc/modules
for module in overlay br_netfilter; do
  grep -Fqx "$module" /etc/modules || printf '%s\n' "$module" >> /etc/modules
  modprobe "$module"
done

touch /etc/sysctl.conf
for setting in \
  'net.bridge.bridge-nf-call-iptables = 1' \
  'net.bridge.bridge-nf-call-ip6tables = 1' \
  'net.ipv4.ip_forward = 1'; do
  grep -Fqx "$setting" /etc/sysctl.conf || printf '%s\n' "$setting" >> /etc/sysctl.conf
done
sysctl -p /etc/sysctl.conf

rc-update add cgroups default
rc-service cgroups start

curl -fsSL https://get.k3s.io -o /tmp/install-k3s.sh

if [ "$role" = "server" ]; then
  if [ -f /var/lib/rancher/k3s/server/node-token ]; then
    cluster_token=$(cat /var/lib/rancher/k3s/server/node-token)
  fi

  INSTALL_K3S_EXEC="server --node-ip=$node_ip --advertise-address=$node_ip --write-kubeconfig-mode=644" \
    K3S_TOKEN="$cluster_token" sh /tmp/install-k3s.sh

  attempts=0
  until curl -kfsS https://127.0.0.1:6443/ping >/dev/null; do
    attempts=$((attempts + 1))
    if [ "$attempts" -ge 120 ]; then
      echo "K3s server did not become ready." >&2
      exit 1
    fi
    sleep 5
  done

else
  K3S_URL="https://192.168.56.10:6443" \
    K3S_TOKEN="$cluster_token" \
    INSTALL_K3S_EXEC="agent --node-ip=$node_ip" \
    sh /tmp/install-k3s.sh
fi
