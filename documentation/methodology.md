# Methodology: Warehouse Capacity & Space Utilisation Model (SYNTHETIC DATA)

## 1. Scope
- In scope: storage capacity for pallet racks, bulk floor lanes, shelf bins and pick faces, across 5 warehouses, snapshot 2026-11-24.
- Out of scope: pick-path and travel distance, fire and safety limit modelling, real-company data, predictive or machine-learning models.

## 2. Process stages and where data is created
1. **Storage Location Master** (location record: capacity, rating, blocked and reserved status). Source: master data.
2. **Inventory Occupancy Snapshot** (SKU-location records at a fixed snapshot date). Source: stock system snapshot.
3. **Capacity Checks** (usable capacity, reconciliation, format and compatibility fit, safety flags). Calculated in the model.
4. **Constraint / Overflow Review** (status per location, zone and warehouse summaries). Calculated.
5. **Rebalance Action** (action and priority per location, with an owner). Rule-based.

## 3. Capacity units
- Unit = shipping case, for both capacity and occupancy. Nominal_Unit_Capacity and Occupied_Units use the same unit.
- CBM and kg are separate measures. They are not converted into units.

## 4. Formulas
| Name | Formula | Notes |
|------|---------|-------|
| Usable factor | 0 if Blocked = Y; 1 − holdback if Reserved = Y; otherwise 1 | Holdback 50% (Config) |
| Usable units | Nominal × usable factor | |
| Usable CBM | Capacity CBM × usable factor | |
| Blocked / reserved units | Nominal − usable | |
| Occupied units | Sum of Occupied_Units for the location | From the occupancy snapshot |
| Unit utilisation | Σ occupied ÷ Σ usable | Capacity-weighted, used for all headline figures |
| Cube utilisation | Σ occupied CBM ÷ Σ usable CBM | |
| Overflow units | MAX(0, occupied − usable) | |
| Free usable units | MAX(0, usable − occupied) | |
| Reconcile check | nominal − blocked/reserved − MIN(occupied, usable) − free usable | Must be 0 |
| Over cube | occupied CBM > usable CBM | Safety flag |
| Over weight | occupied kg > Max_Weight_KG | Safety flag |
| Status | BLOCKED_WITH_STOCK / BLOCKED_EMPTY / EMPTY / OVERFLOW / NEAR_FULL (≥ 85%) / OK | Evaluated in this order |
| Format mismatch | bin type does not accept the SKU unit format (Config matrix) | Row level, counted per location |
| Compatibility mismatch | location rating does not accept the SKU handling class (Config matrix) | Row level, counted per location |
| Projected utilisation | (occupied + inbound 7-day × scenario %) ÷ usable | Aggregate scenario |

## 5. Why unit utilisation is capacity-weighted
Location percentages treat a 40-case shelf bin the same as a 120-case pallet position. Summing units and dividing by summed usable capacity gives each case the same weight. The model also reports location counts for the same zones, so small and large bins are visible separately.

## 6. Priority rules (first match wins)
1. BLOCKED_WITH_STOCK → HIGH: investigate and move or quarantine.
2. Over weight or over cube → HIGH: safety review.
3. OVERFLOW → HIGH: rebalance overflow units.
4. Compatibility mismatch → HIGH: re-slot.
5. Format mismatch → MEDIUM: re-slot by storage fit.
6. BLOCKED_EMPTY → MEDIUM: release only after inspection and authorisation.
7. NEAR_FULL → LOW: reserve for inbound peak.
8. Otherwise NONE.

## 7. Synthetic data generation
- Generated with a fixed random seed (20261127) so the dataset can be regenerated exactly.
- Distributions are chosen to be plausible, not to match a real site: about 3% of placements are deliberately off-rule to create fit exceptions; about 4% of bins are blocked and 6% reserved; some bins are over-filled, which creates overflow edge cases.
- The generator script is not in this repository because the project is built without Python. It can be added as a separate file if the data needs to be regenerated.

## 8. Edge cases tested
- Blocked bins with stock and blocked bins without stock.
- Reserved bins that are over their usable limit.
- Bins with zero usable capacity (no divide-by-zero: utilisation shows blank).
- Multi-SKU bins (SH, PF, BF) against single-SKU pallet positions (PR).
- Over-cube and over-weight locations that are not overflowing.
