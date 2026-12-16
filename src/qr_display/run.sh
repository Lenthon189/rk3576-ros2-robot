#!/bin/bash
# run.sh — qr_display 一键管理: 显示端 + 串口扫码端
# 用法: run.sh [start|restart|stop]   默认 start
# 日志: /tmp/qr_display.log  /tmp/qr_pub_serial.log   串口: /dev/ttyACM0

HERE=$(cd "$(dirname "$0")" && pwd)
WS=$(cd "$HERE/../.." && pwd)
LOG=/tmp/qr_display.log
PUB_LOG=/tmp/qr_pub_serial.log
DISP_PAT='python[0-9.]* .*qr_display_node'
PUB_PAT='python[0-9.]* .*qr_pub_serial_node'
SERIAL_DEV=${SERIAL_DEV:-/dev/ttyACM0}

stop_display() { pids=$(pgrep -f "$DISP_PAT"); [ -n "$pids" ] && kill -9 $pids 2>/dev/null; }
stop_serial()  { pids=$(pgrep -f "$PUB_PAT");  [ -n "$pids" ] && kill -9 $pids 2>/dev/null; }

case "${1:-start}" in
    stop)
        if [ -z "$(pgrep -f "$DISP_PAT")" ] && [ -z "$(pgrep -f "$PUB_PAT")" ]; then
            echo "没有在运行的实例"; exit 0
        fi
        stop_display; stop_serial; sleep 1
        echo "已停止"; exit 0
        ;;
    restart) stop_display; stop_serial; sleep 1 ;;
    start) ;;
    *) echo "用法: $0 [start|restart|stop]"; exit 1 ;;
esac

[ -f /opt/ros/humble/setup.bash ] || { echo "请在容器内运行 (/opt/ros/humble 不存在)"; exit 1; }
source /opt/ros/humble/setup.bash
[ -f "$WS/install/setup.bash" ] || { echo "先编译: cd $WS && colcon build --packages-select qr_display"; exit 1; }
source "$WS/install/setup.bash"

# 显示端
if [ -n "$(pgrep -f "$DISP_PAT")" ]; then
    echo "显示端已在运行, 跳过"
else
    export DISPLAY=:1
    export QT_QPA_PLATFORM=xcb
    # Qt xcb 探测 GL/DRM 在板上会卡死 drm_getunique, 显示端只用 QPainter, 禁用 GL
    export QT_XCB_GL_INTEGRATION=${QT_XCB_GL_INTEGRATION:-none}
    if ! xdpyinfo -display :1 > /dev/null 2>&1; then
        echo "连不上 X server :1 (宿主机 Xorg 没起)"; exit 1
    fi
    xhost +local: > /dev/null 2>&1
    setsid ros2 run qr_display qr_display_node > "$LOG" 2>&1 < /dev/null &
    sleep 2
    # 必须在 Qt 建窗之后, 建窗会把 DPMS 重置回 600s
    xset s off -dpms > /dev/null 2>&1
    sleep 2
    if pgrep -f "$DISP_PAT" > /dev/null; then
        echo "显示端已启动 (日志: $LOG)"
    else
        echo "显示端启动失败, 见 $LOG"; tail -5 "$LOG"; exit 1
    fi
fi

# 扫码端
if [ -n "$(pgrep -f "$PUB_PAT")" ]; then
    echo "扫码端已在运行, 跳过"
elif [ -e "$SERIAL_DEV" ]; then
    setsid ros2 run qr_display qr_pub_serial_node > "$PUB_LOG" 2>&1 < /dev/null &
    sleep 1
    if pgrep -f "$PUB_PAT" > /dev/null; then
        echo "扫码端已启动 (日志: $PUB_LOG)"
    else
        echo "扫码端启动失败, 见 $PUB_LOG"; tail -5 "$PUB_LOG"
    fi
else
    echo "未检测到 $SERIAL_DEV, 跳过扫码端 (插上后: $0 restart)"
fi
