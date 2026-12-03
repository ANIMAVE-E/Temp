# LFU Cache

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: hash-table, linked-list, data-structure-design · Category: Hash Tables

> Brute force to optimized: scanning for the eviction candidate versus frequency buckets ordered by recency.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/lfu-cache  
Code editor: https://algorithmxlr8.io/solve-dsa/lfu-cache

## 1. Problem Statement

Design a Least Frequently Used (LFU) cache with a fixed capacity, supporting get(key) and put(key, value) in O(1) time. When the cache is full and a new key needs to be inserted, evict the key with the smallest use frequency; if multiple keys share that smallest frequency, evict whichever of them was used least recently.

![](../images/lfu-cache/1784886632160-769869666.png)

*Keys are grouped by frequency, and each frequency group keeps its own recency order for tie-breaking*

| Aspect | Detail |
|---|---|
| Input | A capacity, then a sequence of get(key) and put(key, value) calls |
| Output | get returns the value for a key or -1 if absent; put inserts or updates, evicting when full |
| Goal | Implement get and put in true O(1) time, including any needed eviction |
| Constraints | 0 <= capacity, 0 <= key, value <= 100000, at most 200000 calls to get and put combined |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Eviction needs both the lowest frequency and, among ties, the least recent | Two-level ordering: bucket by frequency first, then order by recency within each bucket |
| Every operation, including eviction, must be O(1) | The same doubly-linked-bucket idea as All O`one Data Structure, but with a recency-ordered structure inside each bucket instead of a plain set |
| Frequency only ever changes by exactly +1 per access | A running minFreq pointer, reset to 1 on every new insertion, moved up only when its bucket empties |

---

## 3. Understand the Problem

Design a Least Frequently Used (LFU) cache with a fixed capacity, supporting get(key) and put(key, value) in O(1) time. When the cache is full and a new key needs to be inserted, evict the key with the smallest use frequency; if multiple keys share that smallest frequency, evict whichever of them was used least recently.

> **Analogy: A Small Fridge That Keeps the Most Popular Snacks**
> 
> Like a small dorm fridge with limited shelf space, where whenever a new snack needs to go in and there is no room left, whichever snack has been grabbed the fewest times gets thrown out first, and if there is a tie in popularity, the one that has been sitting untouched the longest goes.

![](../images/lfu-cache/1784728975046-881796611.png)

*Track how often and how recently each key is used, evicting the least frequently (then least recently) used*

---

## 4. Understand with Examples

### Example: capacity 2, put(1,1), put(2,2), get(1), put(3,3)

| Operation | Result | Why |
|---|---|---|
| put(1, 1) | cache: {1:1}, frequency of 1 is now 1 | A brand new key always starts at frequency 1, its very first use |
| put(2, 2) | cache: {1:1, 2:2}, both at frequency 1 | Key 2 is also brand new, joining key 1 in the frequency-1 group |
| get(1) | returns 1, frequency of 1 becomes 2 | Reading key 1 counts as a use, bumping its frequency from 1 to 2 and moving it out of the frequency-1 group |
| put(3, 3) | cache is full, key 2 has the lowest frequency (1), so it is evicted; cache becomes {1:1, 3:3} | With key 1 now at frequency 2, key 2 is the sole occupant of the frequency-1 group, the current minimum, making it the eviction target |

### Example: continuing, get(2), get(3), put(4,4)

| Operation | Result | Why |
|---|---|---|
| get(2) | -1, since key 2 was already evicted | Key 2 no longer exists in the cache, so it cannot be found |
| get(3) | 3, frequency of 3 becomes 2 | Reading key 3 counts as a use, raising its frequency from 1 to 2 |
| put(4, 4) | cache is full again, keys 1 and 3 are tied at frequency 2, but 1 was used less recently, so 1 is evicted | Both remaining keys share the same frequency, so the tie is broken by recency, and key 1's most recent use happened before key 3's just-performed get |

### Edge case: capacity 0

With a capacity of 0, the cache can never hold any key at all, so every put call is effectively ignored and every get call returns **-1**.

---

## 5. How Should We Think?

Before designing anything, notice this problem asks for the same kind of thing All O`one Data Structure needed, instant access to an extreme by a changing count, but now with an extra twist: ties at that extreme must be broken by recency, not left arbitrary.

