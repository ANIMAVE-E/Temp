# Zigzags

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: combinatorics, prefix-sum, arrays · Category: CF combinatorics

> Counting four-index zigzag matching tuples by fixing the middle pair and multiplying independent before and after counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1400d-zigzags  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1400d-zigzags

## 1. Problem Statement

We are given an array a of length n. We need to count tuples of four indices i, j, k, and l, in strictly increasing order, such that the value at position i equals the value at position k, and the value at position j equals the value at position l. This pattern forms a kind of zigzag matching between the outer pair and the inner pair of positions.

![We are counting groups of four positions where the first and third match, and the second and fourth match.](../images/cf-1400d-zigzags/1786228969766-333428965.png)

*We are counting groups of four positions where the first and third match, and the second and fourth match.*

| Field | Detail |
|---|---|
| Problem Summary | Count tuples of four increasing indices where the first and third values match, and the second and fourth values match. |
| Input | An integer t for the number of test cases, then for each test case an integer n, followed by n integers. |
| Output | For each test case, print the number of valid tuples. |
| Constraints | n is between 4 and 3000, each array value is between 1 and n, and the sum of n across test cases is at most 3000. |
| Requirements | The four indices must be strictly increasing, and the two matching conditions must hold at the same time. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Fixing the middle pair and counting matches on both sides. |
| Difficulty | Advanced |
| Tags | Combinatorics, Prefix Sum, Arrays |
| Interview Focus | Recognizing that fixing the two middle positions of a four index pattern, then independently counting matches before and after them, avoids the need to consider all four indices at once. |

---

## 3. Understand the Problem

Instead of thinking about all four indices simultaneously, we can fix the two middle positions, j and k, and separately count how many valid choices exist for the outer positions, i and l. Position i must come before j and hold the same value as position k, so we need to know how many times the value at k has appeared before position j. Position l must come after k and hold the same value as position j, so we need to know how many times the value at j appears after position k. Multiplying these two counts together, for every possible choice of j and k, and summing across all such pairs, gives the total number of valid tuples.

> **A Simple Way to Picture This**
> 
> Picture standing between two chosen middle beads on a string, one earlier bead labeled j and one later bead labeled k. Looking backward from j, count beads matching k's color. Looking forward from k, count beads matching j's color. Multiplying these two counts tells you exactly how many complete zigzag necklaces you could build using this particular middle pair.

---

## 4. Understand with Examples

### Example: 1 3 3 1 2 3

Choosing positions 2 and 4 as the middle pair, with values 3 and 1 respectively, we look for value 1 before position 2, finding it once at position 1, and value 3 after position 4, finding it once at position 6. This single combination contributes 1 times 1, which is 1 valid tuple. Considering every possible middle pair this way and summing their contributions gives a total of 2, matching the expected output.

![Fixing a middle pair and counting matches before and after it captures every valid tuple sharing that same middle pair.](../images/cf-1400d-zigzags/1786228975126-235201116.png)

*Fixing a middle pair and counting matches before and after it captures every valid tuple sharing that same middle pair.*

### Example: 2 2 2 2 2

Since every value is identical, every possible choice of four increasing indices automatically satisfies both matching conditions. The total number of ways to choose 4 indices out of 5 is exactly 5, matching the expected output.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Every valid tuple has a unique pair of middle positions, j and k, which can be fixed and processed independently of the outer positions.  
>   
> Observation 2: For a fixed middle pair, the number of valid outer positions splits cleanly into counting matches before j and matches after k, two completely independent counts.  
>   
> Observation 3: Multiplying these two counts together, for a given middle pair, gives exactly the number of valid tuples sharing that middle pair, since every combination of a valid i and a valid l forms a distinct tuple.  
>   
> Observation 4: Precomputing how many times each value appears from any given position onward lets each middle pair be processed in constant time, while a running count handles values seen so far from the left.

![Fixing the middle pair and multiplying independent before and after counts captures every valid tuple exactly once.](../images/cf-1400d-zigzags/1786228981037-403905297.png)

*Fixing the middle pair and multiplying independent before and after counts captures every valid tuple exactly once.*

This means the whole problem reduces to a double loop over middle pairs, backed by fast lookups for values seen before and after.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible group of four increasing indices directly, checking both matching conditions for each one.

### Step by step algorithm

- Try every possible combination of four increasing indices i, j, k, and l.
- Check whether the value at position i equals the value at position k.
- Check whether the value at position j equals the value at position l.
- Count every combination that satisfies both conditions at once.

![Checking every possible group of four indices directly with nested loops is far too slow for larger arrays.](../images/cf-1400d-zigzags/1786228988249-120316019.png)

*Checking every possible group of four indices directly with nested loops is far too slow for larger arrays.*

**python**

