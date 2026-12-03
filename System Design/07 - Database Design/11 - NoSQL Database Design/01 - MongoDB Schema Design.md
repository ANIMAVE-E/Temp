# MongoDB Schema Design

*Database Design › NoSQL Database Design*

Source: https://algorithmxlr8.io/database-design/mongodb-schema-design

A relational schema starts from the data and normalizes it. A MongoDB schema starts from the screens. You ask which queries run most and shape each document so one read answers one page.

![Access patterns decide whether child data is embedded or referenced](../images/mongodb-schema-design/overview.png)

*Ask how the data is read before you pick a shape.*

The SQL vs NoSQL and Types of Databases lessons covered what a document store is. Here you will learn embedding against referencing and the size limit and a few named patterns.

---

## 1. Understanding the Words

Four terms carry this lesson.

- **Access pattern:** A query your app runs often such as showing one order.
- **Embedding:** Storing child data inside the parent document.
- **Referencing:** Storing the child in its own collection and keeping its `_id`.
- **Unbounded array:** An array with no upper size that keeps growing.

> 💡 **Think of It Like This**
> 
> In an exam hall every student writes answers inside one answer booklet. The booklet has a fixed number of pages. The printed paper is shared by the whole hall so each booklet only carries its set code.
> 
> **The booklet is a document and the answers are embedded data. The fixed pages are the bound. The set code is a reference to shared data.**

---

## 2. Embed or Reference

Embed what is read together and stays small. An order and its line items fit that rule.

```json
{
  "_id": "o1",
  "customerId": "c7",
  "status": "paid",
  "items": [
    { "sku": "p1", "name": "Arabica 250 g", "price": 420, "qty": 2 },
    { "sku": "p3", "name": "Filter blend 1 kg", "price": 980, "qty": 1 }
  ]
}
```

Reference what grows without limit or is shared. A customer has endless orders and one product sits in many orders.

```json
{ "_id": "c7", "name": "Malini Kariappa", "city": "Chikmagalur" }
{ "_id": "o2", "customerId": "c7", "items": [{ "productId": "p1", "qty": 2 }] }
{ "_id": "p1", "name": "Arabica 250 g", "price": 420, "stock": 140 }
```

- **Embed**: One read per page and atomic writes on one document. Best for bounded data owned by one parent.
- **Reference**: Extra reads or a $lookup but no growth limit. Best for unbounded lists and data many documents share.

---

## 3. The 16 MB Trap

A single document can hold at most 16 MB. An orders array inside the customer looks neat on day one and fails years later.

![An embedded orders array growing until the document limit against a separate orders collection](../images/mongodb-schema-design/unbounded.png)

*Unbounded arrays belong in their own collection.*

> **Golden Rule**
> 
> Golden Rule: never embed an array that can grow forever.

---

## 4. Patterns, Indexes and Rules

A few named patterns solve the common cases.

| Pattern | Idea |
|---|---|
| Subset | Embed the latest 10 reviews and keep the rest in a reviews collection |
| Extended reference | Copy a few stable fields such as product name next to the id |
| Bucket | Group time series readings into one document per sensor per hour |
| Computed | Store a running total on write so reads skip the math |

Index the fields your queries filter and sort on. A compound index such as `{ customerId: 1, createdAt: -1 }` serves order history and an index on an array field becomes a multikey index.

MongoDB supports multi document transactions. A good schema keeps related writes in one document so you rarely need them. A `$jsonSchema` validator on the collection rejects documents with missing or wrong typed fields.

---

## 5. A Real Story: The Profile That Stopped Loading

A coffee estate in Chikmagalur sells beans online to cafes.

> 💡 **Step by Step**
> 
> - Owner Malini Kariappa saw the account page of her biggest cafe take nine seconds.
> - Developer Owais Shariff found every order embedded in the customer document at 11 MB.
> - He moved orders to their own collection with a `customerId` index and kept line items embedded.
> - The page now loads the last 20 orders in one indexed query.

---

## 6. Two Shapes in Plain JavaScript

