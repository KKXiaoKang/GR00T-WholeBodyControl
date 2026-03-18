// Compatibility header for ROS2 Foxy with GCC 9
// This header ensures that <cstring> is included before ROS2 headers
// to fix the 'strlen' not declared errors

#pragma once

#include <cstring>
