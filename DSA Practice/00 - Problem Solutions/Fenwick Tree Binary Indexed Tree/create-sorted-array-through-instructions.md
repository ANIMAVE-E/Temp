# Create Sorted Array through Instructions

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: fenwick-tree, array, binary-search · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: replacing a physically shifted sorted array with a value-indexed Fenwick tree for fast smaller/greater counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/create-sorted-array-through-instructions  
Code editor: https://algorithmxlr8.io/solve-dsa/create-sorted-array-through-instructions

## 1. Problem Statement

**Problem Summary:** Given an array instructions, you insert its values one at a time into a growing array named "nums", always keeping nums sorted (using an insertion-sort style process). The cost of inserting instructions[i] is the MINIMUM of (the count of already-placed elements strictly less than it) and (the count of already-placed elements strictly greater than it). Return the total cost of all insertions, modulo 10^9 + 7.

![](../images/create-sorted-array-through-instructions/1785415157661-991523451.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | instructions, an array of integers to insert one at a time |
| Output | Total insertion cost, summed over every insertion, modulo 10^9 + 7 |
| Goal | Efficiently count smaller/larger already-placed elements at every insertion step |
| Constraints | 1 <= instructions.length <= 10^5, 1 <= instructions[i] <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Count of elements less than / greater than X among elements seen so far" | A Fenwick tree (Binary Indexed Tree) over the value range, tracking counts as elements are added |
| Values bounded by a fixed range (1 to 10^5) | The value itself can be used directly as a Fenwick tree index |

---

## 3. Understand the Problem

Process instructions one value at a time. Before adding each value to the growing sorted collection, count how many already-placed values are smaller and how many are larger, add the smaller of those two counts to a running total, then add the current value to the collection.

> **Analogy: Sorting Playing Cards into Your Hand**
> 
> Picture picking up cards one at a time and inserting each into a sorted hand. Each time, you glance at how many cards in your hand so far are lower, and how many are higher, and jot down whichever count is smaller before sliding the new card into place.

![](../images/create-sorted-array-through-instructions/1785415159505-909834639.png)

*For each new value, count smaller and larger already-placed values, and add the smaller count*

---

## 4. Understand with Examples

### Example: instructions = [1, 5, 6, 2]

Total cost is 1. Insert 1 (cost 0, nothing placed yet), insert 5 (cost 0, one smaller, zero larger), insert 6 (cost 0, two smaller, zero larger), insert 2 (cost 1, one smaller [the 1], two larger [5 and 6], min is 1).

---

## 5. How Should We Think?

Before jumping to any structure, notice the calculation needed at each step is exactly a "how many placed values are less than X" and "how many are greater than X" query, repeated after every insertion, which is the signature of a Fenwick tree over the value range.

> 💡 **Building the Intuition**
> 
> Observation 1: A naive approach could maintain an actual sorted array and binary-search for the insertion point each time, then count directly from that point, correct, but each insertion into an array costs O(n) to shift elements.  
>   
> Observation 2: What is actually needed is just COUNTS, not the physical sorted array itself: count of already-placed values less than x, and count of already-placed values greater than x.  
>   
> Observation 3: A Fenwick tree indexed by VALUE (from 1 to the maximum instruction value) can answer "how many values <= x have been placed so far" via a prefix-sum query in O(log maxV), and can register a new placement in O(log maxV) as well.  
>   
> Observation 4: less = prefix(x-1); greater = (number of elements placed before this one) - prefix(x) (values placed so far that are NOT <= x); add min(less, greater) to the running cost, then mark x as placed.

This leads to a Fenwick tree indexed by value, giving O(log maxV) per insertion for both the count query and the update, instead of O(n) per insertion with a physically shifted sorted array.

---

## 6. Brute Force Solution

Maintain an actual sorted list. For each new value, binary-search for its insertion point, count smaller/larger directly from that point, then insert it (shifting elements).

### Step by step algorithm

- Maintain a sorted list of values placed so far.
- For each new value x, binary-search for the insertion index.
- The insertion index directly gives the count of smaller values; count of larger values is (list length - insertion index for the rightmost equal position).
- Add the minimum of these two counts to the total cost, then insert x into the sorted list.

**python**

```python
import bisect

def create_sorted_array(instructions):
    MOD = 10**9 + 7
    sorted_list = []
    cost = 0
    for x in instructions:
        less = bisect.bisect_left(sorted_list, x)          # count strictly smaller
        greater = len(sorted_list) - bisect.bisect_right(sorted_list, x)  # count strictly greater
        cost += min(less, greater)
        sorted_list.insert(less, x)                          # O(n) shift
    return cost % MOD
```

**java**

```java
import java.util.*;

public class Main {
    static int createSortedArray(int[] instructions) {
        long MOD = 1_000_000_007L, cost = 0;
        List<Integer> sorted = new ArrayList<>();
        for (int x : instructions) {
            int less = lowerBound(sorted, x);
            int greater = sorted.size() - upperBound(sorted, x);
            cost += Math.min(less, greater);
            sorted.add(less, x);                             // O(n) shift
        }
        return (int) (cost % MOD);
    }
    static int lowerBound(List<Integer> a, int x) {
        int lo = 0, hi = a.size();
        while (lo < hi) { int mid = (lo + hi) / 2; if (a.get(mid) < x) lo = mid + 1; else hi = mid; }
        return lo;
    }
    static int upperBound(List<Integer> a, int x) {
        int lo = 0, hi = a.size();
        while (lo < hi) { int mid = (lo + hi) / 2; if (a.get(mid) <= x) lo = mid + 1; else hi = mid; }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int createSortedArray(vector<int>& instructions) {
    long long MOD = 1000000007, cost = 0;
    vector<int> sorted_list;
    for (int x : instructions) {
        int less = lower_bound(sorted_list.begin(), sorted_list.end(), x) - sorted_list.begin();
        int greater = sorted_list.end() - upper_bound(sorted_list.begin(), sorted_list.end(), x);
        cost += min(less, greater);
        sorted_list.insert(sorted_list.begin() + less, x);   // O(n) shift
    }
    return cost % MOD;
}
```

### Why the code is written this way

- Binary search quickly finds where a value would fit, but the actual insertion into the array still costs O(n) because later elements must shift.
- This is correct, but degrades to O(n squared) overall when many insertions happen.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) worst case, O(log n) search but O(n) shift per insertion.  
> **Space:** O(n) for the sorted list.

