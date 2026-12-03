# Design HashSet

Difficulty: **Beginner** · Level 4 · 9 min read · Tags: design, hash-table, array · Category: Data Structure Design

> Brute force to optimized: a single flat list scanned linearly versus hashing with chaining across an array of small buckets.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-hashset  
Code editor: https://algorithmxlr8.io/solve-dsa/design-hashset

## 1. Problem Statement

**Problem Summary:** Design a HashSet without using any built-in hash table libraries. Support add(key) (insert if not present), remove(key) (remove if present), and contains(key) (return whether the key exists).

![](../images/design-hashset/1785417729790-55685494.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of add, remove, contains calls |
| Output | contains returns true/false; add and remove modify the set |
| Goal | Approximate O(1) average operations using hashing with chaining, without built-in hash structures |
| Constraints | 0 <= key <= 10^6, at most 10^4 calls |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Implement a hash set without built-in hash structures" | Build hashing with chaining manually: an array of buckets, each a small list |
| Keys bounded in a known range | A simple modulo-based hash function distributes keys evenly across buckets |

---

## 3. Understand the Problem

A hash set needs to support fast insertion, deletion, and membership testing. Without a built-in hash table, this needs to be built manually: a hash function maps each key to a "bucket," and each bucket holds a small list of the keys that landed there, keeping each operation's cost proportional to a bucket's size rather than the whole set's size.

> **Analogy: Sorting Mail into Numbered Cubbyholes**
> 
> Picture sorting mail into a wall of numbered cubbyholes, where each piece of mail's destination cubbyhole is determined by a simple rule (like the last few digits of an ID). Finding, adding, or removing a piece of mail only requires checking the ONE cubbyhole it would be in, not the entire wall.

![](../images/design-hashset/1785417731762-425448026.png)

*A hash function maps each key to one bucket; only that bucket needs to be searched*

---

## 4. Understand with Examples

### Example: add(1), add(2), contains(1), contains(3), add(2), contains(2), remove(2), contains(2)

Results: null, null, true, false, null, true, null, false. Adding 2 twice has no extra effect (it was already present); after removing 2, contains(2) correctly returns false.

---

## 5. How Should We Think?

Before using one giant list scanned linearly for every operation, notice that distributing keys across many smaller "buckets" using a simple hash function (like key modulo bucket count) means each operation only needs to search within one small bucket, not the entire set.

> 💡 **Building the Intuition**
> 
> Observation 1: A single flat list requires scanning up to the ENTIRE set for add (checking for duplicates), remove, and contains, an O(n) cost per operation in the worst case.  
>   
> Observation 2: If keys are distributed across many buckets using a hash function, and keys distribute roughly evenly, each bucket holds only a small fraction of the total keys.  
>   
> Observation 3: A simple and effective hash function here is key modulo (a fixed, reasonably large prime-ish bucket count), which spreads keys out reasonably evenly across buckets.  
>   
> Observation 4: Within a bucket (a small list), add checks for duplicates before inserting, remove finds and deletes the matching entry, and contains just checks for the key's presence, all only within that one bucket.

This leads to an array of buckets (each a small list), with a modulo-based hash function to determine which bucket a key belongs to, keeping each operation's cost proportional to a single bucket's size rather than the whole set.

---

## 6. Brute Force Solution

Maintain a single flat list of all keys currently in the set, scanning it linearly for every operation.

### Step by step algorithm

- add(key): scan the list; if key is not already present, append it.
- remove(key): scan the list for key; if found, remove it.
- contains(key): scan the list for key, returning whether it was found.

**python**

```python
class MyHashSetBrute:
    def __init__(self):
        self.data = []

    def add(self, key):
        if key not in self.data:                  # linear scan for duplicates
            self.data.append(key)

    def remove(self, key):
        if key in self.data:
            self.data.remove(key)                   # linear scan to find and remove

    def contains(self, key):
        return key in self.data                    # linear scan
```

**java**

```java
import java.util.*;

class MyHashSetBrute {
    List<Integer> data = new ArrayList<>();

    void add(int key) {
        if (!data.contains(key)) data.add(key);       // linear scan for duplicates
    }

    void remove(int key) {
        data.remove(Integer.valueOf(key));             // linear scan to find and remove
    }

    boolean contains(int key) {
        return data.contains(key);                      // linear scan
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyHashSetBrute {
public:
    vector<int> data;

    void add(int key) {
        if (find(data.begin(), data.end(), key) == data.end())   // linear scan for duplicates
            data.push_back(key);
    }

    void remove(int key) {
        auto it = find(data.begin(), data.end(), key);            // linear scan to find
        if (it != data.end()) data.erase(it);
    }

    bool contains(int key) {
        return find(data.begin(), data.end(), key) != data.end();  // linear scan
    }
};
```

### Why the code is written this way

- A single flat list directly implements set semantics, easy to reason about.
- Every operation costs O(n) in the worst case, scanning the whole list, too slow for 10^4 calls on a large set.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) per operation, n being the current set size.  
> **Space:** O(n).

