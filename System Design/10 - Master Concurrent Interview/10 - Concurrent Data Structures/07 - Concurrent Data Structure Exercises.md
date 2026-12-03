# Concurrent Data Structure Exercises

*Master Concurrent Interview › Concurrent Data Structures*

Source: https://algorithmxlr8.io/concurrency/concurrent-data-structure-exercises

*A structural engineer inspecting a new building does not need an entirely new set of principles for every unfamiliar shape they encounter. They ask whether load bears locally or spreads globally and choose their reinforcement approach accordingly. This final topic in the concurrent data structures section hands you new structures and asks you to apply that exact same access pattern reasoning built across this entire section.*

---

## 1. The Core Question Behind Every Structure In This Section

Every design in this section ultimately reduced to one question. Does an operation on this structure touch a small local neighborhood of it favoring fine grained locking or an atomic map based approach or does it potentially scatter across the entire structure favoring a single coarse lock instead.

![A new structure being evaluated for whether its access pattern is naturally local which favors fine grained locking or a concurrent map or scattered which favors a single coarse lock as the pragmatic choice](../images/concurrent-data-structure-exercises/1788729535739-703232326.png)

---

## 2. Exercise One A Thread Safe Sorted Linked List

A sorted linked list where insertion requires finding the correct position has a genuinely local access pattern similar to the trie covered in the previous topic since finding the insertion point only requires walking forward from wherever the search currently is rather than touching the entire list.

![Each node in a sorted linked list holding its own independent lock. This lets a thread walking toward its insertion point only ever hold locks on the small local neighborhood of nodes it actually needs to touch](../images/concurrent-data-structure-exercises/1788729536675-449420411.png)

**java**

```java
class LockCouplingList<T extends Comparable<T>> {
    Node<T> head;

    void insert(T value) {
        Node<T> prev = head;
        prev.lock.lock();
        Node<T> curr = prev.next;
        curr.lock.lock();
        while (curr.value.compareTo(value) < 0) {
            prev.lock.unlock();
            prev = curr;
            curr = curr.next;
            curr.lock.lock();
        }
        Node<T> newNode = new Node<>(value, curr);
        prev.next = newNode;
        curr.lock.unlock();
        prev.lock.unlock();
    }
}
```

*Lock coupling also called hand over hand locking holding only two adjacent node locks at any given moment while walking forward. This gives this structure the same local access benefit the trie enjoyed*

---

## 3. Exercise Two A Thread Safe LRU Cache

An LRU cache combines a hash map for fast lookup with a doubly linked list tracking recency order. Every single access even a read needs to move that accessed entry to the front of the recency list. This means even reads mutate shared state and genuinely need real synchronization rather than a lock free read path.

The correct approach here is a single lock guarding both the map and the linked list together since the two structures must stay consistent with each other on every single operation. Splitting them into separately locked pieces would risk the map and the list disagreeing about an entry's actual position.

---

## 4. Exercise Three A Concurrent Union Find Structure

A union find structure used for tracking connected components has a moderately scattered access pattern since path compression during a find operation can touch a long chain of ancestor nodes. This makes it closer to the classic heap's access pattern than the trie's and generally favors a single coarse lock unless very carefully redesigned around lock free path compression.

---

## 5. Exercise Four A Read Heavy Concurrent Set

A set that is read far more often than it is written such as a set of feature flags checked on every request is a strong candidate for the copy on write technique covered in the pub sub system design earlier in this section. It trades write cost for essentially free concurrent reads.

---

## 6. A General Process For Applying This Section's Techniques

- Determine whether the structure's typical operation touches a small local neighborhood or potentially scatters widely
- For a local access pattern reach for fine grained per node locking or an underlying concurrent map
- For a scattered access pattern default to a single coarse lock unless measured throughput genuinely demands more
- Check whether an operation that looks like a pure read actually mutates shared state since that changes the analysis entirely

---

## 7. Why This Section Emphasized Judgment Over A Fixed Recipe

No single technique from this section is universally correct. The genuinely valuable skill this section built is recognizing which technique fits a given structure's actual access pattern. This is exactly what real system design interviews test far more than memorized implementations.

---

## 8. Common Mistakes When Working Through These Exercises

- Applying fine grained locking reflexively to a structure whose access pattern is actually scattered rather than local
- Treating an operation as read only without checking whether it secretly mutates shared state such as recency tracking
- Assuming every structure needs the most sophisticated lock free technique regardless of actual measured need
- Forgetting that two related structures sharing invariants such as an LRU cache's map and list often need one shared lock rather than two separate ones

