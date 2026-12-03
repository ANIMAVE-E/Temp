# Tenant-Aware Caching and Sharding

*Master High Level Design › Multi-Tenancy*

Source: https://algorithmxlr8.io/hld/tenant-aware-caching-and-sharding

A hotel booking software company in Rishikesh powers websites for 3,000 hotels and hotel groups across North India. All tenants shared one Redis cluster and 12 database shards. Tenants were placed on a shard by a hash of the tenant id.

Trouble started when a chain with 400 hotels joined. Its nightly price sync wrote millions of keys into Redis. The cache filled up and evicted keys from all other tenants. Small hotels saw their cache hit rate fall from 92 percent to 55 percent and their booking pages slowed down every night. When that chain changed a tax rate the team needed to clear its keys. There was no way to find them so they ran a SCAN across the cluster for 40 minutes.

The database had a similar story. By bad luck the hash placed the two largest tenants on shard 5. That shard reached 78 percent of its disk while others sat near 30 percent. Moving a tenant meant changing the hash formula which would have moved half of all tenants.

The team made both layers aware of tenants. Cache keys now carry the tenant and a version number so that one tenant can be cleared at once. Large tenants have their own Redis nodes. Shards are now chosen by a catalog so any tenant can be placed or moved on its own. Small hotels no longer feel what the big chain is doing.

![A request for tenant 77 asks the tenant catalog which says shard 4 and builds the cache key t77:v12:room:501 so that it reaches the shard 4 database and the Redis cluster](../images/tenant-aware-caching-and-sharding/overview.png)

*Both the cache key and the shard depend on the tenant*

This topic explains **tenant aware caching and sharding**. You will learn how to design cache keys and clear one tenant quickly and share cache memory fairly. You will also learn why tenant id makes a good shard key and how a catalog beats plain hashing. Finally you will see how to handle a very large tenant and how to move a tenant without downtime.

---

## 1. Why Plain Caching and Sharding Fall Short

Standard guides treat all keys alike. In a shared product keys belong to customers and that changes four things.

| Problem | Plain Design | Tenant Aware Design |
|---|---|---|
| Data leak | Key collides across tenants | Tenant is part of every key |
| Clearing data | Scan the whole cache | Bump one version number |
| Memory fights | One tenant evicts everyone | Limits or separate nodes |
| Shard placement | Hash decides and cannot be changed | A catalog decides and can move tenants |

> 💡 **Think of a Shared Warehouse**
> 
> A warehouse stores goods for many shops. If every box carried only a product name then boxes from two shops would get mixed up. So each box gets the shop's name first.
> 
> A manager keeps a register that says which aisle belongs to which shop. When one shop grows too big the manager gives it a new aisle and updates the register. Nobody has to rearrange the whole warehouse.
> 
> **The shop name on the box is the tenant in a cache key. The manager's register is the tenant catalog.**

---

## 2. Designing Cache Keys

The tenant must be in every key and code should not build keys by hand.

| Key | Verdict | Why |
|---|---|---|
| room:501 | Dangerous | Two tenants can collide |
| t77:room:501 | Safe | The tenant is explicit |
| t77:v12:room:501 | Better | A version allows instant clearing |
| {t77}:room:501 | For Redis Cluster | A hash tag keeps a tenant on one slot |

Use one helper that takes the tenant from context and adds it to the key. A test should fail if any code calls Redis without that helper. The **Tenant Isolation** topic explains why a forgotten prefix is a silent data leak.

### 2.1 Hash Tags in Redis Cluster

Redis Cluster picks a slot from the key. If part of the key sits in braces then only that part is hashed. So all keys with {t77} land on one slot and multi key operations work. The risk is that a very large tenant then overloads one node. Use hash tags only for small groups of related keys and not for a whole big tenant.

---

## 3. Clearing One Tenant

A tenant's data often needs clearing at once after a bulk import or a pricing change. Redis has no command to delete by prefix so teams reach for SCAN. On a large cluster that takes minutes and adds load.

### 3.1 Namespace Versions

Store a small version number for each tenant such as ns:t77 equal to 12. Every key includes that number. To clear the tenant add one to the version. All old keys are now unreachable because no code asks for version 12 any more. They fade away through normal TTL or eviction.

1. Read the version for the tenant and cache it briefly in memory.
2. Add that version to every key the tenant uses.
3. When the tenant needs clearing change the version to 13.
4. New reads miss and refill under the new version.

A full clear can cause a stampede because all that tenant's reads miss together. Use request coalescing and warm the most important keys. The **Cache Stampede** and **Request Coalescing** topics show how.

---

