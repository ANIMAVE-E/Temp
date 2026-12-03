# Bloom Filters

*Master High Level Design › Indexing and Storage Engines*

Source: https://algorithmxlr8.io/hld/bloom-filters

Imagine you need to check whether a specific email address has already signed up for your service, out of half a billion existing accounts, and you need the answer in microseconds, using as little memory as possible. Storing all half a billion emails and checking each one is exactly the kind of expensive lookup a real system cannot afford to do on every single request. A **Bloom filter** answers a narrower, cheaper question instead: "is this item definitely not in the set, or might it be", using a tiny, fixed amount of memory regardless of how large the underlying set actually is.

![A Bloom filter never quite says yes, it says maybe, but it can say no with complete certainty](../images/bloom-filters/1785283187431-758010987.png)

---

## 1. What a Bloom Filter Is

A Bloom filter is a **probabilistic data structure** for testing set membership. Ask it whether an item exists, and it gives you one of two answers: **definitely not**, or **possibly, go check the real source to be sure**. That second answer is the entire trade-off of using one at all, a Bloom filter trades perfect accuracy for extraordinary space efficiency.

This might sound like a strange trade to make, why use a data structure that cannot give you a definite yes, but the "definitely not" answer alone turns out to be enormously valuable in practice, precisely because it lets a system skip an expensive lookup entirely, the moment it can be sure that lookup would come back empty.

It helps to hold onto a simple mental picture: a Bloom filter is like a bouncer with a bad memory for faces but a perfect memory for who has definitely never shown up at all. They cannot always tell you for certain someone was here before, but if their notes say a name was never written down, you can trust that completely.

The name itself comes from Burton Howard Bloom, who described the structure back in 1970, decades before the scale problems it solves so well today, billions of items spread across distributed systems, were anywhere near as common a concern as they are now.

---

## 2. Why Not Just Use a Hash Set

![A real hash set has to store every actual item, growing without bound; a Bloom filter stores none of them, staying a fixed, tiny size](../images/bloom-filters/1785396521725-255254359.png)

A regular hash set answers the same membership question perfectly, with no false answers at all, but it has to actually store every item to do so, memory usage grows directly with the size of the set. For half a billion email addresses, that is a genuinely large amount of memory, especially if this check needs to happen on every single app server, not just one central place.

A Bloom filter sidesteps this entirely by never storing the actual items at all, just a compact, fixed-size summary of what has been inserted. The size of that summary is chosen upfront and barely grows even as the number of inserted items climbs into the billions, at the cost of that summary occasionally giving a wrong "maybe" answer.

This difference becomes dramatic at real scale. A hash set holding half a billion email addresses, at roughly 30 to 50 bytes each once accounting for string overhead and data structure bookkeeping, needs many gigabytes of memory. A Bloom filter tuned for the same half a billion items and a reasonable false-positive rate can often fit in a few hundred megabytes, an order of magnitude difference that matters enormously when that structure needs to be replicated across many servers.

There is a deeper structural reason for this gap too, a hash set has to store enough information to reconstruct the original item on lookup, or at least distinguish it from every other possible item perfectly. A Bloom filter gives up that reconstruction ability entirely, and that giving up is precisely what its memory savings come from.

---

## 3. How It Works: A Bit Array and Multiple Hash Functions

![Inserting an item runs it through several different hash functions, and sets the corresponding bit for each result](../images/bloom-filters/1785283191404-784231741.png)

Underneath, a Bloom filter is simply a bit array, a long sequence of bits, all starting at 0, plus a handful of independent hash functions. To insert an item, run it through each hash function, and for each result, set the corresponding position in the bit array to 1.

**python**

```python
def insert(item):
    for seed in range(NUM_HASHES):
        index = hash(item, seed) % ARRAY_SIZE
        bit_array[index] = 1
```

---

### 3.1 Checking membership

![Checking an item runs it through the same hash functions, and looks up whether every resulting bit is already set](../images/bloom-filters/1785396521725-369386064.png)

To check whether an item might be present, run it through the exact same hash functions, and check whether every single one of the resulting bit positions is already set to 1. If even one of them is still 0, the item is guaranteed to have never been inserted, since inserting it would have set that bit. If all of them happen to be 1, the item might have been inserted, or those bits might simply have been set by the combination of other, different items.

**python**

