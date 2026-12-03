# R-Trees

*Master High Level Design › Data Structures for Scale*

Source: https://algorithmxlr8.io/hld/r-trees

Say you run a food delivery app and every rider's live location is a point on a map. Support wants a feature: tap anywhere on the map and instantly tell them which delivery zone that point falls inside, out of a few thousand zone polygons drawn across the city.

Checking every polygon one by one for every tap works fine with ten zones. It falls apart with ten thousand, especially when this same lookup has to run for every rider update, every few seconds, for thousands of riders at once.

The zones are not points, they are rectangles and irregular shapes, and they can be scattered anywhere and any size. You need a structure that can index shapes like this and answer "what's near this location" without scanning everything.

That structure is an R-tree. It is the workhorse behind spatial indexes in PostGIS, mapping platforms, and pretty much anything that needs to query rectangles, polygons, or points fast at scale.

---

## 1. Introduction

An R-tree is a tree structure built to index objects in two dimensional space, or higher, so you can quickly answer questions like "what overlaps this region" or "what's the nearest object to this point."

The objects don't have to be points. They can be rectangles, roads, building footprints, delivery zones, anything that can be wrapped in a bounding box. That's the R in R-tree: rectangle.

> An R-tree groups nearby objects together into bounding rectangles, then organizes those rectangles into a height balanced tree, similar in spirit to a B-tree but built for space instead of sorted keys.

If you already know B-trees, most of the R-tree's shape will feel familiar. Fixed height, nodes that hold multiple entries, splits when a node overflows. The twist is that instead of comparing keys, every decision is based on geometry: does this box overlap that box, and by how much would this box need to grow.

---

## 2. What an R-Tree Actually Is

Picture your delivery zones scattered across the city. Instead of storing them as one flat list, an R-tree groups zones that sit near each other and draws a rectangle around each group. That rectangle is called a minimum bounding rectangle, or MBR, the smallest axis aligned box that fully contains everything inside it.

---

### 2.1 Minimum bounding rectangles

Every entry in an R-tree, whether it's an actual object or a pointer to a child node, is stored alongside its MBR. A leaf node holds the real objects and their exact bounding boxes. An internal node holds pointers to child nodes, along with an MBR big enough to cover everything that child subtree contains.

![Three nearby points grouped and wrapped in a single minimum bounding rectangle](../images/r-trees/1785397016261-24946128.png)

Nothing here says the objects inside an MBR can't be far apart within that box, or that two different MBRs can't overlap each other. Both can happen, and that's a deliberate trade-off you'll see the consequences of later.

---

### 2.2 Height balanced like a B-tree

One level up, the same trick repeats. A handful of MBRs that sit near each other get wrapped in a bigger parent MBR, and that parent becomes an entry in the next level up. Keep doing this and you end up with a tree where every leaf sits at exactly the same depth.

![Several child MBRs grouped together under one larger parent MBR](../images/r-trees/1785397016263-410922397.png)

That's the height balanced part. Just like a B-tree, every node has a minimum and maximum number of entries, commonly something like 4 to 9 or 40 to 100 depending on the implementation, and the tree rebalances itself on every insert and delete so it never gets lopsided.

![R-tree with a root MBR pointing to two child MBRs, each pointing to their own leaf entries](../images/r-trees/1785306116716-700544337.png)

> **This is not a spatial partition**
> 
> A quad tree carves up space itself into fixed, non-overlapping regions. An R-tree carves up the data into groups, and the rectangles around those groups can and do overlap. Keep that distinction in mind, it explains a lot of the differences later in this lesson.

---

## 3. How Insertion Works

Inserting a new object into an R-tree means walking down from the root, picking one child at each level, until you reach a leaf and drop the object in. The only real decision is which child to pick at each step.

---

### 3.1 Choosing the subtree with least enlargement

At every internal node, you look at each child's MBR and ask: if I put this new object under this child, how much would that child's rectangle need to grow to still cover it? You pick whichever child needs the smallest enlargement.

![New object compared against two candidate MBRs, chosen subtree needs the smaller enlargement](../images/r-trees/1785306119460-292869061.png)

The intuition is simple. Enlarging a rectangle as little as possible keeps rectangles tight, and tight rectangles mean fewer false positives during search later on. If two children would need the exact same enlargement, most implementations break the tie by picking the one with the smaller area to begin with.

