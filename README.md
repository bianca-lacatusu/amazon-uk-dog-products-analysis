# Amazon UK Dog Products: Market Screening

**Excel · Power Query · PostgreSQL** | Bianca-Ioana Lacatusu | December 2026

Which dog product types on Amazon UK could a new private-label seller realistically compete in at £20–35? I screened 5,012 dog products from a public dataset of about 2.2 million Amazon UK listings, first in Excel and Power Query, then in PostgreSQL.

**The seller's brief:** one light product (under 500 g, one size) priced £20–35, with no food, batteries or medical claims.

## Key findings

1. **Dog products are cheap.** The median price is £12.32, and only 15.9% of products are priced £20–35.
2. **The £20–35 band is common only in bulky types:** Travel (41.6%), Beds & bedding (33.9%), Crates & gates (33.3%), Training pads (32.4%) and Food (28.9%). None of them fits the brief.
3. **Training aids don't fit either.** A quarter of them (25.5%) are priced £20–35, but 25 of those 27 products are electronic anti-bark collars and devices, which need batteries.
4. **Competition is lowest where the brief rules products out.** The lowest median reviews per product are in Supplements (293), Treats & chews (304.5) and Flea & worm treatment (308).
5. **Shortlist:** premium versions or bundles of light accessories (Walking gear, Grooming), and light blankets or cushions (Beds & bedding).
6. **Within the shortlist, the best sellers at £20–35 are mostly bulky or sold in sizes:** two large dog beds, a car boot protector, two harnesses and a retractable lead. The clearest fit for the brief is a premium grooming tool: a deshedding brush at £21.99, with 1,000+ bought in the past month.

**Recommendation:** check premium grooming tools with current marketplace data, because this snapshot is from October 2023.

## About the data

