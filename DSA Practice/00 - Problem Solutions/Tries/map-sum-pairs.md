# Map Sum Pairs

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: trie, design, hash-table · Category: Tries

> Brute force to optimized: a hash map scanned for every sum() call versus a trie caching running sums at each node.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/map-sum-pairs  
Code editor: https://algorithmxlr8.io/solve-dsa/map-sum-pairs

## 1. Problem Statement

**Problem Summary:** Design a MapSum with insert(key, val) (insert or update a key-value pair) and sum(prefix) (return the sum of values for all keys starting with the given prefix).

![](../images/map-sum-pairs/1785428642058-818726755.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of insert(key,val) and sum(prefix) calls |
| Output | sum returns the total value of all keys with that prefix |
| Goal | Cache a running sum at every trie node to answer sum() in O(prefix length) |
| Constraints | Up to 50 calls, keys/prefixes up to 50 characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Sum of values for all keys with a given prefix" | A trie where each node caches the running sum of all keys passing through it |
| Keys can be UPDATED (re-inserted with a new value) | Track the delta (change) in value and propagate it along the key's path when updating |

---

## 3. Understand the Problem

Since sum(prefix) is asked repeatedly, caching the sum of values for every key passing through each trie node (updated incrementally on each insert) lets sum(prefix) be answered directly by walking to that prefix's node and reading its cached sum, in O(prefix length).

> **Analogy: A Filing System Where Each Folder Displays the Total Value of Everything Inside It**
> 
> Picture a nested folder system where each folder shows a running total of the value of every file inside it (including subfolders). Looking up the total for any folder is instant, just open it and read the displayed total, rather than manually adding up every file inside every time.

![](../images/map-sum-pairs/1785428648244-800780184.png)

*Each trie node caches the running sum of all keys passing through it, making sum(prefix) an O(prefix length) lookup*

---

## 4. Understand with Examples

### Example: insert("apple",3), sum("ap"), insert("app",2), sum("ap")

Results: null, 3, null, 5. After inserting "app" with value 2, sum("ap") becomes 3+2=5.

---

## 5. How Should We Think?

Before scanning all keys for every sum(prefix) call, notice that if each trie node caches the running sum of all keys passing through it, sum(prefix) becomes a direct O(prefix length) walk-and-read, and insert() just needs to add the VALUE CHANGE (delta, accounting for possible updates to an existing key) along the key's path.

> 💡 **Building the Intuition**
> 
> Observation 1: If a key is inserted for the first time, its full value should be added to every node along its path.  
>   
> Observation 2: If a key is RE-inserted with a new value (updating it), only the DIFFERENCE (delta) between the new and old value should be added along its path, not the full new value (which would double-count the original contribution).  
>   
> Observation 3: Tracking each key's current value in a separate hash map lets this delta be computed directly: delta = new_value - old_value (0 if the key is new).  
>   
> Observation 4: sum(prefix) then simply walks to that prefix's node (if it exists) and returns its cached running sum, or 0 if the prefix path does not exist.

This leads to maintaining a trie with cached sums per node, plus a separate hash map tracking each key's current value; insert() computes and propagates the delta, sum() reads the cached value directly.

---

## 6. Brute Force Solution

Store all key-value pairs in a hash map. For sum(prefix), scan every key, summing the values of those starting with the prefix.

**python**

```python
class MapSumBrute:
    def __init__(self):
        self.map = {}

    def insert(self, key, val):
        self.map[key] = val

    def sum(self, prefix):
        return sum(v for k, v in self.map.items() if k.startswith(prefix))   # scan ALL keys
```

**java**

```java
// Conceptually: store key-value pairs in a hash map; sum(prefix) scans
// every key checking for a matching prefix. Correct, but costs O(total
// keys times key length) per sum() call.
```

### Why the code is written this way

- A hash map directly supports insert() in O(1) and correctly computes sum() by scanning.
- Scanning every key for every sum() call costs O(total keys times key length), unnecessary once a trie caches running sums.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) for insert, O(total keys times key length) for sum.  
> **Space:** O(total key characters).

