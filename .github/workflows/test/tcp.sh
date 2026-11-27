#!/bin/bash
# 自包含 TCP 连通性测试工具（无外部下载依赖）
# 用法: bash tcp.sh [域名:端口]，不带参数时测试常用站点

if [ "$(id -u)" -ne 0 ]; then
    exec sudo "$0" "$@"
fi

timeout_sec=5

check() {
    local host="${1%%:*}"
    local port="${1##*:}"
    if [ "$host" = "$port" ]; then port=443; fi
    if (exec 3<>"/dev/tcp/$host/$port") 2>/dev/null; then
        exec 3>&- 3<&-
        echo "✔ $host:$port 连通正常"
    else
        echo "✘ $host:$port 连接失败（超时 ${timeout_sec}s）"
        return 1
    fi
}

targets=(
    "github.com:443"
    "raw.githubusercontent.com:443"
    "api.github.com:443"
)

# 支持自定义目标参数
[ -n "$1" ] && targets=("$@")

fail=0
for t in "${targets[@]}"; do
    check "$t" || fail=1
done

exit $fail
