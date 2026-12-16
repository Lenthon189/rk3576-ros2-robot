# qr_display

扫码结果显示功能包（ament_python）。`qr_display_node` 订阅 `/qr_data` 全屏显示；`qr_pub_serial_node` 读串口扫码模块并发布 `/qr_data`。

## 可执行入口

| 入口 | 模块 | 说明 |
|---|---|---|
| `qr_display_node` | `qr_display.display` | 显示端：订阅 `/qr_data`（`std_msgs/String`），全屏 480x800 |
| `qr_pub_serial_node` | `qr_display.pub_serial` | 扫码端：读 `/dev/ttyACM0`，发布 `/qr_data` |

## 依赖

- ROS 2：`rclpy`、`std_msgs`
- 系统：`python3-pyside2.qtcore` / `qtgui` / `qtwidgets`、`fonts-noto-cjk`、`x11-utils`、`x11-xserver-utils`、`procps`、`python3-serial`

镜像 `rk3576_humble:v1` 的 Dockerfile 第 2、4 段已装好。

## 配置

| 项 | 位置 | 默认值 |
|---|---|---|
| 话题 | `display.py` / `pub_serial.py` | `/qr_data`（`std_msgs/String`） |
| 节点名 | 同上 | `qr_display_node` / `qr_pub_serial_node` |
| 串口 | `pub_serial.py` | `/dev/ttyACM0`，9600，8N1，`read_until(b'\r')` |
| 字体 | `display.py` `setDefaultFont` | `Noto Sans CJK SC`，145 pt |
| 颜色 | `display.py` | 文字 `Qt.green`，背景黑 |
| 行距 / 纵向偏移 | `display.py` | `setLineHeight(78.0, 1)` / `p.translate(0, -84)`（板子 Qt6 上量的，Qt5 首次要核对） |
| X 显示 | `run.sh` | `DISPLAY=:1`、`QT_QPA_PLATFORM=xcb`、`QT_XCB_GL_INTEGRATION=none` |
| 日志 | `run.sh` | `/tmp/qr_display.log`、`/tmp/qr_pub_serial.log` |
| 串口设备检测 | `run.sh` `SERIAL_DEV` | `/dev/ttyACM0` |
| 无消息时 | `display.py` | 显示 `waiting...` |

前置：宿主机 Xorg `:1` 在跑（`DISPLAY=:1 xdpyinfo | grep dimensions` → 480x800）；首次使用的宿主机一次性配置（关桌面 + 自启）见仓库根 `README.md` 的“宿主机一次性配置”一节。

## 使用

容器内：

```bash
source /opt/ros/humble/setup.bash
cd /ros2_ws && colcon build --packages-select qr_display

/ros2_ws/src/qr_display/run.sh            # 一键启动：显示端 + 扫码端
/ros2_ws/src/qr_display/run.sh restart    # 重启两者
/ros2_ws/src/qr_display/run.sh stop       # 停止两者
```

- 显示端 `qr_display_node`：后台起，日志 `/tmp/qr_display.log`
- 扫码端 `qr_pub_serial_node`：仅当 `/dev/ttyACM0` 存在才起，日志 `/tmp/qr_pub_serial.log`；没插模块时提示“未检测到 /dev/ttyACM0, 跳过扫码端”，插上后 `run.sh restart`
- 也可单独起扫码端：`ros2 run qr_display qr_pub_serial_node`

宿主机（容器外）：

```bash
docker exec humble_rk3576 /ros2_ws/src/qr_display/run.sh restart
docker exec -it humble_rk3576 bash
```

测试（不发码）：

```bash
ros2 topic pub --once /qr_data std_msgs/msg/String "{data: '452+321+254+312'}"
```

预期：屏幕从 `waiting...` 变成四行 `452+` / `321+` / `254+` / `312`，铺满 480x800。

## 排错

```bash
tail -f /tmp/qr_display.log
ros2 node list
ros2 topic echo /qr_data
```

| 现象 | 原因 |
|---|---|
| `连不上 X server :1` | 宿主机 Xorg 没跑（`DISPLAY=:1 xdpyinfo` 确认） |
| `X11 connection broke` | Xorg 重启/挂了，`run.sh restart` |
| `SerialException: could not open port /dev/ttyACM0` | 扫码模块没插或设备名不同 |
| `未检测到 /dev/ttyACM0, 跳过扫码端` | 扫码模块没插；插上后 `run.sh restart` |
