# Keys and Constraints

*Master High Level Design › Database Fundamentals*

Source: https://algorithmxlr8.io/hld/keys-and-constraints

A cashback app in Vadodara gives every new user ₹100 on signup. Within a month the finance team notices that bonuses paid are 30% higher than real new users. Some people signed up as Rahul@mail.com and again as rahul@mail.com. Others tapped the signup button twice quickly and got two accounts with exactly the same email.

The code did check for an existing email before inserting. Yet duplicates still appeared. Worse finance found orders pointing to restaurants that had been deleted months earlier so reports could not say who to pay.

The checks lived in application code. The database itself had no rules at all.

![Two signup requests both ask whether rahul at mail dot com exists and both hear no then both insert so two rows are saved unless a unique constraint makes the second insert fail](../images/keys-and-constraints/race.png)

*Checking in code first cannot stop two requests racing*

This topic explains **keys and constraints**. You will learn every kind of key and every common constraint and the choices for foreign keys when rows are deleted. You will also learn the tricky cases around NULL and case and soft deletes and how to add constraints to big live tables.

---

## 1. What Are Keys and Constraints?

A **key** is a column or set of columns that identifies rows or links tables. A **constraint** is a rule the database checks whenever a row is inserted or changed. If a change breaks a rule the database rejects it with an error.

Keys are themselves a kind of constraint. A primary key promises that no two rows share the same value and that the value is never missing. A foreign key promises that a referenced row really exists.

> 💡 **Think of Aadhaar and a Bank Account**
> 
> A bank links each account to one Aadhaar number. The bank refuses to open a second account for the same person under a scheme that allows only one. It also refuses to open an account for an Aadhaar number that does not exist.
> 
> These checks happen at the counter no matter which clerk is working. Nobody relies on every clerk remembering the rules.
> 
> **Constraints are those counter rules. They hold no matter which part of your code writes to the table.**

---

## 2. Kinds of Keys

Database books use several key names. They nest inside each other.

![Super keys contain candidate keys which split into one primary key such as id and alternate keys such as email kept unique](../images/keys-and-constraints/key-family.png)

*How the kinds of keys relate*

| Key | Meaning | Cashback App Example |
|---|---|---|
| Super key | Any set of columns that uniquely identifies a row | id with email |
| Candidate key | A super key with no extra columns | id or email |
| Primary key | The candidate key chosen as the main identifier | id |
| Alternate key | A candidate key not chosen as primary | email with a UNIQUE constraint |
| Composite key | A key made of more than one column | user_id and coupon_id in redemptions |
| Foreign key | A column that points to a key in another table | orders.restaurant_id |
| Surrogate key | A generated value with no business meaning | An auto increment id |
| Natural key | A real world value used as a key | A PAN or a phone number |

Use a surrogate primary key in most tables and protect natural values such as email with a UNIQUE constraint. Real world values change. People switch phone numbers and fix typos in emails. A surrogate key never needs to change so every foreign key that points to it stays valid.

The size of the primary key matters more than it looks. MySQL's InnoDB stores each table in primary key order and every secondary index stores a copy of the primary key. A 16 byte UUID key therefore makes every index on the table larger than an 8 byte integer would. Random UUIDs also insert in random places which splits pages. Time ordered UUID version 7 keys fix the ordering problem but not the size.

---

## 3. The Common Constraints

Every relational database supports the same core group of constraints. Each one blocks a different kind of bad data.

| Constraint | What It Guarantees | Example |
|---|---|---|
| NOT NULL | The column always has a value | users.email cannot be empty |
| UNIQUE | No two rows share the value | One account per email |
| PRIMARY KEY | UNIQUE plus NOT NULL for the main identifier | users.id |
| FOREIGN KEY | The referenced row exists | orders.restaurant_id points to a real restaurant |
| CHECK | A condition on the row is true | cashback_amount is between 0 and 500 |
| DEFAULT | A value is filled in when none is given | created_at defaults to now |
| EXCLUSION | No two rows conflict under a custom rule | No overlapping bookings for one table in PostgreSQL |

DEFAULT is not a rule that rejects data. It fills gaps. It is listed here because it is defined in the same place and works alongside the others.

Composite unique constraints solve many business rules. A coupon that each user may redeem once needs a UNIQUE rule on user_id and coupon_id in the redemptions table. Two quick taps on redeem then produce one row and one error instead of two discounts.

---

## 4. Why Code Checks Are Not Enough

The opening story shows the classic mistake. The code asked whether the email existed and inserted only if it did not. Two requests arriving within a few milliseconds both saw no row and both inserted.

1. Request A checks and finds no row.
2. Request B checks and finds no row.
3. Request A inserts.
4. Request B inserts and now there are two accounts.

