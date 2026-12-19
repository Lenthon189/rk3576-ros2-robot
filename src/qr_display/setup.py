from setuptools import find_packages, setup

package_name = 'qr_display'

setup(
    name=package_name,
    version='0.0.0',
    packages=find_packages(exclude=['test']),
    data_files=[
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
    ],
    package_data={'': ['py.typed']},
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='root',
    maintainer_email='2842863771@qq.com',
    description='泰山派扫码显示: 串口扫码发布 /qr_data, Qt 显示端',
    license='TODO: License declaration',
    extras_require={
        'test': [
            'pytest',
        ],
    },
    entry_points={
        'console_scripts': [
            'qr_display_node = qr_display.src.display:main',
        'qr_pub_serial_node = qr_display.src.pub_serial:main'
        ],
    },
)
