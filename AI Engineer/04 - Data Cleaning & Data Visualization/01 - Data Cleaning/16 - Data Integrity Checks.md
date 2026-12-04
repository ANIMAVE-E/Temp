# Data Integrity Checks

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/data-integrity-checks

The previous lesson covered data validation checking each column and row against rules. This lesson covers data integrity checks. They go a step further and confirm that relationships between fields and between tables stay consistent with each other.

![Data spread across related tables or fields confirmed by data integrity checks to actually hold true resulting in related data staying consistent with itself across the whole dataset](../images/data-integrity-checks/1785927154814-240572579.png)

*This is exactly what data integrity checks do: confirming that relationships between related pieces of data actually stay true.*

---

## 1. Introduction

### 1.1 What is it?

Data integrity checks confirm that related pieces of data agree. A reference must point to a record that exists. Two related fields in one row must make sense together. A stored total must equal the sum of its parts. Each value can look fine on its own while the relationship between them is broken.

### 1.2 Why does it exist?

Data integrity checks exist because individual values can each look perfectly valid on their own while the relationships between them are quietly broken like an order referencing a customer that no longer exists.

### 1.3 Why should you learn it?

This builds on data validation from the previous lesson. Validation mostly asks "is this value allowed". Integrity asks "does this value agree with the other data it is connected to". Most real datasets are several joined tables so you need both.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A library record pointing to a book that was removed from the shelves without updating the catalog leaves a reference to something that no longer exists. Data integrity checks catch exactly this kind of broken relationship in a dataset.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's monthly order report crashed because some orders referenced a customer_id that had been deleted from the customer table. When the code tried to look up the customer's city it found nothing. An integrity check that ran before the report would have listed those orphaned orders and pointed to the delete job that caused them.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Data validation covered in the previous lesson typically checks one field at a time. Data integrity checks instead look across fields and tables catching problems that only show up in how pieces of data relate to each other.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Primary key | A column whose value is unique for each row such as customer_id in the customers table |
| Foreign key | A column that refers to a primary key in another table such as customer_id in the orders table |
| Referential integrity | Every foreign key value points to a row that exists |
| Orphaned record | A row whose foreign key points to nothing |
| Cross-field consistency | Two fields in the same row agree such as delivery date not before order date |
| Aggregate consistency | A stored total equals the sum of the rows it summarises |

### 3.2 Fundamental principles

Single-field validation covered previously checks one value in isolation. An integrity check instead confirms related values across fields or tables stay consistent.

![Single-field validation covered previously checking one value in isolation compared with integrity check confirming related values across fields or tables stay consistent](../images/data-integrity-checks/1785927157335-865248566.png)

*This comparison shows exactly what integrity checks add: looking at relationships not just individual values.*

### 3.3 Important components

- Defined relationships describing how fields or tables should genuinely connect.
- A checking step verifying those relationships actually hold across the data.
- Root cause investigation understanding why a broken relationship occurred.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify relationships that should hold true across the data.
> - Check whether those relationships actually hold in practice.
> - Flag any records where the relationship is broken.
> - Investigate and correct the root cause of each broken relationship.

### 4.2 Internal processing

You identify relationships that should hold true check whether they actually do flag broken ones and then investigate and correct the root cause of each.

![Identifying relationships that should hold true across the data checking whether those relationships actually hold in practice flagging any records where the relationship is broken investigating and correcting the root cause of each broken relationship](../images/data-integrity-checks/1785927159267-267959671.png)

*This flow is exactly the practical process behind confirming and fixing broken data relationships.*

### 4.3 Data flow

The three common types of integrity check are these. Referential integrity means every reference points to a record that exists. Cross-field consistency means related fields in one row agree with each other. Aggregate consistency means a total matches the sum of its parts. Uniqueness of primary keys sits underneath all three because a reference to a duplicated key is ambiguous.

![Common integrity check types including referential integrity every reference points to a record that actually exists cross-field consistency two related fields agree with each other and aggregate consistency a total matches the sum of its real parts](../images/data-integrity-checks/1785927161223-47303865.png)

*Recognizing these types together is exactly what a developer needs to check integrity across a real related dataset.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset where related fields or tables could drift out of sync has expected relationships defined and checked across the data. Broken relationships are flagged and their root cause investigated so related data stays genuinely consistent throughout the dataset.

![A dataset where related fields or tables could drift out of sync expected relationships defined and checked across the data broken relationships flagged and their root cause investigated related data staying genuinely consistent with itself throughout the dataset](../images/data-integrity-checks/1785927163197-444736031.png)

*This end-to-end view is exactly how data integrity checks fit into a real dataset with related fields or tables.*

### 5.2 Component interaction

- The next lesson covers data quality rules formalizing checks into reusable repeatable rules.
- This builds directly on data validation covered in the previous lesson.
- It also connects to removing duplicate records covered earlier in this module since a broken reference can sometimes result from an incorrectly deduplicated record.

### 5.3 Scalability considerations

Automated integrity checks scale to detect broken relationships across large multi-table datasets far more reliably than manual review.

