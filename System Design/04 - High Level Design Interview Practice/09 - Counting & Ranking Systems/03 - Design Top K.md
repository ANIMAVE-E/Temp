# Design Top K

*High Level Design Interview Practice › Counting & Ranking Systems*

Difficulty: **Medium** · Asked: **High** · Companies: Google, Amazon, Meta · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-top-k

## 1. Problem Statement

Design the system behind a trending list, the top K most frequent search terms, hashtags, or product views over the last hour, computed continuously from a massive, ongoing stream of events. This is a genuinely different problem from the other two systems in this category. The likes counting system tracked one known post's aggregate. The leaderboard tracked a known, bounded set of players with exact ranks. This problem does not even know in advance what the full set of distinct items is, it could be hundreds of millions of unique search terms ever typed, and keeping an exact counter for every single one of them would need an amount of memory that grows without bound as new, never-before-seen items keep showing up.The idea that makes this tractable is accepting a small, mathematically bounded amount of counting error in exchange for memory usage that stays fixed no matter how many distinct items the stream has ever produced, using a structure called a Count-Min Sketch, paired with a small heap that tracks only the current best candidates rather than every item that has ever appeared.

---

## 2. Functional Requirements

The system should ingest a continuous, high-volume stream of item occurrence events. It should return the current top K items by frequency within a recent, rolling time window, such as the last hour, not an all-time total. It should support several independent trending streams at once, for example top search terms and top hashtags tracked completely separately. And it should tolerate a small, known amount of counting error in exchange for the memory savings that make the whole approach possible.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first is the one that shapes literally everything else in this design.

![Five qualities the system must satisfy: bounded memory, high ingestion throughput, bounded approximate error, freshness reflecting recent activity, and fast reads](../images/design-top-k/1785207996355-764455700.png)

Memory usage has to stay bounded and fixed regardless of how many distinct items the stream has ever seen, since the whole point of this system falls apart if memory grows with cardinality the way a naive per-item counter would. Ingestion throughput needs to handle millions of events a second summed across every item combined. A small, mathematically bounded overcounting error is acceptable, and is in fact the entire trade this design makes on purpose. Freshness matters because trending specifically means recent, an item that was hugely popular a week ago and has since gone quiet should not still be sitting at the top of the list. And reads need to stay fast, since checking the trending list happens far more often than any deep analysis of the underlying stream.

---

## 4. Clarifying Questions

- Roughly how large is K in practice, the top ten, the top hundred, or the top thousand?
- How large is the realistic universe of distinct items, thousands, or genuinely hundreds of millions?
- Does trending mean a fixed rolling window like the last hour, or a smoothly decaying weight where more recent events count more?
- What error tolerance is acceptable, is overcounting an item's frequency by a few percent at worst fine, or does it need to be tighter?
- Is exact counting required for the final, displayed top K specifically, even if the wider stream is only tracked approximately?

---

## 5. Assumptions & Constraints

The universe of distinct items is assumed to be far too large to track an exact counter for every one, potentially hundreds of millions of unique terms accumulated over time. A small, bounded, tunable overcounting error is accepted in exchange for a fixed memory footprint, worked out with real numbers in section 6. Trending is modeled as a rolling window made of several smaller time buckets, each bucket being its own sketch, with old buckets dropped as they age out of the window. As a refinement covered in section 28, the underlying approximate structure is used to narrow down likely candidates, with an optional exact recount only for that short list, rather than trusting the raw estimate for the final displayed ranking.

---

## 6. Capacity Estimation

Say the platform ingests a million events a second across every distinct item combined, and over time has seen several hundred million distinct search terms or hashtags. A Count-Min Sketch sized with a width of two thousand and a depth of seven needs only fourteen thousand counters total, a handful of kilobytes, and that size never changes no matter whether the stream has produced a hundred distinct items or a hundred million. Compare that to the naive alternative, one exact counter per distinct item in a hash map: even at a modest fifty bytes per entry, three hundred million distinct items would need on the order of fifteen gigabytes for a single time bucket alone, and a rolling window needs several such buckets kept simultaneously. That gap, kilobytes against tens of gigabytes, is the entire argument for this design.

![Capacity math: a Count-Min Sketch sized width 2000 by depth 7 needs about fourteen thousand fixed counters, versus a naive exact per-item counter approach needing tens of gigabytes](../images/design-top-k/1785208013205-259314342.png)

---

## 7. High-Level Architecture

Incoming events are partitioned across several ingestion workers, and each worker maintains its own independent, partial Count-Min Sketch for the current time bucket, with no coordination needed between workers while ingesting. Periodically, these partial sketches are merged together into one combined sketch per time bucket, a rolling window's current total is the sum of every still-active bucket's sketch, and buckets that have aged past the window are simply dropped. A small heap tracks the current best candidates for the top K list, refreshed from the combined window sketch, and reads are served from a cache of that heap's current contents rather than recomputing it on every single request.

![Ingestion workers each maintain a partial sketch; partial sketches merge into per-minute buckets, combine into a rolling window, feed a top-K heap, and are served through a cache](../images/design-top-k/1785208025708-181266092.png)

### 7.1 The Count-Min Sketch

Each item occurrence is hashed by several independent hash functions, one per row of the sketch, and the corresponding cell in each row is incremented. An item's estimated count is the minimum value across every cell it hit, not the average or the sum. That specific choice, taking the minimum, is the trick that makes this work: a hash collision can only ever inflate a cell's value, since an unrelated item might also hash into that same cell, but it can never deflate it, so the smallest of several independently-hashed cells is always the tightest safe upper bound on an item's true count.

