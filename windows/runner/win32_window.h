#ifndef RUNNER_WIN32_WINDOW_H_
#define RUNNER_WIN32_WINDOW_H_

#include <windows.h>

#include <functional>
#include <memory>
#include <string>

#include "flutter_windows.h"

// A class encapsulating a high DPI-aware Win32 window. It is intended to be
// used as a base class for windows that host a Flutter view or dialog.
class Win32Window {
 public:
  struct Point {
    unsigned int x;
    unsigned int y;
    Point(unsigned int x, unsigned int y) : x(x), y(y) {}
  };

  struct Size {
    unsigned int width;
    unsigned int height;
    Size(unsigned int width, unsigned int height)
        : width(width), height(height) {}
  };

  Win32Window();
  virtual ~Win32Window();

  // Creates and shows this window.
  //
  // Returns false if the window couldn't be created.
  bool Create(const std::wstring& title, const Point& origin,
              const Size& size);

  // Show the window.
  bool Show();

  // Release the window's resources.
  void Destroy();

  // Whether the window should quit the app when it is closed.
  void SetQuitOnClose(bool quit_on_close);

  bool quit_on_close() const { return quit_on_close_; }

  // Inserts |content| into the window's client area.
  void SetChildContent(HWND content);

  HWND GetHandle();

  // Sets the window title.
  void SetWindowTitle(const std::wstring& title);

  // Gets the window title.
  std::wstring GetWindowTitle();

  // Returns the bounds of the current client area, in pixels.
  RECT GetClientArea();

 protected:
  // Processes and routes incoming messages.
  virtual bool OnCreate();

  // Processes and routes incoming messages.
  virtual void OnDestroy();

  virtual LRESULT MessageHandler(HWND window, UINT const message,
                                 WPARAM const wparam,
                                 LPARAM const lparam) noexcept;

  HWND window_handle() { return window_handle_; }

  WNDPROC win32_window_proc_ = nullptr;

  HWND child_content_ = nullptr;

 private:
  friend class WindowClassRegistrar;
  static LRESULT CALLBACK WndProc(HWND const window, UINT const message,
                                  WPARAM const wparam,
                                  LPARAM const lparam) noexcept;
  static Win32Window* GetThisFromHandle(HWND const window) noexcept;

  bool quit_on_close_ = false;

  HWND window_handle_ = nullptr;
  std::wstring window_class_name_;
  std::wstring window_title_;
};

#endif  // RUNNER_WIN32_WINDOW_H_