**Limitation:** caching a running sum at each trie node lets sum() be answered in O(prefix length), independent of the number of keys.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain a trie where each node caches the sum of values for every key passing through it. Also maintain a hash map of each key's current value, so re-inserting an existing key can compute the correct DELTA (new value minus old value) to propagate, rather than the full new value (which would double-count). insert() walks the key's path, adding the delta to every node along the way (creating nodes as needed); sum() walks to the prefix's node and returns its cached sum directly.

Maintain a trie with per-node cached sums, plus a hash map of current key values. insert() computes the delta and adds it along the path; sum() reads the cached value at the prefix's node.

---

## 9. Optimized Solution

### Dry run for insert("apple",3), sum("ap"), insert("app",2), sum("ap")

| Call | Delta | Effect |
|---|---|---|
| insert("apple",3) | +3 | nodes a,ap,app,appl,apple each get +3 |
| sum("ap") | - | reads cached sum at node "ap" = 3 |
| insert("app",2) | +2 (new key) | nodes a,ap,app each get +2 more |
| sum("ap") | - | reads cached sum at node "ap" = 5 |

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.value = 0

class MapSum:
    def __init__(self):
        self.root = TrieNode()
        self.map = {}

    def insert(self, key, val):
        delta = val - self.map.get(key, 0)               # compute the CHANGE in value
        self.map[key] = val
        node = self.root
        node.value += delta
        for c in key:
            if c not in node.children:
                node.children[c] = TrieNode()
            node = node.children[c]
            node.value += delta                             # propagate delta along the path

    def sum(self, prefix):
        node = self.root
        for c in prefix:
            if c not in node.children:
                return 0
            node = node.children[c]
        return node.value                                     # O(1) cached lookup
```

**java**

```java
import java.util.*;

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    int value = 0;
}

class MapSum {
    TrieNode root = new TrieNode();
    Map<String, Integer> map = new HashMap<>();

    void insert(String key, int val) {
        int delta = val - map.getOrDefault(key, 0);            // compute the CHANGE in value
        map.put(key, val);
        TrieNode node = root;
        node.value += delta;
        for (char c : key.toCharArray()) {
            node = node.children.computeIfAbsent(c, k -> new TrieNode());
            node.value += delta;                                  // propagate delta along the path
        }
    }