## 4. Sharing Cache Memory Fairly

Redis evicts keys across the whole instance with no idea of tenants. A heavy tenant can push out all the others. This is the cache form of the **Noisy Neighbor Problem**.

| Technique | How It Works | Good For |
|---|---|---|
| Shorter TTL for bulk data | Big imports expire soon | A simple first step |
| Do not cache bulk reads | Sync jobs skip the cache | Nightly batch work |
| Separate Redis for whales | Large tenants get their own nodes | Clear isolation |
| Per tenant quotas in the app | Count keys or bytes per tenant | Fine control with more code |
| Local memory cache | Each server keeps hot keys in its own process | Very hot small data |

The easiest win is often the first two. Background jobs should rarely write to a shared cache. A sync that touches every row will never read most of those entries again and it pushes out keys that real users need.

### 4.1 What to Watch

Track hit rate per tenant and not only overall. A global 90 percent can hide a small tenant at 40 percent. Sample keys to estimate memory by tenant since exact counts are expensive. The **Tenant-Level Monitoring** topic gives the details.

---

## 5. Tenant Id as the Shard Key

When shared tables outgrow one server **tenant_id** is usually the best shard key.

| Benefit | Why |
|---|---|
| Queries stay on one shard | Most requests touch a single tenant |
| Joins remain simple | All of a tenant's rows live together |
| Transactions stay local | No cross shard commit for normal work |
| Failure is contained | A shard outage affects only its tenants |
| Tenants can move | All rows carry the id that identifies them |

Compare this with sharding by order id. Each order lands on a different shard so listing one tenant's orders means asking all shards. The **Sharding** and **Cross-Shard Queries and Transactions** topics explain why that gets expensive.

---

## 6. Choosing a Shard for Each Tenant

There are two main ways to map a tenant to a shard.

| Method | How It Works | Strength | Weakness |
|---|---|---|---|
| Hash | Shard is hash of tenant id | No lookup table | Whales can collide and moving is hard |
| Catalog | A table lists the shard of each tenant | Full control over placement | One more lookup to cache |

A catalog fits tenancy far better because tenants differ hugely in size. You can place a new tenant on the emptiest shard and keep two large tenants apart. This is a **bin packing** problem where you fit items of different sizes into bins.

![A horizontal bar chart where with hash placement shard 5 uses 78 percent of its disk and other shards 30 percent while with catalog placement the largest shard uses 52 percent and the smallest 38 percent](../images/tenant-aware-caching-and-sharding/load.png)

*A catalog keeps shards far more even than a hash*

### 6.1 Logical Shards

A useful trick is to create many more **logical shards** than physical servers. Each logical shard is a schema or a set of tables. Tenants map to logical shards and logical shards map to machines. Moving a logical shard is much easier than splitting a database. Notion has described using 480 logical shards spread over 32 physical databases when it first sharded.

---

## 7. Very Large Tenants

A whale can be bigger than one shard. Tenant id alone then stops working.

- **Dedicated shard:** give the tenant its own server first.
- **Compound key:** split the tenant by tenant_id and a second value such as hotel_id.
- **Dedicated cell:** move it into a separate stack as the **Cell-Based Architecture** topic describes.
- **Archive old data:** old bookings can leave the hot tables.

A compound key brings back some cross shard work for that tenant only. Everyone else keeps the simple path.

---

## 8. Moving a Tenant

Moves are normal in a healthy system because tenants grow and shards fill. A move must not lose writes.

![A mover copies tenant 77 rows from the old shard and loads them into the new shard then streams new changes through CDC and applies them then pauses writes for about 4 seconds and points the catalog to the new shard and removes the old rows after a week](../images/tenant-aware-caching-and-sharding/move.png)

*A tenant moves with only a brief pause in writes*

1. Copy existing rows to the new shard while the tenant keeps working.
2. Stream changes from the old shard with CDC until the gap is small.
3. Pause writes for this tenant for a few seconds.
4. Apply the last changes and compare row counts.
5. Update the catalog and resume writes.
6. Keep the old rows for a while in case you must go back.

Application servers cache the catalog so tell them to reload or keep the pause longer than the cache lifetime. A write that reaches the old shard after the switch would be lost. Blocking writes on the old shard through its status guards against that. The **Tenant Provisioning and Migration** topic gives more detail.

### 8.1 Rebalancing Over Time

Manual moves work for a few tenants. With thousands a small background job should watch disk use and CPU on each shard. When a shard crosses a limit such as 70 percent the job picks a tenant to move and schedules it for a quiet hour. Move medium tenants first because they free useful space with little risk. Never move a tenant during its busy season. A hotel group should not be moved in the week before Diwali.

