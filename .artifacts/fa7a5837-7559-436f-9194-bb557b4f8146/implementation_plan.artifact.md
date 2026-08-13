# Implementation Plan - Support Direct Docket Manifesting (No Box IDs)

The user wants to update the Manifest module to support dockets that don't have associated Box IDs (empty `bcserials`). These dockets should be shown directly in the list, bypass the scan dialog, and be fully submitted.

## Proposed Changes

### [Manifest Module]

#### [MODIFY] [manifest_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/manifest_page/manifest_controller.dart)
- **Allow Empty Serials**: In `checkValidSerialData`, remove the check that rejects dockets with empty `bcserials`.
- **Handle Submission Logic**: Update `docketManifestAdd` to:
    - Handle cases where `bcserials` is empty by using `totalPkg` and `actuwt` directly.
    - Fix the current bug where serials from all dockets were being incorrectly counted against the global list size for `packagesLb`.
- **Refine countScan**: If `bcserials` is empty, return `totalPkg` (as it's treated as a single unit scanned).

#### [MODIFY] [manifest_screen.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/manifest_page/manifest_screen.dart)
- **Conditional Dialog**: Disable the `GestureDetector` that opens `ManifestScanDialog` if the docket has no box IDs.
- **Display Update**: Ensure the package count display shows `totalPkg/totalPkg` for direct dockets.

## User Review Required

> [!NOTE]
> - **Submission Data**: For dockets without boxes, the `serials` list sent to the API will be empty for that specific docket, but the `docketManifests` entry will contain the full weight and package count. This assumes the backend handles docket-level manifests without individual serial numbers when they aren't available.

## Verification Plan

### Manual Verification
1. Open Manifest screen.
2. Enter a docket number that returns `bcserials: []`.
3. Verify the docket is added to the list and shows its full package count (e.g., `1/1`).
4. Verify that tapping the docket does NOT open the box scan dialog.
5. Submit the manifest and verify the success dialog.