    int sum(String prefix) {
        TrieNode node = root;
        for (char c : prefix.toCharArray()) {
            if (!node.children.containsKey(c)) return 0;
            node = node.children.get(c);
        }
        return node.value;                                          // O(1) cached lookup
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode { unordered_map<char, TrieNode*> children; int value = 0; };

class MapSum {
public:
    TrieNode* root = new TrieNode();
    unordered_map<string, int> keyMap;

    void insert(string key, int val) {
        int delta = val - (keyMap.count(key) ? keyMap[key] : 0);        // compute the CHANGE in value
        keyMap[key] = val;
        TrieNode* node = root;
        node->value += delta;
        for (char c : key) {
            if (!node->children.count(c)) node->children[c] = new TrieNode();
            node = node->children[c];
            node->value += delta;                                          // propagate delta along the path
        }
    }

    int sum(string prefix) {
        TrieNode* node = root;
        for (char c : prefix) {
            if (!node->children.count(c)) return 0;
            node = node->children[c];
        }
        return node->value;                                                  // O(1) cached lookup
    }
};
```

### Why This Works

Since every node along a key's path represents a prefix of that key, adding the key's value (or, on update, the DELTA from its previous value) to every node along the path correctly maintains each node's cached sum as "total value of all keys passing through here." sum(prefix) then directly reads this cached value at the prefix's node, in O(prefix length), correctly reflecting the sum of all matching keys' current values.

> **Time and Space Complexity**
> 
> **Time:** O(key length) for insert, O(prefix length) for sum.  
> **Space:** O(total key characters).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Hash map, scan for sum() | O(1) insert, O(total keys times length) sum | O(total key characters) | Correct, but slow sum() queries. |
| Trie with cached sums | O(length) for both | O(total key characters) | The expected, efficient solution. |

---

## 11. Key Takeaways

Map Sum Pairs demonstrates caching an aggregate (sum) directly at each trie node, turning a potentially expensive prefix query into an O(prefix length) direct lookup.

### Common Mistakes

- Adding the FULL new value instead of the DELTA when updating an existing key, causing double-counting.
- Forgetting to track each key's current value separately, making delta computation impossible on updates.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| sum(prefix) for a prefix never inserted | Returns 0. |
| Re-inserting the same key with a different value | The old value's contribution is correctly replaced, not added on top. |

### Interview Tips

Explicitly explaining the delta-tracking mechanism for handling key updates correctly is the key subtlety to address clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"aggregate query (sum/count) over all keys with a given prefix"**, think: cache the aggregate directly at each trie node.

### Interview Follow-up Questions

- How would you support deleting a key entirely?

### Pattern Connections

- Implement Trie (Prefix Tree), the foundational structure this problem extends with cached aggregates.

> **Complexity Summary**
> 
> The hash map approach costs O(total keys times length) per sum() call; the trie with cached sums costs O(length) for both operations, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** cache an aggregate (sum) directly at each trie node, updated incrementally via delta tracking.
- **Core Idea:** insert propagates the value delta (accounting for updates) along the key's path; sum reads the cached value at the prefix's node directly.
- **Time:** O(total keys times length) per sum() for the hash map approach, O(length) for both operations in the trie approach.
- **Space:** O(total key characters) for both.
- **Most Important Observation:** tracking each key's current value separately allows correct delta computation on updates, avoiding double-counting.
- **Interview Difficulty:** a practical trie extension problem, testing careful handling of updates.
- **One line memory trick:** cache running sums per trie node; propagate the value delta on insert/update.

---

# Practice in the code editor

## Problem

Design a map that allows you to do the following:
- Maps a string key to a given value.
- Returns the sum of the values that have a key with a prefix equal to a given string.

Implement the MapSum class:
- MapSum() initializes the MapSum object.
- void insert(String key, int val) inserts the key-val pair into the map. If the key already existed, the original key-value pair will be overridden to the new one.
- int sum(string prefix) returns the sum of all the pairs' value whose key starts with the prefix.

A key starts with a prefix when its first prefix.length characters are equal to the prefix, so a key equal to the prefix counts as well. If no key starts with the prefix, sum returns 0. Inserting an existing key replaces its old value instead of adding to it.

Input format: The first line contains q, the number of operations. Each of the next q lines is either "insert key val" or "sum prefix".

Output format: Print q lines, one per operation in the given order. For an insert, print null. For a sum, print the returned value.

## Examples

**Example 1**

```
Input:  operations = insert("apple", 3), sum("ap"), insert("app", 2), sum("ap")
Output: [null,3,null,5]
```

After insert("apple", 3), only "apple" starts with "ap", so sum("ap") returns 3. After insert("app", 2), both "apple" and "app" start with "ap", so sum("ap") returns 3 + 2 = 5.

## Constraints

- `1 <= key.length, prefix.length <= 50`
- `key and prefix consist of only lowercase English letters`
- `1 <= val <= 1000`
- `At most 50 calls will be made to insert and sum`

## Hints

<details><summary>Hint 1</summary>

Cache a running sum at every trie node.

</details>

<details><summary>Hint 2</summary>

Track each key's current value in a hash map to compute deltas on update.

</details>

<details><summary>Hint 3</summary>

sum(prefix) walks to that node and reads the cached sum directly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
insert apple 3
sum ap
insert app 2
sum ap
```

Expected output:

```
null
3
null
5
```

