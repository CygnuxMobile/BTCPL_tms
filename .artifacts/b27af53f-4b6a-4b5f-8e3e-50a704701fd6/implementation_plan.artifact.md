# Implementation Plan - Multiple E-Way Bills in Quick Docket

The goal is to allow adding multiple E-Way Bills in the Quick Docket (Quick Cnote) screen. For each added E-Way Bill, the invoice number and invoice value should automatically follow a sequential pattern (1, 2, 3, etc.).

## User Review Required

> [!IMPORTANT]
> - I will add an `addedInvoices` list to `QuickDocketController` to store multiple `DocketInvoice` objects.
> - A new "Add" button will be added to the UI near the E-Way Bill section.
> - Each time an invoice is added, its `invoiceNo` and `invoiceValue` will be set to the next number in the sequence (1, 2, 3...) based on the current list size, as per the user's request.
> - The `quickDocketSubmitApi` will be updated to send the full list of added invoices instead of just a single one.

## Proposed Changes

### [Quick Docket Module]

#### [MODIFY] [quick_docket_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/quick_docket_page/quick_docket_controller.dart)
- Add `RxList<DocketInvoice> addedInvoices = <DocketInvoice>[].obs;`.
- Implement `addInvoice()` method:
    - It will take the current values from controllers (`eWayBillNoController`, `approxWeightController`, `noOfPackageController`, etc.).
    - It will set `invno` to `(addedInvoices.length + 1).toString()`.
    - It will set `decval` and `eWayInvoicevalue` to `(addedInvoices.length + 1).toDouble()`.
    - It will add the new `DocketInvoice` to `addedInvoices`.
    - It will clear the E-Way Bill related controllers after adding.
- Update `quickDocketApiRequest()` to use `addedInvoices`.
- Update `ctrlClear()` to also clear `addedInvoices`.

#### [MODIFY] [quick_docket_screen.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/quick_docket_page/quick_docket_screen.dart)
- Add a UI section to display the list of `addedInvoices`.
- Add an "Add" button next to the E-Way Bill or Invoice Value field.
- Ensure the "Submit" button logic reflects the requirement of multiple invoices.

## Verification Plan

### Manual Verification
- Open Quick Docket screen.
- Enter E-Way Bill number and other details.
- Click "Add" button.
- Verify that the invoice appears in the list with Invoice No "1" and Value "1".
- Add another E-Way Bill.
- Verify the second one has Invoice No "2" and Value "2".
- Submit the docket and verify the request payload contains all added invoices.
- Verify "Clear" or "Submit Success" clears the list.
