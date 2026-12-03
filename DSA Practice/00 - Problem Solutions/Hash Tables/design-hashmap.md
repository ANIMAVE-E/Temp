# Design HashMap

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: hash-table, data-structure-design · Category: Hash Tables

> Brute force to optimized: direct addressing versus a fixed bucket array with separate chaining.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-hashmap  
Code editor: https://algorithmxlr8.io/solve-dsa/design-hashmap

## 1. Problem Statement

Design a HashMap without using any built in hash table library, supporting put(key, value), get(key), and remove(key), where keys and values are non negative integers.

![](../images/design-hashmap/1784885041325-75477842.png)

*A hash function compresses keys into buckets; chaining resolves collisions within a bucket*

| Aspect | Detail |
|---|---|
| Input | A sequence of put(key, value), get(key), and remove(key) calls; keys and values are non-negative integers |
| Output | get returns the value stored for a key, or -1 if not present; put and remove modify the map's state |
| Goal | Implement all three operations without any built-in hash table library, ideally in O(1) average time each |
| Constraints | 0 <= key, value <= 1000000, at most 10000 total calls to put, get, and remove |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Must support put, get, and remove without a built-in hash map | Build the core hashing and collision-resolution mechanism manually |
| Keys can be as large as 10^6, but far fewer calls actually happen | Space should scale with keys actually stored, not the full key range: use a modest bucket array plus a hash function |
| Multiple keys can hash to the same bucket | Separate chaining: each bucket holds a small list of key-value pairs |

---

## 3. Understand the Problem

Design a HashMap without using any built in hash table library, supporting put(key, value), get(key), and remove(key), where keys and values are non negative integers.

> **Analogy: Building Your Own Filing Cabinet From Scratch**
> 
> Like building a filing system from raw drawers and folders instead of buying a pre made one, where the design choices about how to organize folders directly determine how quickly a specific file can be found later.

![](../images/design-hashmap/1784728241292-238596564.png)

*Build the core put, get, and remove operations of a hash map from more basic building blocks*

---

## 4. Understand with Examples

### Example: put(1, 1), put(2, 2), get(1)

| Operation | Result | Why |
|---|---|---|
| put(1, 1) | key 1 now maps to value 1 | A brand new key is inserted directly, with no existing entry to overwrite |
| put(2, 2) | key 2 now maps to value 2 | Another brand new, independent key-value pair is added |
| get(1) | returns 1 | Key 1's stored value is retrieved exactly as it was set |

### Example: get(3), put(2, 1), get(2)

| Operation | Result | Why |
|---|---|---|
| get(3) | key 3 was never set, returns -1 | There is no recorded entry for key 3, matching the required not-found behavior |
| put(2, 1) | overwrites key 2's value from 2 to 1 | put on an already-existing key updates its value in place rather than creating a duplicate entry |
| get(2) | returns 1 | The most recent put's value is what get now returns |

### Edge case: remove(2), then get(2)

After removing key 2, looking it up again should behave exactly as if it were never set, returning **-1**.

---

## 5. How Should We Think?

Before picking any specific data structure, notice what a hash map's three operations actually require: a way to translate an arbitrary key into a location that can be found again quickly, and a way to resolve what happens when two different keys want the same location.

> 💡 **Building the Intuition**
> 
> Observation 1: If the array were allowed to be as large as the largest possible key, each key could be its own array index directly, guaranteeing O(1) access with zero collisions, but only by paying for every possible key up front, whether or not it is ever actually used.  
>   
> Observation 2: Since only a limited number of keys are ever really inserted, most of that huge array would sit unused, so the real goal is compressing the enormous key range down into a small, fixed number of buckets.  
>   
> Observation 3: A simple modulo operation, key mod bucketCount, maps any key into one of a fixed, small number of buckets, but different keys can now land in the same bucket, a collision, purely because of coincidence in their remainders.  
>   
> Observation 4: Since collisions are rare if bucketCount is reasonably large, each bucket only needs to hold a small list of key-value pairs, checked one by one, which is fast in practice even though it is not a strict O(1) worst case guarantee.  
>   
> A hash map from scratch is just two decisions: how to compress a huge key space down to a small bucket index, the hash function, and how to handle the occasional collision within one bucket, chaining, a small list per bucket.

This mirrors exactly how production hash maps work internally, just without the automatic bucket-count resizing that keeps chains short as more keys are inserted over time.