> 💡 **Building the Intuition**
> 
> Observation 1: The eviction rule has two levels: first find the smallest frequency currently present, then, among keys at that frequency, find the least recently used one; both parts must be answered in O(1).  
>   
> Observation 2: Just like All O`one Data Structure, grouping keys by their current frequency into separate buckets, with a running minFreq pointer, answers the first part directly: the minFreq bucket always holds exactly the lowest-frequency keys.  
>   
> Observation 3: Within a single frequency bucket, "least recently used" is exactly what an insertion-ordered structure, such as an ordered dictionary, a linked hash set, or a doubly linked list, naturally tracks: the oldest entry sits at one end, ready to be evicted, and any key can be moved to the "most recent" end in O(1) when it is used again.  
>   
> Observation 4: Since a get or a successful put always increases a key's frequency by exactly 1, the key simply moves from its current frequency bucket to the next one up, always landing as the most recently used entry there, since it was just used; if its old bucket was the minFreq bucket and is now empty, minFreq moves up by exactly 1.  
>   
> Whenever an eviction or extraction rule has two levels, a primary changing quantity to bucket by, and a secondary tie-break to order within each bucket, combine a bucket-by-primary-key structure with a recency-ordered structure inside each bucket.

This is the direct extension of All O`one Data Structure: swap that problem's plain set of keys per bucket for an insertion-ordered set per bucket, and the exact same bucket-and-pointer machinery now also handles the recency tie-break for free.

---

## 6. Brute Force Solution

Store every key alongside its value, its usage frequency, and the last time it was used. On eviction, scan the entire cache to find the key with the lowest frequency, breaking ties by the oldest last-used time.

### Step by step algorithm

- Keep a hash map from key to (value, frequency, last used time).
- get and put update the frequency and last used time directly for O(1) access.
- On eviction, scan every entry in the cache to find the one with the lowest frequency, breaking ties by the least recently used time.

**python**

```python
class LFUCache:
    def __init__(self, capacity):
        self.capacity = capacity
        self.cache = {}                                          # key to [value, frequency, last_used_time]
        self.clock = 0

    def _touch(self, key):
        self.clock += 1
        self.cache[key][1] += 1
        self.cache[key][2] = self.clock

    def get(self, key):
        if key not in self.cache:
            return -1
        self._touch(key)
        return self.cache[key][0]

    def put(self, key, value):
        if self.capacity == 0:
            return
        if key in self.cache:
            self.cache[key][0] = value
            self._touch(key)
            return
        if len(self.cache) >= self.capacity:
            evict_key = min(self.cache, key=lambda k: (self.cache[k][1], self.cache[k][2]))  # scans everything
            del self.cache[evict_key]
        self.clock += 1
        self.cache[key] = [value, 1, self.clock]


if __name__ == "__main__":
    cache = LFUCache(2)
    cache.put(1, 1)
    cache.put(2, 2)
    print(cache.get(1))
    cache.put(3, 3)
    print(cache.get(2))
    print(cache.get(3))
    cache.put(4, 4)
```

**java**

