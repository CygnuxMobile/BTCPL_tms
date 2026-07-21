# Implementation Plan - Stock Update UI Redesign

Match the Stock Update screen UI with the provided mockup image.

## User Review Required

> [!IMPORTANT]
> I will replace the current card layout with the one shown in the image. This involves:
> 1.  Placing "Docket No" first with its value in green.
> 2.  Placing "BS No" second.
> 3.  Replacing the checkmark icon with a `Checkbox`.
> 4.  Removing the "Damage/Shortage/PillFill" indicators from the list items to match the clean look of the image.

## Proposed Changes

### [Modules - Stock Update]

#### [MODIFY] [stock_update_screen.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/stock_update_page/stock_update_screen.dart)
- Redesign `StockUpdateView` widget:
    - Use a `Row` containing a `Column` (text info) and a `Checkbox` (status).
    - Style "Docket No" value with green color.
    - Style "BS No" with bold black color.
    - Link `Checkbox` to `docketBcSerialList.isScan`.
    - Remove the `ColorCirclesWidget` as it's not in the mockup.

## Verification Plan

### Manual Verification
- Navigate to the Stock Update screen.
- Compare the list items with the provided image.
- Verify that checking a box or scanning a barcode updates the UI correctly.
- Verify the "Submit" button functionality.