![An item is hashed by several independent hash functions, each incrementing one cell in its own row; the estimated count is the minimum across all cells the item touched](../images/design-top-k/1785208033839-183795064.png)

### 7.2 Rolling Windows From Time Buckets

Trending has to mean recent, so rather than one sketch accumulating forever, the stream is divided into small time buckets, one minute each for instance, each with its own sketch. The current rolling window's combined sketch is just the sum of every bucket still inside the window, and a bucket that ages past the window's edge is dropped entirely, taking its contribution with it, which is exactly what lets an item that was popular an hour ago naturally fall out of the trending list without anyone needing to explicitly decay or subtract anything.

![Active buckets within the current window are summed for the rolling total; a bucket that has aged past the window is dropped entirely, taking its contribution with it](../images/design-top-k/1785396513109-564758407.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Ingestion Worker | Maintains its own partial sketch for the current time bucket | Splitting ingestion across workers avoids any single point handling the full event rate | Scales horizontally, partial sketches merge cleanly regardless of worker count |
| Sketch Merger | Combines partial sketches from every worker into one sketch per time bucket | A sketch is mathematically mergeable, summing cell by cell, which is what makes distributed ingestion possible at all | Runs on a fixed schedule per bucket, independent of ingestion volume |
| Top-K Heap | Tracks the current best candidates for the top K list from the combined window sketch | Answering "what is the top K" cheaply needs a small, maintained shortlist, not a full rescan | Bounded by K, trivially small regardless of stream size |
| Cached Top-K List | Serves the current trending list to clients without recomputing on every request | Reads vastly outnumber how often the underlying ranking meaningfully changes | Refreshed on a short, fixed interval |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /streams/:streamId/events | POST | Report that an item occurred, ingested into the current time bucket's sketch |
| /streams/:streamId/top | GET | Fetch the current top K trending items for this stream |
| /streams/:streamId/estimate/:itemId | GET | Fetch the current estimated count for one specific item |

The single-item estimate endpoint is a nice illustration of what this whole approach buys: answering it costs a handful of hash lookups and a minimum comparison, entirely independent of how many other distinct items the stream has ever seen.

---

## 10. Database Design

![TrendStream holds live sketch state; TopKSnapshot periodically stores historical top-K results per bucket for trending analysis, not for the live sketch itself](../images/design-top-k/1785396014227-505703700.png)

There is deliberately no table modeling individual events or per-item exact counts, since that is precisely the unbounded-cardinality problem this design exists to avoid. TopKSnapshot exists only to periodically durably record what the top list looked like at a point in time, useful for later analysis, not for serving live queries.

---

## 11. Data Modeling Decisions

This is the one system in this category with essentially no durable, per-entity data model at all, and that absence is itself the design decision. Storing an exact row per distinct item would recreate the unbounded memory growth problem this whole approach was built to avoid, so the live state is a small, fixed collection of sketches and a small heap, with only periodic, summarized snapshots ever touching durable storage.

---

## 12. High-Level Data Flow

### 12.1 Event Ingestion Flow

![An incoming event is hashed into k rows and increments one cell per row in the current bucket sketch, a constant-time operation regardless of total distinct items](../images/design-top-k/1785209422960-657944782.png)

### 12.2 Top-K Query Flow

![A top-K request checks the cache first; a fresh cache serves the list directly, otherwise the current heap is read to build the response](../images/design-top-k/1785209442913-241398843.png)

---

## 13. Detailed Workflows

The happy path is ordinary stream ingestion, cheap and constant-time per event no matter how the item universe grows. The workflow worth walking through in detail is what a single item's estimate actually looks like with real numbers. Say an item hashes into cells holding values 42, 45, and 43 across the sketch's three rows, after some unrelated collisions have also touched two of those cells. The estimate is the minimum of those three, 42, which is guaranteed to be at least as large as this item's true count and, with the sketch sized appropriately for the traffic volume, very unlikely to be inflated by more than a small, bounded amount above it.

---

## 14. Caching Strategy

![New top-K results are written into a TTL cache; reads hit the cache when valid and fall back to recomputing from the heap only once the cache has expired](../images/design-top-k/1785208092444-745124979.png)

Caching the top-K list itself, on top of the already-cheap heap, exists purely because read volume for a trending list is typically enormous compared to how often the ranking meaningfully shifts within any short interval.

---

## 15. Message Queues & Async Processing

![A partitioned event stream fans out to however many ingestion workers are currently running, each maintaining its own independent partial sketch](../images/design-top-k/1785208099827-427805.png)

The partitioned stream is what lets ingestion scale horizontally in the first place, any worker can independently process any partition's events, since a sketch's mergeability means the eventual combined result is correct regardless of exactly how events were split across workers along the way.

---

## 16. Load Balancing Strategy

![Two sketches of matching dimensions merge cleanly by adding their corresponding cells together to form one combined sketch](../images/design-top-k/1785208107213-543671050.png)

This mergeability property is what makes horizontal ingestion scaling genuinely easy here, in sharp contrast to the leaderboard's single-primary approach elsewhere in this category, where a rank fundamentally needs one consistent global order rather than something that can be split and summed back together after the fact.

---

## 17. Scaling Strategy

![A new worker is added once existing workers approach their per-worker throughput limit; its partial sketch merges in exactly the same way every other worker already does](../images/design-top-k/1785208113611-630918164.png)

Scaling ingestion is refreshingly simple compared to the other systems in this category precisely because of sketch mergeability, adding a worker never requires any coordination with the workers already running, each one just contributes its own independent partial sketch.

---

## 18. Database Scaling

There is very little durable data to scale here at all. TopKSnapshot rows accumulate slowly, one small batch per stream per snapshot interval, and partition cleanly by streamId the same way every other system in this document partitions its durable data, with no cardinality-driven growth concern the way the live sketch itself is specifically designed to avoid.

---

## 19. Consistency & Availability

![The one-sided error guarantee: the estimate is never below the true count, and can only overcount by a small amount bounded by the sketch dimensions](../images/design-top-k/1785208118919-557708642.png)

This is a genuinely different, and more precise, correctness guarantee than the loose "eventually consistent" language used for approximate counts elsewhere in this project. A Count-Min Sketch gives a specific, one-directional guarantee, an estimate is never too low, only possibly too high, and by how much is a function the sketch's designer directly controls by choosing its width and depth.

---

## 20. Reliability & Fault Tolerance

![A crashed ingestion worker loses only its own partial sketch since the last checkpoint; the merged total sees a small, bounded undercount rather than a broader failure](../images/design-top-k/1785208123231-638187593.png)

Because a sketch is just a fixed array of counters being summed together, losing one worker's recent, uncommitted contribution is a minor, bounded, self-correcting event, not the kind of cascading failure a crash in a strongly-consistent, single-primary system elsewhere in this category would represent.

---

## 21. Security Considerations

![A normal source is counted as usual; a source whose event rate looks like manufactured spam is filtered out and discarded before ever reaching the sketch](../images/design-top-k/1785208126675-198137775.png)

Trending lists are an attractive manipulation target, since forcing an item artificially into a visible top-K list is a meaningful reward for an attacker, which is exactly why anomalous, bot-like event patterns are filtered before they ever get the chance to inflate a sketch's counters.

---

## 22. Monitoring & Observability

The metric that matters most here is estimated overcounting error itself, typically tracked by comparing the sketch's estimate against an exact recount for a small sample of items, since a growing error signals the sketch needs a larger width or depth for the traffic it is actually seeing. Ingestion lag per worker and merge frequency round out the picture, since both directly affect how quickly the trending list actually reflects reality.

---

## 23. Bottlenecks & Single Points of Failure

![Three risk areas: an undersized sketch causing high error, merging many time buckets on every read becoming expensive, and a flood of fake events trying to force an item into the top K](../images/design-top-k/1785208129774-698578136.png)

Unlike the hot-item bottlenecks in the likes counting and leaderboard systems, this design has no equivalent single-item hotspot at all, since a sketch handles a genuinely massive spike on one item exactly the same way it handles ordinary traffic. The bottlenecks here are structural instead, sizing the sketch correctly and keeping window-merging cheap.

---

## 24. Trade-Offs

| Approach | Memory usage | Accuracy | Where it breaks down |
|---|---|---|---|
| Exact counter per distinct item | Grows without bound as new items appear | Perfectly exact | Any sufficiently large or open-ended item universe |
| Count-Min Sketch plus a top-K heap | Fixed, independent of item cardinality | Small, bounded, one-directional overcounting error | Requires accepting that error, and tuning width and depth for the traffic |
| Sampling a fraction of the stream and counting exactly within the sample | Small, but grows with how many distinct items appear in the sample | Can badly misrepresent rare items the sample happened to miss | Any item whose true frequency is close to the sampling rate's noise floor |

> The Count-Min Sketch is the right default here because its error is mathematically bounded and tunable in one direction only, rather than the sampling approach's much less predictable blind spots for items that simply did not happen to land in the sample.

---

## 25. Cost Optimization

This entire design is, in a real sense, one continuous cost optimization: the gap between kilobytes of fixed sketch memory and tens of gigabytes of naive per-item counters, from section 6, is the whole reason this approach exists. Beyond the sketch itself, keeping merge intervals and cache refresh intervals no tighter than the product actually needs avoids unnecessary background compute that would not meaningfully improve what users see.

---

## 26. Edge Cases

- Two items sit with nearly identical estimated counts right at the boundary of the top K, which can cause the exact K-th position to flicker between them across successive reads.
- A rare hash collision inflates an infrequent item's estimate enough to falsely place it in the top K, mitigated by the sketch's depth, more independent hash rows make this progressively less likely.
- An item is genuinely popular right at the edge of an aging-out time bucket, requiring the bucket boundaries themselves to be handled consistently so it does not abruptly vanish mid-window.
- Two completely different, unrelated items happen to collide across every single hash row at once, an extremely unlikely event that a correctly sized sketch makes vanishingly rare rather than impossible to reason about.

---

## 27. Production Considerations

Sketch width and depth should be tuned against real, measured traffic and an explicit target error rate before launch, rather than picked arbitrarily, since undersizing either dimension directly shows up as visibly wrong trending results. Rolling out a change to bucket duration or window length needs to run alongside the previous configuration briefly, comparing outputs, since a subtle bug here would silently produce a plausible-looking but wrong trending list rather than an obvious error.

---

## 28. Future Improvements

A natural refinement is using the sketch purely to narrow down a short list of likely candidates, then running an exact count against just that short list from the underlying event log, eliminating the sketch's approximation error specifically for the final, displayed top K while still getting all of its memory benefits for the much larger long tail of items that never come close to the top. Smoothly decaying weights, where more recent events count progressively more rather than a hard bucket cutoff, would make the trending signal feel less abrupt at window boundaries.

---

## 29. Follow-Up Questions

- How would you eliminate the sketch's approximation error specifically for the final displayed top K, without giving up its memory benefits for the rest of the stream?
- How would you choose sketch width and depth given a specific target error rate and expected traffic volume?
- How would this design change if trending needed to be personalized per user rather than global across the whole platform?

---

## 30. Final Architecture Diagram

![The complete system: partitioned event ingestion feeds independent partial sketches that merge into time buckets, combine into a rolling window, feed a top-K heap, and are served through a cache, all watched by monitoring](../images/design-top-k/1785208133102-571049699.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable Count-Min Sketch implementation, exactly as you would actually copy, compile and run it, alongside the top-K heap that consumes its estimates, demonstrating a stream of items correctly converging on the genuinely most frequent ones.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        CountMinSketch sketch = new CountMinSketch(200, 5, 42L); // small demo sketch, fixed seed for reproducibility
        TopKTracker tracker = new TopKTracker(sketch, 3);           // track the top 3 items

        // A stream with clearly different true frequencies: apple most common, then
        // banana, then cherry, with a handful of rare, low-frequency filler items.
        Map<String, Integer> trueFrequencies = new LinkedHashMap<>();
        trueFrequencies.put("apple", 50);
        trueFrequencies.put("banana", 30);
        trueFrequencies.put("cherry", 20);
        trueFrequencies.put("date", 5);
        trueFrequencies.put("elderberry", 3);
        trueFrequencies.put("fig", 2);
        trueFrequencies.put("grape", 1);

        for (Map.Entry<String, Integer> entry : trueFrequencies.entrySet()) {
            for (int i = 0; i < entry.getValue(); i++) {
                tracker.onItemOccurred(entry.getKey()); // feed this item's occurrences into the tracker
            }
        }

        System.out.println("Current top 3 estimated items:");
        List<TopKTracker.ItemEstimate> topK = tracker.currentTopK();
        topK.sort((a, b) -> Long.compare(b.estimatedCount, a.estimatedCount)); // print highest first
        for (TopKTracker.ItemEstimate item : topK) {
            System.out.println("  " + item.item + " -> estimated " + item.estimatedCount);
        }

        System.out.println("True frequencies for comparison:");
        for (String item : Arrays.asList("apple", "banana", "cherry", "date")) {
            long estimate = sketch.estimate(item);
            int trueCount = trueFrequencies.get(item);
            System.out.println("  " + item + ": true=" + trueCount + " estimate=" + estimate + " (estimate never undercounts: " + (estimate >= trueCount) + ")");
        }

        Set<String> topKNames = new HashSet<>();
        for (TopKTracker.ItemEstimate item : topK) topKNames.add(item.item);
        System.out.println("Top 3 correctly contains apple, banana, and cherry: " + (topKNames.contains("apple") && topKNames.contains("banana") && topKNames.contains("cherry")));
    }
}

