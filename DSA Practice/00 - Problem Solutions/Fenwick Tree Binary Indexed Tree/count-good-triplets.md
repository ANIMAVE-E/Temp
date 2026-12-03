# Count Good Triplets

Difficulty: **Beginner** · Level 1 · 11 min read · Tags: fenwick-tree, array · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: checking every triple directly versus fixing two indices and using a Fenwick tree over values to count the third in bulk.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-good-triplets  
Code editor: https://algorithmxlr8.io/solve-dsa/count-good-triplets

## 1. Problem Statement

**Problem Summary:** Given an array of integers arr, and integers a, b, c, count the number of "good" index triples (i, j, k), with i less than j less than k, satisfying all three conditions: the absolute difference between arr[i] and arr[j] is at most a, between arr[j] and arr[k] is at most b, and between arr[i] and arr[k] is at most c.

![](../images/count-good-triplets/1785409182855-670252991.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | arr, a, b, c |
| Output | The count of index triples satisfying all three closeness conditions |
| Goal | Count efficiently for larger arrays, beyond the direct triple-loop approach |
| Constraints | 3 <= arr.length <= 3000 (values fit in a small range) |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Three separate pairwise closeness conditions on a triple | Fix the first two indices, then count valid third indices satisfying a value RANGE condition |
| Counting values within a range, restricted to a positional constraint (k > j) | A Fenwick tree over values, built to represent only elements at positions greater than the current j |

---

## 3. Understand the Problem

Count every index triple i less than j less than k where arr[i] and arr[j] are close (within a), arr[j] and arr[k] are close (within b), and arr[i] and arr[k] are close (within c).

> **Analogy: Counting Chains of Three Closely-Matched Runners**
> 
> Picture runners with certain speeds, and needing to count every ordered trio where consecutive pairs (and the two endpoints) all have sufficiently similar speeds, within specific tolerances for each pairing.

![](../images/count-good-triplets/1785409184715-226909692.png)

*Fix the first pair, then count valid third indices with a value in a range, using a Fenwick tree*

---

## 4. Understand with Examples

### Example: arr = [3, 0, 1, 1, 9, 7], a=7, b=2, c=3

There are 4 valid triples satisfying all three conditions.

---

## 5. How Should We Think?

Before checking every triple directly, notice that fixing the first two indices reduces the third condition to counting values within a range, at positions after the second index, exactly what a Fenwick tree over values can answer quickly.

> 💡 **Building the Intuition**
> 
> Observation 1: For a fixed pair i, j satisfying the first condition, the valid values of k are exactly those positions greater than j whose value falls within BOTH [arr[j] minus b, arr[j] plus b] AND [arr[i] minus c, arr[i] plus c], a single combined range.  
>   
> Observation 2: Counting how many values within a range exist among positions greater than j is a range-count query, answerable in O(log maxValue) with a Fenwick tree indexed by value.  
>   
> Observation 3: Processing j from 0 to n minus 1, and maintaining a Fenwick tree that always represents exactly "positions greater than the current j," lets each pair (i, j) query that tree directly.  
>   
> Observation 4: Removing arr[j] from the Fenwick tree exactly once, right before processing pairs with that j, keeps the tree correctly restricted to positions greater than j at every step.

This leads to maintaining a Fenwick tree over values, initially containing every element, removing arr[j] as j advances (so the tree always represents positions greater than j), and for every valid (i, j) pair, range-querying the combined value range for valid k.

---

## 6. Brute Force Solution

Check every index triple i less than j less than k directly against all three conditions.

### Step by step algorithm

- Loop i from 0 to n minus 1, j from i plus 1 to n minus 1, k from j plus 1 to n minus 1.
- Check all three pairwise closeness conditions.
- Count every triple that satisfies all three.

**python**

```python
def count_good_triplets(arr, a, b, c):
    n = len(arr)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):                # every triple, checked directly
                if (abs(arr[i] - arr[j]) <= a and
                        abs(arr[j] - arr[k]) <= b and
                        abs(arr[i] - arr[k]) <= c):
                    count += 1
    return count
```

**java**

```java
public class Main {
    static int countGoodTriplets(int[] arr, int a, int b, int c) {
        int n = arr.length, count = 0;
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)
                for (int k = j + 1; k < n; k++) {          // every triple, checked directly
                    if (Math.abs(arr[i] - arr[j]) <= a &&
                        Math.abs(arr[j] - arr[k]) <= b &&
                        Math.abs(arr[i] - arr[k]) <= c) count++;
                }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countGoodTriplets(vector<int>& arr, int a, int b, int c) {
    int n = arr.size(), count = 0;
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++)
            for (int k = j + 1; k < n; k++) {                  // every triple, checked directly
                if (abs(arr[i] - arr[j]) <= a &&
                    abs(arr[j] - arr[k]) <= b &&
                    abs(arr[i] - arr[k]) <= c) count++;
            }
    return count;
}
```

### Why the code is written this way

- Every one of the roughly n cubed over 6 triples is generated and checked directly against all three conditions.
- No structure is reused between different triples, even when they share the same i, j pair.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), every triple examined directly.  
> **Space:** O(1) extra.

