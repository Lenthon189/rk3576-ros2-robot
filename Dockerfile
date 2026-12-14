FROM ros:humble
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    ros-humble-desktop \
    vim git wget curl python3-pip python3-opencv \
    python3-colcon-common-extensions \
    libgl1-mesa-dri libgl1-mesa-glx libegl1-mesa libgles2-mesa \
    mesa-utils usbutils net-tools iputils-ping \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --no-cache-dir rknn-toolkit-lite2

WORKDIR /ros2_ws
RUN echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc
CMD ["bash"]