- **Dataset:** [Amazon UK Products Dataset 2023 (2.2M Products)](https://www.kaggle.com/datasets/asaniczka/amazon-uk-products-dataset-2023) by asaniczka on Kaggle, licensed under the Open Data Commons Attribution License (ODC-By) v1.0.
- **Collected:** October 2023 by the dataset author (scraped, not official Amazon data). Downloaded on 9 November 2026.
- **Size:** one 620 MB CSV file, too large for an Excel worksheet (limit: 1,048,576 rows).
- **Fields used:** title, price, star rating, number of reviews, "bought in past month" badge, best-seller flag and category.

## How I did it

### 1. Excel and Power Query

- Loaded the CSV with Power Query, kept the Pet Supplies category, then kept titles containing "dog" or "puppy": **5,012 products**.
- Classified each product into 16 product types plus Other with keyword rules. The rules run top to bottom and the first match wins (for example, "bowl" comes before "food", so a food bowl is not classed as food).
- Checked data quality before any analysis: 0 duplicate ASINs, 0 missing prices, 42 products with no rating yet and 162 with no "bought in past month" badge.
- Calculated price, competition and demand metrics by type with Group By, and wrote the findings in the workbook.

### 2. PostgreSQL

- Exported the 5,012 products to CSV, loaded them into PostgreSQL 16 and checked the import against Excel: the same number of rows and the same count for every product type.
- Recalculated the metrics in SQL: medians with `PERCENTILE_CONT`, and the share priced £20–35 with `AVG(CASE ...)`.
- **Data quality review:** the keyword "bark" had put 28 products into Training aids that are not training aids, such as Barking Heads dog food, calming treats that list barking as a symptom and kennel cough remedies. I previewed them with `SELECT` and moved them with `UPDATE` and `CASE`. Training aids fell from 134 to 106 products and its median reviews rose from 228 to 363, so it was no longer the least competitive type. This changed one of my earlier findings. After the correction, 86.5% of products have a type and 677 (13.5%) are labelled Other.
- Answered follow-up questions with `HAVING` (types with at least 100 products and at least 25% priced £20–35), `INNER JOIN` and `LEFT JOIN` with a shortlist table, and a CTE with `ROW_NUMBER()` (the top 3 best sellers in each shortlisted type).

## Results by product type

After the SQL correction, sorted by the share of products priced £20–35.

| Product type | Products | Median price | Priced £20–35 | Median reviews |
|---|---:|---:|---:|---:|
| Travel | 113 | £19.99 | 41.6% | 849 |
| Beds & bedding | 242 | £18.99 | 33.9% | 359.5 |
| Crates & gates | 114 | £29.49 | 33.3% | 603.5 |
| Training pads | 68 | £14.97 | 32.4% | 431.5 |
| Food | 461 | £23.85 | 28.9% | 436 |
| Training aids | 106 | £12.52 | 25.5% | 363 |
| Supplements | 289 | £16.99 | 24.6% | 293 |
| Treats & chews | 556 | £11.56 | 17.8% | 304.5 |
| Bowls & feeders | 298 | £11.80 | 15.4% | 532 |
| Flea & worm treatment | 209 | £8.99 | 12.0% | 308 |
| Other | 677 | £10.99 | 11.8% | 363 |
| Poo bags & waste | 153 | £11.99 | 10.5% | 438 |
| Grooming | 431 | £9.95 | 8.8% | 540 |
| Clothing | 12 | £12.49 | 8.3% | 354 |
| Walking gear | 426 | £9.99 | 7.0% | 643 |
| Dental care | 379 | £9.99 | 5.8% | 412 |
| Toys | 478 | £9.99 | 4.2% | 453 |
| **All dog products** | **5,012** | **£12.32** | **15.9%** | |

## Limitations

- Snapshot from October 2023: prices and competition will have changed since.
- Dog products are identified by title keywords, so items for both cats and dogs are included.
- Each product gets one type (the first matching rule), and some titles can still be misread.
- "Bought in past month" is a rounded threshold shown by Amazon (for example 1K+), not exact sales.
- The data has no weight, dimensions or costs, so the brief's weight limit is judged from titles and profitability is not assessed.

## What I learned

- Validate every import against a known result before analysing it.
- One broad keyword ("bark") changed a conclusion, so classification rules need a review step.
- Storing a business decision, such as the shortlist, in its own table makes the analysis easy to update.

## Files

| File | What it contains |
|---|---|
| `amazon_uk_dog_products_analysis.xlsx` | Excel workbook: Power Query load, data quality checks, metrics, PivotTable and findings |
| `amazon_uk_dog_products.sql` | PostgreSQL script: import checks, metrics, the data quality fix, HAVING, JOINs and a window function |
| `dog_products.csv` | The 5,012 dog products exported from Power Query (the input for the SQL part) |
| `power_query_steps.m` | The Power Query (M) code of the workbook's two queries |

The workbook's `metrics_by_type` sheet shows the original Power Query classification, before the SQL correction of 28 products. The Power Query step names are in Romanian, the language of my Excel.

## How to reproduce

1. **Excel:** download `amz_uk_processed_data.csv` from Kaggle, open the workbook, change the file path of the source (Data > Get Data > Data Source Settings) and refresh.
2. **SQL:** create a PostgreSQL database, run section 1 of the script, import `dog_products.csv` into the `dog_products` table (CSV, header on, UTF-8), then run sections 2 to 11 in order. Sections 8 and 10a change data, so run them only once.

## Project history

- 16 Nov 2026: Excel and Power Query screening (v0.1)
- 27 Nov 2026: SQL validation and correction of 28 misclassified products (v0.2)
- 30 Nov 2026: SQL analysis with HAVING, JOINs and a window function (v0.3)

## Next

A Power BI dashboard of these metrics.

---

**Bianca-Ioana Lacatusu** · Junior Data Analyst · [LinkedIn](https://www.linkedin.com/in/bianca-ioana-lacatusu/)

Data: Amazon UK Products Dataset 2023 by asaniczka (Kaggle), licensed under ODC-By v1.0.