**Limitation:** for a fixed i, j pair, every valid k just needs to satisfy a value-range condition, but the brute force still checks every individual k directly instead of counting matching values in bulk.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every k individually is wasteful: for a fixed i, j pair, the valid k values are exactly those (at positions greater than j) whose value falls within a specific combined range, a count that can be answered directly instead of checked one at a time.  
>   
> What structure answers "how many values in a range, among positions greater than j" quickly: a Fenwick tree indexed by value, from which elements are removed as j advances, so it always represents exactly the positions still ahead.  
>   
> The core idea: process j left to right, remove arr[j] from the Fenwick tree right before considering pairs ending at j, then for each valid i less than j, range-query the combined value bounds to count matching k values in O(log maxValue).

Build a Fenwick tree over the value range, initially containing every element of arr. Process j from 0 to n minus 1: first remove arr[j] from the tree (so it now represents only positions greater than j). Then for every i less than j with arr[i] and arr[j] close enough (within a), compute the combined valid range for arr[k], [max(arr[j] minus b, arr[i] minus c), min(arr[j] plus b, arr[i] plus c)], and add the Fenwick tree's range count for that range to the answer.

---

## 9. Optimized Solution

**python**

```python
def count_good_triplets(arr, a, b, c):
    max_val = max(arr)
    bit = [0] * (max_val + 2)

    def update(i, delta):
        i += 1
        while i <= max_val + 1:
            bit[i] += delta
            i += i & (-i)

    def prefix(i):
        i += 1
        s = 0
        while i > 0:
            s += bit[i]
            i -= i & (-i)
        return s

    def range_count(lo, hi):
        if lo > hi:
            return 0
        lo, hi = max(lo, 0), min(hi, max_val)
        if lo > hi:
            return 0
        return prefix(hi) - (prefix(lo - 1) if lo > 0 else 0)

    for x in arr:
        update(x, 1)

    n = len(arr)
    count = 0
    for j in range(n):
        update(arr[j], -1)                       # tree now represents positions > j
        for i in range(j):
            if abs(arr[i] - arr[j]) <= a:
                lo = max(arr[j] - b, arr[i] - c)
                hi = min(arr[j] + b, arr[i] + c)
                count += range_count(lo, hi)       # O(log maxValue) range count
    return count
```

**java**