### 5.4 Where it fits in production

Relational databases such as PostgreSQL enforce referential integrity with foreign key constraints at write time. Many analytics warehouses do not. Snowflake and BigQuery let you declare primary and foreign keys but do not enforce them. Data loaded into a warehouse or a pandas DataFrame therefore needs its integrity checked by your own code.

---

## 6. Examples

### 6.1 Beginner example

Checking that every order references a customer that exists using a left merge with indicator=True.

```python
import pandas as pd

customers = pd.DataFrame({"customer_id": [1, 2, 3], "city": ["Pune", "Delhi", "Kochi"]})
orders = pd.DataFrame({"order_id": [101, 102, 103], "customer_id": [1, 2, 99]})

joined = orders.merge(customers, on="customer_id", how="left", indicator=True)
print(joined)
print("orphans:", joined.loc[joined["_merge"] == "left_only", "order_id"].tolist())

```

Output:

```text
   order_id  customer_id   city     _merge
0       101            1   Pune       both
1       102            2  Delhi       both
2       103           99    NaN  left_only
orphans: [103]
```

The _merge column says both when a match was found and left_only when the order had no matching customer. Order 103 points to customer 99 which does not exist so its city is NaN.

### 6.2 Intermediate example

Checking aggregate and cross-field consistency on orders and their line items.

```python
import pandas as pd

orders = pd.DataFrame({
    "order_id": [1, 2],
    "total": [500.0, 300.0],
    "order_date": pd.to_datetime(["2026-03-01", "2026-03-05"]),
    "delivery_date": pd.to_datetime(["2026-03-04", "2026-03-02"]),
})
items = pd.DataFrame({"order_id": [1, 1, 2], "line_amount": [200.0, 300.0, 250.0]})

item_sums = items.groupby("order_id")["line_amount"].sum()
orders["item_sum"] = orders["order_id"].map(item_sums)

total_mismatch = orders[(orders["total"] - orders["item_sum"]).abs() > 0.01]
print("total does not match items:", total_mismatch["order_id"].tolist())

bad_dates = orders[orders["delivery_date"] < orders["order_date"]]
print("delivered before ordered:", bad_dates["order_id"].tolist())

```

Output:

```text
total does not match items: [2]
delivered before ordered: [2]
```

Order 2 says its total is 300 but its single line item is 250. It was also delivered before it was ordered. The totals are compared with a small tolerance of 0.01 because floating point sums are not always exact.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce platform runs a nightly job that checks that every order points to a valid customer and product. It also checks that each order total equals the sum of its line items. Any broken rows are written to an exceptions table and the finance team sees the count on a dashboard before the daily revenue report goes out.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a fuller integrity check that tests key uniqueness first and then finds orphaned orders. It also shows pandas merge validate which raises an error when a key you expected to be unique is not.

```python
import pandas as pd
from pandas.errors import MergeError


def duplicate_keys(df, key):
    return df.loc[df[key].duplicated(keep=False), key].unique().tolist()


def find_orphaned_orders(orders, customers):
    valid_customer_ids = set(customers["customer_id"])
    return orders[~orders["customer_id"].isin(valid_customer_ids)]


if __name__ == "__main__":
    customers = pd.DataFrame({"customer_id": [1, 2, 3, 3], "name": ["Asha", "Ravi", "Meera", "Meera K"]})
    orders = pd.DataFrame({"order_id": [101, 102, 103], "customer_id": [1, 2, 99]})

    print("duplicate customer keys:", duplicate_keys(customers, "customer_id"))
    print("orphaned orders:")
    print(find_orphaned_orders(orders, customers))

    try:
        orders.merge(customers, on="customer_id", validate="many_to_one")
    except MergeError as error:
        print("merge refused:", str(error).splitlines()[0])
```

Output:

```text
duplicate customer keys: [3]
orphaned orders:
   order_id  customer_id
2       103           99
merge refused: Merge keys are not unique in right dataset; not a many-to-one merge

```

### 7.2 Code explanation

- duplicate_keys finds primary key values that appear more than once. keep=False marks every copy not just the later ones.
- find_orphaned_orders compares each order's customer_id with the set of real customer ids and returns the orders with no match.
- validate="many_to_one" tells pandas that many orders may share a customer but each customer must appear once. Because customer 3 is duplicated pandas raises MergeError instead of silently doubling rows.
- The output lists customer 3 as a duplicate key and order 103 as an orphan pointing to customer 99.

### 7.3 Best coding practices

- Check primary key uniqueness before checking references. A join on a duplicated key multiplies rows and hides the real problem.
- Pass validate to every pandas merge where you know the expected relationship such as one_to_one or many_to_one.
- Investigate the root cause of an orphan such as a delete job or a late arriving file instead of only dropping the row.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas providing merge with indicator and validate and isin and groupby for checking relationships between DataFrames.
- Database foreign key constraints in PostgreSQL and MySQL InnoDB and SQLite that reject an orphan at write time.
- dbt providing a built in relationships test that checks every value in one column exists in a column of another model.

### 8.2 Frameworks

