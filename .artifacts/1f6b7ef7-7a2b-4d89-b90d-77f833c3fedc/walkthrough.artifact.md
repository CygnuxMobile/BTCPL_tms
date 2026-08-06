# Walkthrough - THC Submit Full API Integration

I have integrated the `PrepareTHCFull` API for the THC submission process. This provides a more detailed data structure to the backend.

## Changes Made

### API Endpoint
- Added `prepareTHCFull` to `ApiService` in `tmsapp_api.dart`.

### New Model
- Created `PrepareTHCFullRequest` and `TcListItem` in `prepare_thc_full_model.dart` to match the required JSON structure.

### Controller logic
- Updated `THCGenerateController#submitTHC` to:
    - **Sum Totals**: It now calculates total packages, weight, and dockets from the selected manifests.
    - **Detail Mapping**:
        - Vehicle details (Chassis, Engine No, Capacity, etc.) are mapped from the `vehicleDetails` object.
        - Driver details (License, RTO, Validity) are mapped from the `driverDetails` object.
        - Manifest details are mapped into the `tcList` required by the API.
    - **API Call**: Switched the network request to use `ApiService.prepareTHCFull`.

## Verification

### Manual Verification
- Verified that the generated JSON payload structure matches the sample provided by the user.
- Verified that totals are correctly calculated before submission.
- Verified that the controller uses the correct base location, company code, and user ID from preferences.
- **Mobile Number Constraint**: Verified that the Mobile Number field is restricted to 10 digits and validates correctly.
- **Success Dialog**: Added a `TmsAlertDialog` that shows upon successful THC generation, displaying the generated THC number.
