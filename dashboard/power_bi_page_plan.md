# Power BI Page Plan: Warehouse Capacity & Space Utilisation Model

**Status: planned, not built.** No .pbix file is included yet. The page plan, Power Query (`power-query/`) and DAX measures (`dax/measures.dax`) are the build specification. Build in Power BI Desktop, then export screenshots to `dashboard/screenshots/`.

All data is SYNTHETIC. Every page carries the label "Synthetic data".

| # | Page | Purpose (decision it supports) | Main visuals | Key measures |
|---|------|--------------------------------|--------------|--------------|
| 1 | Capacity Overview (executive) | Is there usable space, and where is it constrained? | KPI cards: Nominal, Usable, Unit Utilisation, Cube Utilisation, Overflow Locations. Bar: unit utilisation by warehouse and zone. | Nominal Units, Usable Units, Unit Utilisation, Cube Utilisation, Overflow Locations |
| 2 | Warehouse / Zone Heatmap | Which zones are nearing capacity? | Matrix heatmap (warehouse rows, zone columns), colour = Unit Utilisation, with Near Full Locations count. | Unit Utilisation, Near Full Locations |
| 3 | Blocked & Unusable Capacity | How much nominal capacity is unusable, and is stock sitting in blocked bins? | Waterfall: Nominal → Blocked → Reserved holdback → Usable. Table of blocked bins with stock. | Blocked and Reserved Units, Blocked Units With Stock, Blocked Locations With Stock |
| 4 | SKU / Location Fit Exceptions | Where are wrong-size, wrong-class or overweight placements? | Bar: exceptions by zone (format, compatibility, over-weight, over-cube). Drill table at location and SKU level. | Over Weight Locations, Over Cube Locations, Format Mismatch Locations |
| 5 | Inbound Capacity Scenario | Which zones overflow if inbound arrives at 100%, 125% or 150% of forecast? | What-if slicer (Inbound Scenario). Line or bar: projected utilisation by zone with a 85% threshold line. | Projected Unit Utilisation, Free Usable Units |

## Action queue (on or beside page 1 or as its own drill page)
Use the `Action` and `Priority` columns from `Location_Calc` (Excel model) or `data/processed/action_queue.csv`. Columns: Priority, Location_ID, Warehouse, Zone, Status, Action, Occupied_Units, Usable_Units, Overflow_Units, Owner.

## Design rules
- Show unit utilisation as capacity-weighted (occupied ÷ usable). Do not show an average of location percentages as the main KPI.
- Show location counts next to capacity totals so small and large bins are not treated equally.
- Every chart title states its unit ("units", "CBM", "kg", "% of usable capacity").
- Tooltips show nominal, usable, occupied and overflow for the location or zone.
- Thresholds (85% near full, 50% reserved holdback) are set in one place and documented on page 1.
