# Redis Caching

*API Design › API Performance*

Source: https://algorithmxlr8.io/api-design/redis-caching

HTTP caching cannot help a logged in page or an hourly price. A Redis cache sits between your API and the database and holds rows in memory so repeat reads skip the slow query.

![The API asks Redis for the product key and answers at once on a hit. On a miss it reads the database and stores the row for five minutes before answering](../images/redis-caching/aside.png)

*Cache aside keeps the database as the source of truth.*

This lesson covers the cache aside pattern and key naming with TTLs. Then invalidation and the stampede and what to keep out.

---

## 1. Understanding the Words

Four terms carry this topic.

- **Hit and miss:** A hit finds the key in Redis. A miss falls through to the database.
- **TTL:** Seconds before Redis drops the key on its own.
- **Invalidation:** Removing a key because the real row changed.
- **Stampede:** Many requests miss the same hot key at once and all hit the database.

> 💡 **Think of It Like This**
> 
> A momo stall keeps a front steamer of ready plates and a back kitchen that folds fresh ones. A plate comes from the steamer if one waits there. Otherwise the cook folds a batch and steams the extra with a 15 minute mark. When the filling recipe changes the owner empties the steamer.
> 
> **The steamer is Redis and the back kitchen is the database. The 15 minute mark is the TTL and emptying the steamer is invalidation. A hostel crowd arriving to an empty steamer is a stampede.**

---

## 2. Cache Aside and Its Cousins

Cache aside is the default for APIs.

```bash
GET product:42:v1
(nil)
SET product:42:v1 '{"id":42,"price":1800}' EX 300
OK
GET product:42:v1
"{\"id\":42,\"price\":1800}"
DEL product:42:v1
(integer) 1
```

- **Write through**
- **Write behind**

Name keys as `entity:id:version` like `product:42:v1`. Bump the version when the stored shape changes. Pick the TTL from how stale the data may be.

---

## 3. Invalidation on Writes

Write the database first and then delete the key. The next read misses and loads the new row.

> **Golden Rule**
> 
> Delete the key instead of writing the new value into it. Racing writers can leave the older value behind.

The TTL is your safety net. A missed delete still heals once the key expires.

---

## 4. The Cache Stampede

A hot key expiring under heavy traffic can flatten the database.

![Fifty requests miss an expired hot key. Without protection they make fifty database reads while single flight lets one request load and the rest wait for it](../images/redis-caching/stampede.png)

*One loader per key turns fifty reads into one.*

| Fix | How it works |
|---|---|
| Lock or single flight | The first miss takes `SET lock:key 1 NX EX 5` or an in process promise map. Others wait. |
| Early refresh | Reload the key in the background near expiry. |
| TTL jitter | Add random seconds so keys do not expire together. |

---

## 5. What Not to Cache

Some data costs more to cache than it saves.

- Balances and stock counts at checkout.
- Rows read only once.
- Huge blobs and secrets.

Set `maxmemory` with `maxmemory-policy allkeys-lru` so Redis evicts the least recently used keys when full. The same server often holds counters for **Rate Limiting** and records for **Session Based Authentication**.

---

## 6. A Real Story: The Midnight Shawl Sale

A handloom store in Lunglei in Mizoram sells puan shawls online.

> 💡 **Step by Step**
> 
> - Founder Lalremruati Sailo saw 95 percent database CPU at 9,000 reads a minute.
> - Developer Zothansanga added cache aside and hits reached 97 percent.
> - At the midnight sale the top shawl key expired and 600 requests missed together.
> - Single flight and jitter made the next sale smooth.

---

## 7. Fake Redis With a Stampede Test

A Map with TTLs on a fake clock plays Redis and a fake database counts reads.

The code needs Node.js 18 or newer and uses no packages.

