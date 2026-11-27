# Data dictionary (SYNTHETIC DATA)

Booleans are stored as Y/N so the same values work in Excel, Power Query and Power BI.

## synthetic_storage_locations.csv (one row per storage location)
| Field | Type | Definition | Validation |
|-------|------|------------|-----------|
| Location_ID | Text | Unique storage location ID (WH01-PR-0001 pattern) | Unique, not blank |
| Warehouse | Category | WH01–WH05 | Controlled values |
| Zone | Category | PR pallet rack, BF bulk floor, SH shelf, PF pick face | Controlled values |
| Aisle, Rack, Level | Text | Position identifiers | Optional, informational |
| Bin_Type | Category | Pallet_Rack, Bulk_Floor, Shelf_Bin, Pick_Face | Determines accepted SKU format |
| Nominal_Unit_Capacity | Integer | Nominal capacity in cases | ≥ 0 |
| Capacity_CBM | Decimal | Nominal cubic-metre capacity | ≥ 0 |
| Max_Weight_KG | Decimal | Location weight limit, reduced for lower ratings | ≥ 0 |
| Storage_Compatibility | Category | HEAVY_RATED, STANDARD or LIGHT_ONLY | Controlled values |
| Blocked_Flag | Y/N | Location unavailable (damage, maintenance or other block) | Removes all usable capacity |
| Reserved_Flag | Y/N | Capacity reserved for an inbound or specific use | Removes the holdback % from usable capacity |
| Snapshot_Date | Date | Reference date | Fixed: 2026-11-24 |

## synthetic_occupancy_snapshot.csv (one row per Location_ID + SKU_ID)
| Field | Type | Definition | Validation |
|-------|------|------------|-----------|
| Snapshot_Date | Date | Date of occupancy record | Fixed: 2026-11-24 |
| Location_ID | Text | Must exist in the location master | No orphans |
| SKU_ID | Text | Must exist in the SKU requirements table | No orphans |
| Occupied_Units | Integer | Cases held in this location for this SKU | ≥ 0 |
| Occupied_Pallets | Integer | Pallet positions for PALLET-format rows (1 per 60 cases, rounded up); 0 for CASE | ≥ 0 |
| Occupied_CBM | Decimal | Occupied volume | ≥ 0 |
| Occupied_Weight_KG | Decimal | Occupied weight | ≥ 0 |
| Inbound_Expected_7D | Integer | Synthetic forecast of cases to arrive for this SKU-location in 7 days | ≥ 0; labelled synthetic |

Grain check: no duplicate Location_ID + SKU_ID pairs.

## synthetic_sku_requirements.csv (one row per SKU)
| Field | Type | Definition |
|-------|------|------------|
| SKU_ID | Text | Unique SKU |
| Unit_Format | Category | PALLET or CASE; must match the bin type rule |
| Handling_Class | Category | STANDARD, HEAVY or LIGHT; must match the location rating rule |
| Unit_Weight_KG | Decimal | Weight per case |
| Unit_CBM | Decimal | Volume per case |

## Calculated fields (Excel model: Location_Calc, Occupancy_Calc)
See `methodology.md`, section 4.
