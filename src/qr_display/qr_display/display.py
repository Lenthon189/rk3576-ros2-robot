#!/usr/bin/env python3
import sys  #系统库用于传递参数给 QApplication
import rclpy
from std_msgs.msg import String
from PySide2.QtWidgets import QApplication, QWidget #QApplicationQt 应用对象（必须有且只有一个）
from PySide2.QtGui import (QFont, QPainter, QBrush, QTextDocument, QTextCursor,
                           QTextBlockFormat, QTextCharFormat)   #字体、绘画、富文本文档
from PySide2.QtCore import Qt, QTimer, QRectF    #值常量，定时器，浮点矩形

class Screen(QWidget):
    def __init__(self):
        super().__init__()
        self.text = ""
        self.setAttribute(Qt.WA_OpaquePaintEvent)   #不透明窗口

    def set_text(self, text):   #记录最新一条
        if text and text != self.text:
            self.text = text
            self.update()

    def paintEvent(self, event):    #Qt 需要update()重绘窗口时自动调用 paintEvent() 方法
        p = QPainter(self)
        p.fillRect(self.rect(), Qt.black)   #填充背景

        # 用 QTextDocument 排版, 才能控制行距 (drawText 的行距改不了)
        doc = QTextDocument()
        doc.setDefaultFont(QFont("Noto Sans CJK SC", 145))    # 字体, 字号(pt)
        doc.setTextWidth(self.width())  #排版宽度
        doc.setPlainText(self.text or "waiting...")

        cur = QTextCursor(doc)  #要更改的文档
        cur.select(QTextCursor.Document)    

        bf = QTextBlockFormat() #段落格式
        bf.setAlignment(Qt.AlignCenter) #居中对齐
        bf.setLineHeight(78.0, 1)        # 行距百分比

        cf = QTextCharFormat()  #字的格式
        cf.setForeground(QBrush(Qt.green))       # 文字颜色,默认是黑色

        cur.mergeBlockFormat(bf)
        cur.mergeCharFormat(cf)

        # drawContents 的 rect 是裁剪窗不是定位点, 移动要靠 translate
        # -84 与行距 78 是在板子 Qt6 上量出来的; Qt5 行框留白可能不同, 见 README
        p.translate(0, -84) #整个画布移动
        doc.drawContents(p, QRectF(0, 84, self.width(), self.height()))


def main():
    app = QApplication(sys.argv)    # 创建应用对象, 传入命令行参数
    screen = Screen()   # 创建窗口对象
    screen_wh = app.primaryScreen().geometry()  #获取显示屏的大小
    screen.setGeometry(screen_wh)   #将这个大小设置为窗口的大小
    screen.show()

    rclpy.init()
    node = rclpy.create_node("qr_display_node")

    #使用ROS2订阅器订阅主题 /qr_data
    node.create_subscription(String, "/qr_data", lambda m: screen.set_text(m.data), 1) 

    #用定时器回调来获取消息
    timer = QTimer()
    timer.timeout.connect(lambda: rclpy.spin_once(node, timeout_sec=0))
    timer.start(45)

    app.exec_()  #启动应用循环


if __name__ == "__main__":
    main()
