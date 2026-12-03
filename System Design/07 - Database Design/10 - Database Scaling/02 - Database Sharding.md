# Database Sharding

*Database Design › Database Scaling*

Source: https://algorithmxlr8.io/database-design/database-sharding

Replicas spread reads but every write still hits one primary. Sharding splits the rows across separate servers so each takes a share of the writes.

![A router sends a query to the one shard holding that user](../images/database-sharding/overview.png)

*Each shard is a full server with a slice of rows.*

You will learn to pick a shard key and route rows. You will also see why consistent hashing moves fewer rows when a server joins.

---

## 1. Understanding the Words

Interviewers mix these on purpose.

- **Sharding:** Rows split across separate servers. Each shard holds different rows.
- **Replication:** Full copies of the same rows on many servers.
- **Partitioning:** A table split into pieces inside one server.
- **Shard key:** The column that decides which shard owns a row.

> 💡 **Think of It Like This**
> 
> A district court splits case files across courtrooms by case number. One case means one room. The yearly report means visiting every room.
> 
> **Courtrooms are shards and the case number is the shard key. The single room visit is a routed query and the full report is a cross shard query.**

---

## 2. Choosing the Shard Key

A good key has three traits.

| Trait | Why It Matters |
|---|---|
| High cardinality | Millions of values let rows spread over many shards |
| Even spread | No single value owns a huge share of rows or traffic |
| In most queries | The router can send each query to one shard |

Use `tenant_id` in a SaaS app or `user_id` in a consumer app. A key like `country` fails because one value gets most writes and that shard runs hot.

> **Golden Rule**
> 
> Golden Rule: pick the key your busiest queries already filter on and check its spread on real data first.

---

## 3. Range, Hash and Directory

The router needs a rule that maps a key to a shard.

- **Range**: Ids 1 to 1M on shard 1 and so on. Range scans are cheap but new ids all hit the last shard.
- **Hash Modulo**: Hash of the key mod N. Even spread but changing N remaps most keys.
- **Directory**: A lookup table maps each tenant to a shard. Flexible but the table must stay fast and up.
- **Consistent Hash**: Servers and keys share one hash ring. Growth moves a small slice of keys.

---

## 4. Consistent Hashing

Bend the hash space into a circle. Each shard places many points on it called virtual nodes. Every key walks clockwise to the first point and that shard owns it.

![A key walks clockwise to the nearest virtual node on the ring](../images/database-sharding/ring.png)

*Small arcs move from every old shard.*

With modulo most keys change shard when N changes. On the ring the new shard takes only the arcs before its points. Virtual nodes keep arcs small so load stays even.

---

## 5. What Sharding Costs

It fixes write limits and adds new problems.

- **Cross shard queries:** A query without the shard key asks every shard. Joins move data over the network.
- **No cross shard transactions:** Use the saga pattern with compensating steps instead.
- **Resharding:** Splitting a shard copies rows under live traffic.
- **Global unique ids:** Per shard auto increment collides. Use UUIDs or Snowflake style ids.

Vitess shards MySQL. Citus shards PostgreSQL by a distribution column. MongoDB shards a collection by a chosen shard key.

---

## 6. A Real Story: The District That Ate a Shard

A school attendance app in Dharmapuri serves 1,800 schools.

> 💡 **Step by Step**
> 
> - Owner Nusrat Kazmi saw one shard at 95 percent CPU and three near 20.
> - Developer Pranit Shirodkar found the key was district and one district had half the schools.
> - He resharded by `school_id` with a consistent hash ring.
> - All four shards now run near 40 percent.

---

## 7. Modulo Against the Ring in Plain JavaScript

It routes 10,000 user ids both ways and then grows to five shards.

The code needs Node.js 18 or newer. No packages are needed.

```js
const fnv1a = (s) => {
  let h = 0x811c9dc5;
  for (let i = 0; i < s.length; i++) {
    h ^= s.charCodeAt(i);
    h = Math.imul(h, 0x01000193) >>> 0;
  }
  h ^= h >>> 16;
  h = Math.imul(h, 0x85ebca6b) >>> 0;
  h ^= h >>> 13;
  return h >>> 0;
};

const keys = Array.from({ length: 10000 }, (_, i) => `user_${i + 1}`);

const modulo = (n) => (key) => `shard_${fnv1a(key) % n}`;

const ring = (n, vnodes = 100) => {
  const points = [];
  for (let s = 0; s < n; s++)
    for (let v = 0; v < vnodes; v++) points.push([fnv1a(`shard_${s}#${v}`), `shard_${s}`]);
  points.sort((a, b) => a[0] - b[0]);
  return (key) => {
    const h = fnv1a(key);
    let lo = 0, hi = points.length;
    while (lo < hi) {
      const mid = (lo + hi) >> 1;
      if (points[mid][0] < h) lo = mid + 1; else hi = mid;
    }
    return points[lo % points.length][1];
  };
};

const spread = (route) => {
  const counts = {};
  for (const k of keys) counts[route(k)] = (counts[route(k)] || 0) + 1;
  return Object.keys(counts).sort().map((s) => `${s}=${counts[s]}`).join(" ");
};

const moved = (before, after) => {
  const n = keys.filter((k) => before(k) !== after(k)).length;
  return `${n} keys (${((n / keys.length) * 100).toFixed(1)}%)`;
};

console.log("Modulo, 4 shards:", spread(modulo(4)));
console.log("Ring, 4 shards:  ", spread(ring(4)));
console.log("Modulo, 5 shards:", spread(modulo(5)));
console.log("Ring, 5 shards:  ", spread(ring(5)));
console.log("Moved with modulo:", moved(modulo(4), modulo(5)));
console.log("Moved with ring:  ", moved(ring(4), ring(5)));
```

Save the file as database-sharding.mjs and run `node database-sharding.mjs` in a terminal.

```plaintext
Modulo, 4 shards: shard_0=2498 shard_1=2540 shard_2=2421 shard_3=2541
Ring, 4 shards:   shard_0=2626 shard_1=2706 shard_2=2246 shard_3=2422
Modulo, 5 shards: shard_0=1933 shard_1=1942 shard_2=1991 shard_3=2065 shard_4=2069
Ring, 5 shards:   shard_0=2107 shard_1=2379 shard_2=1747 shard_3=2013 shard_4=1754
Moved with modulo: 7991 keys (79.9%)
Moved with ring:   1754 keys (17.5%)
```

Here is what each part of the code does.

1. **fnv1a** hashes a string to a 32 bit number.
2. **modulo** picks the shard as hash mod N.
3. **ring** places 100 virtual nodes per shard and binary searches clockwise.
4. **moved** counts keys whose shard changed.

![Keys moved from four to five shards by method](../images/database-sharding/moved.png)

*Modulo moved four times more rows than the ring.*

Both spread keys evenly. Only the ring keeps most keys in place on growth.

Try these changes yourself.

1. Set virtual nodes to 1.
2. Grow from 5 to 6 shards.
3. Send half the keys to one tenant.

---

## 8. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| Sharding or replication? | Replication copies data for reads. Sharding splits it for writes. |
| What makes a good shard key? | High cardinality with an even spread that appears in most queries. |
| Why consistent hashing? | A new server moves a small share of keys instead of nearly all. |

---

## 9. Quick Revision

The lesson in five lines.

- Sharding splits rows across servers by a shard key.
- A bad key such as country creates hot shards.
- Range, hash modulo and directory are the classic routing rules.
- A ring with virtual nodes moves about 1 in N keys on growth.
- Cross shard joins and transactions plus resharding and ids are the price.

The next lesson **Table Partitioning** splits a big table into pieces inside one server.
