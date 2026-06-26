#!/bin/sh

# 开启严格模式：
# -e：任意命令执行失败时立即退出脚本
# -x：打印每条即将执行的命令，方便排查构建或安装问题
set -ex

# Oracle Instant Client 的安装基础目录
export ORACLE_BASE=/opt/oracle

# Oracle Instant Client 解压后的实际目录
# 注意：这个目录名需要和 zip 包解压出来的目录一致
export INSTANT_CLIENT_DIR=/opt/oracle/instantclient_19_31

# 更新 apt 软件包索引
apt-get update

# 安装 Oracle Instant Client 运行所需依赖
# unzip：用于解压 Oracle Instant Client zip 包
# libaio1t64：Ubuntu 24.04 中替代旧 libaio1 的异步 IO 库
# libnsl2：Oracle 客户端运行时可能需要的网络服务库
# ca-certificates：提供 CA 证书，避免 HTTPS/证书相关问题
# --no-install-recommends：只安装必要依赖，减少镜像体积
apt-get install -y --no-install-recommends \
  unzip \
  libaio1t64 \
  libnsl2 \
  ca-certificates

# 确认 Ubuntu 24.04 的 libaio t64 库文件存在
# 如果不存在，由于 set -e，脚本会在这里直接失败，避免后续创建无效软链接
test -f /usr/lib/x86_64-linux-gnu/libaio.so.1t64

# Oracle Instant Client 19c 通常会查找 libaio.so.1
# 但 Ubuntu 24.04 中实际文件名是 libaio.so.1t64
# 因此这里创建兼容软链接：
# libaio.so.1 -> libaio.so.1t64
ln -sf /usr/lib/x86_64-linux-gnu/libaio.so.1t64 /usr/lib/x86_64-linux-gnu/libaio.so.1

# 创建 Oracle 安装目录
mkdir -p "${ORACLE_BASE}"

# 解压 Oracle Instant Client Basic 包到 /opt/oracle
# -o 表示覆盖已存在文件，适合 Docker build 或重复执行脚本
unzip -o instantclient-basic-linux.x64-19.31.0.0.0dbru.zip -d "${ORACLE_BASE}"

# 删除 Oracle zip 包中可能附带的 META-INF 目录，避免无用文件残留
rm -rf "${ORACLE_BASE}/META-INF"

# 解压 Oracle Instant Client SQL*Plus 包到 /opt/oracle
unzip -o instantclient-sqlplus-linux.x64-19.31.0.0.0dbru.zip -d "${ORACLE_BASE}"

# 再次删除可能生成的 META-INF 目录
rm -rf "${ORACLE_BASE}/META-INF"

# 将 Oracle Instant Client 目录写入动态链接器配置
# 这样系统运行 sqlplus 或其他 Oracle 工具时，可以找到 .so 动态库
echo "${INSTANT_CLIENT_DIR}" > /etc/ld.so.conf.d/oracle-instantclient.conf

# 刷新动态链接器缓存，使上面的配置立即生效
ldconfig

# 验证 SQL*Plus 是否安装成功
# 注意：sqlplus 位于 instantclient 目录下，而不是 /opt/oracle/sqlplus
"${INSTANT_CLIENT_DIR}/sqlplus" -v