# olist-category-revenue-analysis
SQL analysis of which product categories drive revenue on Olist, and what sets them apart.

## Project Question
Which product categories drive the most revenue on Olist, and what sets them apart: volume, price, customer reviews, or repeat buying?

## Dataset
This project uses the **Brazilian E-Commerce Public Dataset by Olist**, published by Olist on Kaggle: [https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
It contains about 100,000 orders placed between 2016 and 2018 at a Brazilian marketplace. 
**Tables used:** orders, order items, products, customers, order reviews, and the product category name translation table.
**Licence:** CC BY-NC-SA 4.0, as listed on the Kaggle page. 
The data files are **not included** in this repository. To reproduce the analysis, download the dataset from Kaggle and load the tables above into SQLite.

## Rules and definitions
- **Revenue:** only orders with status `delivered` count (96,478 of 99,441 orders, about 97%). Shipped, cancelled, unavailable and in-progress orders are excluded, because they can still be cancelled or refunded. The dataset doesn't track returns, so delivered revenue may be slightly overstated.
- **Late delivery:** an item is late if it was delivered on a later calendar day than its estimated delivery date. Delivery on the estimated day, at any time, counts as on time. Delivered orders with no delivery date (8 orders) are excluded from delivery-time and late-share calculations.
- **Repeat buyer:** customers are identified by customer_unique_id, because customer_id is a new value for every order (99,441 distinct customer_id values vs 96,096 distinct customer_unique_id values).
- **Missing category names:** 1,627 of 112,650 order items (1.4%) have no English category name. They stay in overall revenue totals, and are excluded from the repeat-buyer count by category.
- - **Fashion categories:** "fashion" means the seven categories whose English names start with "fashio": `fashion_bags_accessories`, `fashion_shoes`, `fashion_male_clothing`, `fashion_underwear_beach`, `fashion_sport`, `fashio_female_clothing` and `fashion_childrens_clothes`. One of these is misspelled in the source data (`fashio_female_clothing`), so category matching uses the pattern `fashio%`. Related categories such as `perfumery` and `watches_gifts` are not counted as fashion, and items with no English category name are counted in "the rest".

  ## Findings

### Data quality check: missing category names
1,627 of 112,650 order items (1.4%) have no English category name: 1,603 have no category at all, and 24 belong to 2 categories (`pc_gamer` and a kitchen-related one) missing from the translation table. An `INNER JOIN` would have dropped these rows without warning, so I used `LEFT JOIN`s to keep them and count the gap.
### Q1. Which 10 categories earn the most revenue, and how many items did each sell?
Query: [q01_revenue_by_category.sql](q01_revenue_by_category.sql)

Among delivered orders, `health_beauty` leads in revenue with R$ 1,233,131.72 from 9,465 items. `bed_bath_table` sold the most items (10,953) but ranks 3rd. `watches_gifts` ranks 2nd despite only 5,859 items, which fits with its higher average price of about R$ 199 per item (vs. about R$ 93 for `bed_bath_table`).

### Q2. What is the average item price in the top 10 revenue categories?
Query: [q02_avg_price_by_category.sql](q02_avg_price_by_category.sql)

Among the top 10 categories by delivered revenue, average price ranges from R$ 87.25 (`furniture_decor`) to R$ 199.04 (`watches_gifts`). Higher prices don't reliably go with higher revenue: `furniture_decor` earns more than `cool_stuff` despite a lower average price (R$ 87.25 vs R$ 164.12), because it sells more items (8,160 vs 3,718).

### Q3. What share of total revenue do the top 5 categories make up?
Query: [q03_top5_share.sql](q03_top5_share.sql)

Among delivered orders, the top 5 categories earn R$ 5,266,320.62 of R$ 13,221,498.11 total revenue, a 39.8% share.

### Q4. How does monthly revenue change for the top 3 categories?
Query: [q04_monthly_revenue_top3.sql](q04_monthly_revenue_top3.sql)

Among delivered orders, each of the top 3 categories hits its 2017 high in November 2017 (`bed_bath_table` R$ 87,957.63, `health_beauty` R$ 78,274.40, `watches_gifts` R$ 95,292.34) and falls in December. In 2018 they diverge: `health_beauty` mostly climbs to R$ 119,391 in August, `bed_bath_table` stays roughly flat, and `watches_gifts` is volatile, peaking at R$ 119,365 in May before falling to R$ 69,767 in August. The November 2017 spike fits with seasonal shopping, though this data can't prove that. August 2018 is the last month and may be understated.

### Q5. What is the average review score in the top 10 revenue categories?
Query: [q05_review_score_by_category.sql](q05_review_score_by_category.sql)

Among delivered orders, the top 10 revenue categories have tightly clustered average review scores, from 3.92 (`bed_bath_table`) to 4.21 (`toys`), a spread of only 0.29 points. Higher revenue doesn't reliably go with higher scores: `bed_bath_table` ranks 3rd in revenue but has the lowest score, while `toys` ranks 10th and has the highest. Review scores belong to orders, so categories in the same order share a score.

### Q6. How long does delivery take in the top 10 categories?
Query: [q06_delivery_time_by_category.sql](q06_delivery_time_by_category.sql)

Average delivery time for the top 10 revenue categories ranges from 10.9 days (`housewares`) to 13.2 days (`computers_accessories`), a gap of only 2.3 days. Delivery time goes with review scores in this top 10: the three slowest categories (`computers_accessories` 13.2 days, `furniture_decor` 12.9, `bed_bath_table` 12.8) are also the three with the lowest review scores (3.99, 3.95 and 3.92). The pattern isn't perfect: `cool_stuff` takes 12.4 days yet has a 4.19 score. This shows a pattern, not a cause.

### Q7. What share of items arrive late in the top 10 categories?
Query: [q07_late_share_by_category.sql](q07_late_share_by_category.sql)

The share of items arriving late ranges from 5.0% (`housewares`) to 7.6% (`health_beauty`), a spread of 2.6 points. Late share doesn't line up with average delivery time: `housewares` is both the fastest category (10.9 days) and the least often late, but `health_beauty` has the highest late share despite a 12.0-day average, and `computers_accessories`, the slowest at 13.2 days, sits at 6.5%. Late share doesn't line up reliably with review scores either: `bed_bath_table` (7.0% late) has the lowest score (3.92), while `health_beauty` (7.6% late) has one of the highest (4.19).

### Q8. What percentage of customers ordered more than once?
Query: [q08_repeat_customers.sql](q08_repeat_customers.sql)

2,801 of 93,358 customers (3.0%) placed more than one delivered order, so the large majority bought only once. This shows how often customers returned in this window, not why.

### Q9. Which categories have the most repeat buyers?
Query: [q09_repeat_buyers_by_category.sql](q09_repeat_buyers_by_category.sql)

`bed_bath_table` has the most repeat buyers (245 customers who bought from it on more than one order), followed by `sports_leisure` (170) and `health_beauty` (142). Repeat buying doesn't line up with revenue rank: `watches_gifts` ranks 2nd in revenue but only 6th here, with 61 repeat buyers, and `fashion_bags_accessories`, outside the revenue top 10, ranks 8th with 52. These are raw counts, so categories with more customers naturally have more repeat buyers, and a repeat rate would be a fairer comparison.

### Q10. How do fashion categories compare to the rest?
Query: [q10_fashion_vs_rest.sql](q10_fashion_vs_rest.sql)

Fashion categories make up about 1.5% of revenue (R$ 197,338.54 of R$ 13,221,498.11) and about 2.3% of items sold (2,575 of 110,197). Fashion items are cheaper, averaging R$ 76.64 against R$ 121.02 for all other categories, which is why fashion's share of items is larger than its share of revenue.

### Data check: missing category names
1,627 of 112,650 order items (1.4%) have no English category name: 1,603 have no category at all, and 24 belong to 2 categories missing from the translation table. An `INNER JOIN` would have dropped these rows without warning, so the analysis uses `LEFT JOIN`s to keep them.

## Limitations

- No cost or profit data, so the analysis covers revenue, not profit.
- Delivered revenue ignores returns, which the dataset doesn't track.
- Review scores belong to orders, so categories in the same order share a score.
- Delivery time and late share are calculated over item rows, so orders with more items weigh more. Delivered orders with no delivery date (8 orders) are excluded.
- August 2018 is the last month in the data and may be understated.
- Q9 shows raw counts, not repeat rates.
- Findings show patterns, not causes.

## How to reproduce

1. Download the dataset from the Kaggle link above.
2. Load the six tables listed under Dataset into SQLite (for example with DB Browser for SQLite), keeping the file names as table names.
3. Run the `.sql` files in this repository.