This is called a **check then act** race. Only the database can close it because only the database sees both inserts at once. With a UNIQUE constraint the second insert fails and the code can show a friendly message such as this email is already registered.

Code checks are still useful. They give quick friendly errors before a round trip. Treat them as a convenience and treat constraints as the real guard.

### 4.1 Handling Constraint Errors

When a constraint rejects a write the database returns a specific error code. PostgreSQL uses 23505 for a unique violation and 23503 for a foreign key violation. MySQL reports duplicate entries as error 1062. Catch these codes and turn them into clear messages for users instead of a generic server error.

Many writes can avoid the error entirely. PostgreSQL supports INSERT with ON CONFLICT DO NOTHING or DO UPDATE. MySQL has INSERT with ON DUPLICATE KEY UPDATE. A signup or a redemption written this way is safe to retry because the second attempt simply finds the existing row.

---

## 5. Foreign Keys in Depth

A foreign key links a child row to a parent row. The database checks the link on every insert and update of the child. It also decides what happens to children when the parent is deleted or its key changes.

### 5.1 Delete and Update Actions

![Deleting restaurant 9 is refused under RESTRICT or also deletes its menu items under CASCADE or leaves rows with an empty link under SET NULL](../images/keys-and-constraints/fk-actions.png)

*What a foreign key does when the parent row is deleted*

| Action | On Parent Delete | Good For |
|---|---|---|
| RESTRICT or NO ACTION | Refuse the delete while children exist | Orders and payments that must never lose their parent |
| CASCADE | Delete the children too | Menu items that mean nothing without their restaurant |
| SET NULL | Keep children with an empty link | An optional link such as a referred_by user |
| SET DEFAULT | Point children to a default parent | Rare cases such as an unknown category |

Use CASCADE with care. One delete can quietly remove thousands of rows across several tables. For money related data prefer RESTRICT and archive the parent with a status column instead of deleting it.

### 5.2 Index the Foreign Key Column

When a parent row is deleted the database must find its children. Without an index on the child column such as orders.restaurant_id it scans the whole orders table and may hold locks for a long time. MySQL's InnoDB creates that index automatically. PostgreSQL does not so you must add it yourself.

### 5.3 Deferrable Constraints

Sometimes two rows must point at each other or a batch of rows is only valid once the whole batch is in. PostgreSQL lets foreign keys and unique constraints be marked deferrable so they are checked at commit time instead of after each statement.

---

## 6. Tricky Cases

Constraints behave in surprising ways around a few edge cases.

### 6.1 NULL in Unique Columns

SQL treats NULL as unknown. So two NULLs are not considered equal. PostgreSQL and MySQL allow many rows with NULL in a UNIQUE column. SQL Server allows only one. PostgreSQL 15 added NULLS NOT DISTINCT for when you want at most one NULL.

### 6.2 Case and Spaces

A plain UNIQUE constraint treats Rahul@mail.com and rahul@mail.com as different values. That is exactly how the Vadodara duplicates slipped through. Normalize emails to lowercase and trim spaces before saving. As a second guard create a unique index on the lowercased value or use a case insensitive type such as citext in PostgreSQL.

### 6.3 Soft Deletes

If deleted users keep their row with a deleted_at time a plain UNIQUE on email blocks anyone from signing up again with that email. PostgreSQL supports a partial unique index that applies only where deleted_at is NULL. Only active accounts must then be unique.

### 6.4 CHECK Support

MySQL accepted CHECK syntax for years but ignored it. It started enforcing CHECK constraints in version 8.0.16. Older MySQL databases may have CHECK definitions that never ran.

---

## 7. Constraints at Scale

Constraints become harder as data spreads across machines.

- **Manually sharded databases:** a foreign key cannot point to a row on another shard. Uniqueness across shards needs a separate lookup table or a global index.
- **MongoDB sharded collections:** a unique index must include the shard key as its prefix.
- **Distributed SQL databases** such as CockroachDB and Spanner support foreign keys and global uniqueness at the cost of extra coordination on writes.
- **Microservices:** each service owns its own database so a foreign key cannot cross service boundaries. Links between services are checked in code and repaired by background jobs.

Each foreign key and unique check also costs a little on every write. For most systems that cost is tiny compared with the cost of cleaning up bad data. Only at very high write rates does it become a real design factor.

---

## 8. Adding Constraints to Live Tables

Adding a constraint to a table with 50 million rows can lock it while every row is checked. Large tables need a gentler approach.

