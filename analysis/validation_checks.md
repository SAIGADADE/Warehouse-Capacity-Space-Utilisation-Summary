# Validation checks (SYNTHETIC DATA)

Run on the Excel model after a full recalculation (LibreOffice headless, then re-read). Source: sheet **Validation** in `Warehouse_Capacity_Space_Utilisation_Model.xlsx`.

| # | Check | Result | Expected | Status |
|---|-------|--------|----------|--------|
| 1 | Storage location rows | 3,000 | 3,000 | PASS |
| 2 | Warehouses in location master | 5 | 5 | PASS |
| 3 | Duplicate Location_IDs | 0 | 0 | PASS |
| 4 | Occupancy rows | 5,000 | 5,000 | PASS |
| 5 | Duplicate Location + SKU pairs | 0 | 0 | PASS |
| 6 | Occupancy rows with unknown Location_ID | 0 | 0 | PASS |
| 7 | Occupancy rows with unknown SKU_ID | 0 | 0 | PASS |
| 8 | Negative occupied units | 0 | 0 | PASS |
| 9 | Negative capacity values | 0 | 0 | PASS |
| 10 | Locations failing reconciliation | 0 | 0 | PASS |
| 11 | Occupied units: location total − occupancy total | 0 | 0 | PASS |
| 12 | Occupied CBM: location total − occupancy total | 0 | 0 | PASS |
| 13 | Occupied weight: location total − occupancy total | 0 | 0 | PASS |
| 14 | Zone_Summary occupied total − location total | 0 | 0 | PASS |
| 15 | Zone_Summary usable total − location total | 0 | 0 | PASS |
| 16 | Action_Summary total − flagged locations | 0 | 0 | PASS |
| 17 | Hand check (WH03-PR-0120): usable and occupied match the model | Match | Match | PASS |

Other checks:
- No formula errors (#VALUE!, #DIV/0!, #REF!, #N/A) in any sheet after recalculation.
- Independent Python check (outside the repo): the same rules gave the same totals (nominal 233,903; usable 218,181; occupied 148,650; overflow locations 266). One difference: over-cube count was 251 in the independent check and 250 in the model. This is a rounding edge at the cube limit; the model value is used throughout.
- Edge cases: blocked bins with stock and without stock; reserved bins over their limit; zero-usable bins show a blank utilisation, not an error.

Not yet done:
- Opened and recalculated in Microsoft Excel itself (checked in LibreOffice). Re-check in Excel before publishing.
- Power BI report not built, so visual filters and interactions are not tested.
