#!/system/bin/sh

MODDIR=${0%/*}
TOKEN_FILE="${MODDIR}/token"
MODULE_PROP="${MODDIR}/module.prop"
EXE_CLI="${MODDIR}/bin/ddnsto.arm64"
PROG_NAME="ddnsto.arm64"

# 更新module.prop文件中的description
update_module_description() {
    local status_message=$1
    sed -i "/^description=/c\description=[状态]${status_message}" ${MODULE_PROP}
}

# 读取RouterID
get_router_id() {
    local token=$1
    echo $(${EXE_CLI} -u ${token} -w)
}

while true; do
    if ls $MODDIR | grep -q "disable"; then
        update_module_description "关闭中"
        if pgrep -f "${PROG_NAME}" >/dev/null; then
            echo "开关控制$(date "+%Y-%m-%d %H:%M:%S") 进程已存在，正在关闭 ..."
            pkill ${PROG_NAME} # 关闭进程
        fi
    else
        if ! pgrep -f "${PROG_NAME}" >/dev/null; then
            if [ ! -f "$TOKEN_FILE" ]; then
                update_module_description "token不存在"
                sleep 3s
                continue
            fi

            token_value=$(cat $TOKEN_FILE)
            if [ "$token_value" = "xxx" ]; then
                update_module_description "请修改token值，不允许为xxx"
                sleep 3s
                continue
            fi

            echo "开关控制$(date "+%Y-%m-%d %H:%M:%S") 进程不存在，启动 ..."
            export TMPDIR=/data/local/tmp
            ${EXE_CLI} -u ${token_value} &
            sleep 2s

            router_id=$(get_router_id $token_value)
            if [ -z "$router_id" ]; then
                continue
            fi
            update_module_description "本地ID：${router_id}"
        fi
    fi

    sleep 3s
done