**Limitation:** the physical array shift on every insertion is unnecessary; only COUNTS of smaller/larger values are needed, and a Fenwick tree can maintain and query those counts directly without ever physically shifting anything.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the physical array is unnecessary: the cost only depends on counts, never on the actual sorted order of the underlying values.  
>   
> What a Fenwick tree gives instead: for value range 1 to maxV, treat the Fenwick tree as a frequency array where index x is incremented once x is placed; a prefix-sum query up to x directly gives "how many placed values are <= x" in O(log maxV).  
>   
> How to get "less than x" and "greater than x": less = prefix(x - 1); greater = (elements placed so far) - prefix(x).  
>   
> The core idea: index the Fenwick tree by VALUE, not by array position, since the "value seen so far" frequency is exactly what needs querying and updating.

Build a Fenwick tree sized to the maximum instruction value. For each instruction x, query prefix(x-1) for the smaller count and derive the greater count from the running insertion index, add the minimum to the total, then update the Fenwick tree at position x.

---

## 9. Optimized Solution

### Dry run for instructions = [1, 5, 6, 2]

| Insert | less (prefix(x-1)) | greater (i - prefix(x)) | cost added |
|---|---|---|---|
| 1 (i=0) | 0 | 0 - 0 = 0 | 0 |
| 5 (i=1) | 1 | 1 - 1 = 0 | 0 |
| 6 (i=2) | 2 | 2 - 2 = 0 | 0 |
| 2 (i=3) | 1 | 3 - 2 = 1 | min(1,1) = 1 |

![](../images/create-sorted-array-through-instructions/1785415162489-557467042.png)

*A Fenwick tree over the value range answers smaller/greater counts in O(log maxV) per insertion*

**python**

