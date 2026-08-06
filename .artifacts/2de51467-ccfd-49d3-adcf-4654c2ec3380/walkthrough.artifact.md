# Walkthrough - Added "THC" Menu to Dashboard

I have successfully added the "THC" menu to the dashboard. This menu allows users to search for THC details by entering a THC number.

## Changes Made

### Environment Configuration
- Added `'thc'` to the `dashBordList` in [environments .dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/environments%20.dart). This ensures the module is recognized by the app's dashboard logic.

### Menu Mapping
- Updated [dash_board_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/home_page/dash_board_controller.dart) to map the "THC" menu name (from API/Menu Access) to the `'thc'` module key.

### Dashboard UI
- Fixed the logic in `dash_board_screen.dart` to correctly include "THC" in the `if/else if` chain within the dashboard grid loop.
- Set the icon for "THC" to `HugeIcons.strokeRoundedDeliveryTruck02`. This icon represents a truck with cargo, matching your request for a truck-with-boxes icon while remaining consistent with the black-stroke style of other dashboard icons (like DRS and POD).

### Search Functionality
- Implemented `thcCustomBottomSheet` in [custom_drawer.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/widgets/dashboard_widgets/custom_drawer.dart). This bottom sheet:
    - Allows users to enter a THC number.
    - Validates that the input is not empty.
    - Uses the `thcNumber` controller from `DashBoardController`.

## Verification Results

### UI Consistency
- The new "THC" card follows the same styling as existing cards like "POD", "Tracking", and "DRS".
- The bottom sheet UI matches the "Arrival" and "Unloading Sheet" search criteria screens.

> [!NOTE]
> Since the `thcDetailsScreen` route is not currently registered in `get_page.dart`'s `getPages` list, I have added a toast message ("THC Details Screen coming soon...") as a placeholder for the search action. Once the details screen is ready and added to the navigation, you can replace this with a `Get.toNamed` call.
