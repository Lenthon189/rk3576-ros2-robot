import rclpy
from std_msgs.msg import String  # 使用ROS2
import serial


def main():
    node, pub = ros_init("qr_pub_serial_node", "/qr_data") 
    ser = serial.Serial('/dev/ttyACM0', 9600 , timeout=0.1)  
    while rclpy.ok():
        data = ser.read_until(b'\r').decode('utf-8', errors='ignore').strip()
        if data:  
            msg = String()
            msg.data = data
            pub.publish(msg)  # 发布消息
            print(f"Published: {data}")
        else:
            continue
    node.destroy_node()
    rclpy.shutdown()


def ros_init(node_name, topic_name):
    rclpy.init()
    node = rclpy.create_node(node_name)  # 创建节点
    pub = node.create_publisher(String, topic_name, 1)  # 创建发布者
    return node, pub


if __name__ == "__main__":
    main()

    