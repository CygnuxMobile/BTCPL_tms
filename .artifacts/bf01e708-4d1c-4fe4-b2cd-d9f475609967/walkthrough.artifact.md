# Walkthrough - Manifest Scan on Change

I have updated the Manifest screen to trigger the API call automatically as you type or scan, without needing a search button.

## Changes Made

### [Manifest Module]

#### [manifest_screen.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/manifest_page/manifest_screen.dart)

- **Removed Search Button**: The magnifying glass icon has been removed as per your request.
- **Trigger on Change**: The scan field now listens for changes (`onChanged`) and automatically starts the search process.

#### [manifest_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/manifest_page/manifest_controller.dart)

- **Debounce Logic**: Added a `Timer` (debounce) of 600ms. This ensures that:
    - If you are typing manually, it waits until you stop typing for a moment before calling the API.
    - For scanners, it captures the entire code even if the scanner sends characters one by one very quickly.
- **Smart Global Lock**: The `tampScan` variable now resets automatically if the text in the field changes, ensuring that subsequent scans are not blocked by previous attempts.

## Verification Results

### How to test:
1. Select the locations.
2. Type or scan a docket number in the field.
3. Observe that after a very short pause (600ms), the loader appears and the API is called.
4. If you scan a code, it should trigger immediately (most scanners are faster than 600ms).

> [!TIP]
> If the 600ms delay feels too slow or too fast, I can adjust it. It is currently set to provide a balance between manual typing comfort and scan speed.
