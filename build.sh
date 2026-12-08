# Clone into your ROS 2 workspace
cd ~/ros2_ws/src
git clone https://github.com/<auraecosystem>/NavMap.git

# Build
cd ~/ros2_ws
colcon build --packages-up-to navmap_core navmap_ros navmap_rviz_plugin navmap_tools navmap_examples

# Source workspace
source install/setup.bash
