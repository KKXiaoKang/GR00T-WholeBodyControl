add_library(audio_thread audio_thread.cpp)
target_include_directories(audio_thread PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(audio_thread PRIVATE unitree_sdk2)

# For GCC 9, use c++2a instead of c++20
if(CMAKE_CXX_COMPILER_ID STREQUAL "GNU" AND CMAKE_CXX_COMPILER_VERSION VERSION_LESS "10.0")
  target_compile_options(audio_thread PRIVATE -std=c++2a)
endif()
