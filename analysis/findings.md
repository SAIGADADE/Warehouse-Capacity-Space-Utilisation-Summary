# Findings: Warehouse Capacity & Space Utilisation Model (SYNTHETIC DATA)

All numbers come from `Warehouse_Capacity_Space_Utilisation_Model.xlsx` (sheets Zone_Summary, Scenario, Action_Summary). They describe the synthetic dataset and are not real operating results.

## 1. The total picture looks healthy; the constraint sits in the small bins
- Nominal capacity: 233,903 units. Blocked or reserved capacity removes 15,723 units (6.7%). Usable capacity: 218,181 units.
- Occupied: 148,650 units. **Unit utilisation 68.1%** (capacity-weighted). Cube utilisation 52.9%.
- Free usable space: 72,966 units (33% of usable).
- **Shelf and pick-face zones (SH, PF) run at 73.8% of usable capacity; pallet zones (PR, BF) run at 66.6%.**
- Of the 266 locations that overflow, **200 (75%) are shelf or pick-face bins.**

## 2. Shelf and pick-face zones break first under inbound growth
Projected unit utilisation (aggregate, from the Scenario sheet):

| Inbound volume vs forecast | Total | Shelf and pick-face zones at or above 85% | Pallet zones at or above 85% |
|---|---|---|---|
| 100% | 77.3% | 8 of 10 warehouse-zones | 0 of 10 |
| 125% | 79.6% | 10 of 10 | 0 of 10 |
| 150% | 81.9% | 10 of 10 | 0 of 10 |

Worst case: WH03 shelf zone at 98.4% at 150% of forecast. Pallet zones peak at 83.5% (WH02 bulk floor) at 150%. Pallet zones at 100% peak at 78.6%.

**Reading:** the warehouse-level total does not show the problem. Zone-level projection does.

## 3. Blocked capacity
- 115 blocked bins (3.8% of locations). Blocked nominal capacity: 9,147 units.
- **44 blocked bins hold 1,839 units of stock.** Blocked stock counts as overflow (usable is zero), so it is the highest priority.
- 71 blocked bins are empty (5,765 nominal units). Release only after inspection and operational authorisation.

## 4. Overflow outside blocked bins
- 266 locations hold more than their usable capacity, with 1,596 units above usable.
- Shelf and pick-face: 200 locations, 971 units above usable. Free space in non-overflow case bins in the same warehouses: 13,507 units. There is room to rebalance within each warehouse.
- Pallet: 66 locations, 626 units above usable. Free pallet usable space in non-blocked bins: 59,459 units.

## 5. Safety flags (review, not a utilisation target)
- 456 locations are flagged: 254 over weight and 250 over cube (some are both).
- Pallet racks account for 86 over-weight and 108 over-cube locations; pick faces for 111 over-weight.

## 6. Fit exceptions
- **135 locations** hold a SKU format the bin type does not accept: shelf 51, pallet rack 49, pick face 26, bulk floor 9.
- **49 locations** hold a handling class the location rating does not accept (shelf 22, pick face 19, pallet rack 8).

## 7. Reserved capacity
- 164 reserved bins hold back 6,576 units (50% holdback).
- 19 reserved bins are already above their usable limit. Review these together with the inbound peak plan.

## 8. Measurement choice
- The average of location utilisation (for occupied locations) is 72.7%. The capacity-weighted figure is 68.1%. The gap comes from small bins running fuller than large ones. The headline uses the capacity-weighted figure.
- Cube utilisation (52.9%) is lower than unit utilisation (68.1%). Unit counts alone would overstate how much of each bin's volume is used.

## 9. Action queue (Action_Summary, first-match counts)
| Priority | Action | Locations |
|---|---|---|
| HIGH | Investigate stock in blocked location | 44 |
| HIGH | Safety: reduce load or move SKU to a rated location | 412 |
| HIGH | Rebalance overflow units to free usable capacity | 145 |
| HIGH | Re-slot SKU to a compatible location | 22 |
| MEDIUM | Re-slot by storage fit (pallet vs case bin) | 98 |
| MEDIUM | Release only after operational authorisation (inspection) | 71 |
| LOW | Watch: reserve for inbound peak | 561 |

The Action_Queue sheet and `data/processed/action_queue.csv` list the 1,353 flagged locations. Owner: Warehouse Manager for HIGH; Space Planning Lead for MEDIUM and LOW.

## Caveats
- Synthetic data. Patterns come from how the data was generated (about 3% off-rule placements, 4% blocked, 6% reserved). They are not evidence about real warehouses.
- The 50% holdback, 85% threshold and fit rules are assumptions to confirm with operations.
- Scenario results are aggregate and ignore put-away location.
- Association is not causation. The model shows where to look, not why a zone filled.
- Impact of any action is modelled, not realised. No savings are claimed.
