# Project Features

**Project:** Online Store — E-Commerce Database Management System
**Course:** Database Systems (BSCS)

This file lists the 10 functional features implemented in
[`ecommerce_store.sql`](./ecommerce_store.sql). Each feature is a real store
operation written in SQL.

| # | Feature | Operation | SQL Used |
|---|---------|-----------|----------|
| 1 | Register a new customer | Add record | `INSERT` |
| 2 | Add a new product to the catalog | Add record | `INSERT` |
| 3 | Place a new order with line items | Add records | `INSERT` + subquery `UPDATE` |
| 4 | Record a payment and mark order paid | Add + update | `INSERT` + `UPDATE` |
| 5 | Update product price and restock | Update data | `UPDATE` |
| 6 | Cancel / delete an order | Delete record | `DELETE` (with cascade) |
| 7 | Search & filter products | Search data | `SELECT` + `WHERE` + `JOIN` |
| 8 | View a customer's order history | Read data | multi-table `JOIN` |
| 9 | Average rating per product | Report | `LEFT JOIN` + `GROUP BY` + `AVG` |
| 10 | Best-selling products & revenue | Report | `GROUP BY` + `SUM` + `HAVING` |

## Feature Details

1. **Register a new customer** — Inserts a shopper into `Customers`. Email is `UNIQUE`, so duplicates are rejected.
2. **Add a new product** — Inserts an item into `Products` under a valid category (enforced by a foreign key).
3. **Place a new order** — Creates an order header, adds multiple line items in `OrderItems`, then sets the order total with a subquery.
4. **Record a payment** — Inserts into `Payments` (one payment per order) and updates the order status to `Paid`.
5. **Update price & restock** — Raises a product's price by 10% and increases another product's stock.
6. **Cancel / delete an order** — Deletes an order; its line items and payment are removed automatically via `ON DELETE CASCADE`.
7. **Search & filter products** — Finds products by category, price range and name pattern, sorted by price.
8. **Customer order history** — Joins `Customers`, `Orders`, `OrderItems` and `Products` to list everything a customer ordered.
9. **Average rating per product** — Uses a `LEFT JOIN` so products with no reviews still appear, with `AVG` and `COUNT`.
10. **Best-selling products & revenue** — Aggregates units sold and revenue per product using `SUM`, `HAVING` and `ORDER BY`.

## SQL Command Coverage

- **DDL:** `CREATE DATABASE`, `CREATE TABLE`, `ALTER TABLE`, `CREATE INDEX`, `CREATE VIEW`, primary/foreign keys, `CHECK` constraints
- **DML:** `INSERT`, `SELECT`, `UPDATE`, `DELETE`, `JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`, aggregates
- **DCL:** `CREATE USER`, `GRANT`, `REVOKE`, `FLUSH PRIVILEGES`