It counts reads for one order page and grows an embedded array until it passes 16 MB.

The code needs Node.js 18 or newer. No packages are needed.

```js
const products = {
  p1: { _id: "p1", name: "Arabica 250 g", price: 420 },
  p2: { _id: "p2", name: "Robusta 500 g", price: 610 },
  p3: { _id: "p3", name: "Filter blend 1 kg", price: 980 },
};

let reads = 0;
const read = (doc) => { reads++; return doc; };

const embedded = { _id: "o1", customer: "c7", items: [
  { sku: "p1", name: "Arabica 250 g", price: 420, qty: 2 },
  { sku: "p3", name: "Filter blend 1 kg", price: 980, qty: 1 },
] };
const referenced = { _id: "o1", customer: "c7", items: [{ productId: "p1", qty: 2 }, { productId: "p3", qty: 1 }] };

reads = 0;
const a = read(embedded);
const totalA = a.items.reduce((s, i) => s + i.price * i.qty, 0);
console.log(`Embedded order page: ${reads} read, total ${totalA}`);

reads = 0;
const b = read(referenced);
const totalB = b.items.reduce((s, i) => s + read(products[i.productId]).price * i.qty, 0);
console.log(`Referenced order page: ${reads} reads, total ${totalB}`);

const LIMIT = 16 * 1024 * 1024;
const customer = { _id: "c7", name: "Coffee buyer", orders: [] };
let bytes = JSON.stringify(customer).length;
let n = 0;
const marks = new Set([1000, 10000, 50000]);
while (bytes <= LIMIT) {
  n++;
  const order = { _id: `o${n}`, items: [{ sku: "p1", name: "Arabica 250 g", price: 420, qty: 1 + (n % 3) }] };
  bytes += JSON.stringify(order).length + (n > 1 ? 1 : 0);
  customer.orders.push(order);
  if (marks.has(n)) console.log(`${n} embedded orders: ${(bytes / 1048576).toFixed(2)} MB`);
}
console.log(`Order ${n} pushes the document to ${bytes} bytes, past ${LIMIT}`);
console.log(`Check with one full stringify: ${JSON.stringify(customer).length} bytes`);
```

Save the file as mongodb-schema-design.mjs and run `node mongodb-schema-design.mjs` in a terminal.

```plaintext
Embedded order page: 1 read, total 1820
Referenced order page: 3 reads, total 1820
1000 embedded orders: 0.08 MB
10000 embedded orders: 0.78 MB
50000 embedded orders: 3.95 MB
Order 201051 pushes the document to 16777224 bytes, past 16777216
Check with one full stringify: 16777224 bytes
```

Here is what each part of the code does.

1. **read** counts every document fetch like a round trip to the database.
2. The embedded order answers the page in one read with names and prices inside.
3. The referenced order needs one more read per product to get prices.
4. The loop pushes orders into one customer and sums **JSON.stringify** lengths until the total passes 16 MB.

![Read counts and growth limit for embedded and referenced shapes](../images/mongodb-schema-design/result.png)

*Embedding wins reads while referencing wins growth.*

Both totals match at 1820. The single customer breaks at about two lakh orders.

Try these changes yourself.

1. Add a fourth line item and count the referenced reads.
2. Copy product names into the referenced items as an extended reference.
3. Keep only the latest 50 orders in the array as a subset.

---

## 7. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| When do you embed? | When the data is read together and stays bounded. |
| Why not embed all orders in the user? | The array grows forever and hits the 16 MB limit. |
| How is MongoDB modelling different from SQL? | You design for access patterns first instead of normal forms. |

---

## 8. Quick Revision

The lesson in five lines.

- Start from access patterns and not from normal forms.
- Embed bounded data read together and reference unbounded or shared data.
- A document caps at 16 MB so unbounded arrays are the classic mistake.
- Subset and extended reference and bucket and computed solve common cases.
- Index queried fields and lean on one document writes over transactions.

This completes Module 11. The next lesson **CAP Theorem** explains the trade off every distributed database makes.
