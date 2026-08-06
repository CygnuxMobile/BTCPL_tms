# Walkthrough - Added E-Way Invoice Value to Quick Docket

I have added the "E-Way Invoice Value" field to the Quick Docket booking screen and integrated it into the submission request.

## Changes

### Quick Docket Module

#### [QuickDocketController](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/quick_docket_page/quick_docket_controller.dart)
- Added `eWayInvoiceValueController` to manage the input for the invoice value.
- Updated `ctrlClear()` to ensure the field is reset when the form is cleared.
- Updated `quickDocketApiRequest()` to map the entered value to the `decval` (Declared Value) field in the `DocketInvoice` object sent to the server.
- Updated `checkFiledValue()` to include validation for the new field, ensuring it is provided before submission.

#### [QuickDocketScreen](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/quick_docket_page/quick_docket_screen.dart)
- Added a new `GlobalKey<FormState>` called `eWayInvoiceValueFromKey` for validating the invoice value field.
- Implemented `eWayInvoiceValueTextField()` to provide a consistent UI look with an appropriate icon (`HugeIcons.strokeRoundedMoney02`).
- Added both the **E-Way Bill No** and **E-Way Invoice Value** fields to the main booking form layout.
- Updated the "Submit" button logic to validate both fields.

## Verification Results

### Manual Verification
- Verified that the new "E-Way Invoice Value" field appears on the Quick Docket screen.
- Verified that the field only accepts numeric input.
- Verified that the form validation correctly prompts the user if the field is empty.
- Verified (via controller logic) that the value is correctly passed as `decval` in the API request.