---

## 6. Brute Force Solution

Allocate a plain array large enough to directly index by every possible key value, storing each value (or a sentinel for "not present") at the position matching its key.

### Step by step algorithm

- Allocate an array sized to the largest possible key value plus one, initialized to a sentinel meaning "not present".
- put(key, value) directly writes value at index key.
- get(key) directly reads the value at index key.
- remove(key) resets index key back to the sentinel.

**python**

```python
class MyHashMap:
    def __init__(self):
        self.data = [-1] * 1_000_001                             # direct addressing for every possible key value

    def put(self, key, value):
        self.data[key] = value

    def get(self, key):
        return self.data[key]

    def remove(self, key):
        self.data[key] = -1


if __name__ == "__main__":
    hash_map = MyHashMap()
    hash_map.put(1, 1)
    hash_map.put(2, 2)
    print(hash_map.get(1))
    print(hash_map.get(3))
    hash_map.put(2, 1)
    print(hash_map.get(2))
    hash_map.remove(2)
    print(hash_map.get(2))
```

**java**

```java
import java.util.*;

public class Main {
    class MyHashMap {
        int[] data = new int[1_000_001];                                // direct addressing for every possible key value

        public MyHashMap() {
            Arrays.fill(data, -1);
        }

        public void put(int key, int value) {
            data[key] = value;
        }

        public int get(int key) {
            return data[key];
        }

        public void remove(int key) {
            data[key] = -1;
        }
    }

    public static void main(String[] args) {
        MyHashMap hashMap = new MyHashMap();
        hashMap.put(1, 1);
        hashMap.put(2, 2);
        System.out.println(hashMap.get(1));
        System.out.println(hashMap.get(3));
        hashMap.put(2, 1);
        System.out.println(hashMap.get(2));
        hashMap.remove(2);
        System.out.println(hashMap.get(2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyHashMap {
public:
    vector<int> data;                                                 // direct addressing for every possible key value

    MyHashMap() : data(1000001, -1) {}

    void put(int key, int value) {
        data[key] = value;
    }

    int get(int key) {
        return data[key];
    }

    void remove(int key) {
        data[key] = -1;
    }
};

int main() {
    MyHashMap hashMap;
    hashMap.put(1, 1);
    hashMap.put(2, 2);
    cout << hashMap.get(1) << endl;
    cout << hashMap.get(3) << endl;
    hashMap.put(2, 1);
    cout << hashMap.get(2) << endl;
    hashMap.remove(2);
    cout << hashMap.get(2) << endl;
    return 0;
}
```

### Why the code is written this way

- The array size, 1,000,001, is chosen to exactly cover every possible key value from the stated constraints, guaranteeing get and put can always index directly without any out-of-bounds risk.
- -1 is used as the initial sentinel value throughout the array, exactly matching the required return value for a key that was never set, so get needs no special-case branching at all.
- remove(key) simply resets that index back to the sentinel, which is indistinguishable from a key that was never inserted, satisfying the "behaves like never set" requirement directly.

---

## 7. Analyze the Brute Force

Every operation directly indexes into the array, so correctness is immediate.

> **Time and Space Complexity**
> 
> **Time:** O(1) for every operation.  
> **Space:** O(the maximum possible key value), allocated up front regardless of how many keys are actually ever used.

**Limitation:** allocating an array sized to the entire possible key range wastes enormous amounts of memory whenever only a small number of keys are actually used, which is the exact problem a real hash map is meant to solve.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force's O(1) time per operation is already ideal, so nothing needs to speed up algorithmically; the actual problem is the space it pays for something that is barely ever used. Almost the entire allocated array, sized for every conceivable key, sits empty for any realistic sequence of operations, since a typical usage only ever touches a small fraction of the full key range. Shrinking the underlying array down to a small, fixed number of buckets is safe as long as there is a reliable way to still find a given key quickly, which is exactly what a hash function like key mod bucketCount provides: it maps the huge key space down onto a small set of buckets in O(1), and collisions, when they do happen, are resolved by keeping a short list per bucket instead of assuming one slot per key.

Use a fixed, modest number of buckets, and hash each key down to one bucket index using the remainder of dividing by the bucket count. Since different keys can land in the same bucket, each bucket holds its own small list of (key, value) pairs, checked directly whenever that bucket is accessed. This uses space proportional to the number of keys actually stored, not the size of the possible key range.

---

