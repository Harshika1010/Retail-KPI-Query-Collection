# Retail KPI Query Collection — Results

## Dataset overview
- Categories: 3 (Furniture, Office Supplies, Technology)
- Products: 6 (including one intentionally unsold product)
- Sales records: 15 fictional transactions
- Currency: integer Indian rupees (INR)
- Dates: ISO format (`YYYY-MM-DD`)
- Missing region: one transaction; reported as `Unknown`.

## 1. Category performance
| category_name | revenue_rupees | units_sold | transactions |
| --- | --- | --- | --- |
| Furniture | 42300 | 9 | 6 |
| Technology | 7650 | 9 | 3 |
| Office Supplies | 6400 | 36 | 6 |

## 2. Product performance (includes unsold products)
| product_name | category_name | revenue_rupees | units_sold | transactions |
| --- | --- | --- | --- | --- |
| Study Desk | Furniture | 24800 | 4 | 3 |
| Office Chair | Furniture | 17500 | 5 | 3 |
| Wireless Mouse | Technology | 7650 | 9 | 3 |
| Printer Paper | Office Supplies | 3640 | 13 | 3 |
| Notebook Pack | Office Supplies | 2760 | 23 | 3 |
| Bluetooth Speaker | Technology | 0 | 0 | 0 |

## 3. Region performance (missing region shown as Unknown)
| region | revenue_rupees | units_sold | transactions |
| --- | --- | --- | --- |
| North | 31800 | 6 | 4 |
| West | 11250 | 7 | 3 |
| South | 8340 | 13 | 4 |
| East | 4000 | 20 | 3 |
| Unknown | 960 | 8 | 1 |

## 4. Monthly sales trend
| sales_month | revenue_rupees | units_sold | transactions |
| --- | --- | --- | --- |
| 2026-01 | 16350 | 11 | 4 |
| 2026-02 | 7280 | 15 | 4 |
| 2026-03 | 24480 | 14 | 4 |
| 2026-04 | 8240 | 14 | 3 |

## 5. Customer performance
| customer_name | revenue_rupees | units_sold | transactions |
| --- | --- | --- | --- |
| Aarav Stores | 25600 | 5 | 3 |
| Evergreen Shop | 14160 | 11 | 3 |
| Delta Retail | 7740 | 8 | 3 |
| City Mart | 5450 | 15 | 3 |
| Bright Stationers | 3400 | 15 | 3 |

## 6. Reconciliation check
| raw_sales_total_rupees | category_report_total_rupees | product_report_total_rupees |
| --- | --- | --- |
| 56350 | 56350 | 56350 |

**Reconciliation status: PASS.** Category and product report totals are checked against the raw sales total.

## Key observations
- The product report retains the unsold product and shows zero revenue and zero units.
- The region report groups the missing region under `Unknown` rather than dropping that sale.
- Revenue is calculated as `quantity × unit_price_rupees`.
- Category and product totals reconcile to the raw sales total.
