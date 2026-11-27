// Power Query (M): storage location master
// Source: data/raw/synthetic_storage_locations.csv (SYNTHETIC DATA)
// Replace the file path with your local path. ReservedHoldbackPct is a Power BI parameter (default 0.5).
let
    Source      = Csv.Document(File.Contents("data/raw/synthetic_storage_locations.csv"), [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Promoted    = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),

    // Types set on purpose (no automatic detection)
    Typed = Table.TransformColumnTypes(Promoted, {
        {"Location_ID", type text}, {"Warehouse", type text}, {"Zone", type text},
        {"Aisle", type text}, {"Rack", type text}, {"Level", type text}, {"Bin_Type", type text},
        {"Nominal_Unit_Capacity", Int64.Type}, {"Capacity_CBM", type number}, {"Max_Weight_KG", type number},
        {"Storage_Compatibility", type text}, {"Blocked_Flag", type text}, {"Reserved_Flag", type text},
        {"Snapshot_Date", type date}
    }),

    // Normalise labels and trim IDs
    Cleaned = Table.TransformColumns(Typed, {
        {"Location_ID", Text.Trim, type text},
        {"Blocked_Flag", each Text.Upper(Text.Trim(_)), type text},
        {"Reserved_Flag", each Text.Upper(Text.Trim(_)), type text}
    }),

    // Explicit null handling: a missing capacity is treated as 0 (and will fail validation, which is intended)
    NoNulls = Table.ReplaceValue(Cleaned, null, 0, Replacer.ReplaceValue, {"Nominal_Unit_Capacity", "Capacity_CBM", "Max_Weight_KG"}),

    // Usable capacity rules (must match Config sheet in the Excel model)
    UsableFactor = Table.AddColumn(NoNulls, "Usable_Factor", each
        if [Blocked_Flag] = "Y" then 0
        else if [Reserved_Flag] = "Y" then 1 - ReservedHoldbackPct
        else 1, type number),
    UsableUnits  = Table.AddColumn(UsableFactor, "Usable_Units", each [Nominal_Unit_Capacity] * [Usable_Factor], type number),
    UsableCBM    = Table.AddColumn(UsableUnits, "Usable_CBM", each [Capacity_CBM] * [Usable_Factor], type number),
    BlockedRes   = Table.AddColumn(UsableCBM, "Blocked_Reserved_Units", each [Nominal_Unit_Capacity] - [Usable_Units], type number)
in
    BlockedRes