```java
public class Main {
    static int[] bit;
    static int maxVal;

    static void update(int i, int delta) {
        for (i++; i <= maxVal + 1; i += i & (-i)) bit[i] += delta;
    }

    static int prefix(int i) {
        int s = 0;
        for (i++; i > 0; i -= i & (-i)) s += bit[i];
        return s;
    }

    static int rangeCount(int lo, int hi) {
        if (lo > hi) return 0;
        lo = Math.max(lo, 0); hi = Math.min(hi, maxVal);
        if (lo > hi) return 0;
        return prefix(hi) - (lo > 0 ? prefix(lo - 1) : 0);
    }

    static int countGoodTriplets(int[] arr, int a, int b, int c) {
        maxVal = 0;
        for (int x : arr) maxVal = Math.max(maxVal, x);
        bit = new int[maxVal + 3];
        for (int x : arr) update(x, 1);

        int n = arr.length, count = 0;
        for (int j = 0; j < n; j++) {
            update(arr[j], -1);                         // tree now represents positions > j
            for (int i = 0; i < j; i++) {
                if (Math.abs(arr[i] - arr[j]) <= a) {
                    int lo = Math.max(arr[j] - b, arr[i] - c);
                    int hi = Math.min(arr[j] + b, arr[i] + c);
                    count += rangeCount(lo, hi);           // O(log maxValue) range count
                }
            }
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> bit;
int maxVal;

void update(int i, int delta) {
    for (i++; i <= maxVal + 1; i += i & (-i)) bit[i] += delta;
}

int prefix(int i) {
    int s = 0;
    for (i++; i > 0; i -= i & (-i)) s += bit[i];
    return s;
}

int rangeCount(int lo, int hi) {
    if (lo > hi) return 0;
    lo = max(lo, 0); hi = min(hi, maxVal);
    if (lo > hi) return 0;
    return prefix(hi) - (lo > 0 ? prefix(lo - 1) : 0);
}

int countGoodTriplets(vector<int>& arr, int a, int b, int c) {
    maxVal = *max_element(arr.begin(), arr.end());
    bit.assign(maxVal + 3, 0);
    for (int x : arr) update(x, 1);

    int n = arr.size(), count = 0;
    for (int j = 0; j < n; j++) {
        update(arr[j], -1);                              // tree now represents positions > j
        for (int i = 0; i < j; i++) {
            if (abs(arr[i] - arr[j]) <= a) {
                int lo = max(arr[j] - b, arr[i] - c);
                int hi = min(arr[j] + b, arr[i] + c);
                count += rangeCount(lo, hi);                 // O(log maxValue) range count
            }
        }
    }
    return count;
}
```

### Why This Works

Removing arr[j] from the Fenwick tree exactly when j is reached guarantees the tree always represents exactly the elements at positions strictly greater than j, matching the required k less than... wait, k greater than j. For a valid (i, j) pair, the combined range [max(arr[j] minus b, arr[i] minus c), min(arr[j] plus b, arr[i] plus c)] captures exactly the values that satisfy both the j-to-k and i-to-k closeness conditions simultaneously; a single range-count query on the position-restricted Fenwick tree counts every valid k for that pair directly.

> **Time and Space Complexity**
> 
> **Time:** O(n squared log maxValue), for every valid (i, j) pair, one O(log maxValue) range query.  
> **Space:** O(maxValue) for the Fenwick tree.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every triple directly) | O(n cubed) | O(1) | Correct, and often sufficient for small n, but does not scale. |
| Optimized (Fenwick tree over values, position-restricted) | O(n squared log maxValue) | O(maxValue) | A genuine complexity class improvement for larger n. |

---

## 11. Key Takeaways

Count Good Triplets shows how fixing two of three loop variables, and turning the third into a value-range COUNT rather than an individual check, lets a Fenwick tree cut an O(n cubed) search down to O(n squared log maxValue).

### Common Mistakes

- Removing arr[j] from the Fenwick tree at the wrong time, breaking the "represents positions greater than j" invariant.
- Forgetting to intersect BOTH range constraints (from the j-k condition and the i-k condition) into a single combined range before querying.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| a, b, or c very large | Every triple qualifies for that particular condition, effectively removing it as a constraint. |
| All elements identical | Every triple satisfies all three conditions trivially. |

### Interview Tips

Presenting the O(n cubed) brute force first (often sufficient given small constraints), then explaining how fixing i, j and counting valid k with a Fenwick tree improves it, shows both practical awareness and a stronger technique in reserve.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do better than n cubed"**, think: fix two indices, and use a Fenwick tree over values to count the third index's valid range directly.