---

## 9. How To Present Your Reasoning Cleanly In An Interview

1. State explicitly whether the structure's access pattern is local or scattered before proposing a locking strategy
2. Name the specific technique from this section that fits that access pattern
3. Flag any operation that looks read only but actually mutates shared state
4. Explain when related pieces of a structure need to share one lock rather than being locked independently

---

## 10. Quick Practice Questions

Try identifying the fitting technique for each of these before checking your reasoning against the exercises above.

1. A skip list used as a concurrent sorted collection. What access pattern does it have and what technique fits
2. A graph adjacency list where edges are added far more often than the graph is traversed. What technique fits
3. A fixed size ring buffer used for a metrics counter. What technique fits
4. A B tree index used heavily for both reads and writes. What access pattern does it have and what technique fits

> 💡 **Self Check**
> 
> If you can classify a brand new unfamiliar structure as locally accessed or scattered within a few seconds you have genuinely internalized this entire section.

---

## 11. Exercise Five A Concurrent Skip List In Depth

A skip list maintains multiple levels of forward pointers where the bottom level holds every node in sorted order and higher levels skip over larger groups of nodes to speed up search. Because an insertion or removal only needs to touch the specific nodes immediately before and after its target position at each level it actually visits a skip list shares the same genuinely local access pattern discussed for the trie earlier in this section.

![The bottom level of a skip list holding every node in sorted order while an insertion only touches the specific nodes immediately before and after its position rather than the entire structure](../images/concurrent-data-structure-exercises/1788758304145-22348533.png)

**java**

```java
class SkipListNode<T> {
    T value;
    AtomicReferenceArray<SkipListNode<T>> next;
}

// insertion locks only the specific predecessor nodes at each level
// being modified rather than the entire list, following the same
// lock coupling idea used for the sorted linked list exercise earlier
```

*A skip list node holding an array of next pointers per level where insertion only needs to coordinate with the specific predecessor nodes actually being modified at each level*

---

## 12. Why Skip Lists Are A Common Real World Choice

Several production systems including Redis's sorted sets and certain database storage engines use skip lists specifically because their probabilistic balancing avoids the expensive tree rotations a balanced binary search tree would need. This also makes concurrent implementations considerably simpler to reason about.

---

## 13. Exercise Six Comparing A Concurrent Hash Set To A Concurrent Tree Set

A hash based set distributes keys essentially at random across independent buckets so unrelated keys almost never interact during concurrent access. A tree based sorted set enforces a strict global order where inserting or removing a node can require rebalancing a region shared with nearby keys which makes fine grained locking considerably harder to apply safely.

![A hash based set spreading unrelated keys across independent buckets that rarely interact under concurrent access contrasted against a tree based sorted set where nearby keys can affect a shared rebalancing region](../images/concurrent-data-structure-exercises/1788758304977-577997553.png)

| Aspect | Concurrent Hash Set | Concurrent Tree Set |
|---|---|---|
| Ordering guarantee | None at all | Fully sorted |
| Typical concurrency approach | Segmented locking or lock free buckets | Skip list or careful lock coupling |
| Rebalancing concern | No ordering to maintain at all | Potentially expensive under a naive tree design |

---

## 14. Exercise Seven A Concurrent Circular Buffer

A fixed size circular buffer used for a metrics ring where old entries get silently overwritten once the buffer wraps around has an interesting property that neither the producer nor the consumer ever actually blocks the other since overwriting old data is an accepted tradeoff rather than a bug.

- A write index and a read index each advance independently using atomic increment operations
- Overwriting an unread entry is accepted behavior rather than an error condition
- No blocking queue semantics are needed since neither side ever waits for the other

---

## 15. Exercise Eight A Concurrent Graph Adjacency Structure

A graph where edges are added far more often than the graph is traversed benefits from representing each node's adjacency list as its own independently locked or lock free structure following the exact same per node locking idea covered for the trie since adding an edge only ever touches the two specific nodes it connects.

---

## 16. Exercise Nine A Concurrent B Tree Index

A B tree index used heavily for both reads and writes in a real database sits closer to the classic heap's access pattern than the trie's since a single insertion can trigger a node split that propagates upward through several levels affecting more than just a small local neighborhood.

> **Interview Tip**
> 
> Real database engines handle this exact difficulty using sophisticated latch coupling protocols specifically designed for B trees rather than a naive single lock or naive fine grained approach. This is worth mentioning if it comes up as a follow up question.

---

## 17. A Unified Mental Model For This Entire Section