```js
let now = 0;
const store = new Map();
const redis = {
  get(k) {
    const e = store.get(k);
    if (!e) return null;
    if (e.exp <= now) { store.delete(k); return null; }
    return e.v;
  },
  set(k, v, ex) { store.set(k, { v, exp: now + ex * 1000 }); },
  del(k) { store.delete(k); },
};

const rows = new Map([[42, { id: 42, name: "Puan shawl", price: 1800 }]]);
let reads = 0;
const db = {
  async find(id) { reads++; await new Promise((r) => setTimeout(r, 5)); return { ...rows.get(id) }; },
  async update(id, patch) { Object.assign(rows.get(id), patch); },
};

const key = (id) => `product:${id}:v1`;

async function getProduct(id) {
  const hit = redis.get(key(id));
  if (hit) return { ...JSON.parse(hit), from: "cache" };
  const row = await db.find(id);
  redis.set(key(id), JSON.stringify(row), 300);
  return { ...row, from: "db" };
}

async function updatePrice(id, price) {
  await db.update(id, { price });
  redis.del(key(id));
}

const inflight = new Map();
function getSingleFlight(id) {
  const k = key(id);
  const hit = redis.get(k);
  if (hit) return Promise.resolve(JSON.parse(hit));
  if (!inflight.has(k)) inflight.set(k, db.find(id).then((row) => { redis.set(k, JSON.stringify(row), 300); inflight.delete(k); return row; }));
  return inflight.get(k);
}

const show = (label, r) => console.log(`${label.padEnd(18)} ${r.from.padEnd(5)} price ${r.price}  db reads ${reads}`);
show("t=0s", await getProduct(42));
show("t=0s again", await getProduct(42));
now += 120000; show("t=120s", await getProduct(42));
now += 200000; show("t=320s expired", await getProduct(42));
await updatePrice(42, 1650);
show("after update", await getProduct(42));
show("next read", await getProduct(42));

redis.del(key(42)); reads = 0;
await Promise.all(Array.from({ length: 50 }, () => getProduct(42)));
console.log(`stampede plain:    50 misses gave ${reads} db reads`);
redis.del(key(42)); reads = 0;
await Promise.all(Array.from({ length: 50 }, () => getSingleFlight(42)));
console.log(`stampede guarded:  50 misses gave ${reads} db read`);
```

Save the file as redis_caching.mjs and run `node redis_caching.mjs` in a terminal.

```plaintext
t=0s               db    price 1800  db reads 1
t=0s again         cache price 1800  db reads 1
t=120s             cache price 1800  db reads 1
t=320s expired     db    price 1800  db reads 2
after update       db    price 1650  db reads 3
next read          cache price 1650  db reads 3
stampede plain:    50 misses gave 50 db reads
stampede guarded:  50 misses gave 1 db read
```

Here is what each part does.

1. **redis** stores an expiry time with each value and drops expired keys on read.
2. **getProduct** is cache aside with a 300 second TTL.
3. **updatePrice** writes the row and deletes the key.
4. **getSingleFlight** shares one pending database promise per key.

Notice the read at 320 seconds misses and the read after the price change shows 1650.

Try these changes yourself.

1. Comment out the delete in updatePrice and watch the old price survive.
2. Add a random number between 0 and 30 to the TTL.
3. Refresh the key when fewer than 30 seconds remain.

---

## 8. Interview Questions

These come up in backend rounds.

| Question | Short Answer |
|---|---|
| Explain cache aside. | Read Redis first. On a miss load the row and store it with a TTL. |
| Why delete the key on a write instead of storing the new value? | Racing writers can leave a stale value behind. A delete just forces a fresh load. |
| How do you prevent a cache stampede? | Single flight or a lock per key plus early refresh and TTL jitter. |

---

## 9. Quick Revision

Here is the lesson in five lines.

- Redis holds hot rows in memory between the API and the database.
- Cache aside reads Redis first and fills it on a miss with a TTL.
- Write the database then delete the key.
- Stop stampedes with single flight and early refresh and jitter.
- Keep balances and secrets out and set allkeys-lru eviction.

The next lesson **Connection Pooling** makes the database calls that do miss much cheaper.
