# Sharding

*DBMS & SQL › Database Scaling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sharding

The previous topic covered read replicas, which scale reads but leave all writes going through a single primary. This topic covers sharding, a technique that scales both reads and writes together, by splitting the data itself across multiple, independent database servers.

Sharding is a genuinely bigger, more complex step than adding read replicas, and it is usually reached for only once a single primary database can no longer handle write volume alone.

![All customers split by a sharding key into two separate shards, one for customers A through M, one for N through Z](../images/sharding/1786040803081-510637631.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A rapidly growing platform had already added several read replicas, but their single primary database was still struggling, since write volume itself, new users signing up, new orders being placed, had grown too large for one server to handle alone. Read replicas could not help with this specific problem, since they only scale reads. The team split their customers table across four separate database servers, called shards, based on customer id, and each shard now handled only a quarter of the total write load, solving the actual bottleneck.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Read replicas scale reads, but every write still has to go through a single primary, and at a genuinely large enough scale, even one powerful server cannot handle all the writes alone.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Sharding splits the data itself, not just copies of it, across multiple independent servers, so both reads and writes can scale together, each shard handling only a portion of the total load.

---

## 2. Core Concepts

### 2.1 What sharding is

Sharding splits a table data across multiple independent database servers, called shards, with each shard holding a distinct portion of the total data, rather than a full copy.

### 2.2 Shard key

A shard key is the column, or set of columns, used to decide which shard a given row belongs to, like splitting customers by customer_id or by region.

### 2.3 Range based sharding

Range based sharding assigns rows to shards based on a range of the shard key value, like customer ids one to one million on shard one, and one million and one onward on shard two.

### 2.4 Hash based sharding

Hash based sharding applies a hash function, covered in the hash index topic, to the shard key, spreading rows more evenly across shards than a simple range split often achieves.

### 2.5 Cross shard queries are harder

A query that needs data spanning more than one shard, like an aggregate across all customers, becomes genuinely more complex, since the application or a routing layer has to query multiple shards and combine the results.

| Sharding Strategy | How Rows Are Assigned |
|---|---|
| Range based | By a range of shard key values, like id ranges |
| Hash based | By a hash of the shard key, spreading data more evenly |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, sharding in action**
> 
> - Choose a shard key that splits data and load reasonably evenly, like customer_id.
> - Decide on a sharding strategy, range based or hash based.
> - Set up multiple independent database servers, each holding one shard of the data.
> - Route each incoming request to the correct shard, based on the shard key.
> - Handle cross shard queries explicitly, when a request genuinely needs data from more than one shard.

![An incoming request for a specific customer being routed directly to the correct shard, based on a hash or range based shard key](../images/sharding/1786040806699-135112113.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Read replicas and sharding solve genuinely different problems, read replicas scale reads alone, while sharding scales both reads and writes, by splitting the underlying data itself.

![Read replicas scaling reads only, sharding scaling both reads and writes by splitting the data itself](../images/sharding/1786040804954-178051357.png)

A query needing data from more than one shard is genuinely more complex than a single shard query, requiring the application or a routing layer to combine results from multiple servers.

![A query needing data from two different shards being more complex, requiring results to be combined](../images/sharding/1786040808265-791028472.png)

---

## 5. Examples

### 5.1 A simple example

A messaging platform sharding its messages table by user_id, so each shard holds a subset of users messages entirely.

### 5.2 A slightly bigger example

A multi region e-commerce platform sharding its orders table by region, so each region geographic shard handles its own local write load.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Large scale social media and messaging platforms, handling billions of records, rely on sharding as an essential technique, splitting user data across many shards based on user id. Without sharding, no single database server could realistically handle the sheer write volume these platforms generate every single second, across their entire global user base.

---

## 6. Code Implementation

A simple, conceptual shard routing function based on a hash of the shard key.

```javascript
// A simple hash based shard router, choosing among 4 shards.
const shardConnections = [shard0Db, shard1Db, shard2Db, shard3Db];

function getShardForCustomer(customerId) {
    const shardIndex = simpleHash(customerId) % shardConnections.length;
    return shardConnections[shardIndex];
}

async function getCustomer(customerId) {
    const shard = getShardForCustomer(customerId);
    return shard.query('SELECT * FROM customers WHERE id = $1', [customerId]);
}
```

---

## 7. Libraries & Ecosystem

- Vitess, a widely used sharding layer built originally for scaling MySQL at YouTube.
- Citus, a PostgreSQL extension specifically designed to add sharding capability.
- Application level sharding logic, still common, where the application itself decides which shard to query.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Sharding scales both reads and writes together, unlike read replicas alone.
- Each shard handles only a portion of total load, letting the system grow far beyond a single server capacity.
- It is the technique that enables truly massive, internet scale systems to function at all.

### 8.2 Limitations

- Cross shard queries and transactions become genuinely more complex to implement correctly.
- Choosing a poor shard key can lead to uneven load, some shards far busier than others.
- Sharding adds real, significant operational and architectural complexity compared to a single database.

### 8.3 Alternatives to consider

Before reaching for sharding, exhaust simpler options first, proper indexing, read replicas, and vertical scaling, sharding is a genuinely significant architectural commitment.

---

## 9. Best Practices

- Choose a shard key that splits both data and load reasonably evenly across shards.
- Design your application to minimize genuinely necessary cross shard queries.
- Reach for sharding only once simpler scaling techniques have genuinely been exhausted.

---

## 10. Real Company Usage

Large messaging and social media platforms shard user data across many servers to handle massive, global write volume.

Multi region e-commerce platforms sometimes shard by geographic region, keeping regional traffic local.

Companies typically adopt sharding only once they have genuinely outgrown simpler scaling techniques.

---

## 11. Hands-on Project

Practice reasoning through a basic sharding design.

1. Design a simple sharding scheme for a messages table, splitting by user_id across four shards.
2. Write a simple hash based function to determine which shard a given user_id belongs to.
3. Identify one query that would need to touch more than one shard, and describe how you would handle it.
4. Consider what would happen if your chosen shard key led to uneven load across shards.

---

## 12. Production Tips & Debugging

- Monitor load across shards actively, watching for one shard becoming a disproportionate hotspot.
- Design cross shard queries carefully and sparingly, they are inherently more complex and slower.
- Plan your shard key choice carefully upfront, changing it later, after data has accumulated, is genuinely difficult.

> **Common mistake**
> 
> Choosing a poor shard key, like one based on signup date, that concentrates all recent, high activity users onto a single shard, defeating the actual purpose of sharding by creating an uneven, overloaded hotspot.

---

## 13. Summary

Sharding splits data itself across multiple independent database servers, scaling both reads and writes together, unlike read replicas which scale reads alone.

- Choosing a good shard key, one that spreads load evenly, is the single most important sharding decision.
- Cross shard queries add real complexity, and should be minimized through careful design.
- The next topic covers partitioning, a related but distinct technique for splitting data within a single database server.

