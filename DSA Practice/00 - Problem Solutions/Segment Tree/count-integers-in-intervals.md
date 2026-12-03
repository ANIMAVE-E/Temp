# Count Integers in Intervals

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: segment-tree, ordered-set, intervals · Category: Segment Tree

> Brute force to optimized: tracking every individual integer versus merged, sorted intervals with an incrementally maintained running total count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-integers-in-intervals  
Code editor: https://algorithmxlr8.io/solve-dsa/count-integers-in-intervals

## 1. Problem Statement

**Problem Summary:** Design a data structure that stores intervals of integers via add(left, right), which adds every integer from left to right, inclusive, and supports count(), which returns the total number of distinct integers currently added across all intervals.

![](../images/count-integers-in-intervals/1785408910525-424335485.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of add(left, right) and count() calls |
| Output | The result of every count() call |
| Goal | Support both operations efficiently, even over a huge integer range |
| Constraints | 1 <= left <= right <= 10^9; at most 100000 calls total |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Added ranges can overlap, and each integer must only count once | Merge overlapping (or touching) ranges, exactly like Range Module |
| count() must be answered instantly, not recomputed from scratch | Maintain a running total alongside the merged intervals, updated incrementally on each add |

---

## 3. Understand the Problem

This is Range Module's addRange operation, combined with a running count of distinct integers covered so far. Maintain a set of covered integers as merged intervals, and answer count() instantly at any time.

> **Analogy: Tracking Total Reserved Seats Across Merging Blocks**
> 
> Picture reserving blocks of seats in a large venue, where overlapping or adjacent reservations merge into a single larger block, and needing to know the total number of currently reserved seats at any moment, without re-counting from scratch every time.

![](../images/count-integers-in-intervals/1785408912320-496314484.png)

*Keep intervals merged and sorted; maintain a running total count alongside them*

---

## 4. Understand with Examples

### Example: add(2,3), count(), add(7,10), count(), add(5,8), count()

After add(2,3): count is 2. After add(7,10): count is 2+4=6. After add(5,8): [5,8] merges with [7,10] into [5,10] (since 7,8 already counted, only 5,6 are new), giving a total of 8.

---

## 5. How Should We Think?

Before tracking every individual integer, notice this is exactly Range Module's addRange, with a running total count maintained alongside the merged interval list.

> 💡 **Building the Intuition**
> 
> Observation 1: Storing covered integers as a sorted list of merged, non-overlapping intervals is compact regardless of how large the integer range is.  
>   
> Observation 2: When add(left, right) is called, only the existing intervals that OVERLAP OR TOUCH [left, right] need to merge with it; everything else stays untouched.  
>   
> Observation 3: Before merging, subtract the sizes of the intervals about to be replaced from the running total; after computing the new merged interval, add its size back in.  
>   
> Observation 4: This keeps the running total always correct, letting count() be answered in O(1) at any time.

This leads to maintaining a sorted list of merged intervals (as in Range Module), together with a running total count, updated incrementally by subtracting replaced intervals' sizes and adding the new merged interval's size on every add.

---

## 6. Brute Force Solution

Track every individual integer added in a hash set; add(left, right) inserts every integer in the range, and count() returns the set's size.

### Step by step algorithm

- add(left, right): insert every integer from left to right into a set.
- count(): return the size of the set.

**python**

```python
class CountIntervals:
    def __init__(self):
        self.covered = set()

    def add(self, left, right):
        for x in range(left, right + 1):        # insert every individual integer
            self.covered.add(x)

    def count(self):
        return len(self.covered)
```

**java**

```java
import java.util.*;

public class CountIntervals {
    Set<Integer> covered = new HashSet<>();

    void add(int left, int right) {
        for (int x = left; x <= right; x++) covered.add(x);   // insert every individual integer
    }

    int count() {
        return covered.size();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class CountIntervals {
public:
    unordered_set<int> covered;

    void add(int left, int right) {
        for (int x = left; x <= right; x++) covered.insert(x);    // insert every individual integer
    }

    int count() {
        return covered.size();
    }
};
```

### Why the code is written this way

- Every individual integer in a range is inserted directly, tracking coverage exactly.
- With ranges up to 10^9 wide, this is completely impractical, both in time and memory.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(right minus left) per add, potentially up to 10^9.  
> **Space:** O(total distinct integers covered), potentially enormous.

**Limitation:** given ranges up to 10^9 wide, tracking individual integers is entirely infeasible; a merged-interval representation (as in Range Module) is required.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why tracking individual integers is unnecessary: covered integers naturally form contiguous merged ranges, exactly as in Range Module.  
>   
> What additionally needs tracking here: a running total count of covered integers, updated incrementally rather than recomputed by summing every interval's size on each count() call.  
>   
> How add() updates the total: before merging any overlapping/touching intervals into the new one, subtract their sizes from the running total; after computing the new merged interval's size, add it back in.  
>   
> The core idea: maintain merged intervals like Range Module, plus a running total updated by exactly the size difference on every add, giving O(1) count() queries.

Maintain a sorted list of merged, non-overlapping intervals, and a running total. On add(left, right), find every existing interval overlapping or touching [left, right], subtract their sizes from the running total, merge them all with the new range into one interval, add its size to the running total, and replace them in the list. count() simply returns the running total.

---

## 9. Optimized Solution

### Dry run for add(2,3), add(7,10), add(5,8)

| Call | Intervals | Running total |
|---|---|---|
| add(2,3) | [[2,3]] | 2 |
| add(7,10) | [[2,3],[7,10]] | 2 + 4 = 6 |
| add(5,8) | [7,10] merges with new [5,8] into [5,10]; subtract 4 (old [7,10]), add 6 (new [5,10]) | 6 - 4 + 6 = 8 |

![](../images/count-integers-in-intervals/1785408915166-967052418.png)

*Optimized flow: merge intervals like Range Module, track a running total incrementally*

**python**

```python
class CountIntervals:
    def __init__(self):
        self.intervals = []           # sorted, merged, non-overlapping [left, right]
        self.total = 0

    def add(self, left, right):
        res = []
        i, n = 0, len(self.intervals)
        while i < n and self.intervals[i][1] < left - 1:
            res.append(self.intervals[i])
            i += 1
        new_left, new_right = left, right
        while i < n and self.intervals[i][0] <= right + 1:
            self.total -= self.intervals[i][1] - self.intervals[i][0] + 1   # remove the old size
            new_left = min(new_left, self.intervals[i][0])
            new_right = max(new_right, self.intervals[i][1])
            i += 1
        res.append([new_left, new_right])
        self.total += new_right - new_left + 1                              # add the new merged size
        res.extend(self.intervals[i:])
        self.intervals = res

    def count(self):
        return self.total
```

**java**

```java
import java.util.*;

public class CountIntervals {
    List<int[]> intervals = new ArrayList<>();     // sorted, merged, non-overlapping
    long total = 0;

    void add(int left, int right) {
        List<int[]> res = new ArrayList<>();
        int i = 0, n = intervals.size();
        while (i < n && intervals.get(i)[1] < left - 1) res.add(intervals.get(i++));
        int newLeft = left, newRight = right;
        while (i < n && intervals.get(i)[0] <= right + 1) {
            total -= intervals.get(i)[1] - intervals.get(i)[0] + 1;       // remove the old size
            newLeft = Math.min(newLeft, intervals.get(i)[0]);
            newRight = Math.max(newRight, intervals.get(i)[1]);
            i++;
        }
        res.add(new int[]{newLeft, newRight});
        total += newRight - newLeft + 1;                                    // add the new merged size
        while (i < n) res.add(intervals.get(i++));
        intervals = res;
    }

    int count() {
        return (int) total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class CountIntervals {
public:
    vector<pair<int,int>> intervals;    // sorted, merged, non-overlapping
    long long total = 0;

    void add(int left, int right) {
        vector<pair<int,int>> res;
        int i = 0, n = intervals.size();
        while (i < n && intervals[i].second < left - 1) res.push_back(intervals[i++]);
        int newLeft = left, newRight = right;
        while (i < n && intervals[i].first <= right + 1) {
            total -= intervals[i].second - intervals[i].first + 1;     // remove the old size
            newLeft = min(newLeft, intervals[i].first);
            newRight = max(newRight, intervals[i].second);
            i++;
        }
        res.push_back({newLeft, newRight});
        total += newRight - newLeft + 1;                                 // add the new merged size
        while (i < n) res.push_back(intervals[i++]);
        intervals = res;
    }

    int count() {
        return (int)total;
    }
};
```

### Why This Works

Since intervals are always kept merged and sorted, only a contiguous stretch of existing intervals can possibly overlap or touch a new [left, right]; subtracting exactly their combined size and adding back the new merged interval's size keeps the running total exactly correct at every step, since no integer is ever double-counted or missed. count() then answers instantly, since the total is maintained incrementally rather than recomputed.

> **Time and Space Complexity**
> 
> **Time:** O(n) per add in the worst case (n being the current number of stored intervals), O(1) per count().  
> **Space:** O(n) for the stored intervals.

---

## 10. Complexity Comparison

| Solution | add | count | Interview Recommendation |
|---|---|---|---|
| Brute force (track every integer) | O(right - left) | O(1) | Completely impractical given ranges up to 10^9. |
| Optimized (merged intervals, running total) | O(n) | O(1) | The expected answer, independent of the integer range size. |

---

## 11. Key Takeaways

Count Integers in Intervals is Range Module's merging logic plus one added twist: maintaining a running total count incrementally, so it never needs to be recomputed from the interval list.

### Common Mistakes

- Recomputing the total by summing every interval's size on each count() call, instead of maintaining it incrementally.
- Forgetting to subtract the OLD sizes of merged intervals before adding the NEW merged interval's size, causing double counting.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| add() called with a range that exactly touches an existing one | They merge into one continuous interval, sizes combined correctly. |
| No add() calls yet | count() returns 0. |

### Interview Tips

Recognizing this as Range Module with a maintained running total is the fastest path to a correct and efficient solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"does this remind you of another problem"**, think: this is Range Module's addRange, plus a running total count maintained incrementally.

### Interview Follow-up Questions

- How would you support a removeRange operation as well, decrementing the total correctly?
- How would you speed up finding the affected intervals using binary search instead of a linear scan?

### Pattern Connections

- Range Module, the direct parent pattern this problem is built on.

> **Complexity Summary**
> 
> The brute force runs add in O(right - left) time. The optimized merged-interval approach runs add in O(n) time and count in O(1). Space is O(total covered integers) for the brute force, O(n) for the optimized approach.

---

## 12. Final Summary

- **Pattern:** merged, sorted intervals (as in Range Module) with an incrementally maintained running total.
- **Core Idea:** merge overlapping/touching intervals on each add, subtracting replaced intervals' sizes and adding the new merged size to a running total, so count() is always O(1).
- **Time:** O(right - left) per add for the brute force, O(n) for the optimized approach; O(1) count() for the optimized approach.
- **Space:** O(total covered integers) for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** this is exactly Range Module, with a running total maintained alongside the merged intervals.
- **Interview Difficulty:** straightforward once recognized as Range Module with an added running count.
- **One line memory trick:** merge intervals like Range Module, track the total incrementally.

---

# Practice in the code editor

## Problem

Given an empty set of intervals, implement a data structure that can:
- Add an interval to the set of intervals.
- Count the number of integers that are present in at least one interval.

Implement the CountIntervals class:
- CountIntervals() Initializes the object with an empty set of intervals.
- void add(int left, int right) Adds the interval [left, right] to the set of intervals.
- int count() Returns the number of integers that are present in at least one interval.

Note that an interval [left, right] denotes all the integers x where left <= x <= right. Intervals may overlap, and an integer covered by several intervals is counted only once.

Input format: the first line contains q, the number of operations after construction. Each of the next q lines is either "add left right" or "count". The object starts empty.

Output format: for every count operation, print its result on its own line, in the order the operations appear. add operations print nothing.

## Examples

**Example 1**

```
Input:  ["CountIntervals", "add", "count", "add", "count", "add", "count"]
[[], [2, 3], [], [7, 10], [], [5, 8], []]
Output: [2, 6, 8]
```

add(2, 3) adds [2, 3], so count() returns 2 (integers 2 and 3). add(7, 10) adds [7, 10], so count() returns 6 (2, 3, 7, 8, 9, 10). add(5, 8) adds [5, 8], which brings in 5 and 6 while 7 and 8 were already counted, so count() returns 8.
**Example 2**

```
Input:  ["CountIntervals", "add", "count", "add", "count"]
[[], [2, 3], [], [7, 10], []]
Output: [2, 6]
```

After add(2, 3) the covered integers are 2 and 3. After add(7, 10) the covered integers are 2, 3, 7, 8, 9 and 10, so the two counts are 2 and 6.

## Constraints

- `1 <= left <= right <= 10^9`
- `At most 10^5 calls in total will be made to add and count.`
- `At least one call will be made to count.`

## Hints

<details><summary>Hint 1</summary>

This is Range Module's addRange operation: merge overlapping or touching intervals.

</details>

<details><summary>Hint 2</summary>

Maintain a running total count, updated by subtracting replaced intervals' sizes and adding the new merged size.

</details>

<details><summary>Hint 3</summary>

count() simply returns the running total, in O(1).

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
    // For q operations, each "add left right" (no output) or "count" (print the
    // total), implement the interval counter.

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
        // For q operations, each "add left right" (no output) or "count" (print the
        // total), implement the interval counter.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # For q operations, each "add left right" (no output) or "count" (print the
    # total), implement the interval counter.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// For q operations, each "add left right" (no output) or "count" (print the
// total), implement the interval counter.

```

## Sample test cases

**Test 1**

Input:

```
4
add 2 3
count
add 7 10
count
```

Expected output:

```
2
6
```