```java
import java.util.*;

public class Main {
    class LFUCache {
        int capacity;
        int clock = 0;
        Map<Integer, int[]> cache = new HashMap<>();                       // key to [value, frequency, lastUsedTime]

        public LFUCache(int capacity) {
            this.capacity = capacity;
        }

        void touch(int key) {
            clock++;
            cache.get(key)[1]++;
            cache.get(key)[2] = clock;
        }

        public int get(int key) {
            if (!cache.containsKey(key)) return -1;
            touch(key);
            return cache.get(key)[0];
        }

        public void put(int key, int value) {
            if (capacity == 0) return;
            if (cache.containsKey(key)) {
                cache.get(key)[0] = value;
                touch(key);
                return;
            }
            if (cache.size() >= capacity) {
                int evictKey = -1, bestFreq = Integer.MAX_VALUE, bestTime = Integer.MAX_VALUE;
                for (Map.Entry<Integer, int[]> entry : cache.entrySet()) {         // scans everything
                    int[] v = entry.getValue();
                    if (v[1] < bestFreq || (v[1] == bestFreq && v[2] < bestTime)) {
                        bestFreq = v[1]; bestTime = v[2]; evictKey = entry.getKey();
                    }
                }
                cache.remove(evictKey);
            }
            clock++;
            cache.put(key, new int[]{value, 1, clock});
        }
    }

    public static void main(String[] args) {
        LFUCache cache = new LFUCache(2);
        cache.put(1, 1);
        cache.put(2, 2);
        System.out.println(cache.get(1));
        cache.put(3, 3);
        System.out.println(cache.get(2));
        System.out.println(cache.get(3));
        cache.put(4, 4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class LFUCache {
public:
    int capacity, clock = 0;
    unordered_map<int, array<int, 3>> cache;                              // key to {value, frequency, lastUsedTime}

    LFUCache(int capacity) : capacity(capacity) {}

    void touchKey(int key) {
        clock++;
        cache[key][1]++;
        cache[key][2] = clock;
    }

    int get(int key) {
        if (!cache.count(key)) return -1;
        touchKey(key);
        return cache[key][0];
    }

    void put(int key, int value) {
        if (capacity == 0) return;
        if (cache.count(key)) {
            cache[key][0] = value;
            touchKey(key);
            return;
        }
        if ((int)cache.size() >= capacity) {
            int evictKey = -1, bestFreq = INT_MAX, bestTime = INT_MAX;
            for (auto& entry : cache) {                                          // scans everything
                if (entry.second[1] < bestFreq || (entry.second[1] == bestFreq && entry.second[2] < bestTime)) {
                    bestFreq = entry.second[1]; bestTime = entry.second[2]; evictKey = entry.first;
                }
            }
            cache.erase(evictKey);
        }
        clock++;
        cache[key] = {value, 1, clock};
    }
};

int main() {
    LFUCache cache(2);
    cache.put(1, 1);
    cache.put(2, 2);
    cout << cache.get(1) << endl;
    cache.put(3, 3);
    cout << cache.get(2) << endl;
    cout << cache.get(3) << endl;
    cache.put(4, 4);
    return 0;
}
```

### Why the code is written this way

- Each cache entry stores value, frequency, and a last-used timestamp together, since eviction needs all three pieces of information simultaneously to make its two-level decision.
- _touch centralizes the "this key was just used" logic, bumping frequency and stamping the current clock value, so both get and a put on an existing key share the exact same update behavior.
- Eviction compares by frequency first and last-used time second in one combined key, naturally implementing "smallest frequency first, ties broken by the oldest timestamp" in a single expression.

---

## 7. Analyze the Brute Force

get and put correctly maintain frequency and recency, and eviction correctly identifies the least frequently, then least recently, used key.

> **Time and Space Complexity**
> 
> **Time:** O(1) for get and put in the common case, but O(capacity) whenever eviction is needed, due to the full scan.  
> **Space:** O(capacity), for the cache entries.

**Limitation:** the problem requires every operation, including eviction, to run in true O(1), which a full scan can never provide.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's eviction cost comes entirely from re-deriving, by scanning everything, information that barely changes between operations: only one key's frequency and timestamp actually shift on any given call, yet the scan re-examines every key's frequency and timestamp regardless. The fix mirrors All O`one Data Structure directly: instead of storing frequency as just a number to be compared against every other number, use it as a bucket label, grouping keys that currently share a frequency together. The remaining piece unique to this problem is that a bucket itself needs internal order, since a tie in frequency must still be resolved by recency, so each bucket becomes a small recency-ordered structure, evict from one end, promote to the other, instead of a plain unordered set. With buckets tracked by a hash map and a running minFreq pointer, both frequency comparison and recency tie-breaking collapse to O(1) structural operations, no scanning required for either.

Group keys by their current frequency, using a hash map from frequency to an ordered structure, such as an insertion ordered set or list, of keys currently at that exact frequency, ordered from least to most recently used within the group. Maintain a running minFreq pointer tracking the smallest frequency currently present. On get or put for an existing key, remove it from its current frequency group, increment its frequency, and re-insert it as the most recently used entry of its new frequency group, updating minFreq if its old group becomes empty. On put for a brand new key, evict the least recently used key from the minFreq group if the cache is full, then insert the new key at frequency 1 and reset minFreq to 1.