// A fixed-size, mergeable structure that estimates item frequencies
// using bounded memory regardless of how many distinct items appear.
class CountMinSketch {
    private final int width;         // number of columns per row
    private final int depth;            // number of independent hash rows
    private final long[][] table;          // the fixed-size counter grid itself
    private final int[] seeds;                // one hash seed per row

    public CountMinSketch(int width, int depth, long seed) {
        this.width = width;                        // store width
        this.depth = depth;                           // store depth
        this.table = new long[depth][width];             // allocate the counter grid, all zeros
        this.seeds = new int[depth];                        // allocate one seed per row
        Random random = new Random(seed);                     // fixed seed, so results are reproducible every run
        for (int i = 0; i < depth; i++) seeds[i] = random.nextInt(); // one independent seed per row
    }

    // Increments one cell per row for this item, in constant time
    // regardless of how many distinct items the sketch has ever seen.
    public void add(String item) {
        for (int row = 0; row < depth; row++) {
            int column = hash(item, row); // which cell this row maps this item to
            table[row][column]++;            // bump that cell
        }
    }

    // Returns the minimum value across every cell this item hashed to,
    // the tightest safe upper bound on its true count, since a collision
    // can only ever inflate a cell, never deflate one.
    public long estimate(String item) {
        long minimum = Long.MAX_VALUE;              // smallest cell value seen so far
        for (int row = 0; row < depth; row++) {
            int column = hash(item, row);              // which cell this row maps this item to
            minimum = Math.min(minimum, table[row][column]); // keep the smallest across every row
        }
        return minimum; // the tightest safe estimate
    }

