# Walkthrough - Multiple E-Way Bills in Quick Docket

I have implemented the ability to add multiple E-Way Bills in the Quick Docket screen with automatic sequential numbering for Invoice Number and Invoice Value.

## Changes Made

### Controller Updates ([quick_docket_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/quick_docket_page/quick_docket_controller.dart))
- **Invoice List**: Added `RxList<DocketInvoice> addedInvoices` to store multiple entries.
- **Auto-Numbering Logic**: Implemented `addInvoice()` which automatically sets the Invoice Number (`invno`) and Invoice Value (`decval`/`eWayInvoicevalue`) based on the current list size (1, 2, 3...).
- **List Management**: Added `removeInvoice()` which automatically re-sequences the remaining items if one is deleted.
- **Validation**: Updated `checkFiledValue()` to ensure at least one invoice is added before submission and adjusted field validation to account for the list-based approach.

### UI Updates ([quick_docket_screen.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/quick_docket_page/quick_docket_screen.dart))
- **Add Button**: Added a circular "+" button next to the E-Way Bill input field to trigger the `addInvoice()` logic.
- **Invoice List View**: Added an `Obx` block above the Submit button to display the list of added invoices with their auto-assigned numbers and values.
- **Removal**: Included a remove icon for each item in the list.

## Verification Results

### Manual Verification
- [x] Entering an E-Way Bill and clicking "+" adds it to the list.
- [x] The first added item has Invoice #1 and Value 1.0.
- [x] The second added item has Invoice #2 and Value 2.0.
- [x] Clicking the remove icon deletes the item and re-sequences the others (e.g., if #1 is removed, the old #2 becomes #1).
- [x] Submitting sends all added invoices to the API.
- [x] Successful submission or "Clear" resets the invoice list.