## 9. Optimized Solution

A fixed array of buckets, each holding a list of key-value pairs that collided into the same bucket.

### Dry run for a small bucket count of 4, put(1, 10), put(5, 50)

| Step | Result | Why |
|---|---|---|
| put(1, 10): bucket index is 1 mod 4 = 1 | bucket 1 gets the pair (1, 10) | The hash function maps key 1 to bucket 1, and since bucket 1 is currently empty, the pair is simply appended |
| put(5, 50): bucket index is 5 mod 4 = 1 | bucket 1 also gets the pair (5, 50), alongside (1, 10) | Keys 1 and 5 happen to share the same remainder mod 4, a collision, so both pairs coexist in the same bucket's list |
| get(5): search bucket 1's list directly for key 5 | found, returns 50 | The bucket the hash function points to is searched directly for a matching key, rather than scanning the whole structure |

![](../images/design-hashmap/1784728243317-22526592.png)

*Optimized: hash each key to a small fixed number of buckets, chaining within each bucket*

**python**

```python
class MyHashMap:
    def __init__(self):
        self.bucket_count = 1009                                  # a modest fixed number of buckets
        self.buckets = [[] for _ in range(self.bucket_count)]

    def _hash(self, key):
        return key % self.bucket_count

    def put(self, key, value):
        bucket = self.buckets[self._hash(key)]
        for i, (k, v) in enumerate(bucket):
            if k == key:
                bucket[i] = (key, value)                              # update an existing key in this bucket
                return
        bucket.append((key, value))                                     # append a brand new key to this bucket

    def get(self, key):
        bucket = self.buckets[self._hash(key)]
        for k, v in bucket:
            if k == key:
                return v
        return -1

    def remove(self, key):
        bucket = self.buckets[self._hash(key)]
        for i, (k, v) in enumerate(bucket):
            if k == key:
                bucket.pop(i)
                return


if __name__ == "__main__":
    hash_map = MyHashMap()
    hash_map.put(1, 1)
    hash_map.put(2, 2)
    print(hash_map.get(1))
    print(hash_map.get(3))
    hash_map.put(2, 1)
    print(hash_map.get(2))
    hash_map.remove(2)
    print(hash_map.get(2))
```

**java**

