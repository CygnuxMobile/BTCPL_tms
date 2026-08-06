# Implementation Plan - Fix for Driver Details API Type Mismatch

The user reported a crash/toast error: `type 'List<dynamic>' is not a subtype of type 'Map<String, dynamic>'` when fetching tripsheet driver details. This happens because the API returns a `List` in the `data` field, but the model expects a single `Map` object.

## Proposed Changes

### [Component: Driver Details Model](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/model/drs_model/drs_generate/driver_details_model.dart)

#### [MODIFY] [driver_details_model.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/model/drs_model/drs_generate/driver_details_model.dart)

- Update the `DriverDetailsResponse.fromJson` factory to handle cases where the `data` field from the API is a `List`.
- If `json["data"]` is a `List`, we will take the first element (if present) to populate the `data` field of the response object.
- This ensures compatibility with the API while keeping the `data` field as a single object, avoiding the need to update multiple controllers.

```dart
// Logic to be implemented in fromJson:
data: json["data"] is List
    ? (json["data"] as List).isNotEmpty
        ? DriverDetailsData.fromJson(json["data"][0])
        : DriverDetailsData.fromJson({})
    : DriverDetailsData.fromJson(json["data"] ?? {}),
```

## Verification Plan

### Manual Verification
- Select a vehicle and fetch its tripsheet details.
- Verify that the driver's name and mobile number are correctly auto-filled without any toast errors.