```python
def might_contain(item):
    for seed in range(NUM_HASHES):
        index = hash(item, seed) % ARRAY_SIZE
        if bit_array[index] == 0:
            return False  # definitely not present
    return True  # possibly present
```

Using multiple independent hash functions, rather than just one, is what actually gives a Bloom filter its practical accuracy. A single hash function would mean any two different items that happen to collide on that one hash share their entire fate, one false positive causes another instantly. Spreading the check across several independent hash functions means all of them would have to coincidentally agree for a false positive to occur, which is a much rarer event.

It is worth noting the hash functions used here do not need any cryptographic properties at all, unlike a hash function used for security purposes, a Bloom filter simply needs functions that distribute their outputs roughly uniformly across the bit array, which makes them cheap and fast to compute, an important property given how many times they get called on a busy system.

In practice, a single good general-purpose hash function is often used with different seed values to simulate several independent hash functions cheaply, rather than implementing entirely separate hash algorithms, a common and well-tested engineering shortcut that keeps the implementation simple without sacrificing the statistical independence the structure relies on.

---

## 4. False Positives Are Possible, False Negatives Are Not

![An item that was never inserted can still have all its bits set to 1 purely by coincidence, from other items sharing those same positions](../images/bloom-filters/1785283194910-613115731.png)

This is the one asymmetry that defines a Bloom filter entirely: it can tell you an item is present when it actually is not (a **false positive**), but it can never tell you an item is absent when it actually was inserted (no false negatives, ever). Once a bit is set to 1 by any item, it stays 1 for the lifetime of the filter, and any other item that happens to hash to the exact same set of positions will also read back as "possibly present", even though it was never actually inserted.

This one-directional guarantee is exactly what makes a Bloom filter safe to use as a fast pre-check in front of something authoritative: a "maybe" always triggers the expensive, real check just to be sure, while a "definitely not" can be trusted completely and skip that expensive check entirely.

---

### 4.1 Why this asymmetry is actually useful, not just a limitation

It would be easy to read this as pure downside, an imperfect answer instead of a perfect one. But notice what this specific imperfection allows: because a negative answer is completely trustworthy, a Bloom filter can be used anywhere a full, expensive check would otherwise run on every single request, letting the expensive check skip entirely for the majority of cases where the answer really is no.

Compare this to the opposite asymmetry, a structure that occasionally produced false negatives instead, that would be far more dangerous to use as a pre-check, since it could tell you an item is absent when it genuinely is not, causing a real, present item to be silently skipped entirely. The direction of the error a Bloom filter makes is not an accident, it is specifically the safer direction to be wrong in.

---

## 5. Choosing the Size and Number of Hash Functions

![A smaller bit array fills up with 1s faster, producing more false positives; a larger one keeps the false-positive rate lower](../images/bloom-filters/1785396521726-115256549.png)

The false-positive rate is a direct, tunable consequence of two choices made upfront: the size of the bit array relative to the number of items expected to be inserted, and the number of independent hash functions used. A larger array relative to the item count keeps more bits at 0, naturally producing fewer accidental collisions.

| Choice | Effect |
|---|---|
| Larger bit array | Lower false-positive rate, more memory used |
| More hash functions | Lower false-positive rate up to a point, then it gets worse again as bits fill up faster |
| More items inserted than planned for | Rising false-positive rate over time as the array saturates |

In practice, teams pick a target false-positive rate (1 percent is common) and an expected number of items, and a standard formula derives the array size and hash function count needed to hit that target, rather than guessing at either number directly.

---

### 5.1 The formula behind the sizing

![A standard formula derives the array size and hash count directly from how many items you expect and what false-positive rate you can tolerate](../images/bloom-filters/1785283199752-477291007.png)

The standard formulas are `m = -(n * ln(p)) / (ln(2)^2)` for the bit array size, and `k = (m/n) * ln(2)` for the number of hash functions, where n is the expected number of items and p is the target false-positive rate. In practice, most Bloom filter libraries accept n and p directly as inputs and compute m and k internally, so this math rarely needs to be done by hand, but knowing it exists, and that it is a well-studied, standard derivation, is worth being able to reference.

- A 1% target false-positive rate is a common, reasonable default for most general-purpose uses.
- Systems where the cost of a false positive is very high (triggering an expensive fallback) often tune toward a lower rate, accepting more memory use in exchange.
- Systems that only care about a rough, cheap pre-filter can tolerate a higher rate to save memory, since the fallback check is what actually guarantees correctness either way.

