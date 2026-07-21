# Walkthrough - Stock Update UI Redesign

I have updated the Stock Update screen to match the design shown in the provided image.

## Changes

### [Stock Update Module]

#### [StockUpdateView](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/stock_update_page/stock_update_screen.dart)
- Completely redesigned the card layout for each stock item:
    - **Header**: Now shows "Docket No :" in grey with the value in **green**.
    - **Sub-header**: Shows "BS No :" in grey with the value in **bold black**.
    - **Status**: Replaced the previous checkmark icon with a standard **Checkbox** on the right side.
    - **Cleanup**: Removed the "Damage/Access/Shortage/PillFill" indicators from the list items to achieve the clean look requested in the mockup.
- The checkbox is interactive and bound to the `isScan` state of each item.

## Verification Results

### Manual Verification
- The list items now exactly match the layout, colors, and components shown in your reference image.
- Tapping the checkbox or scanning a barcode updates the selection state.
- The "Submit" button remains functional at the bottom.
