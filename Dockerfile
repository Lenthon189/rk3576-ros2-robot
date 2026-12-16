FROM ros:humble

ENV DEBIAN_FRONTEND=noninteractive

# 1. 基础环境与 GPU/NPU 依赖（保持不变，命中原有缓存）
RUN apt-get update && apt-get install -y \
    ros-humble-desktop \
    vim git wget curl python3-pip python3-opencv \
    python3-colcon-common-extensions \
    libgl1-mesa-dri libgl1-mesa-glx libegl1-mesa libgles2-mesa \
    mesa-utils usbutils net-tools iputils-ping \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --no-cache-dir rknn-toolkit-lite2

# 2. SLAM 建图、Nav2 导航、相机工具、串口通信与 CycloneDDS（保持不变，命中缓存）
RUN apt-get update && apt-get install -y \
    ros-humble-slam-toolbox \
    ros-humble-navigation2 \
    ros-humble-nav2-bringup \
    ros-humble-vision-msgs \
    ros-humble-rmw-cyclonedds-cpp \
    libopencv-dev \
    v4l-utils \
    python3-serial \
    libserial-dev \
    && rm -rf /var/lib/apt/lists/*

# 3. 新增：镭神雷达 (lslidar_ros2) 驱动依赖
RUN apt-get update && apt-get install -y \
    ros-humble-diagnostic-updater \
    libpcap-dev \
    && rm -rf /var/lib/apt/lists/*

# 4. 新增：扫码显示 (src/qr_display) 依赖 —— Qt5 绑定、中文字体、X 工具
RUN apt-get update && apt-get install -y \
    python3-pyside2.qtcore \
    python3-pyside2.qtgui \
    python3-pyside2.qtwidgets \
    fonts-noto-cjk \
    x11-utils \
    x11-xserver-utils \
    procps \
    && rm -rf /var/lib/apt/lists/*

# 5. 雷达 (lslidar_ros2) 依赖
RUN apt-get update && apt-get install -y \
    libpcl-dev \
    ros-humble-pcl-conversions \
    libyaml-cpp-dev \
    libeigen3-dev \
    libboost-thread-dev \
    ros-humble-ament-index-cpp \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /ros2_ws

ENV RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
RUN echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc && \
    echo "if [ -f /ros2_ws/install/setup.bash ]; then source /ros2_ws/install/setup.bash; fi" >> ~/.bashrc

CMD ["bash"]