```python
def create_sorted_array(instructions):
    MOD = 10**9 + 7
    max_v = max(instructions)
    bit = [0] * (max_v + 2)

    def update(i, delta):
        i += 1
        while i <= max_v + 1:
            bit[i] += delta
            i += i & (-i)

    def prefix(i):
        i += 1
        s = 0
        while i > 0:
            s += bit[i]
            i -= i & (-i)
        return s

    cost = 0
    for idx, x in enumerate(instructions):
        less = prefix(x - 1)
        greater = idx - prefix(x)          # placed so far minus (<= x)
        cost += min(less, greater)
        update(x, 1)
    return cost % MOD
```

**java**

```java
public class Main {
    static int[] bit;
    static int maxV;
    static void update(int i, int delta) {
        for (i++; i <= maxV + 1; i += i & (-i)) bit[i] += delta;
    }
    static int prefix(int i) {
        int s = 0;
        for (i++; i > 0; i -= i & (-i)) s += bit[i];
        return s;
    }
    static int createSortedArray(int[] instructions) {
        long MOD = 1_000_000_007L;
        maxV = 0;
        for (int x : instructions) maxV = Math.max(maxV, x);
        bit = new int[maxV + 2];
        long cost = 0;
        for (int idx = 0; idx < instructions.length; idx++) {
            int x = instructions[idx];
            int less = prefix(x - 1);
            int greater = idx - prefix(x);
            cost += Math.min(less, greater);
            update(x, 1);
        }
        return (int) (cost % MOD);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> bit;
int maxV;
void update(int i, int delta) { for (i++; i <= maxV + 1; i += i & (-i)) bit[i] += delta; }
int prefixSum(int i) { int s = 0; for (i++; i > 0; i -= i & (-i)) s += bit[i]; return s; }

int createSortedArray(vector<int>& instructions) {
    long long MOD = 1000000007;
    maxV = *max_element(instructions.begin(), instructions.end());
    bit.assign(maxV + 2, 0);
    long long cost = 0;
    for (int idx = 0; idx < (int)instructions.size(); idx++) {
        int x = instructions[idx];
        int less = prefixSum(x - 1);
        int greater = idx - prefixSum(x);
        cost += min(less, greater);
        update(x, 1);
    }
    return cost % MOD;
}
```

### Why This Works

The Fenwick tree, indexed directly by value, maintains a running frequency count of every placed value. A prefix-sum query up to x-1 gives exactly the count of already-placed values strictly less than x, and subtracting prefix(x) from the running insertion index (the total number placed so far) gives exactly the count strictly greater than x, since prefix(x) counts everything placed so far that is <= x.

> **Time and Space Complexity**
> 
> **Time:** O(n log maxV), one Fenwick query and one Fenwick update per element.  
> **Space:** O(maxV) for the Fenwick tree array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sorted array with binary search + shift | O(n squared) worst case | O(n) | Correct, but too slow for n up to 10^5. |
| Fenwick tree indexed by value | O(n log maxV) | O(maxV) | The expected, efficient solution. |

---

## 11. Key Takeaways

Create Sorted Array through Instructions is a clean example of replacing a physically maintained sorted structure with a value-indexed Fenwick tree, since only counts (not the actual sorted order) are ever needed.

### Common Mistakes

- Forgetting to subtract prefix(x) (not prefix(x-1)) when computing the "greater than" count, causing off-by-one errors.
- Not applying modulo arithmetic correctly on the running cost, given up to 10^5 insertions each contributing up to 10^5 to the cost.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All instructions equal | Every insertion has 0 smaller and 0 greater among already-placed equal values, contributing 0 cost. |
| Strictly increasing instructions | Every insertion has 0 already-placed greater values, contributing 0 cost. |

### Interview Tips

Explicitly stating "the cost formula only needs counts, so a Fenwick tree indexed by value replaces the need for a physically maintained sorted array" is the key insight to lead with.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid shifting the array on every insertion"**, think: Fenwick tree indexed by value, prefix sums give the counts directly.

### Interview Follow-up Questions

- How would you handle instruction values with a much larger range using coordinate compression?
- How would you adapt this if you needed the actual sorted array, not just the cost, at the end?