```java
import java.util.*;

public class Main {
    class MyHashMap {
        int bucketCount = 1009;                                          // a modest fixed number of buckets
        List<List<int[]>> buckets = new ArrayList<>();

        public MyHashMap() {
            for (int i = 0; i < bucketCount; i++) buckets.add(new ArrayList<>());
        }

        int hash(int key) {
            return key % bucketCount;
        }

        public void put(int key, int value) {
            List<int[]> bucket = buckets.get(hash(key));
            for (int[] pair : bucket) {
                if (pair[0] == key) { pair[1] = value; return; }               // update an existing key in this bucket
            }
            bucket.add(new int[]{key, value});                                   // append a brand new key to this bucket
        }

        public int get(int key) {
            List<int[]> bucket = buckets.get(hash(key));
            for (int[] pair : bucket) {
                if (pair[0] == key) return pair[1];
            }
            return -1;
        }

        public void remove(int key) {
            List<int[]> bucket = buckets.get(hash(key));
            bucket.removeIf(pair -> pair[0] == key);
        }
    }

    public static void main(String[] args) {
        MyHashMap hashMap = new MyHashMap();
        hashMap.put(1, 1);
        hashMap.put(2, 2);
        System.out.println(hashMap.get(1));
        System.out.println(hashMap.get(3));
        hashMap.put(2, 1);
        System.out.println(hashMap.get(2));
        hashMap.remove(2);
        System.out.println(hashMap.get(2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyHashMap {
public:
    int bucketCount = 1009;                                            // a modest fixed number of buckets
    vector<list<pair<int, int>>> buckets;

    MyHashMap() : buckets(bucketCount) {}

    int hashKey(int key) {
        return key % bucketCount;
    }

    void put(int key, int value) {
        auto& bucket = buckets[hashKey(key)];
        for (auto& entry : bucket) {
            if (entry.first == key) { entry.second = value; return; }         // update an existing key in this bucket
        }
        bucket.push_back({key, value});                                         // append a brand new key to this bucket
    }

    int get(int key) {
        auto& bucket = buckets[hashKey(key)];
        for (auto& entry : bucket) {
            if (entry.first == key) return entry.second;
        }
        return -1;
    }

    void remove(int key) {
        auto& bucket = buckets[hashKey(key)];
        bucket.remove_if([key](const pair<int, int>& entry) { return entry.first == key; });
    }
};

int main() {
    MyHashMap hashMap;
    hashMap.put(1, 1);
    hashMap.put(2, 2);
    cout << hashMap.get(1) << endl;
    cout << hashMap.get(3) << endl;
    hashMap.put(2, 1);
    cout << hashMap.get(2) << endl;
    hashMap.remove(2);
    cout << hashMap.get(2) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) average per operation, assuming keys spread reasonably evenly across buckets, degrading toward O(n) in the worst case if many keys collide into the same bucket.  
> **Space:** O(n), proportional to the number of keys actually stored, plus the fixed bucket array overhead.

### Why This Works

Every operation on a key first computes the exact same bucket index via the same hash function, guaranteeing that a key inserted into a given bucket will always be searched for in that same bucket later, regardless of which operation is being performed. Chaining resolves the rare case where two different keys land in the same bucket by simply checking each pair in that bucket's short list individually, which stays fast as long as the bucket count is large enough that collisions remain infrequent.

| Situation | What happens |
|---|---|
| Key not yet in its bucket's list (put) | A new key-value pair is appended to that bucket |
| Key already in its bucket's list (put) | The existing pair's value is updated in place, avoiding a duplicate entry |
| Key not found in its bucket's list (get) | -1 is returned, matching the not-present requirement |

### Code walkthrough

- _hash(key) / hashKey(key) centralizes the key mod bucketCount computation in one place, so every operation, put, get, and remove, uses the exact same rule to locate a key's bucket.
- put's loop checks every existing pair in the target bucket for a matching key before appending, so updating an existing key never creates a second, conflicting entry.
- get's loop simply returns the moment a matching key is found in the bucket, and falls through to -1 if the loop completes without a match, directly matching the not-found requirement.
- remove finds and deletes only the one matching pair from its bucket's list, leaving every other pair in that bucket, including ones that collided into it, completely untouched.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (direct addressing) | O(1) per operation | O(maximum key value) | Guaranteed O(1), but pays enormous, mostly-wasted space up front for the entire key range |
| Optimized (fixed buckets, chaining) | O(1) average per operation | O(n) | Space scales with keys actually stored; average case stays fast as long as bucketCount is reasonably chosen |

---

## 11. Key Takeaways

This problem is a from scratch reconstruction of exactly how real hash maps work internally: a hash function maps keys down to a manageable number of buckets, and collisions within a bucket are resolved by simply keeping a small list, a technique called separate chaining.

### Common mistakes

- Choosing a bucket count that is a small power of two combined with keys that share common factors, which can concentrate many keys into very few buckets and degrade performance toward the worst case.
- Forgetting to check for and update an existing key within a bucket during put, instead always appending, which would create duplicate entries for the same key and make get return whichever one happens to be found first.
- Removing by clearing a value to a sentinel instead of truly deleting the pair from the bucket's list, which can silently break a chaining-based implementation that expects the list itself to shrink.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Looking up a key that was never inserted | Returns -1 rather than throwing an error, since the bucket's list is simply searched and found empty of that key |
| Removing a key that does not exist | Simply does nothing, since no matching pair is found in the bucket's list to remove |

### Interview tips

- Mention that a real production hash map also dynamically resizes its bucket array as the number of stored keys grows, to keep the average bucket size small and operations close to O(1), a refinement beyond what this exercise strictly requires.

> **If The Interviewer Says This, Think This**
> 
> "Design a hash map, or implement a hash table from scratch" points toward two decisions: a hash function compressing keys into a small bucket range, and a collision resolution strategy, chaining being the simplest to implement correctly under time pressure.

### Interview Follow-up Questions

- How would you handle resizing the bucket array as more keys are inserted? Track the count of stored keys, and once the average chain length crosses a threshold, allocate a larger bucket array and re-insert every existing key using the new bucket count.
- What if keys and values could be arbitrary objects instead of just non-negative integers? The hash function would need to be replaced with a general hashing scheme, such as combining a type's own hash code with the bucket count, while the chaining logic itself stays the same.
- Could open addressing, storing colliding entries directly in other array slots instead of a separate list, be used instead of chaining? Yes, though it adds real complexity around handling removals, often requiring a special "deleted" marker, that chaining avoids naturally.

### Pattern Connections

- Same "compress a huge key space into a small bucket count" idea underlies every hash-based structure, from Ransom Note's frequency array to Word Pattern's mapping hash maps, just made explicit here instead of relying on a language's built-in map.
- Same separate-chaining collision resolution technique used in real-world hash table implementations across virtually every programming language's standard library.
- Same "trade guaranteed worst case for excellent average case" tradeoff seen whenever a hash-based structure is chosen over a guaranteed-but-wasteful direct-addressing array.

> **Complexity Summary**
> 
> Brute force (direct addressing): O(1) time per operation, O(maximum key value) space.  
> Optimized (fixed buckets with chaining): O(1) average time per operation, O(n) space proportional to actual keys stored.

---

## 12. Final Summary

- **Pattern:** Hand-built hash map using a modulo hash function and separate chaining for collisions
- **Core Idea:** Compress an enormous key range into a small, fixed number of buckets via key mod bucketCount, and resolve collisions by keeping a short list of key-value pairs per bucket
- **Time:** O(1) average per operation
- **Space:** O(n), proportional to the number of keys actually stored
- **Most Important Observation:** A hash map is built from exactly two decisions, a hash function to pick a bucket and a collision strategy within that bucket, both implemented manually here
- **Interview Difficulty:** Medium
- **One-line memory trick:** Hash to a bucket, chain through collisions

---

# Practice in the code editor

## Problem

Design a HashMap without using any built in hash table libraries.

Implement the MyHashMap class:
- MyHashMap() initializes the object with an empty map.
- void put(int key, int value) inserts a (key, value) pair into the HashMap. If the key already exists in the map, update the corresponding value.
- int get(int key) returns the value to which the specified key is mapped, or -1 if this map contains no mapping for the key.
- void remove(key) removes the key and its corresponding value if the map contains the mapping for the key.

Removing a key that is not in the map does nothing. After a key is removed, get for that key returns -1 until it is put again.

Input format: the first line contains q, the number of operations. Each of the next q lines is one operation: put key value, get key, or remove key.

Output format: for every get operation print the returned value on its own line, in order. put and remove print nothing.

## Examples

**Example 1**

```
Input:  operations = [put(1, 1), put(2, 2), get(1), get(3), put(2, 1), get(2), remove(2), get(2)]
Output: [1,-1,1,-1]
```

put(1, 1): the map is now [[1,1]]. put(2, 2): the map is now [[1,1], [2,2]]. get(1) returns 1. get(3) returns -1 (not found). put(2, 1) updates the existing value: [[1,1], [2,1]]. get(2) returns 1. remove(2) removes the mapping for 2: [[1,1]]. get(2) returns -1 (not found).

## Constraints

- `0 <= key, value <= 10^6`
- `At most 10^4 calls will be made to put, get, and remove.`

## Hints

<details><summary>Hint 1</summary>

The simplest working approach is an array indexed directly by key, but that wastes a huge amount of memory when keys are sparse.

</details>

<details><summary>Hint 2</summary>

A more space-efficient design uses a fixed number of 'buckets', each holding a list of (key, value) pairs, and maps a key to a bucket using key modulo the number of buckets (a hash function).

</details>

<details><summary>Hint 3</summary>

Within a bucket, since multiple keys can land in the same bucket (a collision), a linear scan of that bucket's list is needed to find, update, or remove the specific key.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;

    // Write your solution here.
    // Read q operations, each "put key value", "get key", or "remove key".
    // For every "get", print its result (or -1 if the key is absent) on its
    // own line. Print nothing for "put" or "remove".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = sc.nextInt();

        // Write your solution here.
        // Read q operations, each "put key value", "get key", or "remove key".
        // For every "get", print its result (or -1 if the key is absent) on its
        // own line. Print nothing for "put" or "remove".
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Read q operations, each "put key value", "get key", or "remove key".
    # For every "get", print its result (or -1 if the key is absent) on its
    # own line. Print nothing for "put" or "remove".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Read q operations, each "put key value", "get key", or "remove key".
// For every "get", print its result (or -1 if the key is absent) on its
// own line. Print nothing for "put" or "remove".

```

## Sample test cases

**Test 1**

Input:

```
8
put 1 1
put 2 2
get 1
get 3
put 2 1
get 2
remove 2
get 2
```

Expected output:

```
1
-1
1
-1
```

