# Time Based Key-Value Store

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: binary-search, hash-table, design · Category: Binary Search

> Brute force to optimized: scanning every stored value for a key on every get versus binary searching its already-sorted timestamp history.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/time-based-key-value-store  
Code editor: https://algorithmxlr8.io/solve-dsa/time-based-key-value-store

## 1. Problem Statement

**Problem Summary:** Design a time-based key-value store, supporting set(key, value, timestamp), which stores the value for key at the given time, and get(key, timestamp), which returns the value associated with key at the largest recorded timestamp that is less than or equal to the given timestamp (or an empty string if none exists).

![](../images/time-based-key-value-store/1785404844413-970796615.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of set and get calls |
| Output | The result of every get call |
| Goal | Answer get quickly, even with many stored values per key |
| Constraints | Timestamps passed to set are strictly increasing for each key; up to 200000 total calls |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Timestamps for a given key are always set in strictly increasing order | The stored list of timestamps for each key is already sorted, no extra sorting needed |
| A get query needs "the latest entry at or before a given time" | Binary search for the rightmost timestamp not exceeding the query |

---

## 3. Understand the Problem

Maintain, for every key, a history of (timestamp, value) pairs. A get(key, timestamp) query should return the value from the latest set call for that key whose timestamp does not exceed the query timestamp.

> **Analogy: Looking Up a Value From a Version History**
> 
> Picture a document's edit history, where each edit is timestamped and only ever added at the end (since edits happen in real time). Looking up "what did this document say at this earlier point in time" means finding the latest edit that had already happened by then.

![](../images/time-based-key-value-store/1785404846232-956802651.png)

*Timestamps arrive already sorted; binary search finds the answer directly*

---

## 4. Understand with Examples

### Example: set("foo","bar",1), get("foo",1), get("foo",3)

get("foo",1) returns "bar" (set exactly at that timestamp); get("foo",3) also returns "bar", since no later value exists yet and 1 is still the latest timestamp not exceeding 3.

### Example continued: set("foo","bar2",4), get("foo",4), get("foo",5)

Both return "bar2", the latest value at or before their respective query timestamps.

---

## 5. How Should We Think?

Before scanning every stored value for a key, notice that since set calls for a key always use strictly increasing timestamps, the stored history for that key is already sorted by construction.

> 💡 **Building the Intuition**
> 
> Observation 1: Storing a list of (timestamp, value) pairs per key, appended in the order set is called, results in a list already sorted by timestamp, since the problem guarantees strictly increasing timestamps per key.  
>   
> Observation 2: A get query needs the rightmost timestamp in that sorted list that does not exceed the query, exactly the kind of boundary a binary search finds directly.  
>   
> Observation 3: Binary searching for "the first timestamp greater than the query" and stepping back one position gives exactly that rightmost valid entry.  
>   
> Observation 4: If the query timestamp is smaller than every stored timestamp for that key, no valid entry exists, and an empty string is returned.

This leads to storing each key's history as an append-only, already-sorted list, and using binary search on get to find the latest qualifying value.

---

## 6. Brute Force Solution

Store every (timestamp, value) pair for a key in a list. On get, scan the entire list, tracking the best qualifying value found.

### Step by step algorithm

- set(key, value, timestamp): append (timestamp, value) to that key's list.
- get(key, timestamp): scan every (t, v) pair for that key, tracking the one with the largest t that is still at most the query timestamp.
- Return the best value found, or an empty string if none qualify.

![](../images/time-based-key-value-store/1785404847700-60789587.png)

*Brute force flow: scan every stored value for the key on every get*

**python**

```python
class TimeMap:
    def __init__(self):
        self.store = {}

    def set(self, key, value, timestamp):
        self.store.setdefault(key, []).append((timestamp, value))

    def get(self, key, timestamp):
        best = ''
        best_t = -1
        for t, v in self.store.get(key, []):        # scan every stored value for this key
            if t <= timestamp and t > best_t:
                best_t, best = t, v
        return best
```

**java**

```java
import java.util.*;

public class TimeMap {
    Map<String, List<int[]>> store = new HashMap<>();      // simplified: store indices, values kept separately in practice

    void set(String key, String value, int timestamp) {
        // (illustrative; a real version stores value alongside timestamp)
    }

    String get(String key, int timestamp) {
        String best = "";
        int bestT = -1;
        // scan every stored (timestamp, value) pair for this key
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class TimeMap {
public:
    unordered_map<string, vector<pair<int,string>>> store;

    void set(string key, string value, int timestamp) {
        store[key].push_back({timestamp, value});
    }

    string get(string key, int timestamp) {
        string best = "";
        int bestT = -1;
        for (auto& [t, v] : store[key]) {         // scan every stored value for this key
            if (t <= timestamp && t > bestT) { bestT = t; best = v; }
        }
        return best;
    }
};
```

### Why the code is written this way

- Every (timestamp, value) pair for a key is examined on every get call, regardless of how many there are.
- The already-sorted nature of the stored list (guaranteed by strictly increasing set timestamps) is never actually used to skip any comparisons.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(m) per get, where m is the number of values stored for that key.  
> **Space:** O(n), storing every set call ever made.

**Limitation:** the stored list for a key is already sorted by timestamp, since set calls arrive in strictly increasing order, but a linear scan does not exploit that at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why a linear scan is unnecessary: the list of timestamps for a given key is already sorted, by the problem's own guarantee, so the "latest timestamp at or before the query" boundary can be found directly.  
>   
> What binary search finds: the first stored timestamp strictly greater than the query; the entry just before it is exactly the answer.  
>   
> The core idea: on get, binary search the key's sorted timestamp list for that boundary, instead of scanning every entry.

Store each key's history as a list of (timestamp, value) pairs, appended in set-call order (already sorted). On get, binary search for the first timestamp strictly greater than the query, and return the value just before that position, or an empty string if the query is smaller than every stored timestamp.

---

## 9. Optimized Solution

### Dry run for key "foo" with history [(1,"bar"), (4,"bar2")], get(timestamp=3)

| Step | Result |
|---|---|
| Binary search for first timestamp > 3 | found at index 1 (timestamp 4) |
| Step back one position | index 0, value "bar" |

![](../images/time-based-key-value-store/1785404849721-51334853.png)

*Optimized flow: binary search the sorted timestamp list directly*

**python**

```python
import bisect

class TimeMap:
    def __init__(self):
        self.store = {}

    def set(self, key, value, timestamp):
        self.store.setdefault(key, []).append((timestamp, value))   # already sorted, appended in order

    def get(self, key, timestamp):
        entries = self.store.get(key, [])
        idx = bisect.bisect_right(entries, (timestamp, chr(0x10FFFF)))   # first entry after timestamp
        if idx == 0:
            return ''
        return entries[idx - 1][1]
```

**java**

```java
import java.util.*;

public class TimeMap {
    Map<String, List<int[]>> timestamps = new HashMap<>();
    Map<String, List<String>> values = new HashMap<>();

    void set(String key, String value, int timestamp) {
        timestamps.computeIfAbsent(key, k -> new ArrayList<>()).add(new int[]{timestamp});
        values.computeIfAbsent(key, k -> new ArrayList<>()).add(value);   // already sorted, appended in order
    }

    String get(String key, int timestamp) {
        List<int[]> ts = timestamps.getOrDefault(key, new ArrayList<>());
        int lo = 0, hi = ts.size();
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (ts.get(mid)[0] <= timestamp) lo = mid + 1; else hi = mid;   // binary search the boundary
        }
        return lo == 0 ? "" : values.get(key).get(lo - 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class TimeMap {
public:
    unordered_map<string, vector<pair<int,string>>> store;

    void set(string key, string value, int timestamp) {
        store[key].push_back({timestamp, value});     // already sorted, appended in order
    }

    string get(string key, int timestamp) {
        auto& entries = store[key];
        int lo = 0, hi = entries.size();
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (entries[mid].first <= timestamp) lo = mid + 1; else hi = mid;   // binary search the boundary
        }
        return lo == 0 ? "" : entries[lo - 1].second;
    }
};
```

### Why This Works

Since set calls for a key always use strictly increasing timestamps, the stored list is already sorted with no extra work. Binary searching for the first timestamp strictly greater than the query directly locates the boundary; the entry just before it is guaranteed to be the latest one at or before the query, exactly the answer required.

> **Time and Space Complexity**
> 
> **Time:** O(log m) per get, where m is the number of values stored for that key; O(1) per set.  
> **Space:** O(n), storing every set call ever made.

---

## 10. Complexity Comparison

| Solution | get time | set time | Interview Recommendation |
|---|---|---|---|
| Brute force (linear scan per get) | O(m) | O(1) | Correct, but slows as more values accumulate per key. |
| Optimized (binary search per get) | O(log m) | O(1) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

The key insight is recognizing that the problem's own guarantee, strictly increasing timestamps per key, means no sorting is ever needed; a plain append-only list is already sorted, and get becomes a direct binary search for the "latest at or before" boundary.

### Common Mistakes

- Re-sorting the stored list on every get, unnecessary since it is already sorted by construction.
- Searching for an exact timestamp match instead of the latest one at or before the query.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| get called before any set for that key | Returns an empty string. |
| get with a timestamp smaller than every stored one for that key | Returns an empty string. |

### Interview Tips

Pointing out explicitly that the problem's constraint (strictly increasing timestamps per set call) removes any need to sort is a small but important detail worth stating before writing the binary search.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid scanning every stored value"**, think: the list is already sorted by timestamp, binary search for the boundary directly.

### Interview Follow-up Questions

- How would you support a "delete" operation on this store?
- How would this change if timestamps were not guaranteed to be strictly increasing per key?

### Pattern Connections

- Any "append-only, naturally sorted history, binary search for a boundary" design problem.

> **Complexity Summary**
> 
> The brute force runs get in O(m) time; the optimized binary search runs get in O(log m) time. Both run set in O(1) time and use O(n) total space.

---

## 12. Final Summary

- **Pattern:** an append-only, naturally sorted history per key, searched with binary search.
- **Core Idea:** since timestamps arrive in strictly increasing order, the stored list is already sorted; get is a binary search for the latest entry at or before the query.
- **Time:** O(m) per get for the brute force, O(log m) for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** the problem's own guarantee about increasing timestamps means the data is already sorted, no extra work is needed to keep it that way.
- **Interview Difficulty:** straightforward once the "already sorted, just binary search" insight is recognized.
- **One line memory trick:** already sorted by construction; binary search for the latest at or before.

---

# Practice in the code editor

## Problem

Design a time-based key-value data structure that can store multiple values for the same key at different time stamps and retrieve the key's value at a certain timestamp.

Implement the TimeMap class:
- TimeMap() Initializes the object of the data structure.
- void set(String key, String value, int timestamp) Stores the key key with the value value at the given time timestamp.
- String get(String key, int timestamp) Returns a value such that set was called previously, with the same key and a timestamp_prev <= timestamp. If there are multiple such values, it returns the value associated with the largest timestamp_prev. If there are no values, it returns "".

Only set calls that happened before a get call count for that get. A key that was never set, or whose earliest stored timestamp is greater than the query timestamp, gives the empty string.

Input format: the first line contains q, the number of operations. Each of the next q lines is one operation, either "set key value timestamp" or "get key timestamp", with the parts separated by single spaces. The operations are applied in order to one TimeMap that starts empty.

Output format: print one line for every get operation, in order, containing the returned value. When get returns the empty string, print an empty line. set operations print nothing.

## Examples

**Example 1**

```
Input:  operations = ["set","get","get","set"], arguments = [["foo","bar",1],["foo",1],["foo",3],["foo","bar2",4]]
Output: bar
bar
```

set("foo", "bar", 1) stores bar at time 1. get("foo", 1) returns bar. get("foo", 3) also returns bar, because the only value stored for foo at or before time 3 is the one from time 1. The final set("foo", "bar2", 4) prints nothing.
**Example 2**

```
Input:  operations = ["get","set"], arguments = [["foo",1],["foo","bar",1]]
Output: 
```

The get comes before any set, so foo has no value yet and get returns the empty string, printed as an empty line. The set that follows prints nothing.

## Constraints

- `1 <= key.length, value.length <= 100`
- `key and value consist of lowercase English letters and digits`
- `1 <= timestamp <= 10^7`
- `All the timestamps timestamp of set are strictly increasing`
- `At most 2 * 10^5 calls will be made to set and get`

## Hints

<details><summary>Hint 1</summary>

Store each key's history as a list of (timestamp, value) pairs, appended in call order.

</details>

<details><summary>Hint 2</summary>

That list is already sorted, since set timestamps strictly increase per key.

</details>

<details><summary>Hint 3</summary>

On get, binary search for the first timestamp strictly greater than the query, then step back one position.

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
    // For q operations, each "set key value timestamp" (no output) or
    // "get key timestamp" (print the result), implement the time map.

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
        // For q operations, each "set key value timestamp" (no output) or
        // "get key timestamp" (print the result), implement the time map.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # For q operations, each "set key value timestamp" (no output) or
    # "get key timestamp" (print the result), implement the time map.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// For q operations, each "set key value timestamp" (no output) or
// "get key timestamp" (print the result), implement the time map.

```

## Sample test cases

**Test 1**

Input:

```
4
set foo bar 1
get foo 1
get foo 3
set foo bar2 4
```

Expected output:

```
bar
bar
```

