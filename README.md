# Online Store — E-Commerce Database Management System

A complete relational database project for an online store, built for the
**Database Systems (BSCS)** course. It models customers, products, orders,
payments, suppliers, and reviews, and implements **10 functional features**
using SQL across **DDL, DML, and DCL** commands.

> **Engine:** MySQL 8.0 (also runs on MariaDB 10.x)
> **Main script:** [`ecommerce_store.sql`](./ecommerce_store.sql)

---

## How to Run

```bash
# Option 1 — command line
mysql -u root -p < ecommerce_store.sql

# Option 2 — MySQL Workbench
# File > Open SQL Script > ecommerce_store.sql > Execute (lightning bolt)
```

The script drops and recreates the `ecommerce_store` database, builds all
tables, loads sample data, runs every feature query, creates a reporting view,
and sets up access-control users.

---

## Scenario

An online store needs to manage its catalog, take customer orders, collect
payments, track inventory and suppliers, and let customers leave product
reviews. The database keeps all of this consistent and queryable for daily
operations and sales reporting.

---

## Database Schema (9 tables)

| Table | Purpose | Key relationships |
|-------|---------|-------------------|
| `Customers` | Registered shoppers | 1–to–many with Orders, Reviews |
| `Categories` | Product groupings | 1–to–many with Products |
| `Suppliers` | Companies that supply products | many–to–many with Products |
| `Products` | Items for sale | belongs to a Category |
| `ProductSuppliers` | Junction: which supplier sells which product | many–to–many |
| `Orders` | Order headers | belongs to a Customer; 1–to–1 with Payments |
| `OrderItems` | Line items per order | junction Orders ↔ Products |
| `Payments` | One payment per order | 1–to–1 with Orders |
| `Reviews` | Product ratings & comments | belongs to Customer + Product |

Relationship types demonstrated: **one-to-one** (Orders ↔ Payments),
**one-to-many** (Customers → Orders), and **many-to-many**
(Orders ↔ Products via OrderItems, Products ↔ Suppliers via ProductSuppliers).
The schema is normalized to **3NF** to avoid redundancy.

---

## The 10 Features

| # | Feature | Operation | SQL focus |
|---|---------|-----------|-----------|
| 1 | Register a new customer | Add record | `INSERT` |
| 2 | Add a new product to the catalog | Add record | `INSERT` |
| 3 | Place a new order with line items | Add records | `INSERT` + subquery `UPDATE` |
| 4 | Record a payment and mark order paid | Add + update | `INSERT` + `UPDATE` |
| 5 | Update product price and restock | Update data | `UPDATE` |
| 6 | Cancel / delete an order | Delete record | `DELETE` (cascade) |
| 7 | Search & filter products | Search data | `SELECT` + `WHERE` + `JOIN` |
| 8 | View a customer's order history | Read data | multi-table `JOIN` |
| 9 | Average rating per product | Report | `LEFT JOIN` + `GROUP BY` + `AVG` |
| 10 | Best-selling products & revenue | Report | `GROUP BY` + `SUM` + `HAVING` |

---

## SQL Command Coverage

- **DDL** — `CREATE DATABASE`, `CREATE TABLE`, `ALTER TABLE`, `CREATE INDEX`,
  `CREATE VIEW`, primary/foreign keys, `CHECK` constraints.
- **DML** — `INSERT`, `SELECT`, `UPDATE`, `DELETE`, `JOIN`, `LEFT JOIN`,
  `GROUP BY`, `HAVING`, aggregate functions.
- **DCL** — `CREATE USER`, `GRANT`, `REVOKE`, `FLUSH PRIVILEGES`.

---

## Repository Contents

```
.
├── ecommerce_store.sql     # Full schema + sample data + 10 features + DCL
└── README.md               # This file
```

The full write-up (scenario, schema, ER diagram, per-feature explanations and
screenshots) is in the project documentation submitted on Slate.