    // Merges another sketch of identical dimensions into this one by
    // summing corresponding cells, which is exactly what lets independent
    // ingestion workers each maintain their own partial sketch.
    public void mergeFrom(CountMinSketch other) {
        for (int row = 0; row < depth; row++) {
            for (int column = 0; column < width; column++) {
                table[row][column] += other.table[row][column]; // add the other sketch's cell into this one
            }
        }
    }

    private int hash(String item, int row) {
        int hashCode = (item.hashCode() ^ seeds[row]); // combine the item's hash with this row's own seed
        return Math.floorMod(hashCode, width);            // map into a valid column index
    }
}

// Tracks the current best candidates for a top K list, backed by a
// Count-Min Sketch's estimates rather than exact per-item counters.
class TopKTracker {
    private final CountMinSketch sketch;                      // the shared frequency estimator
    private final int k;                                          // how many top items to track
    private final PriorityQueue<ItemEstimate> minHeap;               // the current best candidates, smallest on top
    private final Set<String> trackedItems = new HashSet<>();          // which items are currently in the heap

    public TopKTracker(CountMinSketch sketch, int k) {
        this.sketch = sketch; // store the shared sketch
        this.k = k;              // store how many top items to keep
        this.minHeap = new PriorityQueue<>(Comparator.comparingLong(e -> e.estimatedCount)); // ordered smallest-first
    }

