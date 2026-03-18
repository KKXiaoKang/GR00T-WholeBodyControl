/**
 * @file file_sink.hpp
 * @brief Simple CSV file writer used by StateLogger for split-file persistence.
 *
 * Each FileSink manages one output CSV file (e.g. `base_quat.csv`, `q.csv`).
 * It lazily opens the file and writes a header on the first call to
 * `writeLine()`, then appends one timestamped row per call.
 *
 * Header format varies by HeaderType:
 *  - XYZ:        x, y, z columns
 *  - QUATERNION: w, x, y, z columns
 *  - VECTOR:     v0, v1, …, vN columns (sized from the first data span)
 */

#pragma once

#include <array>
#include <cstdint>
#include <fstream>
#include <iomanip>
#include <string>
#include <vector>

// GCC 9 doesn't fully support <span>, use a simple replacement
#if __cplusplus >= 202002L && (!defined(__GNUC__) || __GNUC__ >= 10)
#include <span>
#else
// Simple span replacement for GCC 9
#include <array>
#include <type_traits>
namespace std {
template<typename T>
class span {
public:
    span() : data_(nullptr), size_(0) {}
    span(T* data, size_t size) : data_(data), size_(size) {}
    span(const std::vector<typename std::remove_const<T>::type>& vec) : data_(const_cast<T*>(vec.data())), size_(vec.size()) {}
    template<size_t N>
    span(T (&arr)[N]) : data_(arr), size_(N) {}
    // Constructor from std::array (non-const)
    template<size_t N>
    span(std::array<typename std::remove_const<T>::type, N>& arr) : data_(const_cast<T*>(arr.data())), size_(N) {}
    // Constructor from std::array (const)
    template<size_t N>
    span(const std::array<typename std::remove_const<T>::type, N>& arr) : data_(const_cast<T*>(arr.data())), size_(N) {}
    // Conversion from span<U> to span<const U> (where U is non-const and T is const)
    template<typename U>
    span(const span<U>& other, 
         typename std::enable_if<
             std::is_same<typename std::remove_const<T>::type, typename std::remove_const<U>::type>::value && 
             std::is_const<T>::value && 
             !std::is_const<U>::value
         >::type* = nullptr)
        : data_(other.data()), size_(other.size()) {}
    
    T* data() const { return data_; }
    size_t size() const { return size_; }
    bool empty() const { return size_ == 0; }
    T& operator[](size_t idx) const { return data_[idx]; }
    T* begin() const { return data_; }
    T* end() const { return data_ + size_; }
    
private:
    T* data_;
    size_t size_;
};

// Deduction guides for C++17 class template argument deduction
template<typename T>
span(const std::vector<T>&) -> span<const T>;

template<typename T>
span(std::vector<T>&) -> span<T>;

template<typename T, size_t N>
span(const std::array<T, N>&) -> span<const T>;

template<typename T, size_t N>
span(std::array<T, N>&) -> span<T>;

template<typename T, size_t N>
span(T (&)[N]) -> span<T>;
}
#endif

/**
 * @class FileSink
 * @brief Writes timestamped rows to a single CSV file for one signal type.
 */
class FileSink {
public:
  enum class HeaderType {
    XYZ,
    QUATERNION,
    VECTOR,
  };

  FileSink(bool enable_csv, std::string csv_dir, const std::string& file_prefix, const std::string& header_prefix, HeaderType type);
  void writeLine(std::uint64_t index, double t_ms, double t_realtime_ms, double t_monotonic_ms, double ros_timestamp, const std::span<const double>& arr);

private:
  std::string path_;
  std::string header_prefix_;
  std::ofstream file_;
  HeaderType type_;
  bool header_written = false;

  static bool fileIsEmpty(const std::string& path);
  void open();
  void writeHeaderCommon();
  void writeHeaderIfNecessary(std::size_t vector_size);
};

