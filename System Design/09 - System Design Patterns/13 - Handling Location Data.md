# Handling Location Data

Difficulty: **Medium** · Plan: algorithmxlr8+ · By Himanshu Singour

> Store and query geospatial data efficiently for proximity search and mapping features.

Source: https://algorithmxlr8.io/system-design/interview-pattern/handling-location-data

## 1. What is Location Data at Scale?

**Location data problems ask: given millions of moving or static points on a map, find everything near a given location, fast.** Nearby drivers in a ride app, nearby restaurants, nearby friends: the same core problem everywhere.

![Sequence diagram: rider app queries the location service, which uses the spatial index to return a small set of nearby candidates instead of scanning all drivers](images/handling-location-data/1785235850065-693320512.png)

> **One line definition:** answer "what is near this point" over millions of locations, using spatial indexing (geohash, S2/H3, or database geo indexes) instead of scanning everything.

#### 1.1 The two distinct sub-problems

It helps to separate two related but distinct questions from the start: WHERE questions (find everything near this point, the focus of this whole topic) and WHICH PATH questions (what is the fastest route from A to B, which is the separate discipline of routing engines like OSRM or Google routing). Interviewers usually mean the WHERE question when they say location data, but naming this distinction shows you understand the boundary of what spatial indexing alone solves.

The core query almost every location feature reduces to is a nearest-neighbor search: given a point, find the other points within some radius, fast, and at a scale where a full table scan comparing every row is not an option.

---

## 2. Why the Naive Approach Fails

![Sequence diagram: a naive proximity query loops through every one of 10 million points computing distance, getting slower as data grows](images/handling-location-data/1785235852982-99857875.png)

- A distance calculation (haversine formula) is cheap for one pair of points, but doing it against 10 million drivers, per query, per second, is not.
- **The real fix is not a faster distance formula, it is not computing distance to irrelevant points at all.** That is what spatial indexing gives you.

#### 2.1 Straight-line distance is not travel distance

An important nuance worth naming: everything covered in this topic, haversine distance, geohash, S2, H3, computes straight-line as the crow flies distance. A driver 500 meters away in a straight line might be 3 kilometers away by actual road if there is a river or highway between you. Real ETA calculation layers a routing engine using the actual road network as a graph, on top of spatial indexing: the index narrows candidates fast, then routing computes the real travel distance for that smaller set.

- **No natural sort order:** latitude and longitude alone do not let a database index rule out far-away points cheaply.
- **Every query touches everything:** without a spatial structure, a proximity search has to compute distance to every single row.
- **Gets worse linearly with data size:** doubling the number of points roughly doubles the cost of every single query.

---

## 3. The Core Idea: Grid the World

**Divide the map into a grid of cells, and only look at points in cells near you.** Every spatial indexing technique is a variation on this one idea.

![Flowchart: a query point falls into one grid cell; only that cell and its neighbors are checked while millions of far cells are skipped](images/handling-location-data/1785235854877-698230636.png)

- Every point gets tagged with the cell it falls in.
- A query looks up only the handful of cells around the query point.
- This turns an O(n) scan into an O(1)-ish lookup of a small, bounded set of candidates.

#### 3.1 Choosing cell size

Grid cell size is itself a tuning parameter with a real tradeoff: **cells too large** mean each query still has to check many candidate points inside a big cell; **cells too small** mean a query near a cell boundary must check many neighboring cells to avoid missing nearby points just across the line. Most production systems tune cell size to roughly match the typical query radius (searching "within 2km" works best with cells sized around 1 to 2km).

This single grid idea underlies every technique in the rest of this topic. Geohash grids by encoding coordinates into a prefix-sortable string. S2 and H3 grid using cells designed for a sphere instead of a flat plane. Database geospatial indexes grid using tree structures. All are answering the same question: which cell does this point belong to, and which other cells are physically nearby?

Once the world is divided into cells, a proximity search collapses into a much cheaper problem: find which cell the query point falls into, look at that cell and its immediate neighbors, and only compute exact distance for the handful of points inside those cells.

---

## 4. Geohashing: Turning Coordinates into Strings

**Geohash encodes latitude and longitude into a short string**, where nearby locations tend to share the same prefix.