---

## 9. Queries Across Tenants

Tenant sharding makes tenant queries easy and global queries hard. A platform wide report cannot join across 12 shards at a reasonable speed.

- **Data warehouse:** copy all shards into one analytics store with CDC.
- **Scatter and gather:** ask each shard and merge results for small admin queries.
- **Global tables:** small reference data such as tax rates can be copied to every shard.
- **Separate global store:** the catalog and user logins live outside the shards.

Unique ids also need care. Auto increment numbers repeat across shards so use UUIDs or Snowflake style ids. Tenant scoped numbers such as invoice numbers should come from a counter inside the tenant.

---

## 10. A Worked Example

Here is the Rishikesh system in numbers.

> 💡 **Dry Run**
> 
> - **Scale:** 3,000 tenants and 12 shards and a Redis cluster with 96 GB of memory.
> - **Nightly sync:** the chain wrote about 70 GB of keys and small tenants fell to a 55 percent hit rate.
> - **Fix one:** the sync skips the shared cache and the chain gets 16 GB of Redis of its own. Hit rate for others returns to 92 percent.
> - **Clearing:** a SCAN took 40 minutes. A version bump takes about 1 ms.
> - **Refill:** about 2,000 of the chain's hot keys are warmed by a job in about 3 seconds.
> - **Placement:** shard 5 was at 78 percent. Moving one large tenant takes it to about 52 percent.
> - **Move time:** 40 GB at 50 MB a second takes about 13 minutes while the tenant keeps working.
> - **Pause:** writes stop for about 4 seconds during the cutover.
> - **Cost:** the catalog adds a cached lookup and the chain's Redis adds about ₹25,000 a month.

| Measure | Plain Design | Tenant Aware Design |
|---|---|---|
| Small tenant hit rate at night | 55 percent | 92 percent |
| Clear one tenant | 40 minutes | About 1 ms |
| Fullest shard | 78 percent | About 52 percent |
| Move one tenant | Not possible | About 13 minutes with a 4 second pause |
| Global reports | Direct queries | Through a warehouse |

---

## 11. Real World Examples

Several companies have shared how they do it.

| Company or Tool | Approach |
|---|---|
| Citus | Distributes PostgreSQL tables by tenant id |
| Vitess | Shards MySQL with keyspaces and is used by Slack |
| Notion | Moved workspaces to logical shards on Postgres |
| Shopify | Pods group shops and shops can move between them |
| Salesforce | Instances hold many orgs and orgs can be migrated |

---

## 12. Common Mistakes

These mistakes are common and painful.

- **Keys without a tenant:** the wrong data looks valid.
- **Using SCAN to clear tenants:** slow and heavy on a live cluster.
- **Letting batch jobs fill the cache:** real users lose their keys.
- **Plain hash placement:** whales collide and cannot be moved.
- **Sharding by a non tenant key:** nearly every list becomes a fan out.
- **Forgetting catalog caches during a move:** writes reach the old shard.
- **Auto increment ids across shards:** values collide.
- **Tracking only global hit rate:** small tenants suffer unseen.

---

## 13. Questions Interviewers Ask

These questions appear in SaaS scaling discussions.

- **How do you design cache keys in a multi tenant system?** Put the tenant first and build keys in one helper.
- **How do you clear one tenant's cache quickly?** Include a version in keys and change that version.
- **How do you stop one tenant evicting others?** Keep batch jobs out and give large tenants separate nodes.
- **Why shard by tenant id?** Most queries and joins stay on one shard.
- **Why use a catalog instead of a hash?** Tenants differ in size so placement needs control.
- **What are logical shards?** Many small units mapped to fewer machines so they can move easily.
- **What do you do with a tenant bigger than a shard?** Use a dedicated shard or a compound key.
- **How do you move a tenant?** Copy and stream changes and pause briefly and update the catalog.

> **Golden Rule**
> 
> Put the tenant in every key and a catalog in front of every shard. Then any tenant can be cleared or moved without touching the others.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Cache keys | Tenant first through one helper |
| Clearing | Version number and not SCAN |
| Hash tags | Keep small key groups on one slot |
| Fair memory | Keep batch jobs out of the cache |
| Whale cache | Separate Redis nodes |
| Shard key | tenant_id |
| Placement | Catalog instead of hash |
| Bin packing | Fit large and small tenants evenly |
| Logical shards | Many units on fewer machines |
| Moves | Copy then CDC then a brief pause |
| Global queries | Use a warehouse |
| Ids | UUID or Snowflake and not auto increment |