It is worth sanity-checking these numbers with a concrete example rather than trusting the formula blindly, for one million expected items and a 1 percent target false-positive rate, the formula works out to roughly 9.6 bits per item, well under 1.2 megabytes total, a useful reference point for judging whether a proposed filter size is in a reasonable ballpark.

---

## 6. Why You Cannot Remove an Item

![Clearing a bit to "remove" one item can silently break every other item that happens to share that same bit position](../images/bloom-filters/1785283201384-799467024.png)

A standard Bloom filter supports insertion and lookup, but not deletion. Simply flipping a bit back to 0 to "remove" an item is dangerous, since that same bit might also be one of the positions used by a completely different item that is still supposed to be present, silently turning a true positive into a false negative for that other item, the one guarantee a Bloom filter is never supposed to break.

---

### 6.1 Counting Bloom Filters

When deletion genuinely needs to be supported, a **counting Bloom filter** replaces each single bit with a small counter instead, incrementing on insert and decrementing on delete, only treating a position as "empty" once its counter actually reaches zero. This adds real memory overhead (a few bits per position instead of one), a direct trade of space for the ability to delete safely.

![A cuckoo filter is a newer alternative purpose-built to support deletion cleanly, without the extra memory overhead a counting Bloom filter needs](../images/bloom-filters/1785396521726-554031826.png)

A newer alternative worth knowing by name is the **cuckoo filter**, which supports deletion natively through a different underlying structure (based on cuckoo hashing rather than a plain bit array), often with better space efficiency than a counting Bloom filter for the same target false-positive rate. It is increasingly used in newer systems specifically because deletion support was a real, recurring pain point with the classic Bloom filter design.

This limitation is worth weighing early, during initial design, rather than discovering it only once a real product requirement for deletion shows up, retrofitting a counting or cuckoo variant onto a system already built around a plain Bloom filter is a meaningfully bigger change than choosing the right variant from the very start.

---

### 6.2 A practical workaround without a new data structure

When deletion is rare and a counting or cuckoo filter feels like overkill, some systems simply rebuild the entire Bloom filter from scratch periodically, from whatever the current true set of items actually is. This is a blunt, but simple and often perfectly adequate, way to handle deletions without adopting a more complex structure.

---

## 7. Real-World Uses

- **Databases and storage engines:** checking whether a key might exist in a specific data file before paying for a real disk read, covered in more depth below.
- **Web crawlers:** quickly checking whether a URL has already been visited, without storing every single visited URL in full.
- **CDN and cache layers:** checking whether a piece of content might already be cached somewhere before making a network call to find out for certain.
- **Password breach checks:** services that let you check if a password appears in a known breach list, without transmitting or storing the actual password.

Across every one of these uses, the underlying pattern is identical, an expensive, authoritative check exists somewhere (a database, a network call, a full URL history), and the Bloom filter sits in front of it purely to absorb the volume of checks that would otherwise be wasted on items that were never going to be found anyway.

Distributed databases also use Bloom filters between nodes themselves, to cheaply check whether a remote node might hold a piece of data worth requesting over the network, before actually paying for that network round trip, extending the same disk-read-avoidance idea from a single machine to an entire cluster.

---

### 7.1 What happens when the filter fills up beyond its planned capacity

![A scalable Bloom filter adds a fresh layer once the current one starts producing too many false positives, rather than degrading silently forever](../images/bloom-filters/1785396521726-115658707.png)

For workloads where the total number of items is not known upfront, a **scalable Bloom filter** starts with one filter sized for an initial estimate, and adds an additional filter layer once the false-positive rate of the current layer degrades past an acceptable threshold, checking a lookup against every layer added so far. This avoids the alternative of either wildly over-provisioning the initial size just in case, or accepting a silently rising false-positive rate as the true item count grows past what was planned for.

This layered approach mirrors a pattern seen elsewhere in distributed systems design, rather than trying to perfectly predict capacity upfront, the structure is built to degrade gracefully and then extend itself once a threshold is crossed, similar in spirit to how auto-scaling adds capacity to a service under real load rather than requiring it to be perfectly sized on day one.

---

## 8. Bloom Filters Inside LSM Trees

![Before reading from disk, an LSM tree checks a Bloom filter for each data file, skipping the ones that definitely do not contain the key](../images/bloom-filters/1785283207027-248160759.png)