    // Called whenever an item occurs, re-evaluating whether it now
    // belongs among the current top K candidates.
    public void onItemOccurred(String item) {
        sketch.add(item);                              // record this occurrence in the shared sketch
        long currentEstimate = sketch.estimate(item);      // this item's updated estimate
        if (trackedItems.contains(item)) {
            refreshHeap(); // this item's position in the heap may have changed
            return;
        }
        if (minHeap.size() < k) {                                          // still room in the top K
            minHeap.add(new ItemEstimate(item, currentEstimate));              // add it directly
            trackedItems.add(item);
        } else if (currentEstimate > minHeap.peek().estimatedCount) {          // beats the current weakest entry
            ItemEstimate evicted = minHeap.poll();                                // remove the weakest
            trackedItems.remove(evicted.item);
            minHeap.add(new ItemEstimate(item, currentEstimate));                    // add the new, stronger item
            trackedItems.add(item);
        }
    }

    private void refreshHeap() {
        List<ItemEstimate> refreshed = new ArrayList<>();                         // rebuilt entries with fresh estimates
        for (ItemEstimate entry : minHeap) {
            refreshed.add(new ItemEstimate(entry.item, sketch.estimate(entry.item))); // re-read this item's current estimate
        }
        minHeap.clear();           // drop the stale heap
        minHeap.addAll(refreshed); // rebuild it with fresh values
    }

    public List<ItemEstimate> currentTopK() {
        return new ArrayList<>(minHeap); // a snapshot of the current top K candidates
    }

    static class ItemEstimate {
        String item;               // the item itself
        long estimatedCount;          // its current estimated frequency

        ItemEstimate(String item, long estimatedCount) {
            this.item = item;                     // store the item
            this.estimatedCount = estimatedCount;    // store its estimate
        }
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <climits>
#include <functional>
#include <iostream>
#include <map>
#include <random>
#include <set>
#include <string>
#include <vector>

// A fixed-size, mergeable structure that estimates item frequencies
// using bounded memory regardless of how many distinct items appear.
class CountMinSketch {
public:
    CountMinSketch(int width, int depth, long seed)
        : width_(width), depth_(depth), table_(depth, std::vector<long>(width, 0)) {
        std::mt19937 rng(static_cast<unsigned>(seed));   // fixed seed, so results are reproducible every run
        std::uniform_int_distribution<int> dist(0, INT_MAX);
        for (int i = 0; i < depth; i++) seeds_.push_back(dist(rng));   // one hash seed per row
    }

    // Increments one cell per row for this item, in constant time
    // regardless of how many distinct items the sketch has ever seen.
    void add(const std::string& item) {
        for (int row = 0; row < depth_; row++) {
            int column = hash(item, row);   // which cell this row maps this item to
            table_[row][column]++;             // bump that cell
        }
    }

    // Returns the minimum value across every cell this item hashed to,
    // the tightest safe upper bound on its true count, since a collision
    // can only ever inflate a cell, never deflate one.
    long estimate(const std::string& item) const {
        long minimum = LONG_MAX;                 // smallest cell value seen so far
        for (int row = 0; row < depth_; row++) {
            int column = hash(item, row);           // which cell this row maps this item to
            minimum = std::min(minimum, table_[row][column]);   // keep the smallest across every row
        }
        return minimum;   // the tightest safe estimate
    }

private:
    int hash(const std::string& item, int row) const {
        size_t h = std::hash<std::string>{}(item) ^ static_cast<size_t>(seeds_[row]);   // combine the item's hash with this row's own seed
        int column = static_cast<int>(h % static_cast<size_t>(width_));
        return column;   // map into a valid column index
    }

    int width_;   // number of columns per row
    int depth_;      // number of independent hash rows
    std::vector<std::vector<long>> table_;   // the fixed-size counter grid itself
    std::vector<int> seeds_;                    // one hash seed per row
};

struct ItemEstimate {
    std::string item;         // the item itself
    long estimatedCount;         // its current estimated frequency
};

// Tracks the current best candidates for a top K list, backed by a
// Count-Min Sketch's estimates rather than exact per-item counters.
class TopKTracker {
public:
    TopKTracker(CountMinSketch* sketch, int k) : sketch_(sketch), k_(k) {}

    // Called whenever an item occurs, re-evaluating whether it now
    // belongs among the current top K candidates.
    void onItemOccurred(const std::string& item) {
        sketch_->add(item);                              // record this occurrence in the shared sketch
        long currentEstimate = sketch_->estimate(item);      // this item's updated estimate
        if (trackedItems_.count(item)) {
            refreshHeap();   // this item's position in the heap may have changed
            return;
        }
        if (static_cast<int>(heap_.size()) < k_) {                                       // still room in the top K
            heap_.push_back({ item, currentEstimate });
            trackedItems_.insert(item);
        } else {
            auto weakest = std::min_element(heap_.begin(), heap_.end(),
                                             [](auto& a, auto& b) { return a.estimatedCount < b.estimatedCount; });
            if (currentEstimate > weakest->estimatedCount) {   // beats the current weakest entry
                trackedItems_.erase(weakest->item);
                *weakest = { item, currentEstimate };
                trackedItems_.insert(item);
            }
        }
    }