![Flowchart: geohash encodes coordinates into strings; two nearby points share a long prefix while a distant point shares none](images/handling-location-data/1785235856787-929330978.png)

```python
# geohash property: longer shared prefix = closer together
encode(12.9716, 77.5946) -> "tdr1qb8z"   # Bangalore
encode(12.9720, 77.5950) -> "tdr1qb8y"   # 50m away, shares "tdr1qb8"
encode(28.6139, 77.2090) -> "ttnfv2u0"   # Delhi, totally different prefix
```

#### 4.1 Querying with geohash

- Store geohash strings in a normal sorted index (a B-tree works fine).
- A "nearby" query becomes: find my cell, compute its 8 neighboring cells (to catch points just across a boundary), and run a range query on those prefixes.
- **The prefix trick is what makes it fast:** a sorted string index turns proximity search into simple range lookups.

> **The boundary edge case**
> 
> Two points can be physically close but fall in different geohash cells right at a cell boundary, and their prefixes will look completely different. This is why real implementations always check the 8 surrounding neighbor cells, not just the exact match.

#### 4.2 Precision is tunable by string length

The length of the geohash string directly controls precision: an 8-character geohash pins a location to roughly 19 meters, while a 5-character geohash only narrows it to about 5 kilometers. **Choosing the right precision level matters**: too precise and you waste index space with barely-different cells; too coarse and your neighbor-cell search returns far more candidates than necessary.

#### 4.3 A worked precision example

Concretely: searching within 2km in a dense city means you want cells roughly 1 to 5km wide, which corresponds to a 5-character geohash prefix. Query only that prefix plus its 8 neighbors, and you have narrowed millions of citywide points down to a few hundred candidates before doing a single real distance calculation.

> **A useful property**
> 
> Two geohash strings that share a long common prefix are guaranteed to be geographically close, which is exactly why geohashes can be indexed and prefix-searched like ordinary strings in any standard database index.

---

## 5. Beyond Geohash: S2 and H3

Geohash treats the Earth like a flat grid, which distorts badly near the poles and gives uneven cell sizes. **Google S2 and Uber H3 are newer systems built for a sphere.**

