#include "flutter_window.h"

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <ole2.h>
#include <shellapi.h>

#include <algorithm>
#include <cwctype>
#include <optional>

#include "utils.h"

#include "flutter/generated_plugin_registrant.h"

namespace {

std::wstring SingleFile(IDataObject* data) {
  FORMATETC format{CF_HDROP, nullptr, DVASPECT_CONTENT, -1, TYMED_HGLOBAL};
  STGMEDIUM medium{};
  if (FAILED(data->GetData(&format, &medium))) return {};

  auto files = reinterpret_cast<HDROP>(medium.hGlobal);
  std::wstring path;
  if (DragQueryFileW(files, 0xFFFFFFFF, nullptr, 0) == 1) {
    const UINT length = DragQueryFileW(files, 0, nullptr, 0);
    path.resize(length + 1);
    path.resize(DragQueryFileW(files, 0, path.data(), length + 1));
  }
  ReleaseStgMedium(&medium);
  const auto attributes = GetFileAttributesW(path.c_str());
  if (attributes == INVALID_FILE_ATTRIBUTES ||
      (attributes & FILE_ATTRIBUTE_DIRECTORY)) return {};
  const auto dot = path.find_last_of(L'.');
  if (dot == std::wstring::npos) return {};
  auto extension = path.substr(dot);
  std::transform(extension.begin(), extension.end(), extension.begin(),
                 [](wchar_t c) { return static_cast<wchar_t>(std::towlower(c)); });
  return extension == L".json" || extension == L".asset" || extension == L".txt"
             ? path
             : std::wstring{};
}

class EditorDropTarget final : public IDropTarget {
 public:
  EditorDropTarget(HWND window, flutter::BinaryMessenger* messenger)
      : window_(window),
        channel_(messenger, "sekai_text/windows_drop",
                 &flutter::StandardMethodCodec::GetInstance()) {
    channel_.SetMethodCallHandler([this](const auto& call, auto result) {
      if (call.method_name() != "setEnabled") {
        result->NotImplemented();
        return;
      }
      const auto* enabled = std::get_if<bool>(call.arguments());
      enabled_ = enabled && *enabled;
      result->Success();
    });
  }

  HRESULT STDMETHODCALLTYPE QueryInterface(REFIID iid, void** object) override {
    if (iid != IID_IUnknown && iid != IID_IDropTarget) {
      *object = nullptr;
      return E_NOINTERFACE;
    }
    *object = static_cast<IDropTarget*>(this);
    AddRef();
    return S_OK;
  }

  ULONG STDMETHODCALLTYPE AddRef() override { return ++references_; }

  ULONG STDMETHODCALLTYPE Release() override {
    const auto remaining = --references_;
    if (!remaining) delete this;
    return remaining;
  }

  HRESULT STDMETHODCALLTYPE DragEnter(IDataObject* data, DWORD, POINTL point,
                                     DWORD* effect) override {
    path_ = enabled_ ? SingleFile(data) : std::wstring{};
    return DragOver(0, point, effect);
  }

  HRESULT STDMETHODCALLTYPE DragOver(DWORD, POINTL point, DWORD* effect) override {
    if (!enabled_ || path_.empty() || !(*effect & DROPEFFECT_COPY)) {
      *effect = DROPEFFECT_NONE;
      return S_OK;
    }
    *effect = DROPEFFECT_COPY;
    const bool upper = IsUpper(point);
    if (last_upper_ != upper) {
      last_upper_ = upper;
      Send("hover", upper);
    }
    return S_OK;
  }

  HRESULT STDMETHODCALLTYPE DragLeave() override {
    if (last_upper_.has_value()) channel_.InvokeMethod("leave", nullptr);
    last_upper_.reset();
    path_.clear();
    return S_OK;
  }

  HRESULT STDMETHODCALLTYPE Drop(IDataObject*, DWORD, POINTL point,
                                DWORD* effect) override {
    if (enabled_ && !path_.empty() && (*effect & DROPEFFECT_COPY)) {
      *effect = DROPEFFECT_COPY;
      Send("drop", IsUpper(point));
      last_upper_.reset();
      path_.clear();
    } else {
      *effect = DROPEFFECT_NONE;
      DragLeave();
    }
    return S_OK;
  }

 private:
  ~EditorDropTarget() { channel_.SetMethodCallHandler(nullptr); }

  bool IsUpper(POINTL point) const {
    POINT client{point.x, point.y};
    RECT bounds{};
    ScreenToClient(window_, &client);
    GetClientRect(window_, &bounds);
    return client.y < bounds.bottom / 2.0;
  }

  void Send(const char* method, bool upper) {
    using flutter::EncodableValue;
    channel_.InvokeMethod(method, std::make_unique<EncodableValue>(
        flutter::EncodableMap{
            {EncodableValue("path"), EncodableValue(Utf8FromUtf16(path_.c_str()))},
            {EncodableValue("upper"), EncodableValue(upper)},
        }));
  }

  HWND window_;
  flutter::MethodChannel<flutter::EncodableValue> channel_;
  ULONG references_ = 1;
  bool enabled_ = false;
  std::wstring path_;
  std::optional<bool> last_upper_;
};

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  const HWND view = flutter_controller_->view()->GetNativeWindow();
  SetChildContent(view);
  auto* target = new EditorDropTarget(view, flutter_controller_->engine()->messenger());
  if (SUCCEEDED(RegisterDragDrop(view, target))) drop_window_ = view;
  target->Release();

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (drop_window_) {
    RevokeDragDrop(drop_window_);
    drop_window_ = nullptr;
  }
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