    void refreshHeap() {
        for (auto& e : heap_) e.estimatedCount = sketch_->estimate(e.item);   // re-read every item's current estimate
    }

    std::vector<ItemEstimate> currentTopK() const { return heap_; }   // a snapshot of the current top K candidates

private:
    CountMinSketch* sketch_;   // the shared frequency estimator
    int k_;                       // how many top items to track
    std::vector<ItemEstimate> heap_;
    std::set<std::string> trackedItems_;   // which items are currently in the heap
};

int main() {
    std::cout << std::boolalpha;
    CountMinSketch sketch(200, 5, 42L);   // small demo sketch, fixed seed for reproducibility
    TopKTracker tracker(&sketch, 3);           // track the top 3 items

    // A stream with clearly different true frequencies: apple most common, then
    // banana, then cherry, with a handful of rare, low-frequency filler items.
    std::vector<std::pair<std::string, int>> trueFrequencies = {
        { "apple", 50 }, { "banana", 30 }, { "cherry", 20 }, { "date", 5 }, { "elderberry", 3 }, { "fig", 2 }, { "grape", 1 },
    };

    for (auto& [word, count] : trueFrequencies) {
        for (int i = 0; i < count; i++) {
            tracker.onItemOccurred(word);   // feed this item's occurrences into the tracker
        }
    }

    std::cout << "Current top 3 estimated items:\n";
    auto topK = tracker.currentTopK();
    std::sort(topK.begin(), topK.end(), [](auto& a, auto& b) { return a.estimatedCount > b.estimatedCount; });   // print highest first
    for (auto& item : topK) std::cout << "  " << item.item << " -> estimated " << item.estimatedCount << "\n";

    std::cout << "True frequencies for comparison:\n";
    std::map<std::string, int> freqMap(trueFrequencies.begin(), trueFrequencies.end());
    for (auto& word : { "apple", "banana", "cherry", "date" }) {
        long estimate = sketch.estimate(word);
        int trueCount = freqMap[word];
        std::cout << "  " << word << ": true=" << trueCount << " estimate=" << estimate
                  << " (estimate never undercounts: " << (estimate >= trueCount) << ")\n";
    }

    std::set<std::string> topKNames;
    for (auto& item : topK) topKNames.insert(item.item);
    bool containsAll = topKNames.count("apple") && topKNames.count("banana") && topKNames.count("cherry");
    std::cout << "Top 3 correctly contains apple, banana, and cherry: " << containsAll << "\n";
    return 0;
}

```

**python**

```python
import heapq
import random
from typing import Dict, List, Set


# A fixed-size, mergeable structure that estimates item frequencies
# using bounded memory regardless of how many distinct items appear.
class CountMinSketch:
    def __init__(self, width: int, depth: int, seed: int):
        self._width = width                        # number of columns per row
        self._depth = depth                            # number of independent hash rows
        self._table = [[0] * width for _ in range(depth)]   # the fixed-size counter grid itself
        rng = random.Random(seed)                            # fixed seed, so results are reproducible every run
        self._seeds = [rng.getrandbits(31) for _ in range(depth)]   # one hash seed per row

    # Increments one cell per row for this item, in constant time
    # regardless of how many distinct items the sketch has ever seen.
    def add(self, item: str) -> None:
        for row in range(self._depth):
            column = self._hash(item, row)   # which cell this row maps this item to
            self._table[row][column] += 1        # bump that cell

    # Returns the minimum value across every cell this item hashed to,
    # the tightest safe upper bound on its true count, since a collision
    # can only ever inflate a cell, never deflate one.
    def estimate(self, item: str) -> int:
        minimum = None                              # smallest cell value seen so far
        for row in range(self._depth):
            column = self._hash(item, row)             # which cell this row maps this item to
            value = self._table[row][column]
            minimum = value if minimum is None else min(minimum, value)   # keep the smallest across every row
        return minimum   # the tightest safe estimate

    # Merges another sketch of identical dimensions into this one by
    # summing corresponding cells, which is exactly what lets independent
    # ingestion workers each maintain their own partial sketch.
    def merge_from(self, other: "CountMinSketch") -> None:
        for row in range(self._depth):
            for column in range(self._width):
                self._table[row][column] += other._table[row][column]

    def _hash(self, item: str, row: int) -> int:
        hash_code = hash(item) ^ self._seeds[row]   # combine the item's hash with this row's own seed
        return hash_code % self._width                 # map into a valid column index


# Tracks the current best candidates for a top K list, backed by a
# Count-Min Sketch's estimates rather than exact per-item counters.
class TopKTracker:
    def __init__(self, sketch: CountMinSketch, k: int):
        self._sketch = sketch                   # the shared frequency estimator
        self._k = k                                # how many top items to track
        self._min_heap: List[List[int]] = []          # [estimatedCount, item] pairs, smallest on top
        self._tracked_items: Set[str] = set()            # which items are currently in the heap

