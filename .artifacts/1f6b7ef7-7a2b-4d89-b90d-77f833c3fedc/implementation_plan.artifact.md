# Implementation Plan - THC Submit Full API Integration

The user wants to upgrade the THC submission process to use the more comprehensive `PrepareTHCFull` API.

## User Review Required

> [!IMPORTANT]
> The new API requires many additional fields. I will map as much data as possible from the existing models (`VehicleDetailItem`, `DriverDetailsData`, `AvailableMFItem`). For fields not currently available in the UI or models (like `pan_No`, `seal`, `outRemark`), I will use default or empty values as per the sample provided.

## Proposed Changes

### API & Models

#### [MODIFY] [tmsapp_api.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/utils/tmsapp_api.dart)
- Add `static String prepareTHCFull = '${baseUrl}V1/Operation/PrepareTHCFull';`

#### [NEW] [prepare_thc_full_model.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/model/thc_model/thc_generate/prepare_thc_full_model.dart)
- Create `PrepareTHCFullRequest` and `TcListItem` classes based on the provided JSON structure.

### Controller

#### [MODIFY] [thc_generate_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/thc_page/thc_generate_controller.dart)
- Update `submitTHC()` to:
    - Calculate totals for packages, weight, and dockets from `selectedManifests`.
    - Map `selectedManifests` to `TcListItem` objects.
    - Populate vehicle and driver details from the reactive variables `vehicleDetails` and `driverDetails`.
    - Use `ApiService.prepareTHCFull` for the network request.

## Verification Plan

### Manual Verification
- Attempt to generate a THC with multiple manifests.
- Verify through logs that the payload structure matches the requirement.
- Confirm successful response from the server (Status 200).