This is, in practice, one of the most important real-world uses of a Bloom filter, and it is covered in full under LSM Trees elsewhere in this section. An LSM tree storage engine can end up with many separate data files (SSTables) on disk, and looking up a single key naively could mean checking every one of them. Keeping a small Bloom filter for each file lets the engine skip the disk read entirely for any file the filter confidently says does not contain the key, only paying the real disk cost for files that might actually have it.

This single optimization is a large part of why LSM tree based databases remain fast for reads despite having to potentially check many separate files for a single key, without Bloom filters guarding each one, every read could mean many wasted disk seeks for files that never had the key in the first place.

Each SSTable in an LSM tree typically carries its own dedicated Bloom filter, sized for the number of keys that specific file holds, rather than one shared filter for the entire dataset, since files are created and eventually discarded through compaction independently of each other.

Keeping these per-file filters resident in memory, rather than on disk alongside the actual data, is what makes the whole optimization worthwhile, checking a small in-memory filter is orders of magnitude faster than the disk seek it exists specifically to avoid.

---

## 9. Common Mistakes

- Sizing the filter for the wrong number of expected items, letting the false-positive rate silently climb as real usage exceeds the original estimate.
- Trying to delete from a standard Bloom filter directly, corrupting the guarantees for unrelated items sharing the same bit positions.
- Treating a "maybe present" answer as a definite yes, skipping the authoritative check it was only ever meant to guard, not replace.
- Forgetting that a Bloom filter needs to be rebuilt, not incrementally patched, if the underlying dataset changes so much that resizing becomes necessary.

A subtler mistake worth naming: assuming a Bloom filter is inherently thread-safe just because setting a single bit seems like a simple operation. Concurrent inserts from multiple threads without proper synchronization can still race and lose an update, depending on the exact underlying implementation, this is worth verifying rather than assuming for any library actually used in production.

Another common mistake is choosing a Bloom filter for a use case where deletions are actually frequent and central to the workload, rather than rare, in that situation the overhead of a counting variant, or a different structure entirely, is usually worth it from the start rather than retrofitting it later.

It is also worth double checking the false-positive rate empirically once real data is loaded, rather than trusting the theoretical formula blindly, real-world key distributions occasionally interact with a specific hash function in unexpected ways that a clean mathematical model does not fully capture.

---

## 10. HLD Interview: How to Talk About This

A strong answer leads with the specific guarantee, no false negatives, possible false positives, since that asymmetry is the entire reason this structure is useful and safe to deploy as a pre-check. Being able to name a concrete real-world use, especially the LSM tree read-path optimization, shows the concept is understood as a practical tool, not just an abstract probability exercise.

> A Bloom filter never lies about what is missing, it only occasionally exaggerates about what might be there.

It is also worth being ready to sketch the bit array and hash function mechanism on a whiteboard if asked, being able to actually walk through an insert and a lookup step by step, rather than only describing the high-level behavior, tends to separate a candidate who has internalized the structure from one who has only memorized its name and purpose.

A natural follow-up question to expect is how you would decide the right false-positive rate for a specific system, a good answer ties the decision back to the actual cost of a false positive downstream, a false positive that only triggers a slightly wasted cache check is cheap to tolerate, while one that triggers an expensive cross-region network call deserves a much lower target rate.

---

## Key Takeaways

- A Bloom filter answers "definitely not present" or "possibly present", using a fixed, tiny amount of memory regardless of set size.
- It works via a bit array and multiple hash functions, setting bits on insert and checking them on lookup.
- False positives are possible; false negatives are not, that one-directional guarantee is what makes it safe to use as a cheap pre-check.
- The false-positive rate is tunable through the array size and number of hash functions, chosen based on the expected number of items.
- Standard Bloom filters cannot support deletion safely; counting Bloom filters trade extra memory for that capability.
- One of the most important real-world uses is inside LSM tree storage engines, skipping unnecessary disk reads for keys that are not present in a given file.

This structure connects most directly to LSM Trees in this section, but the underlying trade, a small amount of inaccuracy in exchange for a large amount of space efficiency, shows up as a recurring theme across many probabilistic data structures used throughout large-scale systems, well beyond just membership testing.

Treat this structure as a small, reusable tool worth reaching for any time a system needs to cheaply rule out the vast majority of negative answers before paying for something expensive, rather than a niche trick specific to any single technology or use case.