    # Called whenever an item occurs, re-evaluating whether it now
    # belongs among the current top K candidates.
    def on_item_occurred(self, item: str) -> None:
        self._sketch.add(item)                       # record this occurrence in the shared sketch
        current_estimate = self._sketch.estimate(item)   # this item's updated estimate
        if item in self._tracked_items:
            self._refresh_heap()   # this item's position in the heap may have changed
            return
        if len(self._min_heap) < self._k:                                     # still room in the top K
            heapq.heappush(self._min_heap, [current_estimate, item])             # add it directly
            self._tracked_items.add(item)
        elif current_estimate > self._min_heap[0][0]:                          # beats the current weakest entry
            evicted = heapq.heapreplace(self._min_heap, [current_estimate, item])   # remove weakest, add new
            self._tracked_items.discard(evicted[1])
            self._tracked_items.add(item)

    def _refresh_heap(self) -> None:
        refreshed = [[self._sketch.estimate(item), item] for _, item in self._min_heap]   # re-read every item's current estimate
        heapq.heapify(refreshed)
        self._min_heap = refreshed   # rebuild it with fresh values

    def current_top_k(self) -> List["ItemEstimate"]:
        return [ItemEstimate(item, count) for count, item in self._min_heap]   # a snapshot of the current top K candidates


class ItemEstimate:
    def __init__(self, item: str, estimated_count: int):
        self.item = item                       # the item itself
        self.estimated_count = estimated_count     # its current estimated frequency


if __name__ == "__main__":
    sketch = CountMinSketch(200, 5, 42)   # small demo sketch, fixed seed for reproducibility
    tracker = TopKTracker(sketch, 3)          # track the top 3 items

    # A stream with clearly different true frequencies: apple most common, then
    # banana, then cherry, with a handful of rare, low-frequency filler items.
    true_frequencies = {
        "apple": 50,
        "banana": 30,
        "cherry": 20,
        "date": 5,
        "elderberry": 3,
        "fig": 2,
        "grape": 1,
    }

    for word, count in true_frequencies.items():
        for _ in range(count):
            tracker.on_item_occurred(word)   # feed this item's occurrences into the tracker

    print("Current top 3 estimated items:")
    top_k = sorted(tracker.current_top_k(), key=lambda e: e.estimated_count, reverse=True)   # print highest first
    for item in top_k:
        print(f"  {item.item} -> estimated {item.estimated_count}")

    print("True frequencies for comparison:")
    for word in ["apple", "banana", "cherry", "date"]:
        estimate = sketch.estimate(word)
        true_count = true_frequencies[word]
        never_undercounts = str(estimate >= true_count).lower()
        print(f"  {word}: true={true_count} estimate={estimate} (estimate never undercounts: {never_undercounts})")

    top_k_names = {item.item for item in top_k}
    contains_all = "apple" in top_k_names and "banana" in top_k_names and "cherry" in top_k_names
    print(f"Top 3 correctly contains apple, banana, and cherry: {str(contains_all).lower()}")

```

```java
import java.util.*;

// A fixed-size, mergeable structure that estimates item frequencies
// using bounded memory regardless of how many distinct items appear.
class CountMinSketch {
    private final int width;         // number of columns per row
    private final int depth;            // number of independent hash rows
    private final long[][] table;          // the fixed-size counter grid itself
    private final int[] seeds;                // one hash seed per row

    public CountMinSketch(int width, int depth, long seed) {
        this.width = width;                        // store width
        this.depth = depth;                           // store depth
        this.table = new long[depth][width];             // allocate the counter grid, all zeros
        this.seeds = new int[depth];                        // allocate one seed per row
        Random random = new Random(seed);                     // fixed seed, so results are reproducible every run
        for (int i = 0; i < depth; i++) seeds[i] = random.nextInt(); // one independent seed per row
    }

    // Increments one cell per row for this item, in constant time
    // regardless of how many distinct items the sketch has ever seen.
    public void add(String item) {
        for (int row = 0; row < depth; row++) {
            int column = hash(item, row); // which cell this row maps this item to
            table[row][column]++;            // bump that cell
        }
    }

    // Returns the minimum value across every cell this item hashed to,
    // the tightest safe upper bound on its true count, since a collision
    // can only ever inflate a cell, never deflate one.
    public long estimate(String item) {
        long minimum = Long.MAX_VALUE;              // smallest cell value seen so far
        for (int row = 0; row < depth; row++) {
            int column = hash(item, row);              // which cell this row maps this item to
            minimum = Math.min(minimum, table[row][column]); // keep the smallest across every row
        }
        return minimum; // the tightest safe estimate
    }

    // Merges another sketch of identical dimensions into this one by
    // summing corresponding cells, which is exactly what lets independent
    // ingestion workers each maintain their own partial sketch.
    public void mergeFrom(CountMinSketch other) {
        for (int row = 0; row < depth; row++) {
            for (int column = 0; column < width; column++) {
                table[row][column] += other.table[row][column]; // add the other sketch's cell into this one
            }
        }
    }

    private int hash(String item, int row) {
        int hashCode = (item.hashCode() ^ seeds[row]); // combine the item's hash with this row's own seed
        return Math.floorMod(hashCode, width);            // map into a valid column index
    }
}

// Tracks the current best candidates for a top K list, backed by a
// Count-Min Sketch's estimates rather than exact per-item counters.
class TopKTracker {
    private final CountMinSketch sketch;                      // the shared frequency estimator
    private final int k;                                          // how many top items to track
    private final PriorityQueue<ItemEstimate> minHeap;               // the current best candidates, smallest on top
    private final Set<String> trackedItems = new HashSet<>();          // which items are currently in the heap

