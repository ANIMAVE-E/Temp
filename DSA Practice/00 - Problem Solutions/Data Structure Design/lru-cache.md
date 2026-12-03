# LRU Cache

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: design, hash-table, linked-list · Category: Data Structure Design

> Brute force to optimized: a timestamped list scanned linearly versus a hash map combined with a doubly linked list for O(1) get and put.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/lru-cache  
Code editor: https://algorithmxlr8.io/solve-dsa/lru-cache

## 1. Problem Statement

**Problem Summary:** Design a Least Recently Used (LRU) cache with a fixed positive capacity. Implement get(key) (return the value if present, else -1, and mark it as recently used) and put(key, value) (insert or update the value; if this exceeds capacity, evict the least recently used entry first). Both operations must run in O(1) average time.

![](../images/lru-cache/1785417938580-445406113.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | Constructor: capacity. Then a sequence of get(key) and put(key, value) calls |
| Output | get returns the cached value or -1; put updates the cache, evicting the LRU entry if full |
| Goal | O(1) average time for both get and put |
| Constraints | 1 <= capacity <= 3000, up to 2*10^5 calls |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Evict the least recently used entry" plus "O(1) operations required" | A hash map for O(1) lookup, combined with a doubly linked list for O(1) reordering and eviction |
| Every access needs to update "recency" ordering | Move the accessed node to one end of the list (most recent), keeping the other end as the eviction candidate |

---

## 3. Understand the Problem

The cache must track not just key-value pairs, but also their RELATIVE ORDER of use, so that when it becomes full, it knows exactly which entry has gone the longest without being accessed (get or put), and evicts that one.

> **Analogy: A Small Desk With Room for Only a Few Active Files**
> 
> Picture a desk that can only hold a few active folders at once. Every time you pull out or update a folder, you place it back on TOP of the pile. Whenever a new folder needs to be added and the desk is full, you remove the folder currently at the BOTTOM of the pile, since it is the one that has gone longest untouched.

![](../images/lru-cache/1785417940352-286513294.png)

*Every get or put moves a key to the "most recent" end; the "least recent" end is evicted when full*

---

## 4. Understand with Examples

### Example: capacity = 2

| Call | Result | Cache state after (most to least recent) |
|---|---|---|
| put(1,1) | null | {1=1} |
| put(2,2) | null | {2=2, 1=1} |
| get(1) | 1 (moves 1 to most recent) | {1=1, 2=2} |
| put(3,3) | null (evicts 2, the least recent) | {3=3, 1=1} |
| get(2) | -1 (evicted) | {3=3, 1=1} |
| put(4,4) | null (evicts 1) | {4=4, 3=3} |
| get(1) | -1 (evicted) | {4=4, 3=3} |
| get(3) | 3 | {3=3, 4=4} |
| get(4) | 4 | {4=4, 3=3} |

---

## 5. How Should We Think?

Before trying to track recency with timestamps scanned linearly, notice that a doubly linked list naturally maintains an ordered sequence, and moving a node to the front (or removing it from anywhere) in O(1) is possible if you already have a direct pointer to that node, which is exactly what a hash map (key to node) provides.

> 💡 **Building the Intuition**
> 
> Observation 1: get(key) needs O(1) lookup of the value, which a hash map from key to node naturally provides.  
>   
> Observation 2: Every get or put on an existing key needs to mark that key as "most recently used," which means moving its node to one specific end of an ordering structure.  
>   
> Observation 3: A DOUBLY linked list supports O(1) removal of a node from anywhere (given a direct pointer to it) and O(1) insertion at either end, unlike a singly linked list (which needs O(n) to find the previous node) or a plain array (which needs O(n) to shift elements).  
>   
> Observation 4: Combining a hash map (key -> node) for O(1) lookup with a doubly linked list (maintaining recency order) gives O(1) for both "find and update recency" and "evict the least recent" (simply removing the list's tail, or head, whichever end represents "least recent").

This leads to combining a hash map (key to list node) for O(1) lookup with a doubly linked list maintaining usage order, moving accessed nodes to the "most recent" end and evicting from the "least recent" end, both in O(1).

---

## 6. Brute Force Solution

Maintain a simple list of [key, value, last-used-time] entries, updating the timestamp on every access and scanning for the oldest timestamp when eviction is needed.

### Step by step algorithm

- Maintain a list of entries, each with a key, value, and a "last used" counter/timestamp.
- On get(key): scan for the entry with the matching key, update its timestamp, and return its value (or -1 if not found).
- On put(key, value): scan for an existing entry to update, or if not found and the list is full, scan for the entry with the OLDEST timestamp and remove it before inserting the new one.

**python**

```python
class LRUCacheBrute:
    def __init__(self, capacity):
        self.capacity = capacity
        self.entries = []          # list of [key, value, timestamp]
        self.clock = 0

    def get(self, key):
        for entry in self.entries:
            if entry[0] == key:                        # linear scan for the key
                self.clock += 1
                entry[2] = self.clock
                return entry[1]
        return -1

    def put(self, key, value):
        self.clock += 1
        for entry in self.entries:
            if entry[0] == key:
                entry[1] = value
                entry[2] = self.clock
                return
        if len(self.entries) >= self.capacity:
            oldest_idx = min(range(len(self.entries)), key=lambda i: self.entries[i][2])  # scan for LRU
            self.entries.pop(oldest_idx)
        self.entries.append([key, value, self.clock])
```

**java**

```java
import java.util.*;

class LRUCacheBrute {
    int capacity, clock = 0;
    List<int[]> entries = new ArrayList<>();   // [key, value, timestamp]

    LRUCacheBrute(int capacity) { this.capacity = capacity; }

    int get(int key) {
        clock++;
        for (int[] e : entries) {
            if (e[0] == key) { e[2] = clock; return e[1]; }    // linear scan for the key
        }
        return -1;
    }

    void put(int key, int value) {
        clock++;
        for (int[] e : entries) {
            if (e[0] == key) { e[1] = value; e[2] = clock; return; }
        }
        if (entries.size() >= capacity) {
            int oldestIdx = 0;
            for (int i = 1; i < entries.size(); i++)
                if (entries.get(i)[2] < entries.get(oldestIdx)[2]) oldestIdx = i;  // scan for LRU
            entries.remove(oldestIdx);
        }
        entries.add(new int[]{key, value, clock});
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class LRUCacheBrute {
public:
    int capacity, clock = 0;
    vector<array<int,3>> entries;   // [key, value, timestamp]

    LRUCacheBrute(int cap) : capacity(cap) {}

    int get(int key) {
        clock++;
        for (auto& e : entries) {
            if (e[0] == key) { e[2] = clock; return e[1]; }      // linear scan for the key
        }
        return -1;
    }

    void put(int key, int value) {
        clock++;
        for (auto& e : entries) {
            if (e[0] == key) { e[1] = value; e[2] = clock; return; }
        }
        if ((int)entries.size() >= capacity) {
            int oldestIdx = 0;
            for (int i = 1; i < (int)entries.size(); i++)
                if (entries[i][2] < entries[oldestIdx][2]) oldestIdx = i;   // scan for LRU
            entries.erase(entries.begin() + oldestIdx);
        }
        entries.push_back({key, value, clock});
    }
};
```

### Why the code is written this way

- A plain list with timestamps directly tracks recency, correctly identifying the least recently used entry via a scan.
- Both lookup (finding a key) and eviction (finding the oldest timestamp) cost O(n), too slow for up to 2*10^5 calls.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) per get or put, n being the current cache size (up to capacity).  
> **Space:** O(capacity).

**Limitation:** both lookup and recency-tracking need to be O(1); a hash map gives O(1) lookup, and a doubly linked list gives O(1) reordering and eviction, together achieving the required O(1) average time for both operations.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why scanning is unnecessary: a hash map from key directly to its corresponding node gives O(1) lookup, eliminating the need to scan for a key.  
>   
> Why an array cannot achieve O(1) reordering: moving an element to the front of an array (or removing one from the middle) requires shifting other elements, an O(n) cost; a doubly linked list, however, supports O(1) removal and O(1) insertion at either end given a direct node pointer.  
>   
> Combining both structures: the hash map provides O(1) access to a node given its key; the doubly linked list maintains the actual recency ORDER, with dummy head/tail sentinels simplifying edge cases at the boundaries.  
>   
> The core idea: on every get or put for an existing key, unlink the corresponding node and re-insert it at the "most recently used" end; when inserting a new key over capacity, evict the node at the "least recently used" end and remove it from the hash map too.

Maintain a hash map (key to node) and a doubly linked list with dummy head/tail sentinels. On access, move the corresponding node to just after the head (most recent). On put when full, remove the node just before the tail (least recent) from both the list and the map, then insert the new node after the head.

---

## 9. Optimized Solution

### Dry run for capacity = 2: put(1,1), put(2,2), get(1), put(3,3)

| Step | List order (most to least recent) | Map |
|---|---|---|
| put(1,1) | 1 | {1: node1} |
| put(2,2) | 2, 1 | {1: node1, 2: node2} |
| get(1) | 1, 2 (1 moved to front) | unchanged |
| put(3,3) | 3, 1 (2 evicted, was at the tail) | {1: node1, 3: node3} |

![](../images/lru-cache/1785417943499-98468543.png)

*Hash map for O(1) lookup, doubly linked list for O(1) reordering and eviction*

**python**

```python
class Node:
    def __init__(self, key=0, val=0):
        self.key, self.val = key, val
        self.prev = self.next = None

class LRUCache:
    def __init__(self, capacity):
        self.capacity = capacity
        self.map = {}
        self.head, self.tail = Node(), Node()          # dummy sentinels
        self.head.next, self.tail.prev = self.tail, self.head

    def _remove(self, node):
        node.prev.next, node.next.prev = node.next, node.prev

    def _insert_front(self, node):
        node.next, node.prev = self.head.next, self.head
        self.head.next.prev = node
        self.head.next = node

    def get(self, key):
        if key not in self.map:
            return -1
        node = self.map[key]
        self._remove(node)
        self._insert_front(node)                        # mark as most recently used
        return node.val

    def put(self, key, value):
        if key in self.map:
            self._remove(self.map[key])
        elif len(self.map) >= self.capacity:
            lru = self.tail.prev                          # least recently used, at the tail
            self._remove(lru)
            del self.map[lru.key]
        node = Node(key, value)
        self.map[key] = node
        self._insert_front(node)
```

**java**

```java
import java.util.*;

class LRUCache {
    class Node { int key, val; Node prev, next; Node(int k, int v) { key = k; val = v; } }

    int capacity;
    Map<Integer, Node> map = new HashMap<>();
    Node head = new Node(0, 0), tail = new Node(0, 0);    // dummy sentinels

    LRUCache(int capacity) {
        this.capacity = capacity;
        head.next = tail; tail.prev = head;
    }

    void remove(Node node) { node.prev.next = node.next; node.next.prev = node.prev; }
    void insertFront(Node node) {
        node.next = head.next; node.prev = head;
        head.next.prev = node; head.next = node;
    }

    int get(int key) {
        if (!map.containsKey(key)) return -1;
        Node node = map.get(key);
        remove(node);
        insertFront(node);                                    // mark as most recently used
        return node.val;
    }

    void put(int key, int value) {
        if (map.containsKey(key)) {
            remove(map.get(key));
        } else if (map.size() >= capacity) {
            Node lru = tail.prev;                              // least recently used, at the tail
            remove(lru);
            map.remove(lru.key);
        }
        Node node = new Node(key, value);
        map.put(key, node);
        insertFront(node);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct Node { int key, val; Node* prev; Node* next; Node(int k, int v) : key(k), val(v), prev(nullptr), next(nullptr) {} };

class LRUCache {
public:
    int capacity;
    unordered_map<int, Node*> map;
    Node *head, *tail;                                          // dummy sentinels

    LRUCache(int cap) : capacity(cap) {
        head = new Node(0, 0); tail = new Node(0, 0);
        head->next = tail; tail->prev = head;
    }

    void remove(Node* node) { node->prev->next = node->next; node->next->prev = node->prev; }
    void insertFront(Node* node) {
        node->next = head->next; node->prev = head;
        head->next->prev = node; head->next = node;
    }

    int get(int key) {
        if (!map.count(key)) return -1;
        Node* node = map[key];
        remove(node);
        insertFront(node);                                        // mark as most recently used
        return node->val;
    }

    void put(int key, int value) {
        if (map.count(key)) {
            remove(map[key]);
        } else if ((int)map.size() >= capacity) {
            Node* lru = tail->prev;                                // least recently used, at the tail
            remove(lru);
            map.erase(lru->key);
        }
        Node* node = new Node(key, value);
        map[key] = node;
        insertFront(node);
    }
};
```

### Why This Works

The hash map gives direct O(1) access to any key's corresponding node, eliminating the need for any scan. The doubly linked list maintains a strict recency ordering: the node just after the head is always the most recently used, and the node just before the tail is always the least recently used. Since a doubly linked list supports O(1) removal of ANY node (given a direct pointer, which the hash map supplies) and O(1) insertion at the front, both "mark as recently used" (remove + reinsert at front) and "evict the LRU entry" (remove the node before the tail) run in O(1).

> **Time and Space Complexity**
> 
> **Time:** O(1) for both get and put.  
> **Space:** O(capacity), for the hash map and linked list nodes.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| List with timestamps, linear scan | O(n) per operation | O(capacity) | Correct, but too slow for up to 2*10^5 calls. |
| Hash map + doubly linked list | O(1) per operation | O(capacity) | The expected, standard LRU cache implementation. |

---

## 11. Key Takeaways

LRU Cache is the quintessential "combine a hash map with a doubly linked list" design problem, a technique that shows up whenever O(1) lookup needs to be paired with O(1) reordering.

### Common Mistakes

- Forgetting to update recency on get() calls too, not just put() calls, which would break the LRU ordering.
- Not using dummy head/tail sentinel nodes, leading to fragile null-checking edge cases when the list is empty or has one element.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| capacity = 1 | Every new put() (for a different key) evicts the single existing entry. |
| put() called on an existing key | Updates its value and marks it as most recently used, without changing the cache's size. |

### Interview Tips

Explicitly stating "hash map for O(1) lookup, doubly linked list for O(1) reordering, combined" as the design upfront, before writing any code, demonstrates the key insight clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"O(1) lookup AND O(1) reordering by recency"**, think: hash map plus doubly linked list, moving nodes to the front on access.

### Interview Follow-up Questions

- How would you implement an LFU (Least Frequently Used) cache instead, which needs a different eviction rule?
- How would you make this thread-safe for concurrent access?

### Pattern Connections

- LFU Cache, a related but more complex design problem tracking frequency instead of just recency.
- Any "O(1) lookup plus O(1) reordering" design problem, solvable via the hash map plus doubly linked list combination.

> **Complexity Summary**
> 
> The linear-scan approach costs O(n) per operation; the hash map plus doubly linked list approach costs O(1) per operation, both using O(capacity) space.

---

## 12. Final Summary

- **Pattern:** hash map (O(1) lookup) combined with a doubly linked list (O(1) reordering and eviction).
- **Core Idea:** on access, move the corresponding node to the "most recent" end of the list; when full, evict the node at the "least recent" end.
- **Time:** O(n) per operation for the linear-scan approach, O(1) for the hash map plus linked list approach.
- **Space:** O(capacity) for both.
- **Most Important Observation:** a doubly linked list is what makes O(1) reordering possible, since a plain array or singly linked list cannot remove/reinsert nodes in O(1).
- **Interview Difficulty:** a very common, must-know system-design-flavored coding interview question.
- **One line memory trick:** hash map finds the node, doubly linked list reorders it, both in O(1).

---

# Practice in the code editor

## Problem

Design a data structure that follows the constraints of a Least Recently Used (LRU) cache.

Implement the LRUCache class:
- LRUCache(int capacity) initializes the LRU cache with positive size capacity.
- int get(int key) returns the value of the key if the key exists, otherwise returns -1.
- void put(int key, int value) updates the value of the key if the key exists. Otherwise, it adds the key-value pair to the cache. If the number of keys exceeds the capacity from this operation, evict the least recently used key.

The functions get and put must each run in O(1) average time complexity.

A key becomes the most recently used key whenever it is read by a successful get or written by put, both when it is inserted and when its value is updated. A get for a missing key does not change the order. When a put adds a new key and the cache then holds more than capacity keys, the key that has gone the longest without being used is removed.

Input format: The first line contains the integer capacity. The second line contains q, the number of operations. Each of the next q lines is either "get key" or "put key value".

Output format: Print q lines, one per operation in the given order. For a get, print the returned value (-1 when the key is not in the cache). For a put, print null.

## Examples

**Example 1**

```
Input:  capacity = 2, operations = put(1,1), put(2,2), get(1), put(3,3), get(2), put(4,4), get(1), get(3), get(4)
Output: [null,null,1,null,-1,null,-1,3,4]
```

put(1,1) and put(2,2) fill the cache {1=1, 2=2}. get(1) returns 1 and makes key 1 the most recent. put(3,3) exceeds the capacity, so the least recently used key 2 is evicted, leaving {1=1, 3=3}. get(2) returns -1. put(4,4) evicts key 1, leaving {3=3, 4=4}. get(1) returns -1, get(3) returns 3 and get(4) returns 4.

## Constraints

- `1 <= capacity <= 3000`
- `0 <= key <= 10^4`
- `0 <= value <= 10^5`
- `At most 2 * 10^5 calls will be made to get and put`

## Hints

<details><summary>Hint 1</summary>

Combine a hash map (key -> node) with a doubly linked list tracking recency order.

</details>

<details><summary>Hint 2</summary>

On get/put for an existing key, move that node to the "most recent" end.

</details>

<details><summary>Hint 3</summary>

When full, evict the node at the "least recent" end from both structures.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int capacity, q;
    cin >> capacity >> q;
    cin.ignore();

    // Write your solution here.
    // Print the result of each get on its own line ("null" for put).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int capacity = sc.nextInt(), q = sc.nextInt();

        // Write your solution here.
        // Print the result of each get on its own line ("null" for put).
    }
}

```

**python**

```python
def main():
    capacity = int(input())
    q = int(input())

    # Write your solution here.
    # Print the result of each get on its own line ("null" for put).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const capacity = parseInt(data[0]);
const q = parseInt(data[1]);

// Write your solution here.
// Print the result of each get on its own line ("null" for put).

```

## Sample test cases

**Test 1**

Input:

```
2
9
put 1 1
put 2 2
get 1
put 3 3
get 2
put 4 4
get 1
get 3
get 4
```

Expected output:

```
null
null
1
null
-1
null
-1
3
4
```

