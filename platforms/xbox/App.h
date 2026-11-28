#pragma once

#include "pch.h"
#include "App.g.h"

namespace winrt::BackyardLauncher::implementation {
struct App : AppT<App> {
    App();
    void OnLaunched(Windows::ApplicationModel::Activation::LaunchActivatedEventArgs const&);

private:
    fire_and_forget LoadGame(Windows::UI::Xaml::Controls::Grid grid,
                             Windows::UI::Xaml::Controls::TextBlock status);
};
}

namespace winrt::BackyardLauncher::factory_implementation {
struct App : AppT<App, implementation::App> {};
}
