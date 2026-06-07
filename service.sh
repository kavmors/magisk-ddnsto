#!/system/bin/sh

MODDIR=${0%/*}
LOG_FILE="/data/tmp/ddnsto.log"
DAEMON_LOG_FILE="/data/tmp/ddnsto_daemon.log"
DAEMON_LOG_LINK=/data/local/tmp/logs/ddnstoshell.log

# 赋予执行权限
chmod -R 755 "$MODDIR"

# 等待系统启动成功
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 5s
done

# 防止系统挂起
echo "PowerManagerService.noSuspend" > /sys/power/wake_lock

sed -i 's/\(description=\)[^"]*/\1[状态]关闭中/' $MODDIR/module.prop

ln -sf ${DAEMON_LOG_LINK} ${DAEMON_LOG_FILE}

mkdir -p /data/tmp && touch $LOG_FILE
echo "Starting: $(date '+%Y-%m-%d %H:%M:%S')" > $LOG_FILE
/system/bin/sh "$MODDIR"/runner.sh >> $LOG_FILE 2>&1 &
