# Implementation Plan - Set up Part B Process in THC Generation

The user wants to implement the same post-submission success dialog process in the `THCGenerateController` as seen in the `DRSGenerateController`. This includes showing a "Part B" button in the success dialog and handling Part B updates and consolidated E-Way Bill generation.

## Proposed Changes

### [THC Generation Component]

#### [MODIFY] [thc_generate_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/thc_page/thc_generate_controller.dart)

1.  **Add necessary imports:**
    - `package:hugeicons/hugeicons.dart`
    - `../../widgets/tms_button.dart`
    - `../../widgets/tms_richtext.dart`
    - `../../model/drs_model/update_part_b_response.dart`
    - `../../model/drs_model/generate_consolidated_response.dart`

2.  **Update `submitTHC` method:**
    - In the `TmsAlertDialog` call, add `isPartBShow: true`.
    - Add `partBTap: () => updatePartBApi(context: Get.context!, docNo: thcNo)`.

3.  **Add new methods ported from `DRSGenerateController`:**
    - `updatePartBApi({required BuildContext context, required String docNo})`
    - `showPartBDetailsDialog(BuildContext context, List<UpdatePartBResponse> details, String docNo)`
    - `generateConsolidatedEWayBillsApi({required BuildContext context, required String docNo})`
    - `showConsolidatedDialog(BuildContext context, GenerateConsolidatedResponse res)`

## Verification Plan

### Manual Verification
- Verify that after successfully preparing a THC, a success dialog appears with an "OK" and a "Part B" button.
- Verify that clicking "Part B" triggers the `updatePartBApi` call.
- Verify that the Part B details dialog and consolidated dialogs work as expected (matching the DRS flow).