Validation frameworks such as Great Expectations and Deequ also have checks for uniqueness and for values that must appear in a reference set. They are useful once you have many tables to check every night.

### 8.3 Tools

The cheapest guard is a constraint inside the database. Wherever you control the schema declare primary keys and foreign keys and NOT NULL so bad writes fail immediately.

### 8.4 When to use each

Use database-level constraints for strict referential integrity and application-level checks for more nuanced cross-field or aggregate consistency.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Data integrity checks catch broken relationships that individual field validation would completely miss.
- They prevent orphaned or inconsistent records from silently causing errors downstream.

### 9.2 Drawbacks

- Checking relationships across large multi-table datasets can be computationally more expensive than single-field checks.
- Fixing a broken relationship often requires deeper investigation than fixing an individual invalid value.

### 9.3 Trade-offs

Data integrity checks trade some added computational and investigative effort for genuinely consistent trustworthy related data.

### 9.4 Common mistakes

- Only validating individual fields and never checking relationships between tables.
- Fixing a flagged broken relationship without understanding or addressing its actual root cause.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to enforce keys in the operational database and to re-check integrity in the warehouse after every load since the warehouse usually does not enforce them.

### 10.2 Optimization techniques

Run integrity checks on a regular schedule catching drift as data changes over time rather than only checking once.

### 10.3 Performance recommendations

Index the columns used in integrity checks. PostgreSQL creates an index for a primary key automatically but not for the foreign key column that refers to it. Add that index yourself or checks and deletes on large tables become slow.

---

## 11. Real Company Usage

### 11.1 PostgreSQL

PostgreSQL foreign keys reject an insert that points to a missing row. ON DELETE RESTRICT blocks deleting a parent that still has children. ON DELETE CASCADE deletes the children too. Choosing between them decides whether orphans can appear at all.

### 11.2 SQLite

SQLite supports foreign keys but only enforces them when PRAGMA foreign_keys = ON is set on each connection. Many apps that use SQLite never turn it on and collect orphans without knowing.

### 11.3 Snowflake

Snowflake lets you define primary and foreign keys but does not enforce them. Only NOT NULL is enforced. Integrity has to be checked by queries or tests after loading.

### 11.4 Google BigQuery

BigQuery primary and foreign keys must be declared NOT ENFORCED. They help the query optimiser but they do not stop bad data so separate integrity checks are still needed.

### 11.5 dbt

dbt ships four generic tests. unique and not_null check primary keys. relationships checks referential integrity between two models. accepted_values checks allowed categories. Many warehouse teams use these to cover exactly the gap left by unenforced keys.

### 11.6 pandas merge validate

pandas merge accepts validate with one_to_one or one_to_many or many_to_one or many_to_many. If the data breaks the stated relationship pandas raises MergeError instead of quietly duplicating rows.

### 11.7 Production architecture

A typical production setup enforces keys in the source database. It then runs uniqueness and relationship and total checks in the warehouse after each load and writes broken rows to an exceptions table.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that checks referential integrity between two related sample tables.

### 12.2 Step-by-step implementation

1. Create small customers and orders and order_items tables in pandas.
2. Check that customer_id and order_id are unique in their own tables.
3. Find orphaned orders and orphaned order items and orders whose total does not match their items.
4. Load the same tables into SQLite with PRAGMA foreign_keys = ON and confirm an orphan insert is rejected.

### 12.3 Production-ready approach

A production-ready approach enforces integrity at the database level where possible supplemented by regular application-level checks with clear investigation and correction processes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a join that silently multiplies rows because the key on the lookup side was not unique. Revenue then looks higher than it really is. Another is an inner join that silently drops orphaned rows so nobody notices them.

### 13.2 Debugging techniques

When totals look too high compare the row count before and after each merge. When rows go missing switch to a left merge with indicator=True to see which keys failed to match.

### 13.3 Monitoring

Monitor the number of orphaned or inconsistent records found over time watching for a pattern that reveals a systemic upstream issue.

### 13.4 Logging

Log every broken relationship found during an integrity check supporting root cause investigation.

### 13.5 Security

Integrity checks only need key columns. Select just the ids when you join tables for a check so that names and phone numbers and addresses are not copied into logs or exception tables.

### 13.6 Cost optimization

Catching broken relationships early avoids the larger cost of a downstream report or calculation failing unexpectedly in production.

---

## 14. Summary

### 14.1 Key takeaways

- Data integrity checks confirm that references and related fields and totals agree across rows and tables.
- Check primary key uniqueness first and then referential and cross-field and aggregate consistency.
- Warehouses such as Snowflake and BigQuery do not enforce foreign keys so integrity must be tested after loading.

### 14.2 Important points to remember

- Enforce referential integrity at the database level where possible.
- Run integrity checks regularly since relationships can drift over time.
- The next lesson covers data quality rules formalizing checks into reusable repeatable rules.

### 14.3 Quick revision

Data integrity checks confirm that relationships between fields or tables like references and totals genuinely hold true across a dataset. The next lesson covers data quality rules formalizing checks into reusable repeatable rules.

