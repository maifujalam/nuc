#!/bin/bash
# set -euo pipefail

ETCD_VERSION="v3.6.5"

ARCH=$(uname -m)
case "$ARCH" in
  x86_64) ETCD_ARCH="amd64" ;;
  aarch64) ETCD_ARCH="arm64" ;;
  armv7l) ETCD_ARCH="arm" ;;
  *)
    echo "Unsupported architecture: $ARCH"
    exit 1
    ;;
esac

URL="https://github.com/etcd-io/etcd/releases/download/${ETCD_VERSION}/etcd-${ETCD_VERSION}-linux-${ETCD_ARCH}.tar.gz"

echo "Downloading ${URL} ..."
curl -L -o /tmp/etcd.tar.gz "$URL"

tar -xzf /tmp/etcd.tar.gz -C /tmp

sudo cp "/tmp/etcd-${ETCD_VERSION}-linux-${ETCD_ARCH}/etcdctl" /usr/local/bin/
sudo chmod +x /usr/local/bin/etcdctl

echo
echo "Installed:"
etcdctl version