This repeats level by level. Pick the best child at the root, descend into it, pick the best child there, and so on until you land on a leaf. Along the way, every ancestor's MBR gets enlarged just enough to still contain the new object.

---

### 3.2 Splitting an overflowing node

Leaves and internal nodes both have a maximum capacity. Insert one entry past that limit and the node overflows. When that happens, the R-tree splits the node into two, dividing its entries between them so that both resulting MBRs are as small and as non-overlapping as possible.

![An overflowing node splitting into two smaller nodes, each holding half the entries](../images/r-trees/1785306121178-31307571.png)

Finding the mathematically best split is expensive, so real implementations use heuristics. A simple one picks the two entries that would waste the most area if forced into the same rectangle, seeds the two new nodes with those, then assigns the rest one at a time to whichever seed needs less enlargement.

The split doesn't stop at one node. If the parent was already full, adding a pointer to the new sibling can overflow the parent too, and the split cascades upward exactly like it does in a B-tree. If the root itself splits, the tree grows one level taller, and a brand new root is created above it.

> **Splits are the expensive part**
> 
> Insertion itself is cheap, a few comparisons per level. Splits are where the real cost and the real design decisions live, since a bad split leaves you with bloated, overlapping rectangles that slow down every future search.

---

## 4. How Search and Range Queries Work

A range query gives the tree a query rectangle and asks for everything that overlaps it. The search starts at the root and only recurses into a child if that child's MBR overlaps the query rectangle. Any child whose MBR is completely outside the query gets skipped, along with everything underneath it.

![Search recursing into an overlapping MBR while skipping a sibling MBR that does not overlap](../images/r-trees/1785306122722-90418379.png)

---

### 4.1 Skipping subtrees that cannot overlap

This is the entire performance win of the structure. A single overlap check on a parent MBR can rule out an enormous subtree in one comparison, without touching a single object inside it. The bigger and denser your dataset, the more this pruning matters.

Once the search reaches a leaf whose MBR overlaps the query, it checks each actual object stored there against the query rectangle, since a leaf's MBR overlapping doesn't guarantee every object inside it does too.

Nearest neighbor queries work on a similar principle. Instead of a fixed query box, the search keeps track of the closest match found so far and prunes any subtree whose MBR is already farther away than that best distance, so it never has to visit hopeless branches.

> **Overlap is not containment**
> 
> A query overlapping an MBR doesn't mean everything inside that MBR overlaps the query too. You always need that final check against the real objects in a leaf, the MBR check is just a fast way to decide whether it's worth looking at all.

---

## 5. R-Tree vs Quad-Tree

Both structures index spatial data and both prune during search, but they get there very differently, and knowing exactly where they diverge is the kind of detail that separates a decent interview answer from a sharp one.

---

### 5.1 Overlapping regions vs strict partitioning

A quad tree splits space itself into four fixed quadrants that never overlap, no matter what data lives in them. An R-tree doesn't touch space directly at all, it groups the data into rectangles, and those rectangles are free to overlap each other since they're shaped by the data, not by a fixed grid.

![R-tree with overlapping bounding rectangles next to a quad tree with strict non-overlapping quadrants](../images/r-trees/1785306124295-397038159.png)

---

### 5.2 Balanced vs not necessarily balanced

An R-tree is height balanced by construction, every leaf sits at the same depth, because it rebalances on insert exactly like a B-tree. A quad tree has no such guarantee. A dense cluster of points in one corner of the map can push that corner many levels deeper than a sparse area elsewhere in the same tree.

| Aspect | R-tree | Quad-tree |
|---|---|---|
| What it indexes | Rectangles, polygons, points, anything with a bounding box | Mostly points, or shapes approximated by their bounding box |
| Space handling | Groups data into rectangles that may overlap | Splits space itself into fixed, non overlapping quadrants |
| Balance | Always height balanced, like a B-tree | Can grow unevenly deep in dense areas |
| Best fit | Databases indexing arbitrary shapes, like PostGIS | Uniform point data, game engines, collision detection |

Neither one is strictly better. R-trees earn their keep the moment your data is made of shapes rather than points, or when you need guaranteed balanced performance regardless of how clustered the data gets.

---

## 6. Worked Example: Delivery Zone Polygons