![Flowchart: geohash's flat grid distorts near the poles, while Google S2's cube projection and Uber H3's hexagonal grid fix this](images/handling-location-data/1785235858815-556575634.png)

- **S2:** projects the Earth onto a cube then subdivides each face, giving consistent cell sizes globally. Used internally at Google and MongoDB.
- **H3:** Uber open source hexagonal grid system, popular for ride sharing and delivery because hexagons have uniform neighbor distances (unlike squares, where diagonal neighbors are farther than side neighbors).
- **When it matters:** global scale systems with precision requirements. For most apps, geohash or a database geo index is entirely sufficient.

#### 5.1 Why hexagons specifically

The reason Uber specifically chose hexagons for H3 rather than squares: **in a square grid, the four diagonal neighbors are about 1.4 times farther away than the four side neighbors**, which distorts any calculation that assumes uniform distance to adjacent cells (like estimating driver density or delivery zones). Every one of a hexagon six neighbors is exactly the same distance away, which makes density and coverage calculations meaningfully simpler and more accurate.

#### 5.2 Multi-resolution: zooming in and out

Both S2 and H3 support multiple resolution levels simultaneously, the same point can be described by a coarse cell (covering many square kilometers) or a fine cell (covering a few square meters), and these levels nest cleanly inside each other. This lets a single system answer both find restaurants in this city and find restaurants on this block using the same underlying index, just at different zoom levels.

Geohash rectangular cells distort near the poles and have inconsistent neighbor relationships at cell boundaries. Google S2 system (projecting the sphere onto a cube) and Uber H3 grid (hexagonal cells) both fix this distortion, at the cost of being less human-readable than a simple geohash string.

---

## 6. The Practical Shortcut: Database Geospatial Indexes

You rarely need to implement geohashing yourself. **Modern databases have geospatial indexes built in** that do this work for you.

![Quadtree diagram: a database geospatial index recursively subdivides space into quadrants so a radius query only descends the branch containing nearby points](images/handling-location-data/1785235860811-206884782.png)

```sql
-- PostGIS example
SELECT id, name FROM restaurants
WHERE ST_DWithin(location, ST_MakePoint(77.59, 12.97)::geography, 2000);
-- "within 2000 meters", backed by a spatial (GiST) index

// MongoDB example
db.restaurants.find({
  location: { $near: { $geometry: { type: "Point", coordinates: [77.59, 12.97] }, $maxDistance: 2000 } }
})
```

#### 6.1 How the index works under the hood

PostGIS and MongoDB geospatial indexes are typically implemented as an R-tree or a quadtree, both of which are, at their core, exactly the grid-of-cells idea from section 3, just organized as a tree so that zooming into a specific area is a fast tree traversal instead of a full scan. Knowing this connects the practical database feature directly back to the fundamental concept, which is a strong signal in an interview.

#### 6.1 What these indexes actually do under the hood

PostGIS, the MongoDB 2dsphere index, and Elasticsearch geo queries all implement some variant of the same grid-and-index idea internally. The win is that the database handles the cell math for you, exposing a simple radius or bounding-box query instead of requiring you to hand-roll geohash logic.

Reaching for a managed geospatial index is almost always the right starting point. Building a custom geohash or S2-based system from scratch is rarely justified until a specific, measured limitation of the built-in index actually shows up in production.

---

## 7. When Points Are Moving: Drivers, Not Restaurants

Restaurants sit still; a database index is perfect. **Drivers move every few seconds**, which needs a different shape of system.

![Sequence diagram: driver app sends GPS pings every 3 to 5 seconds to an in-memory Redis GEO index, which is snapshotted to the durable database far less often](images/handling-location-data/1785235862863-430478910.png)

- **Redis GEO commands** (GEOADD, GEOSEARCH) store locations in memory and answer nearby queries in microseconds, ideal for updates every 3 to 5 seconds from millions of drivers.
- The durable database gets periodic snapshots or trip level records, not every single GPS ping.
- This is a specific case of the general read-heavy caching principle: keep hot, fast-changing data in memory, and the source of truth in durable storage updated less frequently.

#### 7.1 The real write volume

One million active drivers, each sending a GPS update every 3 to 5 seconds, works out to roughly **200,000 to 300,000 location writes per second**. This volume is exactly why this data lives in an in-memory store like Redis rather than a traditional disk-backed database, at this rate, disk-based writes with durability guarantees would become the bottleneck.

#### 7.2 A concrete ride-sharing query

```bash
# Redis GEO commands for a ride-sharing nearby query
GEOADD drivers -122.4194 37.7749 "driver:501"
GEOSEARCH drivers FROMLONLAT -122.42 37.77 BYRADIUS 2 km ASC COUNT 10
# returns up to 10 nearest drivers within 2km, sorted closest first
```

#### 7.3 Streaming location updates to riders

Once a ride is matched, the rider watching their driver car move on the map in real time is not a location-indexing problem anymore, it is a realtime updates problem (see the Realtime Updates pattern): the driver location updates are published to a channel the rider client subscribes to, typically over a WebSocket, and location indexing hands off entirely to that different piece of infrastructure once the match is made.

> **Redis GEO under the hood**
> 
> Redis GEO commands are actually implemented on top of a sorted set using geohash-encoded scores, which means the general grid and prefix-matching principles from earlier in this topic are the exact mechanism powering this in-memory driver-tracking use case, not a completely separate technology.

A moving point means the index entry itself has to be updated on every location ping. At the scale of a ride-sharing fleet, this can mean tens of thousands of writes per second purely to keep driver positions current, which pushes real systems toward an in-memory index (like Redis geospatial commands) rather than a disk-backed one.

---

## 8. Choosing Your Approach

![Decision flowchart: static data uses a database geospatial index, frequently moving data uses an in-memory store, both can layer S2 or H3 for global scale](images/handling-location-data/1785235864731-638994333.png)

- **Static or slow changing data** (restaurants, stores, landmarks): a database geospatial index (PostGIS, MongoDB $near) is simple and sufficient.
- **Millions of rapidly moving points** (drivers, delivery riders): an in-memory geo store like Redis GEO for the live "where is everyone right now" queries.
- **Massive global scale with precision needs:** S2 or H3 cell indexing, often layered on top of the storage choice above.

#### 8.1 Geofencing: a related but distinct problem

A closely related problem worth naming: **geofencing**, checking whether a given point falls inside an arbitrary polygon (a delivery zone, a country border, a restricted area). This uses a different algorithm (point-in-polygon tests, often accelerated by the same grid/cell indexing covered in this topic) but shares the same underlying goal, answering spatial questions fast at scale.

- Ray casting: count how many times a ray from the point crosses the polygon boundary, odd means inside.
- Most production geofencing (delivery zones, service areas) precomputes which grid cells fall entirely inside or outside a zone, so most points resolve instantly without ever running the full polygon test.

#### 8.2 Route optimization: a related but distinct problem

Delivery and logistics platforms face a further problem beyond simple proximity search: **given hundreds of delivery addresses and a fleet of drivers, what is the most efficient assignment and ordering of stops?** This is a variant of the traveling salesman problem, NP-hard in general, and production systems use heuristics (clustering nearby addresses, then optimizing order within each cluster) rather than exact solutions, since an exact optimal solution is computationally infeasible at real-world scale.

1. Group delivery addresses into geographic clusters, often using the same grid or H3 cell indexing already in place.
2. Assign each cluster to a driver based on their current location and capacity.
3. Within each cluster, order the stops using a fast heuristic (nearest neighbor, or a 2-opt local search) rather than an exact optimal solver.

#### 8.3 A quick self-check

1. Is the data static or moving? Static favors a database geo index; moving/high-frequency favors an in-memory store.
2. Is the scale global with precision requirements? Consider S2 or H3 over plain geohash.
3. Do you need real travel time, not just proximity? Layer a routing engine on top of the spatial index.
4. Is this really a polygon containment question (geofencing) rather than a nearest-neighbor question? Different algorithm, same underlying grid infrastructure.

Static points (restaurants, stores) can lean on whatever geospatial index the primary database already offers, since write volume is low. Highly dynamic points (delivery drivers, live vehicles) usually need a purpose-built in-memory geospatial store to keep pace with constant position updates.

---

## 9. How to Answer This in an Interview

1. State the naive approach and why it fails: distance to every point does not scale.
2. Introduce gridding as the core idea: only check nearby cells.
3. Explain geohash: encode into strings, nearby points share prefixes, query the 8 neighboring cells.
4. Mention S2/H3 as the sphere-aware upgrade for global scale and precision.
5. Split moving vs static data: Redis GEO for live driver locations, a DB geo index for static places.

#### Common follow-up: "How would you find the nearest available driver, not just the nearest driver?"

This adds a filter on top of the spatial query: **fetch a few more candidates than needed from the geo index (say, the nearest 20 instead of just 5), then filter by availability status** in application code or a secondary index, since availability changes far more often than location and should not require re-indexing the geo structure itself.

A strong answer names the specific bottleneck early (a full scan cannot compute distance to every row fast enough), introduces gridding as the fix, and only then compares geohash against S2 or H3 as refinements, rather than jumping straight to naming libraries.

## 10. Key Takeaways

- Naive "distance to everyone" does not scale past a few thousand points.
- Grid the map: only examine cells near the query point.
- Geohash encodes coordinates into strings where nearby points share a prefix, enabling fast range queries.
- Always check the 8 neighboring cells, since boundaries split physically close points.
- S2 and H3 fix geohash flat-grid distortion for global, high precision use.
- Database geospatial indexes (PostGIS, MongoDB) handle most static-data cases out of the box.
- Fast moving points (drivers) belong in an in-memory geo store, not the primary durable database.

- Distinguish proximity search (this topic) from route optimization (a related but separate problem)
- Grid size is a tunable tradeoff between candidate count and boundary accuracy
- Geospatial database indexes are usually R-trees or quadtrees under the hood, the same grid idea in tree form
- Fast-moving data belongs in memory; slow-moving or static data belongs in a database index

This pattern often composes with Handling Hot Keys: a viral event near one grid cell (a stadium during a game) can make that single cell far busier than its neighbors, requiring the same replication or splitting tactics used for any other hot key.
