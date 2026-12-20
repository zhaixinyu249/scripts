#!/bin/bash
# 配置本地hosts解析
# 使用方法：
# 1）bash <(curl -sSfLk https://github.com/zhaixinyu249/scripts/raw/refs/heads/main/hosts.sh) www.example.com
# 2）bash <(curl -sSfLk https://gitee.com/zhaixinyu249/scripts/raw/main/operation/hosts.sh) www.example.com

set -euo pipefail

domain="${1:?用法: $0 <域名>}"

# 1. 获取所有 IPv4 STREAM 地址并去重
ips=$(getent ahostsv4 "$domain" | awk '$2 == "STREAM" && !seen[$1]++ {print $1}')

if [ -z "$ips" ]; then
    echo "解析失败：未找到 $domain 的 IPv4 地址" >&2
    exit 1
fi

# 2. 备份 hosts
cp -a /etc/hosts "/etc/hosts.bak.$(date +%Y%m%d%H%M%S)"

# 3. 删除该域名已有记录（按字段精确匹配，避免正则转义问题）
tmp=$(mktemp)
awk -v d="$domain" '
    {
        for (i = 2; i <= NF; i++)
            if ($i == d) next
        print
    }
' /etc/hosts > "$tmp"
cat "$tmp" > /etc/hosts   # 用重定向保留 /etc/hosts 原权限/inode
rm -f "$tmp"

# 4. 每个 IP 写一行
while read -r ip; do
    echo "$ip $domain" >> /etc/hosts
done <<< "$ips"

echo "=========================="
tail -n 10 /etc/hosts