1. Clean the existing bad data first such as merging duplicate accounts.
2. In PostgreSQL add the constraint with NOT VALID. New rows are checked at once and old rows are not checked yet.
3. Run VALIDATE CONSTRAINT later. It checks old rows with a lighter lock that does not block normal reads and writes.
4. For unique rules build the unique index with CREATE INDEX CONCURRENTLY first and then attach it as a constraint.

The **Database Migrations** topic covers safe rollout of schema changes in more detail.

---

## 9. Choosing Constraints for a New Table

Run through this checklist whenever you create a table.

1. Give it a surrogate primary key.
2. Mark every column that must always have a value as NOT NULL.
3. Find every natural value that must be unique and add UNIQUE with the right case and soft delete handling.
4. Add a foreign key for every link to another table and choose its delete action on purpose.
5. Index every foreign key column.
6. Add CHECK rules for ranges and allowed values such as amounts above zero.
7. Add DEFAULT values for timestamps and statuses.

Constraints also act as documentation. A new engineer reading the schema learns that an order always has a restaurant and a user can redeem a coupon once without reading any application code.

---

## 10. A Worked Example

The Vadodara app has 800,000 users and gets about 3,000 signups a day. The signup bonus is ₹100.

> 💡 **Dry Run**
> 
> - **Case duplicates:** a cleanup query finds 9,000 accounts whose lowercased email matches another account. That is ₹9 lakh in extra bonuses.
> - **Race duplicates:** about 0.5% of signups are double taps. At 3,000 a day that is about 15 extra accounts daily or about ₹45,000 a month.
> - **The fix for emails:** lowercase and trim on save plus a unique index on the lowercased email that ignores soft deleted rows.
> - **Rollout:** merge the 9,000 duplicates then build the index concurrently. The table stays fully usable during the build.
> - **The fix for orphans:** add a foreign key from orders to restaurants with RESTRICT. Restaurants are now archived with a status column instead of deleted.
> - **The fix for bonus limits:** a CHECK that cashback_amount is between 0 and 500 catches a bug that once tried to credit ₹10,000.
> - **Result:** double taps now hit the unique index and the second request gets a clear already registered message.

| Problem | Before | After |
|---|---|---|
| Duplicate emails by case | 9,000 accounts | Blocked by a lowercase unique index |
| Duplicate emails by double tap | About 15 a day | Second insert fails |
| Orders with deleted restaurants | Thousands | Delete refused by the foreign key |
| Wrong cashback amounts | Possible | Rejected by CHECK |

---

## 11. Common Mistakes

Teams often rely on luck instead of constraints.

- **Checking for duplicates only in code:** concurrent requests slip through.
- **Case sensitive email uniqueness:** the same person registers twice.
- **No foreign keys to save effort:** orphan rows pile up and reports stop adding up.
- **CASCADE on important data:** one delete wipes out order history.
- **Missing index on the child column:** parent deletes lock and scan big tables.
- **Natural keys as primary keys:** a changed phone number breaks every reference.
- **Adding constraints on huge tables in one step:** the table locks during peak hours.

---

## 12. Questions Interviewers Ask

Keys and constraints come up in database rounds and in system design when correctness matters. These answers cover the usual follow ups.

- **What is the difference between a primary key and a unique key?** A primary key is unique and never NULL and there is one per table. A table can have many unique keys.
- **Surrogate or natural primary key?** Surrogate in most cases because real world values change. Protect natural values with UNIQUE.
- **Why not just check for duplicates in code?** Two requests can check at the same moment and both insert. Only a database constraint closes that race.
- **What happens to children when a parent is deleted?** It depends on the foreign key action such as RESTRICT or CASCADE or SET NULL.
- **How do you keep uniqueness with soft deletes?** A partial unique index that covers only rows that are not deleted.
- **How do you enforce uniqueness across shards?** A global lookup table or a distributed database with global indexes.

> **Golden Rule**
> 
> Let the database guard every rule that must always hold. Code checks give friendly messages but only constraints survive concurrent requests and buggy code paths.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Candidate key | Smallest column set that identifies a row |
| Primary key | Chosen candidate key that is unique and never NULL |
| Alternate key | Other candidate keys protected with UNIQUE |
| Foreign key | Points to a real row in another table |
| Surrogate key | Generated ID with no business meaning |
| Constraints | NOT NULL and UNIQUE and CHECK and FOREIGN KEY and EXCLUSION |
| Race | Check then act in code lets duplicates through |
| FK actions | RESTRICT and CASCADE and SET NULL and SET DEFAULT |
| FK index | Always index the child column |
| Case | Unique index on the lowercased value |
| Soft delete | Partial unique index on active rows |
| Big tables | NOT VALID then VALIDATE and concurrent index builds |
| Errors | Catch unique and foreign key codes or use upserts |
