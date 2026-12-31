# Online Shopping Database - T-SQL Task

## About This Project

This is a human-written T-SQL project based on a real-world-style online retail dataset. I created this project as part of my database work to practice the role of a database consultant and understand how an online shopping system connects customer, order, product, and payment information.

The project uses five data sources:

- `Customers.csv`
- `Products.csv`
- `Orders.csv`
- `Order_items.csv`
- `Payments.csv`

## What I Did

In this task, I created the `OnlineShoppingDB` database and used T-SQL to structure the five datasets as related tables. I then established foreign-key relationships between customers, orders, ordered items, products, and payments so that the database represents the complete flow of an online purchase.

I also wrote queries and a stored procedure for practical business scenarios, including:

- Finding customers whose order totals fall within a specific range
- Finding purchases made by customers in the UK or Australia
- Calculating values after VAT
- Applying a 12.2% VAT adjustment to qualifying payments
- Finding the most popular products and their quantities
- Applying a 5% discount to high-value Laptop and Smartphone purchases
- Finding customers with payments but no purchased items
- Retrieving the highest-value orders
- Finding products purchased more than ten times

## Database Relationships

The database follows this structure:

![Online Shopping Database Diagram](database-diagram.png)

```text
Customers 1 ---> * Orders
Orders    1 ---> * Order_items
Products  1 ---> * Order_items
Orders    1 ---> * Payments
```

- A customer can place multiple orders.
- An order can contain multiple order items.
- An order item connects an order to a product.
- An order can have related payment records.

## Files

- `task2.sql` - Database creation, table relationships, business queries, and the discount stored procedure.
- `database-diagram.png` - Visual diagram of the database relationships.

## Technologies

- Microsoft SQL Server
- T-SQL

## How to Run

1. Import the five CSV files into SQL Server tables with matching table names and columns.
2. Open `task2.sql` in SQL Server Management Studio or another T-SQL editor.
3. Run the script to create the database relationships and execute the queries.
4. Review or run `ApplyHighValueDiscount` to apply the Laptop and Smartphone discount policy.
