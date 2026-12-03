# Range Module

Difficulty: **Advanced** · Level 1 · 12 min read · Tags: design, ordered-set, intervals · Category: Bst Ordered Set

> Brute force to optimized: tracking every individual number directly versus a sorted list of merged, non-overlapping ranges.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/range-module  
Code editor: https://algorithmxlr8.io/solve-dsa/range-module

## 1. Problem Statement

**Problem Summary:** Design a Range Module that tracks ranges of numbers, supporting addRange(left, right), which adds the half-open range [left, right) to the tracked numbers; queryRange(left, right), which returns true only if every number in [left, right) is currently being tracked; and removeRange(left, right), which stops tracking every number in [left, right).

![](../images/range-module/1785405795151-428263160.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of addRange, removeRange, and queryRange calls |
| Output | The result of every queryRange call |
| Goal | Support all three operations efficiently, even over a huge numeric range |
| Constraints | 0 <= left < right <= 10^9; up to 10000 calls total |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The tracked numbers form contiguous ranges, over a potentially huge domain | Represent tracked numbers as a sorted list of merged, non-overlapping ranges, not individual numbers |
| Ranges must be merged (on add) or split (on remove) at their boundaries | Binary search to quickly find which existing ranges are affected by a new operation |

---

## 3. Understand the Problem

Maintain a set of tracked numbers, described compactly as ranges rather than individual values (since the domain can be up to a billion). Support adding a range (merging with anything it overlaps or touches), removing a range (splitting any overlapping range at the boundary), and querying whether an entire range is fully tracked.

> **Analogy: Managing Which Sections of a Highway Are Under Construction**
> 
> Picture tracking which stretches of a very long highway are currently closed for construction. Instead of marking every individual mile marker, it is far more efficient to store just the list of closed STRETCHES, merging newly closed sections into existing ones, and splitting a stretch when part of it reopens.

![](../images/range-module/1785405797071-526707090.png)

*Keeping ranges merged and sorted lets binary search find affected ranges directly*

---

## 4. Understand with Examples

### Example: addRange(10,20), removeRange(14,16), queryRange(10,14), queryRange(13,15), queryRange(16,17)

After adding [10,20) and removing [14,16), the tracked ranges become [10,14) and [16,20). queryRange(10,14) is true (fully within [10,14)); queryRange(13,15) is false (15 falls in the removed gap); queryRange(16,17) is true (fully within [16,20)).

---

## 5. How Should We Think?

Before tracking every individual number, notice that tracked numbers naturally form contiguous ranges, and operations only ever need to touch the ranges near the operation's boundaries.

> 💡 **Building the Intuition**
> 
> Observation 1: Maintaining a sorted list of merged, non-overlapping ranges is a compact representation regardless of how large the numeric domain is.  
>   
> Observation 2: Adding a range only affects existing ranges that overlap or touch it; everything else in the list stays untouched.  
>   
> Observation 3: Removing a range only affects existing ranges that overlap it, potentially splitting one into two pieces (if the removed range sits strictly inside it) or trimming an edge.  
>   
> Observation 4: A query only needs to check whether some single existing range fully contains the queried range, findable directly since the list is sorted.

This leads to representing tracked numbers as a sorted list of ranges, and implementing each operation as a scan (or binary search) that only touches the handful of ranges actually affected.

---

## 6. Brute Force Solution

Conceptually, track every individual number using a set. addRange inserts every number in the range; removeRange deletes every number in the range; queryRange checks every number in the range is present.

### Step by step algorithm

- Maintain a set of every individually tracked number.
- addRange(left, right): insert every integer from left to right minus 1 into the set.
- removeRange(left, right): delete every integer from left to right minus 1 from the set.
- queryRange(left, right): check that every integer from left to right minus 1 is present in the set.

![](../images/range-module/1785405798833-940212382.png)

*Brute force flow: track and manipulate every individual number directly*

**python**

```python
class RangeModule:
    def __init__(self):
        self.tracked = set()

    def add_range(self, left, right):
        for x in range(left, right):           # mark every individual number
            self.tracked.add(x)

    def query_range(self, left, right):
        return all(x in self.tracked for x in range(left, right))   # check every individual number

    def remove_range(self, left, right):
        for x in range(left, right):            # unmark every individual number
            self.tracked.discard(x)
```

**java**

```java
import java.util.*;

public class RangeModule {
    Set<Integer> tracked = new HashSet<>();

    void addRange(int left, int right) {
        for (int x = left; x < right; x++) tracked.add(x);      // mark every individual number
    }

    boolean queryRange(int left, int right) {
        for (int x = left; x < right; x++) if (!tracked.contains(x)) return false;  // check every number
        return true;
    }

    void removeRange(int left, int right) {
        for (int x = left; x < right; x++) tracked.remove(x);    // unmark every individual number
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class RangeModule {
public:
    unordered_set<int> tracked;

    void addRange(int left, int right) {
        for (int x = left; x < right; x++) tracked.insert(x);        // mark every individual number
    }

    bool queryRange(int left, int right) {
        for (int x = left; x < right; x++) if (!tracked.count(x)) return false;  // check every number
        return true;
    }

    void removeRange(int left, int right) {
        for (int x = left; x < right; x++) tracked.erase(x);          // unmark every individual number
    }
};
```

### Why the code is written this way

- Every operation directly touches every individual number in its range, using a hash set for membership.
- This is correct, but with ranges potentially spanning up to a billion numbers, iterating over every one is completely impractical.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(right minus left) per operation, potentially up to a billion per call.  
> **Space:** O(total tracked numbers), potentially enormous.

**Limitation:** tracked numbers are almost always contiguous, so representing and manipulating them one at a time is wildly wasteful; a range-based representation is required for the given constraints.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why tracking individual numbers is unnecessary: tracked (or untracked) numbers naturally group into contiguous ranges, and an operation on a range only interacts with a handful of EXISTING ranges near its boundaries.  
>   
> What structure captures this compactly: a sorted list of merged, non-overlapping [start, end) ranges.  
>   
> How addRange works: find every existing range that overlaps or touches [left, right), merge them all together with the new range into one combined range, and replace them with that single merged range.  
>   
> How removeRange works: find every existing range that overlaps [left, right), and for each, keep whatever portion falls outside [left, right), which may split one range into two, trim one edge, or remove it entirely.  
>   
> How queryRange works: find whether some single existing range fully contains [left, right).  
>   
> The core idea: maintain a sorted list of merged ranges, and implement each operation by scanning (or binary searching) only the ranges actually affected.

Keep tracked numbers as a sorted list of non-overlapping ranges. For addRange, merge every overlapping or touching range with the new one into a single combined range. For removeRange, keep only the portions of overlapping ranges that fall outside the removed range, splitting where needed. For queryRange, check whether one existing range fully contains the query.

---

## 9. Optimized Solution

### Dry run for addRange(10,20), removeRange(14,16)

| Operation | Ranges before | Ranges after |
|---|---|---|
| addRange(10,20) | [] | [[10,20)] |
| removeRange(14,16) | [[10,20)] | [[10,14), [16,20)] (the middle is cut out) |

![](../images/range-module/1785405800533-444361809.png)

*Optimized flow: merge on add, split on remove, check containment on query*

**python**

```python
class RangeModule:
    def __init__(self):
        self.ranges = []          # sorted, merged, non-overlapping [start, end) pairs

    def add_range(self, left, right):
        res, i, n = [], 0, len(self.ranges)
        while i < n and self.ranges[i][1] < left:
            res.append(self.ranges[i]); i += 1
        new_left, new_right = left, right
        while i < n and self.ranges[i][0] <= right:      # merge every overlapping/touching range
            new_left = min(new_left, self.ranges[i][0])
            new_right = max(new_right, self.ranges[i][1])
            i += 1
        res.append([new_left, new_right])
        res.extend(self.ranges[i:])
        self.ranges = res

    def query_range(self, left, right):
        for s, e in self.ranges:
            if s <= left and right <= e:
                return True
            if s > left:
                break
        return False

    def remove_range(self, left, right):
        res = []
        for s, e in self.ranges:
            if e <= left or s >= right:
                res.append([s, e])            # untouched by the removal
                continue
            if s < left:
                res.append([s, left])           # keep the left remainder
            if e > right:
                res.append([right, e])          # keep the right remainder
        self.ranges = res
```

**java**

```java
import java.util.*;

public class RangeModule {
    List<int[]> ranges = new ArrayList<>();    // sorted, merged, non-overlapping [start, end)

    void addRange(int left, int right) {
        List<int[]> res = new ArrayList<>();
        int i = 0, n = ranges.size();
        while (i < n && ranges.get(i)[1] < left) res.add(ranges.get(i++));
        int newLeft = left, newRight = right;
        while (i < n && ranges.get(i)[0] <= right) {           // merge every overlapping/touching range
            newLeft = Math.min(newLeft, ranges.get(i)[0]);
            newRight = Math.max(newRight, ranges.get(i)[1]);
            i++;
        }
        res.add(new int[]{newLeft, newRight});
        while (i < n) res.add(ranges.get(i++));
        ranges = res;
    }

    boolean queryRange(int left, int right) {
        for (int[] r : ranges) {
            if (r[0] <= left && right <= r[1]) return true;
            if (r[0] > left) break;
        }
        return false;
    }

    void removeRange(int left, int right) {
        List<int[]> res = new ArrayList<>();
        for (int[] r : ranges) {
            if (r[1] <= left || r[0] >= right) { res.add(r); continue; }   // untouched
            if (r[0] < left) res.add(new int[]{r[0], left});                 // left remainder
            if (r[1] > right) res.add(new int[]{right, r[1]});               // right remainder
        }
        ranges = res;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class RangeModule {
public:
    vector<pair<int,int>> ranges;   // sorted, merged, non-overlapping [start, end)

    void addRange(int left, int right) {
        vector<pair<int,int>> res;
        int i = 0, n = ranges.size();
        while (i < n && ranges[i].second < left) res.push_back(ranges[i++]);
        int newLeft = left, newRight = right;
        while (i < n && ranges[i].first <= right) {              // merge every overlapping/touching range
            newLeft = min(newLeft, ranges[i].first);
            newRight = max(newRight, ranges[i].second);
            i++;
        }
        res.push_back({newLeft, newRight});
        while (i < n) res.push_back(ranges[i++]);
        ranges = res;
    }

    bool queryRange(int left, int right) {
        for (auto& r : ranges) {
            if (r.first <= left && right <= r.second) return true;
            if (r.first > left) break;
        }
        return false;
    }

    void removeRange(int left, int right) {
        vector<pair<int,int>> res;
        for (auto& r : ranges) {
            if (r.second <= left || r.first >= right) { res.push_back(r); continue; }  // untouched
            if (r.first < left) res.push_back({r.first, left});                           // left remainder
            if (r.second > right) res.push_back({right, r.second});                        // right remainder
        }
        ranges = res;
    }
};
```

### Why This Works

Keeping ranges merged and sorted means addRange only needs to absorb the handful of existing ranges that overlap or touch the new one, replacing them with a single combined range. removeRange only needs to trim or split the handful of ranges overlapping the removed portion, keeping whatever falls outside it. queryRange only needs to find whether one existing range fully covers the query, since ranges never overlap each other. None of these operations ever need to look at, or touch, ranges far from the operation's boundaries.

> **Time and Space Complexity**
> 
> **Time:** O(n) per operation, where n is the number of currently stored ranges (O(log n) to locate the boundary with binary search, though a full scan is also acceptable given the constraints).  
> **Space:** O(n) for the stored ranges, always at most proportional to the number of operations performed.

---

## 10. Complexity Comparison

| Solution | Time per operation | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (track every individual number) | O(right - left), up to 10^9 | O(total tracked numbers) | Completely impractical given the problem's constraints. |
| Optimized (sorted, merged range list) | O(n), n = number of stored ranges | O(n) | The expected answer, independent of the numeric domain size. |

---

## 11. Key Takeaways

Range Module is a strong example of representing state compactly by its STRUCTURE (contiguous ranges) rather than its raw contents (individual numbers), a technique essential whenever the domain is far too large to enumerate directly.

### Common Mistakes

- Forgetting these are half-open ranges [left, right), which affects exactly how touching (not overlapping) ranges should be merged or split.
- Not correctly splitting a range into TWO pieces when a removal falls strictly inside it.
- Breaking early in queryRange incorrectly, missing that only one single range needs to fully contain the query, not multiple ranges combined.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| addRange called with a range that exactly touches an existing one | They should merge into a single continuous range. |
| removeRange removing a range that exactly matches an existing tracked range | That range disappears entirely from the list. |

### Interview Tips

Explicitly stating that the domain size (up to a billion) rules out tracking individual numbers, and that ranges must be the unit of storage, sets up the correct approach immediately.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the range can be up to a billion, how do you track it"**, think: store merged, non-overlapping ranges, not individual numbers.

### Interview Follow-up Questions

- How would you speed up finding the affected ranges using binary search instead of a linear scan?
- How would you support a "count total tracked numbers" query efficiently?

### Pattern Connections

- Any interval-merging problem (like Merge Intervals) applied here in a dynamic, repeatedly-updated setting.
- Segment trees over compressed coordinates, an alternative structure for the same kind of range tracking, often used when queries need to be even faster.

> **Complexity Summary**
> 
> The brute force runs in O(right - left) time per operation, up to 10^9. The optimized merged-range-list approach runs in O(n) time per operation, where n is the number of stored ranges, independent of the numeric domain.

---

## 12. Final Summary

- **Pattern:** representing tracked state as a sorted list of merged, non-overlapping ranges instead of individual values.
- **Core Idea:** addRange merges overlapping/touching ranges into one; removeRange keeps only the portions outside the removed range, splitting where needed; queryRange checks for a single fully-containing range.
- **Time:** O(right - left) per operation for the brute force, O(n) (number of stored ranges) for the optimized approach.
- **Space:** O(total tracked numbers) for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** tracked numbers are naturally contiguous; storing ranges instead of individual values makes every operation independent of the domain size.
- **Interview Difficulty:** the range-splitting and merging logic requires careful boundary handling, but the core idea is a natural fit once the domain size rules out per-number tracking.
- **One line memory trick:** store merged ranges, not numbers; merge on add, split on remove.

---

# Practice in the code editor

## Problem

A Range Module is a module that tracks ranges of numbers. Design a data structure to track the ranges represented as half-open intervals and query about them.

A half-open interval [left, right) denotes all the real numbers x where left <= x < right.

Implement the RangeModule class:
- RangeModule() Initializes the object of the data structure.
- void addRange(int left, int right) Adds the half-open interval [left, right), tracking every real number in that interval. Adding an interval that partially overlaps currently tracked numbers should add any numbers in the interval [left, right) that are not already tracked.
- boolean queryRange(int left, int right) Returns true if every real number in the interval [left, right) is currently being tracked, and false otherwise.
- void removeRange(int left, int right) Stops tracking every real number currently being tracked in the half-open interval [left, right).

Because the intervals are half-open, adjacent intervals such as [10, 14) and [14, 20) together track all of [10, 20) with no gap. Removing [14, 16) from [10, 20) stops tracking 14 but keeps 16 tracked. A queryRange is true only when the whole interval is covered, so a single untracked point inside it makes the answer false.

Input format: the first line contains q, the number of operations. Each of the next q lines contains an operation name (addRange, removeRange or queryRange) followed by the two integers left and right. The module starts with nothing tracked.

Output format: for each queryRange operation, in the given order, print true or false on its own line. addRange and removeRange print nothing.

## Examples

**Example 1**

```
Input:  operations = ["addRange","removeRange","queryRange","queryRange","queryRange"], arguments = [[10,20],[14,16],[10,14],[13,15],[16,17]]
Output: [true,false,true]
```

After addRange(10, 20) and removeRange(14, 16) the tracked numbers are [10, 14) and [16, 20). queryRange(10, 14) is true because every number in [10, 14) is tracked. queryRange(13, 15) is false because numbers like 14 and 14.03 are not tracked. queryRange(16, 17) is true because 16 is still tracked: removeRange(14, 16) stopped just before 16.

## Constraints

- `1 <= left < right <= 10^9`
- `At most 10^4 calls will be made to addRange, queryRange, and removeRange`

## Hints

<details><summary>Hint 1</summary>

Store tracked numbers as a sorted list of merged, non-overlapping ranges, not individual numbers.

</details>

<details><summary>Hint 2</summary>

addRange merges every overlapping or touching range with the new one.

</details>

<details><summary>Hint 3</summary>

removeRange keeps only the parts of overlapping ranges that fall outside the removed range, splitting a range into two if needed.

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
    // For q operations, each "addRange l r", "removeRange l r" (no output),
    // or "queryRange l r" (print true/false), implement the range module.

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
        // For q operations, each "addRange l r", "removeRange l r" (no output),
        // or "queryRange l r" (print true/false), implement the range module.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # For q operations, each "addRange l r", "removeRange l r" (no output),
    # or "queryRange l r" (print true/false), implement the range module.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// For q operations, each "addRange l r", "removeRange l r" (no output),
// or "queryRange l r" (print true/false), implement the range module.

```

## Sample test cases

**Test 1**

Input:

```
5
addRange 10 20
removeRange 14 16
queryRange 10 14
queryRange 13 15
queryRange 16 17
```

Expected output:

```
true
false
true
```

