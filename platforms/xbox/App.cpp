#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#undef GetCurrentTime
#include <unknwn.h>
#include <winrt/Windows.ApplicationModel.Activation.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.UI.Xaml.h>
#include <winrt/Windows.UI.Xaml.Controls.h>
#include <winrt/Microsoft.UI.Xaml.Controls.h>
#include <winrt/Microsoft.Web.WebView2.Core.h>
#include "App.g.h"

using namespace winrt;
using namespace Windows::UI::Xaml;
using namespace Windows::UI::Xaml::Controls;
using GameWebView = Microsoft::UI::Xaml::Controls::WebView2;

namespace winrt::BackyardLauncher::implementation {
struct App : AppT<App> {
    App() {
        RequiresPointerMode(ApplicationRequiresPointerMode::WhenRequested);
        Resources().MergedDictionaries().Append(Microsoft::UI::Xaml::Controls::XamlControlsResources{});
    }

    void OnLaunched(Windows::ApplicationModel::Activation::LaunchActivatedEventArgs const&) {
        auto window = Window::Current();
        Grid grid;
        TextBlock status;
        status.Text(L"Loading Genevieve's Backyard…");
        grid.Children().Append(status);
        window.Content(grid);
        window.Activate();
        LoadGame(grid, status);
    }

private:
    fire_and_forget LoadGame(Grid grid, TextBlock status) {
        const auto lifetime = get_strong();
        try {
            GameWebView view;
            co_await view.EnsureCoreWebView2Async();
            auto browser = view.CoreWebView2();
            browser.SetVirtualHostNameToFolderMapping(
                L"backyard.local", L"WebCode",
                Microsoft::Web::WebView2::Core::CoreWebView2HostResourceAccessKind::DenyCors);
            browser.Settings().AreDefaultContextMenusEnabled(false);
            view.NavigationCompleted([status](auto const&, auto const& result) {
                if (!result.IsSuccess()) {
                    status.Text(L"The game page failed to open.");
                }
            });
            grid.Children().Clear();
            grid.Children().Append(view);
            view.Source(Windows::Foundation::Uri(L"https://backyard.local/index.html"));
            view.Focus(FocusState::Programmatic);
        } catch (hresult_error const& error) {
            status.Text(hstring(L"Could not start the game's browser. ") + error.message());
        }
    }
};
}

namespace winrt::BackyardLauncher::factory_implementation {
struct App : AppT<App, implementation::App> {};
}

#include "module.g.cpp"

int __stdcall wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    winrt::init_apartment();
    Application::Start([](auto&&) { winrt::make<winrt::BackyardLauncher::implementation::App>(); });
    return 0;
}
