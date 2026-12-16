## 主要下载dockerfile文件配置基础的容器环境

## 容器第一次运行执行以下命令，创建并启动容器（打通 GPU/NPU/雷达/相机与工作空间）

```bash
docker run -it \
  --name humble_rk3576 \
  --net=host --ipc=host --privileged \
  -v /dev:/dev \
  --device=/dev/dri:/dev/dri \
  --group-add video --group-add render \
  -v /usr/lib/librknnrt.so:/usr/lib/librknnrt.so \
  -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
  -v ~/ros2_ws:/ros2_ws \
  rk3576_humble:v1
```

`src/opencv` 是刚开始测试用的。

## 编译

rk3576 直接八核编译会死机，24.04 官方系统没有 swap；建议分配 swap，编译用 1-2 核。


## 宿主机一次性配置：关桌面 + Xorg :1 自启（systemd） 在容器外运行

整段粘贴运行一次（输出 `active` 和 `dimensions: 480x800` 即成功）：

```bash
sudo systemctl disable --now gdm.service gdm3.service 2>/dev/null || true
sudo systemctl set-default multi-user.target

sudo tee /etc/systemd/system/xorg-dsi.service > /dev/null <<'EOF'
[Unit]
Description=Xorg :1 for DSI panel
After=local-fs.target

[Service]
ExecStart=/usr/bin/Xorg :1 -keeptty -novtswitch
ExecStartPost=/bin/sh -c 'sleep 1; DISPLAY=:1 xhost +local: >/dev/null 2>&1 || true'
Restart=on-failure
RestartSec=2

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now xorg-dsi.service
sleep 2
systemctl is-active xorg-dsi.service
DISPLAY=:1 xdpyinfo | grep dimensions
```
