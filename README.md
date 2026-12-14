## 主要下载dockerfile文件配置基础的容器环境
## 容器第一次运行执行以下命令，创建并启动容器（打通 GPU/NPU/雷达/相机与工作空间)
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
  ## src/下的文件是刚开始测试用的
  