---

## 9. Optimized Solution

A hash map of frequency to an insertion ordered group of keys, plus a running minFreq pointer, giving O(1) get, put, and eviction.

### Dry run for capacity 2: put(1,1), put(2,2), get(1), put(3,3)

- put(1, 1): cache empty, insert key 1 at frequency 1. minFreq becomes 1, since this is the only key present and every key starts fresh at frequency 1.
- put(2, 2): insert key 2 at frequency 1, alongside key 1, with key 2 recorded as the more recently added of the two within that same frequency-1 group.
- get(1): key 1 moves from the frequency-1 group to the frequency-2 group, since reading it counts as a use; the frequency-1 group still has key 2 left in it, so minFreq correctly stays at 1.
- put(3, 3): cache is full (2 keys), so evict the least recently used key from the minFreq (1) group, which is key 2, the older of the two entries ever placed there; insert key 3 at frequency 1, and minFreq resets to 1 since a fresh key always starts the minimum over again.

![](../images/lfu-cache/1784728976991-808242233.png)

*Optimized: keys grouped by frequency, ordered by recency within each group, with a running minFreq pointer*

**python**

```python
from collections import OrderedDict, defaultdict

class LFUCache:
    def __init__(self, capacity):
        self.capacity = capacity
        self.min_freq = 0
        self.key_value = {}
        self.key_freq = {}
        self.freq_keys = defaultdict(OrderedDict)                # frequency to an ordered set of keys, oldest first

    def _touch(self, key):
        freq = self.key_freq[key]
        del self.freq_keys[freq][key]                                # remove from its current frequency group
        if not self.freq_keys[freq] and freq == self.min_freq:
            self.min_freq += 1                                          # that group is now empty
        self.key_freq[key] = freq + 1
        self.freq_keys[freq + 1][key] = None                           # re-insert as most recent in the next group

    def get(self, key):
        if key not in self.key_value:
            return -1
        self._touch(key)
        return self.key_value[key]

    def put(self, key, value):
        if self.capacity == 0:
            return
        if key in self.key_value:
            self.key_value[key] = value
            self._touch(key)
            return
        if len(self.key_value) >= self.capacity:
            oldest_key, _ = self.freq_keys[self.min_freq].popitem(last=False)  # evict least recently used at minFreq
            del self.key_value[oldest_key]
            del self.key_freq[oldest_key]
        self.key_value[key] = value
        self.key_freq[key] = 1
        self.freq_keys[1][key] = None
        self.min_freq = 1


if __name__ == "__main__":
    cache = LFUCache(2)
    cache.put(1, 1)
    cache.put(2, 2)
    print(cache.get(1))
    cache.put(3, 3)
    print(cache.get(2))
    print(cache.get(3))
    cache.put(4, 4)
```

**java**

