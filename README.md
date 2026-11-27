# Warehouse Capacity & Space Utilisation Model

> **All data in this repository is SYNTHETIC.** It was generated with a fixed seed (20261127) to test the method. It does not describe any real warehouse or company. Findings describe the synthetic dataset only and must not be read as real savings or real operating results.

## Business problem
Warehouse capacity can look available in total while individual zones are full. Slots are blocked, stock does not fit the location's size or handling rules, and some capacity is reserved and cannot be used. The planning question is: **where is usable storage constrained or wasted, and which stock should be rebalanced?**

This project is about storage capacity. It is not a pick-path or travel-distance project.

## Decision owner and decision
- **Primary users:** Warehouse Manager and Space Planning Lead.
- **Decisions supported:** release or keep blocked bins, rebalance overflow stock to usable space, re-slot stock that does not fit its bin, review safety-flagged locations, and reserve capacity for the inbound peak.

## Process
Storage Location Master → Inventory Occupancy Snapshot → Capacity Checks → Constraint / Overflow Review → Rebalance Action

## Dataset
| File | Grain | Rows | Notes |
|------|-------|------|-------|
| `data/raw/synthetic_storage_locations.csv` | One row per storage location | 3,000 | 5 warehouses (WH01–WH05), 4 zones (PR pallet rack, BF bulk floor, SH shelf, PF pick face) |
| `data/raw/synthetic_occupancy_snapshot.csv` | One row per Location_ID + SKU_ID, snapshot 2026-11-24 | 5,000 | 2,779 locations occupied; multi-SKU bins allowed in SH and PF (and BF) only |
| `data/raw/synthetic_sku_requirements.csv` | One row per SKU | 400 | Unit format (PALLET or CASE), handling class, unit weight and cube |

Full field definitions are in `documentation/data_dictionary.md`.

**Capacity unit:** shipping case. Pallet-format SKUs are held in pallet racks and bulk floor lanes. Case-format SKUs are held in shelf bins and pick faces. Unit (case), CBM and kg are modelled separately.

## Method (summary; full detail in `documentation/methodology.md`)
- **Usable capacity** = Nominal × usable factor. Blocked bins: factor 0. Reserved bins: factor 1 − 50% holdback (configurable). Other bins: factor 1.
- **Unit utilisation** = occupied units ÷ usable units, calculated as sums (capacity-weighted). Averages of location percentages are not used as the headline metric.
- **Cube utilisation** = occupied CBM ÷ usable CBM.
- **Overflow** = occupied units above usable units.
- **Reconciliation:** nominal − blocked/reserved − MIN(occupied, usable) − free usable = 0 for every location.
- **Fit checks:** format mismatch (SKU unit format not accepted by the bin type) and compatibility mismatch (SKU handling class not accepted by the location rating). The accepted rules are in the Config sheet.
- **Safety flags:** occupied kg above the location's maximum, or occupied CBM above usable CBM. These go to review, not to a utilisation target.
- **Inbound scenario:** (occupied + 7-day inbound forecast × scenario %) ÷ usable, at 100%, 125% and 150% of forecast. This is an aggregate view and ignores put-away location.

## Results (synthetic data)
Headline numbers come from `Warehouse_Capacity_Space_Utilisation_Model.xlsx`, sheets Zone_Summary and Action_Summary.

- Nominal capacity 233,903 units. Blocked or reserved removes 15,723 (6.7%), leaving 218,181 usable units.
- Occupied 148,650 units: **68.1% unit utilisation** of usable capacity; **52.9% cube utilisation**. Free usable space is 72,966 units.
- **266 locations overflow** (9.6% of occupied locations). Shelf and pick-face bins account for 200 of them (75%).
- Shelf and pick-face zones run at 73.8% of usable capacity, against 66.6% for pallet zones. At the 100% inbound forecast, shelf or pick-face zones reach 85% or more in **8 of 10** warehouse-zones. Pallet zones stay at or below 83.5%, even at 150% of forecast.
- **44 blocked bins hold 1,839 units of stock.** 71 blocked bins are empty (5,765 nominal units) and can be considered for release after inspection.
- **456 locations are flagged for safety review** (254 over weight, 250 over cube; some are both).
- **135 locations** hold a SKU format the bin type does not accept (shelf 51, pallet rack 49, pick face 26, bulk 9). **49 locations** hold a SKU handling class their rating does not accept.
- 164 reserved bins hold back 6,576 units. **19 of them are already above their usable limit.**

