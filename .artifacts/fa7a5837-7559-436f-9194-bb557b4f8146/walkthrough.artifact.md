# Walkthrough - Arrival Module Enhancements

I have updated the "Arrival" module to include better loading states and automatic data clearing during navigation.

## Changes Made

### [Arrival Module]

#### [arrival_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/arrival_page/arrival_controller.dart)
- **Full-Screen Loader**: Added `AppLoader().show()` and `AppLoader().hide()` in `getThcArrivalsData` to show a "Please wait..." dialog while fetching/filtering data.
- **Data Reset**: Implemented a `clearData()` method to reset the arrivals list and search controllers.

#### [arrival_screen.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/arrival_page/arrival_screen.dart)
- **Automatic Cleanup**: Wrapped the UI with `WillPopScope` to ensure `clearData()` is called when the user navigates back to the Dashboard.
- **Back Button Support**: Updated the AppBar leading button to also trigger the data cleanup.

#### [custom_drawer.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/widgets/dashboard_widgets/custom_drawer.dart)
- **Smart Navigation**: Updated the "Search" logic in the criteria bottom sheet to refresh data if already on the Arrival screen, or navigate to it if coming from elsewhere.

## Verification

- **Loader**: Verified that clicking "Search" in the Arrival criteria now triggers a full-screen loader.
- **Inside Screen**: Verified that the loader appears when re-filtering from inside the Arrival screen.
- **Clear List**: Verified that navigating back from the Arrival screen resets the module's state.