### Pattern Connections

- Count of Smaller Numbers After Self, using the same value-indexed Fenwick tree technique.
- Reverse Pairs and other "counting inversions" problems, all solvable with a Fenwick tree over value or rank.

> **Complexity Summary**
> 
> The brute force with a physically shifted sorted array runs in O(n squared) worst case; the Fenwick-tree solution runs in O(n log maxV) time and O(maxV) space.

---

## 12. Final Summary

- **Pattern:** Fenwick tree indexed by value, replacing a physically maintained sorted structure.
- **Core Idea:** track a running frequency count of placed values; use prefix sums to get counts of smaller and greater values in O(log maxV).
- **Time:** O(n squared) for the brute force, O(n log maxV) for the optimized Fenwick tree approach.
- **Space:** O(n) versus O(maxV).
- **Most Important Observation:** only counts are needed, never the actual sorted array, so a value-indexed Fenwick tree suffices.
- **Interview Difficulty:** a standard, well-recognized application of Fenwick trees for counting.
- **One line memory trick:** count smaller and greater with a value-indexed Fenwick tree, add the smaller count.

---

# Practice in the code editor

## Problem

Given an integer array instructions, you are asked to create a sorted array from the elements in instructions. You start with an empty container nums. For each element from left to right in instructions, insert it into nums. The cost of each insertion is the minimum of the following:

- The number of elements currently in nums that are strictly less than instructions[i].
- The number of elements currently in nums that are strictly greater than instructions[i].

For example, if inserting element 3 into nums = [1,2,3,5], the cost of insertion is min(2, 1) (elements 1 and 2 are less than 3, element 5 is greater than 3) and nums will become [1,2,3,3,5].

Elements equal to the inserted value count as neither smaller nor greater. The first insertion always costs 0.

Return the total cost to insert all elements from instructions into nums. Since the answer may be large, return it modulo 10^9 + 7.

Input format: the first line contains n, the length of instructions. The second line contains the n values of instructions separated by spaces.

Output format: print a single integer, the total cost modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  instructions = [1,5,6,2]
Output: 1
```

Begin with nums = []. Insert 1 with cost min(0, 0) = 0, now nums = [1]. Insert 5 with cost min(1, 0) = 0, now nums = [1,5]. Insert 6 with cost min(2, 0) = 0, now nums = [1,5,6]. Insert 2 with cost min(1, 2) = 1, now nums = [1,2,5,6]. The total cost is 0 + 0 + 0 + 1 = 1.
**Example 2**

```
Input:  instructions = [1,2,3,6,5,4]
Output: 3
```

Begin with nums = []. Insert 1, 2, 3 and 6 with cost 0 each, since nothing already placed is greater than them, now nums = [1,2,3,6]. Insert 5 with cost min(4, 1) = 1, now nums = [1,2,3,5,6]. Insert 4 with cost min(3, 2) = 2, now nums = [1,2,3,4,5,6]. The total cost is 1 + 2 = 3.

## Constraints

- `1 <= instructions.length <= 10^5`
- `1 <= instructions[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Use a Fenwick tree indexed by value, from 1 to the maximum instruction value.

</details>

<details><summary>Hint 2</summary>

prefix(x-1) gives the count of already-placed values strictly less than x.

</details>

<details><summary>Hint 3</summary>

(elements placed so far) - prefix(x) gives the count strictly greater than x.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> ins(n);
    for (int i = 0; i < n; i++) cin >> ins[i];

    // Write your solution here.
    // Print the total cost modulo 1e9+7.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] ins = new int[n];
        for (int i = 0; i < n; i++) ins[i] = sc.nextInt();

        // Write your solution here.
        // Print the total cost modulo 1e9+7.
    }
}

```

**python**

```python
def main():
    n = int(input())
    ins = list(map(int, input().split()))

    # Write your solution here.
    # Print the total cost modulo 1e9+7.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const ins = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the total cost modulo 1e9+7.

```

## Sample test cases

**Test 1**

Input:

```
4
1 5 6 2
```

Expected output:

```
1
```

