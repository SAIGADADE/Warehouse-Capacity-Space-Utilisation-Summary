<!-- PRE-PUBLISH CHECKS (delete this block before posting)
1. Build the Power BI report from power-query/ and dax/ and export screenshots. Your standing rule requires a Power BI document attached to the post.
2. Replace [GitHub repo link] with the real repo URL after you push.
3. Attach the one-page-cover PDF: documentation/Warehouse_Capacity_Space_Utilisation_Summary.pdf
4. Post yourself. Nothing here is published or scheduled.
-->

Warehouse capacity can look fine on paper and still be full where it matters.

For my November project I built a synthetic model of a 5-warehouse storage network: 3,000 storage locations and 5,000 SKU-location records. The question was simple: where is usable space constrained or wasted, and what should the Warehouse Manager do first?

At the total level, usable capacity was 68% utilised, with about 73,000 units of free usable space. The constraint sat in the small bins. Shelf and pick-face bins held 200 of the 266 overflowing locations. At the inbound forecast, most shelf and pick-face zones went past 85%. Pallet racks and bulk floors stayed under 84%, even at 150% of forecast.

Three other things stood out:
- 44 blocked bins still held 1,839 units. Move or quarantine that stock before anything is released.
- 456 locations needed a weight or cube safety review.
- 135 locations held a SKU format the bin was not built for, and 49 held a handling class their rating does not accept.

The actions I would take first, each with an owner: clear the blocked stock, rebalance about 970 overflow units in case bins to free space in the same warehouse, run the safety review, and re-slot the mismatches. Then reserve space for the inbound peak.

Tools: Excel for the calculations and validation, Power Query for cleaning, DAX for the measures, and Power BI for the report.

The data is synthetic, so these are patterns in a test dataset, not real savings or real results. The model and the method are in the repo: [GitHub repo link]

#SupplyChain #WarehouseOperations #InventoryManagement #PowerBI #Excel