```java
import java.util.*;

public class Main {
    class LFUCache {
        int capacity, minFreq = 0;
        Map<Integer, Integer> keyValue = new HashMap<>();
        Map<Integer, Integer> keyFreq = new HashMap<>();
        Map<Integer, LinkedHashSet<Integer>> freqKeys = new HashMap<>();     // frequency to ordered keys, oldest first

        public LFUCache(int capacity) {
            this.capacity = capacity;
        }

        void touch(int key) {
            int freq = keyFreq.get(key);
            freqKeys.get(freq).remove(key);                                    // remove from its current frequency group
            if (freqKeys.get(freq).isEmpty() && freq == minFreq) minFreq++;       // that group is now empty
            keyFreq.put(key, freq + 1);
            freqKeys.computeIfAbsent(freq + 1, k -> new LinkedHashSet<>()).add(key); // re-insert into the next group
        }

        public int get(int key) {
            if (!keyValue.containsKey(key)) return -1;
            touch(key);
            return keyValue.get(key);
        }

        public void put(int key, int value) {
            if (capacity == 0) return;
            if (keyValue.containsKey(key)) {
                keyValue.put(key, value);
                touch(key);
                return;
            }
            if (keyValue.size() >= capacity) {
                int oldestKey = freqKeys.get(minFreq).iterator().next();            // least recently used at minFreq
                freqKeys.get(minFreq).remove(oldestKey);
                keyValue.remove(oldestKey);
                keyFreq.remove(oldestKey);
            }
            keyValue.put(key, value);
            keyFreq.put(key, 1);
            freqKeys.computeIfAbsent(1, k -> new LinkedHashSet<>()).add(key);
            minFreq = 1;
        }
    }

    public static void main(String[] args) {
        LFUCache cache = new LFUCache(2);
        cache.put(1, 1);
        cache.put(2, 2);
        System.out.println(cache.get(1));
        cache.put(3, 3);
        System.out.println(cache.get(2));
        System.out.println(cache.get(3));
        cache.put(4, 4);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class LFUCache {
public:
    int capacity, minFreq = 0;
    unordered_map<int, int> keyValue, keyFreq;
    unordered_map<int, list<int>> freqKeys;                              // frequency to keys, oldest at the front
    unordered_map<int, list<int>::iterator> keyIter;                       // key to its position within its group

    LFUCache(int capacity) : capacity(capacity) {}

    void touchKey(int key) {
        int freq = keyFreq[key];
        freqKeys[freq].erase(keyIter[key]);                                    // remove from its current frequency group
        if (freqKeys[freq].empty() && freq == minFreq) minFreq++;                // that group is now empty
        keyFreq[key] = freq + 1;
        freqKeys[freq + 1].push_back(key);                                        // re-insert into the next group
        keyIter[key] = prev(freqKeys[freq + 1].end());
    }

    int get(int key) {
        if (!keyValue.count(key)) return -1;
        touchKey(key);
        return keyValue[key];
    }

    void put(int key, int value) {
        if (capacity == 0) return;
        if (keyValue.count(key)) {
            keyValue[key] = value;
            touchKey(key);
            return;
        }
        if ((int)keyValue.size() >= capacity) {
            int oldestKey = freqKeys[minFreq].front();                               // least recently used at minFreq
            freqKeys[minFreq].pop_front();
            keyValue.erase(oldestKey);
            keyFreq.erase(oldestKey);
            keyIter.erase(oldestKey);
        }
        keyValue[key] = value;
        keyFreq[key] = 1;
        freqKeys[1].push_back(key);
        keyIter[key] = prev(freqKeys[1].end());
        minFreq = 1;
    }
};

int main() {
    LFUCache cache(2);
    cache.put(1, 1);
    cache.put(2, 2);
    cout << cache.get(1) << endl;
    cache.put(3, 3);
    cout << cache.get(2) << endl;
    cout << cache.get(3) << endl;
    cache.put(4, 4);
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) for every get and put operation, including eviction.  
> **Space:** O(capacity), for the value, frequency, and grouped key structures.

### Why This Works

Grouping keys by frequency into buckets, combined with a minFreq pointer that only ever changes by exactly 1, up when its bucket empties, reset to 1 whenever a brand-new key is inserted, guarantees the minFreq bucket always holds exactly the currently lowest-frequency keys, with no comparison needed at read time. Within that bucket, keeping keys in insertion order, and always moving a key to the "most recent" end whenever it is used again, guarantees the oldest remaining entry is always the correct least-recently-used one to evict, resolving the tie-break exactly as required.

| Structure | What it guarantees in O(1) |
|---|---|
| The bucket at minFreq | The exact set of keys currently at the lowest frequency, ready for eviction from its oldest end |
| An insertion-ordered structure per bucket | Correct least-recently-used tie-breaking within any single frequency level |

### Code walkthrough

- Touching a key removes it from its current frequency's ordered group before incrementing its frequency, since a key's position must be fully cleared from the old bucket before it can correctly land in the new one.
- The minFreq bump only happens when the just-vacated bucket was both the current minFreq bucket and now empty, since a key leaving a non-minimum bucket never affects where the true minimum currently sits.
- Re-inserting a touched key always places it as the most recent entry of its new, frequency plus 1, group, correctly reflecting that it was just used, ahead of any key that has been sitting at that frequency longer.
- put on a brand new key always resets minFreq to exactly 1, since a freshly inserted key starts at frequency 1, which by definition can never be beaten by anything already in the cache.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (full scan to find eviction candidate) | O(1) for get/put, O(capacity) for eviction | O(capacity) | Correct, but the required full scan for eviction violates the problem's strict O(1)-per-operation requirement |
| Optimized (frequency buckets, recency-ordered within each) | O(1) for every operation | O(capacity) | Both the frequency comparison and the recency tie-break are answered structurally, with no scanning |

---

## 11. Key Takeaways

LFU Cache is a direct, specialized application of the same "bucket by a changing property, ordered by recency within each bucket" pattern used in All O`one Data Structure and Maximum Frequency Stack, here applied to frequency buckets that additionally need internal recency ordering for correct tie breaking.