### Interview Follow-up Questions

- How would you adapt this Fenwick tree technique to count 4-index tuples with similar pairwise conditions?
- How does the choice of removing arr[j] at the right moment maintain the "positions greater than j" invariant correctly?

### Pattern Connections

- Any "fix some indices, count the rest with a value-range Fenwick tree query" problem.
- Count of Smaller Numbers After Self, a related Fenwick-tree-over-values counting technique.

> **Complexity Summary**
> 
> The brute force runs in O(n cubed) time; the optimized Fenwick tree approach runs in O(n squared log maxValue) time. Space is O(1) for the brute force and O(maxValue) for the optimized approach.

---

## 12. Final Summary

- **Pattern:** fix two loop variables, count the third with a Fenwick tree over values restricted by position.
- **Core Idea:** process j left to right, removing arr[j] from a value-indexed Fenwick tree so it always represents positions greater than j; for each valid (i,j) pair, range-count valid k values directly.
- **Time:** O(n cubed) for the brute force, O(n squared log maxValue) for the optimized approach.
- **Space:** O(1) for the brute force, O(maxValue) for the optimized approach.
- **Most Important Observation:** for a fixed pair, valid third indices form a value range, countable directly instead of checked one at a time.
- **Interview Difficulty:** the brute force is often accepted given small constraints; the Fenwick tree optimization demonstrates a stronger technique.
- **One line memory trick:** fix i, j; Fenwick-tree-count valid k values in a combined range, restricted to positions after j.

---

# Practice in the code editor

## Problem

Given an array of integers arr, and three integers a, b and c. You need to find the number of good triplets.

A triplet (arr[i], arr[j], arr[k]) is good if the following conditions are true:
- 0 <= i < j < k < arr.length
- |arr[i] - arr[j]| <= a
- |arr[j] - arr[k]| <= b
- |arr[i] - arr[k]| <= c

Where |x| denotes the absolute value of x.

Return the number of good triplets.

Triplets are counted by their indices, so two triplets with the same values at different index positions are counted separately.

Input format: the first line contains four integers n, a, b and c. The second line contains the n integers of arr separated by spaces.

Output format: print a single integer, the number of good triplets.

## Examples

**Example 1**

```
Input:  arr = [3,0,1,1,9,7], a = 7, b = 2, c = 3
Output: 4
```

There are 4 good triplets: [(3,0,1), (3,0,1), (3,1,1), (0,1,1)]. The triplet (3,0,1) appears twice because there are two 1s at different indices.
**Example 2**

```
Input:  arr = [1,1,2,2,3], a = 0, b = 0, c = 1
Output: 0
```

No triplet satisfies all conditions. With a = 0 and b = 0 all three values would have to be equal, and no value appears three times.

## Constraints

- `3 <= arr.length <= 100`
- `0 <= arr[i] <= 1000`
- `0 <= a, b, c <= 1000`

## Hints

<details><summary>Hint 1</summary>

For a fixed i, j pair, valid k values fall within a combined range derived from both the j-k and i-k conditions.

</details>

<details><summary>Hint 2</summary>

Use a Fenwick tree indexed by value, removing arr[j] as j advances so it represents only positions greater than j.

</details>

<details><summary>Hint 3</summary>

Range-count the combined valid range for each (i,j) pair in O(log maxValue).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, a, b, c;
    cin >> n >> a >> b >> c;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the count of good triplets.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), a = sc.nextInt(), b = sc.nextInt(), c = sc.nextInt();
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print the count of good triplets.
    }
}

```

**python**

```python
def main():
    n, a, b, c = map(int, input().split())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the count of good triplets.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, a, b, c] = data[0].split(/\s+/).map(Number);
const arr = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the count of good triplets.

```

## Sample test cases

**Test 1**

Input:

```
6 7 2 3
3 0 1 1 9 7
```

Expected output:

```
4
```

