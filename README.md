## 主要下载dockerfile文件配置基础的容器环境
## 容器第一次运行执行以下命令，创建并启动容器（打通 GPU/NPU/雷达/相机与工作空间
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
  ## src/opencv文件是刚开始测试用的
  ## 编译问题
如果在rk7576上直接八核编译的话会死机，24.04官方系统是没有swap虚拟空间的建议分配一下，然后编译的时候可以用一两个核心
  