Details, the recommended action queue and caveats are in `analysis/findings.md`.

## Recommendations (each tied to a finding; impact is modelled, not realised)
| Priority | Action | Owner | Evidence | Follow-up KPI |
|----------|--------|-------|----------|---------------|
| High | Move or quarantine the 1,839 units in 44 blocked bins before any release | Warehouse Manager | 44 BLOCKED_WITH_STOCK | Blocked bins with stock = 0 |
| High | Safety review of 456 over-weight or over-cube locations | Warehouse Manager (with safety) | Over_Weight / Over_Cube flags | Safety-flagged locations |
| High | Rebalance 971 units above usable in shelf and pick-face bins to free case-bin space in the same warehouse (13,507 free units in non-overflow case bins) | Space Planning Lead | 200 SH/PF overflow locations | SH/PF overflow locations |
| High | Re-slot 49 locations with handling-class mismatch | Warehouse Manager | Compatibility_Mismatch_Rows | Compatibility mismatch locations |
| Medium | Re-slot 135 locations with format mismatch (pallet vs case bin) | Space Planning Lead | Format_Mismatch_Rows | Format mismatch locations |
| Medium | Inspect and decide on the 71 empty blocked bins (5,765 nominal units) | Space Planning Lead, with operational sign-off | BLOCKED_EMPTY | Usable units added after release |
| Medium | Review the 19 reserved bins already above usable, and set the inbound peak reservation | Space Planning Lead | Reserved overflow | Reserved overflow locations |

## Limitations
- Synthetic data only. Findings do not measure any real warehouse and do not show real savings.
- The 50% reserved holdback, the 100% blocked removal, the 85% near-full threshold and the accepted format and compatibility rules are assumptions. They need confirming with operations.
- Storage capacity depends on fire and safety limits, operating rules and handling constraints that are not modelled here.
- A high utilisation can be healthy or risky depending on design. The model shows where to look, not whether a level is acceptable.
- The inbound scenario is an aggregate projection. It does not model put-away location or congestion.
- Causality is not established. Associations in the synthetic data do not prove real-world causes.

## Repository structure
```
README.md
Warehouse_Capacity_Space_Utilisation_Model.xlsx   # main model: formulas, validation, action queue, scenario
data/raw/                 # synthetic source files (locations, occupancy, SKU requirements)
data/processed/           # exports of Location_Calc, Zone_Summary and Action_Queue
power-query/              # Power Query (M) for locations and occupancy, with validation
dax/measures.dax          # DAX measures for Power BI
dashboard/power_bi_page_plan.md   # 5-page report plan (report not yet built)
dashboard/screenshots/            # pending (after the Power BI report is built)
analysis/findings.md      # findings and action queue summary
analysis/validation_checks.md     # checks run and results
documentation/            # methodology, data dictionary, summary PDF
linkedin/post.md          # draft LinkedIn post (not published)
```

## How to reproduce
1. Open `Warehouse_Capacity_Space_Utilisation_Model.xlsx`. Formulas are live. Change inputs on the **Config** sheet (yellow cells) to test other thresholds, holdback or scenarios.
2. Check the **Validation** sheet. Every row should read PASS.
3. Check the **Hand_Check** sheet. Change the yellow Location_ID to recalculate any location by hand.
4. Power BI: load `power-query/storage_locations.m` and `power-query/occupancy_snapshot.m`, create the relationship on Location_ID, add the measures in `dax/measures.dax`, and build the pages in `dashboard/power_bi_page_plan.md`.

## Tools
Excel (formulas, lookups, SUMIFS and COUNTIFS for the model), Power Query (M) for repeatable cleaning and typing, Power BI and DAX for measures and report pages.

## Status
- Done: synthetic data, data dictionary, Excel model with validation, findings, action queue, Power Query and DAX support files, page plan, summary PDF, LinkedIn draft.
- Pushed to GitHub (first commit on `main`).
- Pending: Power BI report (.pbix) and screenshots; user review of calculations, visuals and LinkedIn draft; add the repository URL to the LinkedIn post before publishing.