Back to the delivery app. You have four thousand zone polygons covering a city, and every rider's GPS ping needs to resolve to exactly one zone, dozens of times per second across thousands of riders.

Each zone polygon gets wrapped in its MBR and inserted into the R-tree. Nearby zones, say all the zones in one neighborhood, naturally end up grouped under the same parent MBR, because insertion always picks the subtree needing the least enlargement, and nearby shapes need less enlargement from each other than distant ones do.

![A delivery point checked against one zone polygon that contains it and another that does not](../images/r-trees/1785306126493-33062038.png)

> 🧪 **Resolving a rider's location to a zone**
> 
> A rider's GPS ping comes in as a single point. You query the R-tree with a tiny box around that point. The search descends only into MBRs that overlap this box, which in a well built tree is usually just one or two branches out of thousands. At the leaf, you run the exact point-in-polygon test only against the handful of candidate zones the tree handed you, instead of all four thousand.

Without the R-tree, resolving one ping means testing it against every polygon in the city. With the R-tree, it means testing it against a small handful your MBR overlap checks already narrowed down. That difference is what makes this feature viable at real time, per rider, scale.

---

## 7. A Simple R-Tree Implementation

Production R-trees, like the one inside PostGIS, have years of tuning behind their split heuristics. But the core mechanics fit in a small amount of code. Here's a simplified version that captures insertion by least enlargement and overlap based search.

**javascript**

```javascript
function area(r) {
  return Math.max(0, r.maxX - r.minX) * Math.max(0, r.maxY - r.minY);
}

function enlarge(r, obj) {
  return {
    minX: Math.min(r.minX, obj.minX),
    minY: Math.min(r.minY, obj.minY),
    maxX: Math.max(r.maxX, obj.maxX),
    maxY: Math.max(r.maxY, obj.maxY),
  };
}

function enlargementNeeded(r, obj) {
  return area(enlarge(r, obj)) - area(r);
}

function overlaps(a, b) {
  return a.minX <= b.maxX && a.maxX >= b.minX &&
         a.minY <= b.maxY && a.maxY >= b.minY;
}
```

**javascript**

```javascript
class RTreeNode {
  constructor(isLeaf, maxEntries = 4) {
    this.isLeaf = isLeaf;
    this.maxEntries = maxEntries;
    this.entries = []; // { mbr, data } for leaves, { mbr, child } for internal nodes
    this.mbr = null;
  }

  insert(entry) {
    if (this.isLeaf) {
      this.entries.push(entry);
    } else {
      const best = this.entries.reduce((a, b) =>
        enlargementNeeded(a.mbr, entry.mbr) <= enlargementNeeded(b.mbr, entry.mbr) ? a : b
      );
      best.child.insert(entry);
      best.mbr = enlarge(best.mbr, entry.mbr);
    }
    if (this.entries.length > this.maxEntries) this.split();
  }

  search(query, found = []) {
    for (const e of this.entries) {
      if (!overlaps(e.mbr, query)) continue; // skip non overlapping subtree entirely
      if (this.isLeaf) found.push(e.data);
      else e.child.search(query, found);
    }
    return found;
  }
}
```

> **This skips the hard part on purpose**
> 
> Real R-trees, including the R*-tree variant, spend most of their complexity on smarter splitting: minimizing overlap between the two new nodes, not just their combined area. The sketch above uses whatever grouping falls out of insertion order, which is fine for learning the shape of the algorithm but not for production.

---

## 8. Where R-Trees Show Up in Real Systems

---

### 8.1 PostGIS and spatial databases

PostGIS, the spatial extension for PostgreSQL, uses an R-tree, wrapped inside the generalized search tree framework, as the default index for its geometry and geography columns. Every "find rows whose polygon intersects this box" query rides on exactly the mechanics you just read about.

![A map application querying PostGIS, which uses an R-tree index to return nearby results](../images/r-trees/1785306128630-556788312.png)

This is why questions like "find all warehouses within 5 kilometers" or "find every parcel that touches this road" run fast even on tables with tens of millions of geometries, as long as there's a spatial index on that column.

---

### 8.2 Mapping platforms: roads, buildings, polygons

Mapping platforms index far more than points. Roads are line strings, buildings and zones are polygons, and all of it needs to answer "what's visible in this map viewport" as you pan and zoom. An R-tree handles this naturally because it was built around bounding boxes, not points, from the start.