    public TopKTracker(CountMinSketch sketch, int k) {
        this.sketch = sketch; // store the shared sketch
        this.k = k;              // store how many top items to keep
        this.minHeap = new PriorityQueue<>(Comparator.comparingLong(e -> e.estimatedCount)); // ordered smallest-first
    }

    // Called whenever an item occurs, re-evaluating whether it now
    // belongs among the current top K candidates.
    public void onItemOccurred(String item) {
        sketch.add(item);                              // record this occurrence in the shared sketch
        long currentEstimate = sketch.estimate(item);      // this item's updated estimate
        if (trackedItems.contains(item)) {
            refreshHeap(); // this item's position in the heap may have changed
            return;
        }
        if (minHeap.size() < k) {                                          // still room in the top K
            minHeap.add(new ItemEstimate(item, currentEstimate));              // add it directly
            trackedItems.add(item);
        } else if (currentEstimate > minHeap.peek().estimatedCount) {          // beats the current weakest entry
            ItemEstimate evicted = minHeap.poll();                                // remove the weakest
            trackedItems.remove(evicted.item);
            minHeap.add(new ItemEstimate(item, currentEstimate));                    // add the new, stronger item
            trackedItems.add(item);
        }
    }

    private void refreshHeap() {
        List<ItemEstimate> refreshed = new ArrayList<>();                         // rebuilt entries with fresh estimates
        for (ItemEstimate entry : minHeap) {
            refreshed.add(new ItemEstimate(entry.item, sketch.estimate(entry.item))); // re-read this item's current estimate
        }
        minHeap.clear();           // drop the stale heap
        minHeap.addAll(refreshed); // rebuild it with fresh values
    }

    public List<ItemEstimate> currentTopK() {
        return new ArrayList<>(minHeap); // a snapshot of the current top K candidates
    }

    static class ItemEstimate {
        String item;               // the item itself
        long estimatedCount;          // its current estimated frequency

        ItemEstimate(String item, long estimatedCount) {
            this.item = item;                     // store the item
            this.estimatedCount = estimatedCount;    // store its estimate
        }
    }
}

public class Main {
    public static void main(String[] args) {
        CountMinSketch sketch = new CountMinSketch(200, 5, 42L); // small demo sketch, fixed seed for reproducibility
        TopKTracker tracker = new TopKTracker(sketch, 3);           // track the top 3 items

        // A stream with clearly different true frequencies: apple most common, then
        // banana, then cherry, with a handful of rare, low-frequency filler items.
        Map<String, Integer> trueFrequencies = new LinkedHashMap<>();
        trueFrequencies.put("apple", 50);
        trueFrequencies.put("banana", 30);
        trueFrequencies.put("cherry", 20);
        trueFrequencies.put("date", 5);
        trueFrequencies.put("elderberry", 3);
        trueFrequencies.put("fig", 2);
        trueFrequencies.put("grape", 1);

        for (Map.Entry<String, Integer> entry : trueFrequencies.entrySet()) {
            for (int i = 0; i < entry.getValue(); i++) {
                tracker.onItemOccurred(entry.getKey()); // feed this item's occurrences into the tracker
            }
        }

        System.out.println("Current top 3 estimated items:");
        List<TopKTracker.ItemEstimate> topK = tracker.currentTopK();
        topK.sort((a, b) -> Long.compare(b.estimatedCount, a.estimatedCount)); // print highest first
        for (TopKTracker.ItemEstimate item : topK) {
            System.out.println("  " + item.item + " -> estimated " + item.estimatedCount);
        }

        System.out.println("True frequencies for comparison:");
        for (String item : Arrays.asList("apple", "banana", "cherry", "date")) {
            long estimate = sketch.estimate(item);
            int trueCount = trueFrequencies.get(item);
            System.out.println("  " + item + ": true=" + trueCount + " estimate=" + estimate + " (estimate never undercounts: " + (estimate >= trueCount) + ")");
        }

        Set<String> topKNames = new HashSet<>();
        for (TopKTracker.ItemEstimate item : topK) topKNames.add(item.item);
        System.out.println("Top 3 correctly contains apple, banana, and cherry: " + (topKNames.contains("apple") && topKNames.contains("banana") && topKNames.contains("cherry")));
    }
}
```

---

## Deliverables Recap

- Architecture: partitioned ingestion into independent, mergeable partial sketches, combined into time-bucketed windows, feeding a small top-K heap served through a cache.
- Capacity: a million events per second platform-wide, hundreds of millions of distinct items ever seen, a fourteen-thousand-counter sketch against a naive tens-of-gigabytes-per-bucket alternative.
- The core data structure: a Count-Min Sketch, worked through with a real, hand-verified estimate example and a genuine, mergeable implementation.
- Database: deliberately minimal, since avoiding a per-item durable row is the entire point of this design, with only periodic top-K snapshots ever persisted.
- End-to-end workflows: event ingestion and a top-K query, both traced as sequence diagrams.
- Trade-offs: exact per-item counting versus a Count-Min Sketch versus stream sampling, compared directly on memory, accuracy, and where each breaks down.
- Consistency: a precise, one-directional guarantee, an estimate never undercounts and overcounts only by a bounded amount, a sharper claim than the general eventual consistency used elsewhere in this project.