Every structure covered across this section can be placed somewhere on a single spectrum running from fully local access like a trie or skip list through moderately scattered access like a union find structure to fully global access like a classic array backed heap. Locating a new unfamiliar structure on that same spectrum is the single most transferable skill this section built.

---

## 18. Final Practice Advice

1. For any new structure ask exactly which nodes or entries a typical operation actually touches
2. Compare that access footprint against the trie the skip list and the classic heap as your three reference points
3. Choose fine grained locking or a concurrent map for local access and a single coarse lock for scattered access
4. Always double check whether an operation that looks read only secretly mutates shared bookkeeping state

---

## 19. Exercise Ten A Concurrent Least Frequently Used Cache

An LFU cache tracks how often each entry is accessed rather than how recently which means every access mutates a frequency counter exactly like the LRU cache's recency list mutates on every read. The same conclusion applies here since a single lock guarding the cache map and the frequency tracking structure together is the correct approach rather than splitting them apart.

---

## 20. Exercise Eleven A Concurrent Disjoint Set With Path Splitting

An alternative to full path compression called path splitting makes each node on the search path point to its grandparent instead of the root. This touches fewer nodes per find call and can be implemented with simpler atomic pointer updates than full path compression requires.

**java**

```java
// path splitting touches only two nodes at a time rather than the whole path
while (parent[x] != x) {
    int next = parent[x];
    parent.compareAndSet(x, next, parent[next]); // point to grandparent
    x = next;
}
```

*Path splitting updating each node to point at its grandparent using a single atomic compare and swap per step rather than needing to hold the entire search path in memory at once*

---

## 21. Exercise Twelve A Concurrent Multi Level Cache Hierarchy

A system with a small fast local cache backed by a larger shared cache needs careful thought about where locking actually happens. The local cache can often be lock free per thread since it is never shared while only the shared backing cache needs the concurrent map or read write lock techniques covered earlier.

- Keep the fast local tier entirely thread local with no synchronization needed at all
- Apply the shared cache techniques only to the slower backing tier that multiple threads actually contend over
- Decide explicitly how staleness between the two tiers is tolerated or invalidated

---

## 22. Exercise Thirteen A Concurrent Sparse Matrix

A sparse matrix represented as a map of nonzero entries rather than a dense array behaves more like a hash map than like the classic heap since most updates touch only a handful of specific entries rather than scattering across the entire logical matrix.

---

## 23. A Comparison Table Revisiting Every Structure Covered In This Section

| Structure | Access Pattern | Best Fitting Technique |
|---|---|---|
| Concurrent hash map | Local per key | Segmented fine grained locking |
| Blocking queue | Local at each end | Two conditions on one lock |
| Bloom filter | Local per packed word | Atomic compare and swap per word |
| Lock free queue | Local at head and tail | Compare and swap with a helping mechanism |
| Priority queue heap | Scattered across the array | Single coarse lock |
| Trie | Local per word path | Concurrent map per node |
| Skip list | Local per level | Lock coupling per level |

---

## 24. Why This Table Is Worth Memorizing By Shape Not By Name

Rather than memorizing which specific structure uses which specific technique internalize the underlying shape each row represents. A brand new structure you have never seen before will still fall into one of these same rows once you identify its actual access pattern.

> **Interview Tip**
> 
> If you genuinely do not recognize a new structure being asked about in an interview describing its access pattern out loud and mapping it onto the closest row in a table like this one is a strong recovery strategy.

---

## 25. Closing Thoughts On Concurrent Data Structures

This section deliberately avoided treating each structure as an isolated puzzle to memorize. The recurring lesson across every exercise was that the shape of an operation's footprint on the underlying structure rather than the structure's name determines which concurrency technique actually fits.

---

## 26. One Last Note Before The Final Section

The next and final section applies these exact same access pattern instincts to algorithms rather than standalone data structures. It asks whether a computation splits into independent pieces cleanly or carries a genuine sequential dependency that limits how far it can be parallelized.

---

## 27. A Short Reflection Before Moving Forward

Every data structure in a real codebase eventually needs to survive concurrent access at some point in its life. Carrying this section's access pattern lens into that future work is far more durable than remembering any single implementation shown here verbatim.

---

## 28. Key Takeaway

1. Every structure in this section reduced to the same question of local versus scattered access pattern
2. Local access patterns favor fine grained locking or an underlying concurrent map while scattered ones favor a coarse lock
3. An operation that appears to be a read can still require real synchronization if it secretly mutates shared state
4. The next section moves into multi threaded algorithms which apply these same structural insights to parallel computation itself
