# Foreign Key

*DBMS & SQL › Relational Database Design*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/foreign-key

The previous topic covered primary keys, the column that uniquely identifies a row. This topic covers the foreign key, the column that lets one table point reliably to a row in another table.

Foreign keys are what actually connect tables together, turning a set of separate tables into a true relational database.

![An order customer_id column pointing to a specific customer id, a foreign key relationship](../images/foreign-key/1786026641430-160697055.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A small shop stored orders in one table and customers in another, connecting them just by typing a customer id number into the order manually. One day, a customer record was deleted, but nobody updated the orders that referenced it, leaving several orders pointing at a customer that no longer existed. Reports started failing since they could not find matching customer details for those orders.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without an enforced link between related tables, it is easy to end up with broken, orphaned references, data pointing at something that does not actually exist.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A foreign key lets the database enforce this link automatically, blocking any change that would create a broken reference, which is called referential integrity.

![An order referencing a customer that does not exist, an orphaned, broken reference](../images/foreign-key/1786026643369-921022060.png)

---

## 2. Core Concepts

### 2.1 What a foreign key is

A foreign key is a column in one table that references the primary key of another table, linking a row in each together.

### 2.2 Referential integrity

Referential integrity means the database will not allow a foreign key value that does not match an actual existing primary key value in the referenced table.

### 2.3 The referencing and referenced table

The table with the foreign key column is the referencing table. The table whose primary key is being pointed to is the referenced table.

### 2.4 Delete and update behavior

A foreign key can be configured with rules for what happens if the referenced row is deleted or updated, like CASCADE, which applies the same change downstream, or RESTRICT, which blocks it.

### 2.5 One table can have several foreign keys

A single table, like an order_items table, can have foreign keys pointing to more than one other table, like both orders and products.

| Term | Meaning |
|---|---|
| Foreign key | A column referencing another table primary key |
| Referential integrity | The guarantee that a reference always points to something real |
| CASCADE | Automatically apply the same change to related rows |
| RESTRICT | Block a change that would break a reference |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using a foreign key**
> 
> - Define the foreign key column in the referencing table, matching the referenced table primary key type.
> - Add a FOREIGN KEY constraint pointing to that primary key.
> - Any insert or update with an invalid reference is now automatically rejected by the database.
> - Decide the delete behavior, like CASCADE or RESTRICT, based on what should happen to related rows.

![A foreign key constraint blocking an insert that references a customer that does not exist](../images/foreign-key/1786026645117-585393469.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The delete behavior of a foreign key decides what happens to related rows when the referenced row is deleted, CASCADE removes them too, RESTRICT blocks the deletion entirely.

![A customer being deleted, with CASCADE removing their orders too, or RESTRICT blocking the deletion](../images/foreign-key/1786026646726-682007171.png)

Foreign keys can chain across multiple tables, connecting an entire related structure together, like customers, orders, and order items.

![Customers linked to orders, and orders linked to order items, through a chain of foreign keys](../images/foreign-key/1786026648340-521782606.png)

---

## 5. Examples

### 5.1 A simple example

An orders table with a customer_id column, a foreign key referencing the customers table id column.

### 5.2 A slightly bigger example

An order_items table with foreign keys pointing to both orders and products, linking which product belongs to which order.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce platform relies on foreign keys throughout its schema, orders reference customers, order items reference both orders and products. This chain of foreign keys is what guarantees the entire order history stays consistent and reliable, even as millions of orders are created.

---

## 6. Code Implementation

Defining a foreign key linking orders to customers.

```sql
CREATE TABLE customers (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE orders (
    id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- This works, customer 1 exists.
INSERT INTO customers (id, name) VALUES (1, 'Priya');
INSERT INTO orders (id, customer_id, total) VALUES (1, 1, 250.00);

-- This fails, customer 99 does not exist.
-- INSERT INTO orders (id, customer_id, total) VALUES (2, 99, 100.00);
```

---

## 7. Libraries & Ecosystem

- PostgreSQL and MySQL, both fully supporting foreign key constraints with configurable delete behavior.
- ORMs, like Sequelize or Hibernate, generate foreign key constraints automatically based on defined relationships.
- Database diagramming tools visualize foreign key relationships as connecting lines between tables.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Foreign keys guarantee referential integrity automatically, without relying on application code alone.
- They make relationships between tables explicit and easy to understand.
- They prevent orphaned, broken references from ever being created.

### 8.2 Limitations

- Foreign key checks add a small amount of overhead on every insert, update, and delete.
- Poorly planned CASCADE behavior can delete more data than intended if not carefully reviewed.
- Very large, deeply nested chains of foreign keys can make some operations more complex to reason about.

### 8.3 Alternatives to consider

Some very high write systems intentionally skip foreign key constraints and enforce integrity in application code instead, trading safety for raw write speed, but this should be a deliberate, informed choice.

---

## 9. Best Practices

- Always define foreign keys explicitly for real relationships, rather than relying only on naming conventions.
- Choose delete behavior deliberately, understanding exactly what CASCADE will remove.
- Index foreign key columns, covered in a later module, since they are frequently used in joins.

---

## 10. Real Company Usage

E-commerce platforms rely on foreign keys to keep orders, customers, and products consistently linked.

Banking systems use foreign keys to ensure every transaction references a real, existing account.

Almost every well designed relational schema uses foreign keys to enforce these relationships automatically.

---

## 11. Hands-on Project

Practice defining and testing a foreign key relationship.

1. Create a customers table and an orders table with a foreign key linking them.
2. Insert a customer, then insert an order referencing that customer.
3. Try inserting an order referencing a customer id that does not exist, and observe it get rejected.
4. Try deleting a customer that has orders, and observe the RESTRICT behavior in action.

---

## 12. Production Tips & Debugging

- If an insert unexpectedly fails with a foreign key error, check that the referenced row actually exists first.
- Review CASCADE delete behavior carefully before relying on it in production, it can remove more than expected.
- Add indexes on foreign key columns to keep joins and referential checks fast.

> **Common mistake**
> 
> Skipping foreign key constraints entirely to save a small amount of write overhead, then discovering broken, orphaned references much later once bad data has already accumulated.

---

## 13. Summary

A foreign key connects one table to another by referencing its primary key, and the database enforces that the reference always points to something real.

- Referential integrity prevents orphaned, broken references from being created.
- Delete behavior like CASCADE or RESTRICT controls what happens to related rows.
- The next topic covers candidate and composite keys, other kinds of keys used in relational design.