### Common mistakes

- Forgetting to reset minFreq to 1 every time a brand new key is inserted, since a fresh key always starts at frequency 1, which is always the new minimum.
- Only incrementing minFreq without checking whether the group that just lost its key is actually empty, which can incorrectly skip over frequency groups that still have other members.
- Using a plain, unordered set per frequency bucket instead of an insertion-ordered structure, which would lose the ability to correctly identify the least recently used key within a tied frequency group.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Capacity 0 | put should do nothing at all, and get should always return -1, since the cache can never hold any key |
| Updating an existing key's value via put | Must also count as a use and move that key up in frequency, not just overwrite its value silently, since put on an existing key is itself an access |

### Interview tips

- Explicitly connect this problem to the simpler LRU Cache first, frequency ignored, only recency matters, then explain that LFU adds one more dimension, frequency, requiring a hash map of ordered structures instead of just one.

> **If The Interviewer Says This, Think This**
> 
> "Design a cache with an eviction rule that has a primary and a secondary tie-break criterion" points toward bucketing by the primary criterion, here frequency, and using a recency-ordered structure within each bucket for the secondary criterion, here LRU.

### Interview Follow-up Questions

- How does this compare to a plain LRU Cache? LRU Cache is a strict simplification of this exact structure: it only needs one recency-ordered structure overall, since frequency is ignored entirely, whereas LFU needs one such structure per frequency bucket, plus the minFreq pointer to know which bucket to evict from.
- What if ties needed to be broken by most recently used instead of least? Simply evict from the opposite end of each frequency bucket's ordered structure, promoting to the same end used for insertion either way.
- How would you handle a very large key space where most frequency buckets are usually empty? Only create a bucket's ordered structure lazily, the first time a key actually reaches that frequency, and delete it immediately once it becomes empty, exactly as the optimized solution already does, to avoid wasting memory on frequencies nothing currently occupies.

### Pattern Connections

