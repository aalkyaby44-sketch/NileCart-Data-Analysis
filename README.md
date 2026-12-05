# NileCart Analytics — SQL Server Cleaning + Power BI Dashboard

End-to-end data analyst portfolio project on a **synthetic** Egyptian e-commerce dataset ("NileCart"): raw messy tables → cleaning in SQL Server → star-schema model → 3-page Power BI dashboard.

> The data is fictional and was generated deliberately with real-world quality problems (inconsistent text, mixed formats, duplicates, orphan keys, impossible dates). No real customers are involved.

## Tools
- SQL Server Express + SSMS (T-SQL)
- Power BI Desktop (DAX, star schema)
- Raw data: 6 tables

| Raw table | Rows |
|---|---|
| customers | 8,280 |
| products | 133 |
| orders | 20,121 |
| order_items | 43,857 |
| returns | 2,364 |
| marketing_spend | 86 |

## Pipeline
`stg_*` (raw, untouched) → `clean_*` (types/format fixes, mappings, de-duplication) → `final_*` (typed, flagged, ready for BI).
Mapping tables drive standardisation: `map_governorate`, `map_channel`, `map_brand`, `map_category`, `map_reason`, `map_payment`, `map_customer_dup`, `map_product_dup`. Decisions are recorded in `cleaning_log.txt`.

## Cleaning decisions
| Area | Problem | Decision |
|---|---|---|
| Text | Extra spaces, mixed case, Arabic/English variants | `LTRIM/RTRIM`, mapping tables for governorate, channel, brand, category, payment method, return reason |
| Numbers | `EGP`, thousands commas, `pcs`, `10%` vs `0.1` | Strip symbols, `TRY_CAST` to `DECIMAL(12,2)` / `INT` |
| Placeholders | `0`, `9,999,999`, `-1`, `500` as fake values | Set to `NULL` (never guess) |
| Empty vs NULL | Empty strings mixed with NULL | Empty text converted to `NULL` |
| Discount | NULL discount | Treated as `0` |
| Duplicates | Exact and key-based duplicates | Verified `DISTINCT rows = DISTINCT keys` before deleting; child rows re-pointed to the surviving parent via `map_*_dup` tables |
| Missing unit price | 452 rows | Filled from product `list_price`: orders before 2025-10-01 use `list_price / 1.12` (prices rose 12% in Oct 2025); 421 filled, 31 stay NULL |
| Orphan order items | Items pointing to non-existent orders/products (ghost IDs `ORD-9xxxxx`, `P5xxx`) | 562 rows moved to quarantine table `orphan_order_items`; 215 of them belong to valid orders and are real revenue lines, so they were restored with `product_id = NULL` and `product_key_issue = 1` |
| Impossible dates | Delivery before order (78 rows); order date placeholder in 2027 (59 rows) | Flagged in `date_issue`, offending date set to `NULL` (not silently fixed) |
| Order totals | Reconciled `order_total` vs items + shipping | Flag column `total_check`: `ok`, `total_higher`, `total_lower`, `incomplete_items`, `no_items` |
| Customers | Remaining unresolved duplicates | Documented below as a limitation |

Principles: keep raw data untouched, prefer `NULL` over guessing, flag instead of silently fixing, and quarantine instead of deleting what might be real.

## Data model (Power BI)
Direct connection to SQL Server (`final_*` tables), one-to-many relationships:
- `final_customers[customer_id]` → `final_orders[customer_id]`
- `final_orders[order_id]` → `final_order_items[order_id]`
- `final_products[product_id]` → `final_order_items[product_id]`
- `final_orders[order_id]` → `final_returns[order_id]`

## Key measures
| Measure | Logic |
|---|---|
| Total Sales | `quantity × unit_price × (1 − discount%)` on orders not Cancelled/Failed |
| Sales (Known Product) | Same, but only lines with a known product, quantity and price |
| Total Cost | `quantity × cost_price`, same rows as Sales (Known Product) |
| Total Profit / Profit Margin % | Sales (Known Product) − Total Cost, and the ratio |
| Total Orders / Active Customers | Distinct orders / customers excluding Cancelled & Failed |
| Avg Order Value | Total Sales ÷ Total Orders |
| Returned Orders / Return Rate % | Distinct returned orders; ÷ all orders |
| Cancel Rate % | Cancelled orders ÷ all orders |

**Why two sales measures?** The 215 restored lines have no product, so no cost. Profit computed from Total Sales would be inflated (revenue without cost). Profit and margin therefore use *Sales (Known Product)* so numerator and cost cover exactly the same rows; revenue KPIs use *Total Sales*.

## Dashboard (3 pages)
### Sales
![Sales page](images/sales.png)

### Profit & Cost
![Profit and Cost page](images/profit_cost.png)

### Customers & Returns
![Customers and Returns page](images/customers_returns.png)
1. **Sales** — Total Sales, Total Orders, Avg Order Value, Active Customers; monthly trend; Top 9 governorates; sales by category; sales by payment method.
2. **Profit & Cost** — Sales (Known Product), Total Cost, Total Profit, Margin; profit vs cost by month; Top 9 governorates by profit; margin by category; Top 10 products by profit.
3. **Customers & Returns** — Active Customers, Return Rate, Cancel Rate, Returned Orders; return rate by month and by acquisition channel; returns by reason; Top 10 customers by sales.

Navigation uses a page navigator in the header; slicers for governorate and year/month.

## Headline numbers (all periods)
| Metric | Value |
|---|---|
| Total Sales | 64.35M EGP (matches SQL: 64,345,358) |
| Total Orders (non-cancelled/failed) | ~17.6K |
| Avg Order Value | ~3.65K EGP |
| Total Profit | 15.76M EGP (Sales Known Product 64.08M − Cost 48.32M) |
| Profit Margin | 24.6% |
| Return Rate | 7.3% |
| Cancel Rate | 8.0% (1,597 of 19,883 orders) |

## Findings
- Sales grow from ~2.3M/month (Jan 2025) to ~5.0M (Oct 2026), with visible peaks around White Friday (Nov 2025).
- Cairo, Giza and Alexandria lead sales; Electronics is the top category (~25M) followed by Home & Kitchen.
- Cash on Delivery is ~51% of sales.
- **The biggest category is not the most profitable:** Grocery has the highest margin (31.0%), Sports the lowest (22.0%), while Electronics leads sales.
- **TikTok Ads has a return rate of 14.9%**, about double the other channels (~6–7.6%).
- Top return reason: Defective (477), then Wrong Size (276) and Late Delivery (269).

## Known limitations
- 215 order lines have no product → excluded from profit/margin, and appear as `(Blank)` category.
- Some orders have unrecoverable lost lines (ghost `ORD-9xxxxx` items), so `order_total` differs from items + shipping: 827 orders `total_higher`, 239 `total_lower`.
- 31 order lines still have no unit price; some products have NULL cost/list price.
- NULL `shipping_fee` is treated as 0 in reconciliation, although the real fee may have been 35/45/65/80.
- Around 47 customer duplicates (NULL email/phone or differing phone) were not confirmed as duplicates and were kept.
- 59 orders have no order date and are excluded from time charts; 198 orders reference customers missing from the customers table (shown as `(Blank)`/Unknown governorate).
- Return Rate % uses all orders (including cancelled/failed) as denominator.
- Dashboard is connected to a local SQL Server; a published version would show a snapshot.

## Repository contents
```
/sql            cleaning scripts (staging → clean → final)
/data           raw CSVs (synthetic)
/powerbi        NileCart.pbix
/images         dashboard screenshots
cleaning_log.txt
README.md
```
