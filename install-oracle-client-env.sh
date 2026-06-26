#!/bin/sh
set -e

export ORACLE_BASE=/opt/oracle
export INSTANT_CLIENT_DIR=/opt/oracle/instantclient_19_31

apt-get update
apt-get install -y --no-install-recommends \
  unzip \
  libaio1t64 \
  libnsl2 \
  ca-certificates

ln -sf /usr/lib/x86_64-linux-gnu/libaio.so.1t64 /usr/lib/x86_64-linux-gnu/libaio.so.1

mkdir -p "${ORACLE_BASE}"
unzip instantclient-basic-linux.x64-19.31.0.0.0dbru.zip -d "${ORACLE_BASE}"
# rm -f instantclient-basic-linux.x64-19.31.0.0.0dbru.zip

echo "${INSTANT_CLIENT_DIR}" > /etc/ld.so.conf.d/oracle-instantclient.conf
ldconfig

