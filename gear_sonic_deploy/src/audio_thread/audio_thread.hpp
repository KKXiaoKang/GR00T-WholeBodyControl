#pragma once

#include <memory>
#include <thread>
#include <atomic>
#include <unitree/robot/g1/audio/g1_audio_client.hpp>

// GCC 9 doesn't support <stop_token> and std::jthread, use a replacement
#if __cplusplus >= 202002L && (!defined(__GNUC__) || __GNUC__ >= 10)
#include <stop_token>
#else
// Simple stop_token replacement for GCC 9
namespace std {
class stop_token {
public:
    bool stop_requested() const { return stop_flag_ && stop_flag_->load(); }
private:
    friend class jthread;
    std::shared_ptr<std::atomic<bool>> stop_flag_;
};

class jthread {
public:
    jthread() : thread_(), stop_flag_(std::make_shared<std::atomic<bool>>(false)) {}
    
    template<typename F>
    jthread(F&& f) : stop_flag_(std::make_shared<std::atomic<bool>>(false)) {
        stop_token token;
        token.stop_flag_ = stop_flag_;
        thread_ = std::thread([f = std::forward<F>(f), token]() mutable {
            f(token);
        });
    }
    
    ~jthread() {
        if (thread_.joinable()) {
            if (stop_flag_) stop_flag_->store(true);
            thread_.join();
        }
    }
    
    jthread(const jthread&) = delete;
    jthread& operator=(const jthread&) = delete;
    jthread(jthread&&) = default;
    jthread& operator=(jthread&&) = default;
    
    void join() { thread_.join(); }
    bool joinable() const { return thread_.joinable(); }
    
private:
    std::thread thread_;
    std::shared_ptr<std::atomic<bool>> stop_flag_;
};
}
#endif

struct AudioCommand {
  bool streaming_data_absent = false;
};

class AudioThread {
 public:
  AudioThread();

  void SetCommand(const AudioCommand& command);

 private:
  void loop(std::stop_token st);

  unitree::robot::g1::AudioClient client_;
  std::jthread thread_;

  std::mutex command_mutex_;
  AudioCommand command_;
  AudioCommand command_last_;
};
