// Power Query (M): SKU-location occupancy snapshot
// Source: data/raw/synthetic_occupancy_snapshot.csv (SYNTHETIC DATA)
// Grain: one row per Location_ID + SKU_ID (duplicates are rejected by the validation step below).
let
    Source   = Csv.Document(File.Contents("data/raw/synthetic_occupancy_snapshot.csv"), [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    Typed    = Table.TransformColumnTypes(Promoted, {
        {"Snapshot_Date", type date}, {"Location_ID", type text}, {"SKU_ID", type text},
        {"Occupied_Units", Int64.Type}, {"Occupied_Pallets", Int64.Type},
        {"Occupied_CBM", type number}, {"Occupied_Weight_KG", type number}, {"Inbound_Expected_7D", Int64.Type}
    }),
    Trimmed  = Table.TransformColumns(Typed, {{"Location_ID", Text.Trim, type text}, {"SKU_ID", Text.Trim, type text}}),
    NoNulls  = Table.ReplaceValue(Trimmed, null, 0, Replacer.ReplaceValue, {"Occupied_Units", "Occupied_Pallets", "Occupied_CBM", "Occupied_Weight_KG", "Inbound_Expected_7D"}),

    // Validation: fail loudly on duplicate Location + SKU, and on negative quantities
    Dupes    = Table.Group(NoNulls, {"Location_ID", "SKU_ID"}, {{"n", Table.RowCount, Int64.Type}}),
    DupCount = Table.RowCount(Table.SelectRows(Dupes, each [n] > 1)),
    Checked  = if DupCount > 0 then error "Duplicate Location + SKU rows found" else
               if Table.RowCount(Table.SelectRows(NoNulls, each [Occupied_Units] < 0)) > 0 then error "Negative occupied units" else
               NoNulls
in
    Checked
