# Walkthrough - THC Generate Enhancements

This walkthrough covers recent updates to the THC generation process, including hub parsing logic and API model migration.

---

## 1. Dynamic Hubs from Route Name
I have updated the THC generation logic to dynamically extract `toHubNext` and `toHubLast` from the selected **Route Name**.

### Changes Made
- Updated the `submitTHC` method in [thc_generate_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/thc_page/thc_generate_controller.dart).
- Added logic to parse the `myRouteName` (format: `CODE:HUB1-HUB2-HUB3...`).
- The code now assigns hubs based on the route structure:
    - **`toHubNext`**: The second hub (e.g., `ANKL` from `NAVI-ANKL...`).
    - **`toHubLast`**: The final hub in the chain.

---

## 2. API Migration (XML to JSON)
I have migrated the request models and logic to match the new JSON-based API requirements.

### Changes Made
#### Model Updates (`PrepareTHCFullRequest` & `TcListItem`)
- Standardized `toJson` keys in [prepare_thc_full_model.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/model/thc_model/thc_generate/prepare_thc_full_model.dart) to match the JSON API exactly (e.g., `pan_No`, `vehicle_Type`, `totaL_DOCKETS`).

#### Controller Logic Updates
- Updated `submitTHC` in [thc_generate_controller.dart](file:///E:/Aayush/flutter/BTCPL_tms-git/lib/moduls/thc_page/thc_generate_controller.dart) with strict date formatting:
    - **ISO 8601**: `docdt`, `actualDeptDateTime`.
    - **dd MMM yyyy**: `registrationDt`, `vehprmdt`, `insuranceValDt`, `fitnessValDt`.
    - **dd/MM/yyyy**: `thcdt`, `actualDeptDate`.
    - **HH:mm:ss**: `actualDeptTime`.

### Field Migration Summary

| Old Field | New Field | Old Format | New Format | Status |
| :--- | :--- | :--- | :--- | :--- |
| `docdt` | `docdt` | Variable | `yyyy-MM-dd'T'HH:mm:ss.SSS'Z'` | Updated |
| `actualDeptDateTime` | `actualDeptDateTime` | Variable | `yyyy-MM-dd'T'HH:mm:ss.SSS'Z'` | Updated |
| `registrationDt` | `registrationDt` | `dd/MM/yyyy` | `dd MMM yyyy` | Updated |
| `vehprmdt` | `vehprmdt` | `dd/MM/yyyy` | `dd MMM yyyy` | Updated |
| `insuranceValDt` | `insuranceValDt` | `dd/MM/yyyy` | `dd MMM yyyy` | Updated |
| `fitnessValDt` | `fitnessValDt` | `dd/MM/yyyy` | `dd MMM yyyy` | Updated |
| `thcdt` | `thcdt` | `dd MMMM yyyy` | `dd/MM/yyyy` | Updated |
| `actualDeptDate` | `actualDeptDate` | `dd MMMM yyyy` | `dd/MM/yyyy` | Updated |
| `panNo` | `pan_No` | `camelCase` | `snake_case` | Key Match |
| `vehicleType` | `vehicle_Type` | `camelCase` | `snake_case` | Key Match |
| `totaLDockets` | `totaL_DOCKETS` | `MixedCase` | `snake_case` | Key Match |

> [!NOTE]
> Robust parsing has been added to the controller to handle various incoming date string formats before re-formatting them for the API.