- Rendering a map viewport, only the roads and buildings whose MBR overlaps the visible screen area get drawn.
- Reverse geocoding, given a latitude and longitude, find which administrative boundary polygon contains it.
- Routing engines, quickly find road segments near a given coordinate before running the actual pathfinding.

---

## 9. R-Trees in System Design Interviews

R-trees come up whenever a design problem involves geography: ride hailing, delivery zone assignment, store locators, geofencing, or anything that stores polygons instead of just latitude and longitude pairs.

The signal an interviewer is listening for is whether you reach for a spatial index at all instead of proposing a linear scan with a distance filter, and whether you can explain why an R-tree specifically fits when the data includes shapes, not just points.

- Say plainly what you're indexing: points, bounding boxes, or full polygons, since that decides whether an R-tree or a simpler structure like geohash fits better.
- Mention that most real deployments don't hand roll this, they lean on PostGIS or a managed spatial database that already implements it correctly.
- Be ready to explain the insertion and search mechanics in plain terms if pushed, least enlargement to insert, overlap pruning to search.

---

## 10. Trade-offs and Limitations

---

### 10.1 Overlap between MBRs

Because sibling MBRs can overlap, a single query point can legitimately fall inside more than one of them, forcing the search to descend into multiple branches to be sure it hasn't missed anything. Heavily overlapping trees, usually the result of bad splits or highly clustered data, lose a lot of their pruning advantage.

![A query point falling inside two overlapping MBRs, forcing the search down both branches](../images/r-trees/1785306130698-935246159.png)

---

### 10.2 R*-trees and other variants

The R*-tree is the most widely used improvement. Its splitting heuristic actively minimizes overlap between the resulting nodes rather than just their combined area, and it occasionally reinserts a few entries instead of always splitting, which keeps the tree noticeably tighter over time. Most production spatial indexes, PostGIS included, are really R*-trees under the hood.

| Pros | Cons |
|---|---|
| Indexes arbitrary shapes, not just points, including polygons and roads | Sibling rectangles can overlap, which can force multiple branches to be searched |
| Always height balanced, so worst case query cost stays predictable | Split quality directly determines real world performance, naive splits hurt badly |
| Well proven in production databases like PostGIS via the R*-tree | More complex to implement correctly than a quad tree or a geohash grid |

---

## 11. R-Tree vs Quad-Tree vs Geohash: Picking One

All three answer the same broad question, what's near this location or region, but they fit different shapes of data and different constraints.

![Decision flow choosing between R-tree, quad tree, and geohash based on data shape](../images/r-trees/1785306132589-492910162.png)

| Situation | Better fit |
|---|---|
| Data is rectangles, polygons, or roads, not just points | R-tree |
| Data is points with wildly uneven density across the map | Quad tree |
| Data is points and you want simple string based sharding or caching keys | Geohash |
| You're already on Postgres and need a spatial index today | R-tree, via PostGIS |

> **These aren't mutually exclusive in a real system**
> 
> It's common to use geohash as a coarse, cheap sharding key across servers, and run an R-tree inside each shard for the precise geometry queries. Pick based on what a given layer of the system actually needs.

---

## 12. Key Takeaways

1. An R-tree indexes rectangles, polygons, and points by grouping nearby objects into minimum bounding rectangles, then organizing those MBRs into a height balanced tree.
2. Insertion walks down picking the child that needs the least enlargement, and splits a node into two whenever it overflows past its capacity.
3. Search only recurses into subtrees whose MBR overlaps the query, skipping everything else without inspecting it.
4. Unlike a quad tree, an R-tree's rectangles can overlap and it stays height balanced by construction, closer in spirit to a B-tree than to a spatial grid.
5. PostGIS and most spatial databases use an R*-tree, an overlap minimizing variant, as their default spatial index.
6. Reach for an R-tree whenever the data you're indexing is shapes, not just points, or when you need guaranteed balanced query performance regardless of clustering.

> An R-tree is a B-tree that learned geometry: group what's nearby, bound it tightly, and never bother looking where the query couldn't possibly reach.

Once that clicks, spotting when a design question needs a spatial index, and specifically an R-tree over a quad tree or geohash, gets a lot easier.
