#include "App.h"


using namespace winrt;
using namespace Windows::UI::Xaml;
using namespace Windows::UI::Xaml::Controls;
using GameWebView = Microsoft::UI::Xaml::Controls::WebView2;

namespace winrt::BackyardLauncher::implementation {
App::App() {
    RequiresPointerMode(ApplicationRequiresPointerMode::WhenRequested);
}

void App::OnLaunched(Windows::ApplicationModel::Activation::LaunchActivatedEventArgs const&) {
    auto window = Window::Current();
    Grid grid;
    TextBlock status;
    status.Text(L"Loading Genevieve's Backyard…");
    status.HorizontalAlignment(HorizontalAlignment::Center);
    status.VerticalAlignment(VerticalAlignment::Center);
    status.TextWrapping(TextWrapping::Wrap);
    grid.Children().Append(status);
    window.Content(grid);
    window.Activate();
    LoadGame(grid, status);
}

fire_and_forget App::LoadGame(Grid grid, TextBlock status) {
    const auto lifetime = get_strong();
    wchar_t const* step = L"Could not load the game's interface. ";
    try {
        ResourceDictionary resources;
        resources.MergedDictionaries().Append(Microsoft::UI::Xaml::Controls::XamlControlsResources{});
        Resources(resources);

        step = L"Could not start the game's browser. ";
        GameWebView view;
        co_await view.EnsureCoreWebView2Async();
        auto browser = view.CoreWebView2();
        browser.SetVirtualHostNameToFolderMapping(
            L"backyard.local", L"WebCode",
            Microsoft::Web::WebView2::Core::CoreWebView2HostResourceAccessKind::DenyCors);
        browser.Settings().AreDefaultContextMenusEnabled(false);
        view.NavigationCompleted([status](auto const&, auto const& result) {
            if (result.IsSuccess()) {
                status.Visibility(Visibility::Collapsed);
            } else {
                status.Text(L"The game page failed to open.");
            }
        });
        grid.Children().InsertAt(0, view);
        view.Source(Windows::Foundation::Uri(L"https://backyard.local/index.html"));
        view.Focus(FocusState::Programmatic);
    } catch (hresult_error const& error) {
        status.Text(hstring(step) + error.message());
    }
}
}

#include "module.g.cpp"

int __stdcall wWinMain(HINSTANCE, HINSTANCE, PWSTR, int) {
    winrt::init_apartment();
    Application::Start([](auto&&) { winrt::make<winrt::BackyardLauncher::implementation::App>(); });
    return 0;
}
