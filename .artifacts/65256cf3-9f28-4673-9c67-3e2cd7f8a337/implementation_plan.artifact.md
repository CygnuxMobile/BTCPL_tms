# Implementation Plan - THC API Integration (Tripsheet & Driver Details)

Integrate additional API calls to fetch Tripsheet numbers based on Vehicle selection and automatically populate Driver details from the Tripsheet.

## Proposed Changes

### API Service
#### [MODIFY] [tmsapp_api.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/utils/tmsapp_api.dart)
- Added `getTripsheetNo` and `getTripSheetDriverDetails` endpoints.

### THC Generate Module
#### [MODIFY] [thc_generate_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/thc_page/thc_generate_controller.dart)
- Add observable for `tripsheetNo`.
- Implement `fetchTripsheetNo(String vehicleNo)`:
    - Calls `ApiService.getTripsheetNo`.
    - If a Tripsheet is found, calls `fetchTripSheetDriverDetails`.
- Implement `fetchTripSheetDriverDetails(String tripsheetNo)`:
    - Calls `ApiService.getTripSheetDriverDetails`.
    - Auto-populates `driverNameController` and `mobileNoController`.
- Update `fetchVehicleDetails` to trigger `fetchTripsheetNo`.
- Ensure `fetchVendors` uses the correct parameters as per user's curl (Location and Username).

#### [NEW] [tripsheet_details_model.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/model/thc_model/thc_generate/tripsheet_details_model.dart)
- Define models for Tripsheet number and Tripsheet Driver details.

## Verification Plan
- Select a Vehicle in the THC Generate screen.
- Verify that the Tripsheet number is fetched.
- Verify that Driver Name and Mobile Number are automatically filled if a Tripsheet exists.