**Limitation:** distributing keys across many buckets via hashing reduces each operation's cost to roughly O(n / bucket count) on average, approximating O(1) with a well-chosen bucket count.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why scanning the entire set is wasteful: only keys that HASH to the same bucket as the target key could possibly match it, so scanning the other buckets is unnecessary.  
>   
> Choosing the hash function: key modulo a fixed bucket count (a moderately large number, larger than the expected number of distinct keys, to keep buckets small on average) is simple and effective for this problem's bounded key range.  
>   
> Handling collisions: multiple keys can hash to the SAME bucket (a "collision"), so each bucket is itself a small list ("chaining"), and add/remove/contains operate within that one list only.  
>   
> The core idea: hashing with chaining, distributing keys across an array of buckets so each operation only needs to search a small fraction of the total keys.

Maintain an array of buckets, each a small list, sized generously beyond the expected key count. Hash a key via key modulo bucket count; add, remove, and contains operate only within that one bucket's list.

---

## 9. Optimized Solution

### Dry run with bucket count 1009

| Operation | Bucket used (key mod 1009) | Effect |
|---|---|---|
| add(1) | bucket 1 | bucket 1 = [1] |
| add(2) | bucket 2 | bucket 2 = [2] |
| contains(1) | bucket 1 | found, true |
| remove(2) | bucket 2 | bucket 2 becomes [] |

![](../images/design-hashset/1785417735621-208318318.png)

*Hashing with chaining: an array of buckets, each a small list, keeps operations fast*

**python**

```python
class MyHashSet:
    def __init__(self):
        self.size = 1009                                # a fixed, moderately large bucket count
        self.buckets = [[] for _ in range(self.size)]

    def _hash(self, key):
        return key % self.size

    def add(self, key):
        bucket = self.buckets[self._hash(key)]
        if key not in bucket:                          # only scan within this one bucket
            bucket.append(key)

    def remove(self, key):
        bucket = self.buckets[self._hash(key)]
        if key in bucket:
            bucket.remove(key)

    def contains(self, key):
        return key in self.buckets[self._hash(key)]      # only scan within this one bucket
```

**java**

```java
import java.util.*;

class MyHashSet {
    int size = 1009;                                     // a fixed, moderately large bucket count
    List<List<Integer>> buckets = new ArrayList<>();

    MyHashSet() {
        for (int i = 0; i < size; i++) buckets.add(new ArrayList<>());
    }

    int hash(int key) { return key % size; }

    void add(int key) {
        List<Integer> bucket = buckets.get(hash(key));
        if (!bucket.contains(key)) bucket.add(key);       // only scan within this one bucket
    }

    void remove(int key) {
        buckets.get(hash(key)).remove(Integer.valueOf(key));
    }

    boolean contains(int key) {
        return buckets.get(hash(key)).contains(key);        // only scan within this one bucket
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyHashSet {
public:
    int size = 1009;                                       // a fixed, moderately large bucket count
    vector<vector<int>> buckets;

    MyHashSet() : buckets(size) {}

    int hashKey(int key) { return key % size; }

    void add(int key) {
        auto& bucket = buckets[hashKey(key)];
        if (find(bucket.begin(), bucket.end(), key) == bucket.end())  // only scan this bucket
            bucket.push_back(key);
    }

    void remove(int key) {
        auto& bucket = buckets[hashKey(key)];
        auto it = find(bucket.begin(), bucket.end(), key);
        if (it != bucket.end()) bucket.erase(it);
    }

    bool contains(int key) {
        auto& bucket = buckets[hashKey(key)];
        return find(bucket.begin(), bucket.end(), key) != bucket.end();  // only scan this bucket
    }
};
```

### Why This Works

Since the hash function deterministically maps every key to exactly one bucket, a key can only ever be found in that ONE bucket, never any other. This means every operation only needs to examine that one (typically small) bucket rather than the entire set, and with a reasonably large, fixed bucket count relative to the expected number of distinct keys, each bucket stays small on average, keeping operations close to O(1).

