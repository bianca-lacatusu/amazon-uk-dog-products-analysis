// =============================================================================
// Power Query (M) code from amazon_uk_dog_products_analysis.xlsx
// Author: Bianca-Ioana Lacatusu
//
// Query 1, amz_uk_processed_data: loads the 620 MB CSV, keeps the 5,012 dog
//          products and classifies them into 16 product types plus Other.
// Query 2, metrics_by_type: price, competition and demand metrics by type.
//
// The file path below is a placeholder: point it to your copy of
// amz_uk_processed_data.csv (Kaggle, asaniczka, ODC-By v1.0).
//
// Step names are in Romanian, the language of my Excel:
//   Sursă = Source                      Anteturi promovate = Promoted headers
//   Tip modificat = Changed type        Rânduri filtrate = Filtered rows
//   Text cu litere mici inserat = Inserted lowercase text
//   Coloane redenumite = Renamed columns
//   Coloană particularizată adăugată = Added custom column
//   Rânduri grupate = Grouped rows      Rânduri sortate = Sorted rows
// =============================================================================

section Section1;

shared amz_uk_processed_data = let
    Sursă = Csv.Document(File.Contents("C:\path\to\amz_uk_processed_data.csv"),[Delimiter=",", Columns=10, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Anteturi promovate" = Table.PromoteHeaders(Sursă, [PromoteAllScalars=true]),
    #"Tip modificat" = Table.TransformColumnTypes(#"Anteturi promovate",{{"asin", type text}, {"title", type text}, {"imgUrl", type text}, {"productURL", type text}, {"stars", type number}, {"reviews", Int64.Type}, {"price", type number}, {"isBestSeller", type logical}, {"boughtInLastMonth", Int64.Type}, {"categoryName", type text}}),
    #"Rânduri filtrate" = Table.SelectRows(#"Tip modificat", each ([categoryName] = "Pet Supplies")),
    #"Text cu litere mici inserat" = Table.AddColumn(#"Rânduri filtrate", "litere mici", each Text.Lower([title]), type text),
    #"Rânduri filtrate1" = Table.SelectRows(#"Text cu litere mici inserat", each Text.Contains([litere mici], "dog") or Text.Contains([litere mici], "puppy")),
    #"Coloane redenumite" = Table.RenameColumns(#"Rânduri filtrate1",{{"litere mici", "title_lower"}}),
    #"Coloană particularizată adăugată" = Table.AddColumn(#"Coloane redenumite", "product_type", each let
    t = if [title_lower] = null then "" else [title_lower],
    has = (words as list) as logical =>
        List.AnyTrue(List.Transform(words, (w) => Text.Contains(t, w)))
in
    if has({"bowl", "feeder", "fountain", "food storage", "water bottle"}) then "Bowls & feeders"
    else if has({"poo bag", "poop bag", "waste bag", "scoop"}) then "Poo bags & waste"
    else if has({"training pads", "puppy pads", "pee pads", "wee pads"}) then "Training pads"
    else if has({"flea", "worm"}) then "Flea & worm treatment"
    else if has({"tooth", "teeth", "dental"}) then "Dental care"
    else if has({"shampoo", "brush", "nail", "groom", "towel", "deshedding"}) then "Grooming"
    else if has({"supplement", "joint", "probiotic", "vitamin", "salmon oil", "fish oil"}) then "Supplements"
    else if has({"muzzle", "clicker", "whistle", "bark"}) then "Training aids"
    else if has({"harness", "leash", "collar", "lead ", "lead,", "leads"}) then "Walking gear"
    else if has({"bed", "blanket", "cushion"}) then "Beds & bedding"
    else if has({"crate", "cage", "gate", "kennel", "playpen"}) then "Crates & gates"
    else if has({"car seat", "seat cover", "carrier", "travel"}) then "Travel"
    else if has({"toy"}) then "Toys"
    else if has({"treat", "snack", "biscuit", "jerky", "chew"}) then "Treats & chews"
    else if has({"ball"}) then "Toys"
    else if has({"food", "kibble"}) then "Food"
    else if has({"coat", "jacket", "jumper"}) then "Clothing"
    else "Other")
in
    #"Coloană particularizată adăugată";

shared metrics_by_type = let
    Sursă = amz_uk_processed_data,
    #"Coloană particularizată adăugată" = Table.AddColumn(Sursă, "in_price_band", each if [price] >= 20 and [price] <= 35 then 1 else 0),
    #"Tip modificat" = Table.TransformColumnTypes(#"Coloană particularizată adăugată",{{"in_price_band", Int64.Type}}),
    #"Rânduri grupate" = Table.Group(#"Tip modificat", {"product_type"}, {{"Products", each Table.RowCount(_), Int64.Type}, {"median_price", each List.Median([price]), type nullable number}, {"pct_20_35", each List.Average([in_price_band]), type nullable number}, {"median_reviews", each List.Median([reviews]), type nullable number}, {"median_bought", each List.Median([boughtInLastMonth]), type nullable number}}),
    #"Rânduri sortate" = Table.Sort(#"Rânduri grupate",{{"Products", Order.Descending}})
in
    #"Rânduri sortate";