```python
def solve_small(n, a):
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):
                for l in range(k + 1, n):
                    if a[i] == a[k] and a[j] == a[l]:
                        count += 1
    return count


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))
        out.append(str(solve_small(n, a)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every group of four indices directly with four nested loops
// is only shown conceptually here, since it does not scale to n up to 3000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would check every possible i < j < k < l
        // directly against both matching conditions. See the optimized
        // solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every group of four indices directly with four nested loops
// is only shown conceptually here, since it does not scale to n up to 3000.
int main() {
    // A real brute force would check every possible i < j < k < l
    // directly against both matching conditions. See the optimized
    // solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every combination of four indices directly matches the problem's definition exactly, making correctness easy to verify on tiny inputs.
- Four nested loops mean the total work grows with the fourth power of n, which becomes extremely slow very quickly.
- With n up to 3000, this approach is far too slow, since the number of combinations grows enormously.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible group of four indices against both matching conditions directly.

> **Time and Space Complexity**
> 
> Time: O(n to the fourth power), since every combination of four indices is checked directly.  
> Space: O(1) extra, beyond a running count.

With n up to 3000, this approach is completely infeasible, since the number of combinations grows far too quickly to check individually.

---

## 8. Optimize the Solution

Instead of considering all four indices at once, we fix the two middle positions and count matches before and after them independently, using a precomputed table of value counts from any position onward, combined with a running count of values seen so far from the left.

- Precompute, for every position, how many times each value appears from that position onward, working from right to left.
- Loop over every possible middle pair, j before k, maintaining a running count of how many times each value has appeared strictly before j.
- For each middle pair, multiply the running count of the value at k by the precomputed count of the value at j appearing after k.
- Add this product to the running total, and continue to the next middle pair, updating the running left count as j advances.

---

## 9. Optimized Solution

### Dry run for 1 3 3 1 2 3

Processing the middle pair at positions 2 and 4, with values 3 and 1, the running left count shows value 1 has appeared once before position 2, and the precomputed table shows value 3 appears once after position 4. Multiplying gives 1, contributing 1 valid tuple. Repeating this process for every possible middle pair and summing the contributions gives a total of 2, matching the expected output.

### Why This Works

Since every valid tuple has exactly one specific pair of middle positions, processing every possible middle pair once and multiplying independent before and after counts correctly tallies every valid tuple exactly once, without ever needing to consider the outer positions directly, since counting how many valid choices exist for them is enough.

![Precomputed suffix counts and a running prefix count let every middle pair be processed in constant time.](../images/cf-1400d-zigzags/1786228994246-221876032.png)

*Precomputed suffix counts and a running prefix count let every middle pair be processed in constant time.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        n = int(data[idx]); idx += 1
        a = list(map(int, data[idx:idx + n])); idx += n

        # suf[p][v] = how many times value v appears at position p or later
        suf = [[0] * (n + 2) for _ in range(n + 1)]
        for pos in range(n - 1, -1, -1):
            for v in range(1, n + 1):
                suf[pos][v] = suf[pos + 1][v]
            suf[pos][a[pos]] += 1

        total = 0
        left_count = [0] * (n + 1)
        for j in range(n):
            for k in range(j + 1, n):
                total += left_count[a[k]] * suf[k + 1][a[j]]
            left_count[a[j]] += 1

        out.append(str(total))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            int[][] suf = new int[n + 1][n + 2];
            for (int pos = n - 1; pos >= 0; pos--) {
                for (int v = 1; v <= n; v++) suf[pos][v] = suf[pos + 1][v];
                suf[pos][a[pos]]++;
            }

            long total = 0;
            int[] leftCount = new int[n + 1];
            for (int j = 0; j < n; j++) {
                for (int k = j + 1; k < n; k++) {
                    total += (long) leftCount[a[k]] * suf[k + 1][a[j]];
                }
                leftCount[a[j]]++;
            }

            sb.append(total).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto& v : a) cin >> v;

        vector<vector<int>> suf(n + 1, vector<int>(n + 2, 0));
        for (int pos = n - 1; pos >= 0; pos--) {
            for (int v = 1; v <= n; v++) suf[pos][v] = suf[pos + 1][v];
            suf[pos][a[pos]]++;
        }

        long long total = 0;
        vector<int> leftCount(n + 1, 0);
        for (int j = 0; j < n; j++) {
            for (int k = j + 1; k < n; k++) {
                total += (long long)leftCount[a[k]] * suf[k + 1][a[j]];
            }
            leftCount[a[j]]++;
        }

        out += to_string(total) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes every middle pair in constant time after the initial precomputation, giving a total time proportional to the square of n, which is already a massive improvement over checking all four indices directly. Given that n is capped at 3000, this quadratic approach comfortably fits within the time limit without further restructuring.

> **Why There Is Nothing Left to Improve**
> 
> Since every pair of middle positions must be considered at least once to account for every possible tuple sharing that pair, and each one is already processed in constant time, this is already close to the minimum necessary work.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every group of four indices) | O(n to the fourth power) | O(1) extra | Far too slow for n up to 3000, checks vastly more combinations than necessary. |
| Optimized (fixed middle pair with precomputed counts) | O(n squared) | O(n squared) | The expected answer, reducing the problem to a double loop with constant time lookups. |

---

## 12. Key Takeaways

The core idea is fixing the two middle positions of the four index pattern, then counting matches before and after them completely independently, turning an expensive four dimensional search into a manageable two dimensional one.

### Common Mistakes

- Forgetting to update the running left count only after processing the current middle position, not before, which would incorrectly include the current position in its own count.
- Precomputing the suffix counts starting from the wrong position, causing off by one errors in which positions are actually counted as after the current one.
- Using a fixed size integer type that overflows when the total count grows large for bigger arrays with many repeated values.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 4, the smallest allowed size | Only one possible middle pair exists, and the answer depends entirely on whether it produces a valid match. |
| Every value in the array is identical | Every possible group of four increasing indices is valid, giving the full combination count of n choose 4. |
| Every value in the array is distinct | No valid tuple can ever exist, since no two positions ever share the same value. |
| A single value appears very frequently | Many middle pairs involving that value can contribute large counts to the total. |

### Interview Tips

This problem rewards recognizing that fixing the middle of a pattern, rather than all four positions at once, decouples the counting into two independent, easily computed pieces. Explaining why the before and after counts multiply together, rather than add, for a fixed middle pair shows solid combinatorial reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking all four indices together, think about which two positions could be fixed first, and whether the remaining choices become independent.  
> If they say why do the before and after counts multiply, think about how every valid choice for one outer position pairs with every valid choice for the other, forming distinct tuples.  
> If they say how would you reduce the space usage of the precomputed table, think about whether a coordinate compression or an incremental update strategy could shrink it.

### Interview Follow up Questions

- How would you reduce the space used by the precomputed suffix count table for very large n?
- How would the solution change if the pattern required five indices instead of four, with a similar matching rule?
- Can you adapt this approach to count tuples where the two matching values are also required to be different from each other?

### Pattern Connections

- Any problem where a fixed length pattern of indices can be decomposed by anchoring some positions and counting the rest independently.
- Prefix and suffix counting problems in general, where precomputed tables answer count queries in constant time.
- Combinatorial counting problems where multiplying independent counts for different parts of a pattern avoids an expensive combined search.

> **Complexity Summary**
> 
> The optimized method runs in O(n squared) time and space, using a precomputed suffix count table and a running prefix count.

---

## 13. Final Summary

- Pattern: fixing the middle pair of a four index pattern and counting matches independently on both sides.
- Core Idea: for every pair of middle positions, multiply how many matching values exist before the first with how many matching values exist after the second.
- Time: O(n squared) for the optimized method. O(n to the fourth power) for the brute force method.
- Space: O(n squared) for the optimized method, O(1) extra for the brute force method.
- Most Important Observation: every valid tuple has a unique middle pair, letting the outer positions be counted completely independently once that pair is fixed.
- Interview Difficulty: advanced, a strong example of anchoring part of a pattern to decouple an otherwise expensive combined search.
- One line memory trick: fix the middle two, count matches behind and ahead, multiply, and sum over every middle pair.

---

# Practice in the code editor

## Problem

You are given an array a_1, a_2, ..., a_n. Calculate the number of tuples (i, j, k, l) such that:
- 1 <= i < j < k < l <= n;
- a_i = a_k and a_j = a_l.

In other words, count the ways to choose four positions in increasing order such that the first and third chosen elements are equal and the second and fourth chosen elements are equal. All four values may also be equal.

Notes:
- Tuples are counted by positions, so equal values at different positions give different tuples.
- The answer can exceed the range of a 32 bit integer.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
For each test case print a single line with the number of such tuples.

## Examples

**Example 1**

```
Input:  t = 2, cases: [2,2,2,2,2], [1,3,3,1,2,3]
Output: 5
2
```

Case 1: all values are equal, so every choice of 4 positions out of 5 works, giving 5 tuples. Case 2: the valid tuples are (1,2,4,6) and (1,3,4,6), where a_1 = a_4 = 1 and a_2 = a_6 = 3 or a_3 = a_6 = 3.

## Constraints

- `1 <= t <= 100`
- `4 <= n <= 3000`
- `1 <= a_i <= n`
- `The sum of n over all test cases does not exceed 3000`

## Hints

<details><summary>Hint 1</summary>

Fix the two middle positions j and k of each tuple, and count valid i and l independently.

</details>

<details><summary>Hint 2</summary>

Precompute suf[pos][v] = count of value v from position pos onward, built right to left.

</details>

<details><summary>Hint 3</summary>

Loop over j < k, maintaining a running count of values seen before j, and add left_count[a[k]] * suf[k+1][a[j]] for each pair.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Precompute suffix counts, loop over middle pairs j<k, sum left_count[a[k]] * suf[k+1][a[j]].

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();

        // Write your solution here.
        // Precompute suffix counts, loop over middle pairs j<k, sum left_count[a[k]] * suf[k+1][a[j]].
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    # Write your solution here.
    # Precompute suffix counts, loop over middle pairs j<k, sum left_count[a[k]] * suf[k+1][a[j]].


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Precompute suffix counts, loop over middle pairs j<k, sum left_count[a[k]] * suf[k+1][a[j]].

```

## Sample test cases

**Test 1**

Input:

```
2
5
2 2 2 2 2
6
1 3 3 1 2 3
```

Expected output:

```
5
2
```

