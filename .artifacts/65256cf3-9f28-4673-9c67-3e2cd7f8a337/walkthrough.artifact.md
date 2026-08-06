# Walkthrough - THC Generate Screen Implementation

I have successfully implemented the **THC Generate** screen, replacing the simple search bottom sheet with a full form as requested.

## Changes Made

### Navigation & Routes
- Added `thcGenerateScreen` to [app_routes.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/app_routes.dart).
- Registered the route with its binding and screen in [get_page.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/get_page.dart).
- Updated [dash_board_screen.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/home_page/dash_board_screen.dart) to navigate to the new screen when the "THC" menu is tapped.
- Added `thc` to `DashBordMenuEnum`.

### THC Generate Module
- **Controller**: Implemented [THCGenerateController](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/thc_page/thc_generate_controller.dart) to handle:
    - Date picking.
    - Vendor Type, Vendor, and Vehicle fetching logic.
    - Manifest fetching and selection logic.
    - Form validation and submission.
- **Screen**: Implemented [THCGenerateScreen](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/thc_page/thc_generate_screen.dart) using custom widgets:
    - Form fields for THC Date, Route Name, Vendor Type, Vendor, and Vehicle.
    - Manual entry fields for Driver Name, Mobile Number, and Loading Supervisor.
    - A scrollable list of available manifests with selection capability.
- **Binding**: Implemented [THCGenerateBinding](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/thc_page/thc_generate_binding.dart).

### Models & API
- Created [prepare_thc_model.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/model/thc_model/thc_generate/prepare_thc_model.dart) for the request payload.
- Created [available_mf_model.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/model/thc_model/thc_generate/available_mf_model.dart) for manifest listing.
- Added `prepareTHC` and `availableManifestInTHC` endpoints to [tmsapp_api.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/utils/tmsapp_api.dart).

### API Updates
- **Vendor Type API**: Updated to use `routeMode: "S"` and `moduleID: ""`.
- **MF List API**: Replaced `AvailableManifestInTHC` with `GetMFListFromRouteInTHC`.
    - Now triggered dynamically when a route is selected.
    - Passes the combined `myRouteCode:myRouteName` to the `location` field.
    - Uses the updated `thcDate` format (`dd MMMM yyyy`).
- **Tripsheet & Driver APIs**: Added `GetTripsheetNo` and `GetTripSheetDriverDetails`.
    - Selecting a vehicle automatically fetches the associated Tripsheet number.
    - If a Tripsheet is found, it automatically fetches and populates the **Driver Name** and **Mobile Number**.
    - The **Tripsheet No** is displayed as a read-only field in the UI for verification.
    - Added logic to handle list responses and ignore dummy `"--Select--"` values from the API.

## Verification Results

### UI Components
- Form fields are laid out logically according to the provided requirements.
- Uses existing custom components (`TmsText`, `Dropdown`, `TmsButton`) for consistency.
- Responsive design with `SingleChildScrollView`.

### Logic
- Selection of "Market" vendor type (XX) correctly swaps dropdowns for manual text fields.
- Submitting requires validation of all mandatory fields and at least one manifest selection.
- Dates are formatted for API consumption.

> [!NOTE]
> Ensure the actual API endpoints match the ones added to `ApiService`.