> **Time and Space Complexity**
> 
> **Time:** O(n / bucket count) average per operation, approximating O(1) for a well-chosen bucket count relative to n.  
> **Space:** O(bucket count + n) for the buckets and stored keys.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Single flat list, linear scan | O(n) per operation | O(n) | Correct, but slow for large sets with many calls. |
| Hashing with chaining (array of buckets) | O(n / bucket count) average per operation | O(bucket count + n) | The expected, standard hash-set implementation technique. |

---

## 11. Key Takeaways

Design HashSet is the foundational exercise in implementing hashing with chaining manually: a hash function to pick a bucket, and small per-bucket lists to resolve collisions, approximating O(1) average operations.

### Common Mistakes

- Choosing too small a bucket count, causing many keys to collide into the same bucket and degrading performance toward the flat-list approach.
- Forgetting to check for existing membership before adding (which would allow duplicate entries in a bucket, though harmless for set semantics if contains and remove account for it, it is cleaner to prevent duplicates outright).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| remove() called on a key never added | No effect, since the key is not found in its bucket. |
| add() called twice with the same key | The second call has no effect, since the key is already present. |

### Interview Tips

Explicitly discussing the bucket-count-versus-collision trade-off, and mentioning that a real hash table would dynamically resize buckets as load increases, shows depth beyond just implementing the basic chaining mechanism.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"implement a hash table from scratch"**, think: an array of buckets (chaining), each a small list, selected via a modulo-based hash function.

### Interview Follow-up Questions

- How would you dynamically resize the bucket array as the number of keys grows, to keep buckets small (like a real hash table)?
- How would you design a HashMap (key-value pairs) using this same chaining technique?

### Pattern Connections

- Design HashMap, essentially identical but storing key-value pairs instead of just keys.
- Any "implement a fundamental data structure from scratch" design problem, testing understanding of the structure's internal mechanics.

> **Complexity Summary**
> 
> The flat-list approach runs in O(n) time per operation; the hashing-with-chaining approach runs in O(n / bucket count) average time per operation, approximating O(1) with a well-chosen bucket count.

---

## 12. Final Summary

- **Pattern:** hashing with chaining, the fundamental technique behind hash table implementations.
- **Core Idea:** a modulo-based hash function picks one of many buckets; each bucket is a small list resolving any collisions.
- **Time:** O(n) per operation for the flat-list approach, O(n / bucket count) average for the chaining approach.
- **Space:** O(n) versus O(bucket count + n).
- **Most Important Observation:** distributing keys across many buckets via hashing means each operation only ever needs to search one small bucket.
- **Interview Difficulty:** a foundational exercise in understanding how hash tables work internally.
- **One line memory trick:** hash to pick a bucket, then operate only within that small bucket.

---

# Practice in the code editor

## Problem

Design a HashSet without using any built in hash table libraries.

Implement MyHashSet class:
- void add(key) Inserts the value key into the HashSet.
- bool contains(key) Returns whether the value key exists in the HashSet or not.
- void remove(key) Removes the value key in the HashSet. If key does not exist in the HashSet, do nothing.

Adding a key that is already present does nothing, since a set stores each key at most once.

Input format: the first line contains q, the number of operations. Each of the next q lines is one operation: add key, remove key, or contains key.

Output format: print one line per operation, in order: null for add and remove, and true or false for contains.

## Examples

**Example 1**

```
Input:  operations = [add(1), add(2), contains(1), contains(3), add(2), contains(2), remove(2), contains(2)]
Output: [null,null,true,false,null,true,null,false]
```

add(1): set = [1]. add(2): set = [1, 2]. contains(1) returns true. contains(3) returns false (not found). add(2): set = [1, 2], already present. contains(2) returns true. remove(2): set = [1]. contains(2) returns false (already removed).

## Constraints

- `0 <= key <= 10^6`
- `At most 10^4 calls will be made to add, remove, and contains.`

## Hints

<details><summary>Hint 1</summary>

Use an array of buckets, each a small list.

</details>

<details><summary>Hint 2</summary>

Hash a key via key modulo a fixed, moderately large bucket count.

</details>

<details><summary>Hint 3</summary>

add/remove/contains only need to search within the one matching bucket.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    cin.ignore();

    // Write your solution here.
    // For each operation, print the result ("null" for add/remove).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = Integer.parseInt(sc.nextLine().trim());

        // Write your solution here.
        // For each operation, print the result ("null" for add/remove).
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # For each operation, print the result ("null" for add/remove).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// For each operation, print the result ("null" for add/remove).

```

## Sample test cases

**Test 1**

Input:

```
8
add 1
add 2
contains 1
contains 3
add 2
contains 2
remove 2
contains 2
```

Expected output:

```
null
null
true
false
null
true
null
false
```