- Direct specialization of All O`one Data Structure's frequency-bucket-linked-list pattern, adding a recency-ordered structure inside each bucket for the secondary tie-break.
- Directly builds on the classic LRU Cache design, a hash map plus doubly linked list for O(1) recency tracking, reusing that exact recency mechanism once per frequency bucket instead of once globally.
- Same "primary bucket, secondary order within bucket" two-level structuring seen whenever an eviction or ranking rule has more than one criterion to satisfy in order.

> **Complexity Summary**
> 
> Brute force: O(1) for get and put in the common case, O(capacity) for eviction, O(capacity) space.  
> Optimized (frequency buckets with recency ordering): O(1) for every operation, O(capacity) space.

---

## 12. Final Summary

- **Pattern:** Frequency-bucketed hash map, each bucket an insertion-ordered structure for recency-based tie-breaking, plus a running minFreq pointer
- **Core Idea:** Bucket keys by frequency for O(1) lowest-frequency access, and keep each bucket internally ordered by recency so the correct least-recently-used tie-break is also O(1)
- **Time:** O(1) for get and put, including eviction
- **Space:** O(capacity)
- **Most Important Observation:** A two-level eviction rule, a primary criterion then a secondary tie-break, is solved by bucketing on the primary criterion and ordering within each bucket by the secondary one
- **Interview Difficulty:** Hard
- **One-line memory trick:** Bucket by frequency, LRU-order inside each bucket, minFreq resets to 1 on every fresh key

---

# Practice in the code editor

## Problem

Design and implement a data structure for a Least Frequently Used (LFU) cache.

Implement the LFUCache class:
- LFUCache(int capacity) Initializes the object with the capacity of the data structure.
- int get(int key) Gets the value of the key if the key exists in the cache. Otherwise, returns -1.
- void put(int key, int value) Updates the value of the key if present, or inserts the key if not already present. When the cache reaches its capacity, it should invalidate and remove the least frequently used key before inserting a new item. For this problem, when there is a tie (two or more keys with the same frequency), the least recently used key is invalidated.

To determine the least frequently used key, a use counter is maintained for each key in the cache. The key with the smallest use counter is the least frequently used key.

When a key is first inserted into the cache, its use counter is set to 1 (due to the put operation). The use counter for a key in the cache is incremented when either a get or put operation is called on it. A get on a missing key changes nothing. Updating an existing key with put never evicts anything.

The functions get and put must each run in O(1) average time complexity.

Input format: The first line contains two integers capacity and q, where q is the number of operations. Each of the next q lines is one operation on a cache created with the given capacity, executed in order: either "put key value" or "get key".

Output format: For every get operation, print the value it returns on its own line, in order. put operations print nothing.

## Examples

**Example 1**

```
Input:  capacity = 2, operations = [put(1,1), put(2,2), get(1), put(3,3), get(2), get(3), put(4,4), get(1), get(3), get(4)]
Output: [1,-1,3,-1,3,4]
```

put(1,1) and put(2,2) fill the cache, both with count 1. get(1) returns 1 and key 1 now has count 2. put(3,3): the cache is full and key 2 has the smallest count, so key 2 is removed. get(2) returns -1. get(3) returns 3 and key 3 now has count 2. put(4,4): keys 1 and 3 both have count 2, and key 1 was used less recently, so key 1 is removed. get(1) returns -1, get(3) returns 3 and get(4) returns 4.

## Constraints

- `1 <= capacity <= 10^4`
- `0 <= key <= 10^5`
- `0 <= value <= 10^9`
- `At most 2 * 10^5 calls will be made to get and put`

## Hints

<details><summary>Hint 1</summary>

Track two things per key: its current use-frequency, and, among keys sharing a frequency, how recently it was used, to correctly break ties.

</details>

<details><summary>Hint 2</summary>

A hash map from key to (value, frequency) handles the basic storage, but efficiently finding 'the least frequent, and among those, least recent' key needs more structure than a single map.

</details>

<details><summary>Hint 3</summary>

A common approach groups keys by frequency, each frequency's group ordered by recency (for example, using an ordered structure per frequency bucket); the globally least-frequently-used key is always in the lowest non-empty frequency bucket, and within it, the least recently used entry.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int capacity, q;
    cin >> capacity >> q;

    // Write your solution here.
    // Build an LFU cache of the given capacity, then read q operations, each
    // "put key value" or "get key". For every "get", print the result (-1 if
    // absent) on its own line. On a full cache, put evicts the least
    // frequently used key, breaking ties by least recently used.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int capacity = sc.nextInt();
        int q = sc.nextInt();

        // Write your solution here.
        // Build an LFU cache of the given capacity, then read q operations, each
        // "put key value" or "get key". For every "get", print the result (-1 if
        // absent) on its own line. On a full cache, put evicts the least
        // frequently used key, breaking ties by least recently used.
    }
}

```

**python**

```python
def main():
    capacity, q = map(int, input().split())

    # Write your solution here.
    # Build an LFU cache of the given capacity, then read q operations, each
    # "put key value" or "get key". For every "get", print the result (-1 if
    # absent) on its own line. On a full cache, put evicts the least
    # frequently used key, breaking ties by least recently used.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [capacity, q] = data[0].split(/\s+/).map(Number);

// Write your solution here.
// Build an LFU cache of the given capacity, then read q operations, each
// "put key value" or "get key". For every "get", print the result (-1 if
// absent) on its own line. On a full cache, put evicts the least
// frequently used key, breaking ties by least recently used.

```

## Sample test cases

**Test 1**

Input:

```
2 10
put 1 1
put 2 2
get 1
put 3 3
get 2
get 3
put 4 4
get 1
get 3
get 4
```

Expected output:

```
1
-1
3
-1
3
4
```

