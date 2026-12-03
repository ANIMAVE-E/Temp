# Two Arrays And Swap

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: two-pointers, sorting, greedy · Category: Two Pointers And Prefix Sum

> Maximize the sum of array a by performing up to k free swaps with array b, using a sort then greedy pairing of smallest against largest values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1353b-two-arrays-and-swap  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1353b-two-arrays-and-swap

## Problem Statement

Given 2 arrays a and b, each of length n, and an integer k, you may perform up to k operations, where each operation swaps any single element of array a with any single element of array b, chosen freely and independently each time. Find the maximum possible sum of array a achievable this way.

![Freely swapping elements between array a and array b, up to k times, to maximize array a's total sum is the goal here.](../images/cf-1353b-two-arrays-and-swap/1786441871682-571194398.png)

*Freely swapping elements between array a and array b, up to k times, to maximize array a's total sum is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | Maximize the sum of array a by performing up to k free swaps of individual elements between array a and array b. |
| Input | The array length, the number of allowed swaps, and the 2 arrays themselves. |
| Output | The maximum achievable sum of array a. |
| Constraints | The arrays stay small enough that even trying many combinations could work, though a direct formula answers it immediately. |
| Requirements | Each swap may involve any position in array a and any position in array b, entirely independent of each other. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort then greedy pairing, recognizing that since swap positions are chosen freely, only the actual values matter, letting the smallest values in a be matched directly against the largest values in b. |
| Difficulty | Beginner |
| Tags | Two Pointers, Sorting, Greedy |
| Interview Focus | Recognizing that when operations can target any position freely, a problem often reduces to comparing sorted values directly, rather than reasoning about specific positions at all. |

---

## Understand the Problem

Since every swap may involve any position in array a and any position in array b, chosen independently each time, the original positions of the values never actually matter, only which specific values end up swapped. This means the best possible strategy is always to replace array a's smallest values with array b's largest values, since doing so increases the sum by exactly the difference between the incoming and outgoing value, and this difference is always maximized by pairing the largest available gain with the smallest available loss.

> **A Simple Way to Picture This**
> 
> Picture laying out array a's values from smallest to largest, and array b's values from largest to smallest, side by side, and trading across the pairs 1 at a time only as long as the trade genuinely helps.

---

## Understand with Examples

### Example: arrays 1, 2 and 3, 4 with 1 allowed swap

Swapping array a's smallest value, 1, with array b's largest value, 4, replaces it directly, turning array a into 4, 2, raising its sum from 3 to 6, the best possible outcome achievable with just 1 allowed swap here.

![Sorting array a ascending and array b descending, then trading matching positions only while they genuinely help, always finds the maximum achievable sum.](../images/cf-1353b-two-arrays-and-swap/1786441873668-137089858.png)

*Sorting array a ascending and array b descending, then trading matching positions only while they genuinely help, always finds the maximum achievable sum.*

### Example: when further swaps stop helping

Once every remaining value in array b, even its largest remaining 1, no longer exceeds the corresponding value still left in array a, continuing to swap further would only ever lower the total sum instead of raising it, so the process should stop there even if more swaps remain available.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since swap positions in both arrays are chosen freely, only the actual values being exchanged matter, never their original placement.  
>   
> Observation 2: replacing 1 of array a's values with a larger value from array b always increases the sum by exactly the difference between them.  
>   
> Observation 3: this gain is maximized by always pairing the smallest available value in array a with the largest available value in array b.  
>   
> Observation 4: sorting array a ascending and array b descending, then comparing matching positions 1 at a time, directly reveals every beneficial swap in the best possible order.  
>   
> Observation 5: the moment a matching pair no longer favors swapping, every remaining pair would also fail to favor it, so the process can stop immediately.

![Comparing sorted arrays position by position, stopping the moment a swap no longer helps, always finds the maximum achievable sum.](../images/cf-1353b-two-arrays-and-swap/1786441875310-185342352.png)

*Comparing sorted arrays position by position, stopping the moment a swap no longer helps, always finds the maximum achievable sum.*

This turns the problem into 2 sorts, followed by a short greedy scan comparing matched positions.

---

## Brute Force Solution

A brute force approach might try every possible combination of up to k positions in array a paired with up to k positions in array b, computing the resulting sum for each combination directly.

### Step by step algorithm

- Consider every possible number of swaps from 0 up to k.
- For each count, consider every possible choice of that many positions in array a and that many positions in array b.
- For each such choice, consider every possible pairing between the chosen positions.
- Compute the resulting sum of array a after performing this specific set of swaps.
- Track the largest sum found across every possible combination.

![Testing every possible combination of positions to swap repeats work that sorting and comparing directly would avoid entirely.](../images/cf-1353b-two-arrays-and-swap/1786441877624-190799081.png)

*Testing every possible combination of positions to swap repeats work that sorting and comparing directly would avoid entirely.*

**python**

```python
def brute_force(n, k, a, b):
    from itertools import combinations, permutations

    best = sum(a)
    for size in range(0, k + 1):
        for a_positions in combinations(range(n), size):
            for b_positions in combinations(range(n), size):
                for pairing in permutations(b_positions):
                    new_a = list(a)
                    for pos, b_pos in zip(a_positions, pairing):
                        new_a[pos] = b[b_pos]
                    best = max(best, sum(new_a))
    return best
```

**java**

```java
static int bruteForce(int n, int k, int[] a, int[] b) {
    // Try every possible combination of positions to swap
    // directly, far too slow once the arrays grow.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int k, vector<int>& a, vector<int>& b) {
    // Try every possible combination of positions to swap
    // directly, far too slow once the arrays grow.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible combination of swaps is tried directly, guaranteeing correctness by exhaustive search.
- Computing the resulting sum for each combination matches the problem's own requirement exactly.
- This approach works correctly on tiny arrays, but the number of possible combinations grows explosively as the arrays and allowed swap count grow.

---

## Analyze the Brute Force

Trying every possible combination of positions to swap means the total work grows combinatorially with both the array length and the number of allowed swaps, which becomes impractical well before any meaningfully sized input, especially since only the sorted values themselves, never their positions, ever actually determine the best outcome.

> **Time and Space Complexity**
> 
> Time: combinatorial in the array length and swap count, from trying every combination.  
> Space: O(array length), for a candidate array.

This motivates sorting both arrays once and comparing matched positions directly instead.

---

## Optimize the Solution

Sort array a from smallest to largest, and array b from largest to smallest. Walk through both sorted arrays together, and for each matching position up to the allowed swap count, add the value from array b into the running sum while subtracting the value from array a, but only as long as this genuinely increases the total, stopping the moment it no longer does.

![Sorting both arrays and comparing matched positions directly replaces trying every possible combination of swaps.](../images/cf-1353b-two-arrays-and-swap/1786441879265-73728327.png)

*Sorting both arrays and comparing matched positions directly replaces trying every possible combination of swaps.*

- Compute the starting sum of array a directly.
- Sort array a from smallest to largest, and array b from largest to smallest.
- Walk through both sorted arrays together, up to the allowed number of swaps.
- At each matching position, if the value from array b exceeds the value from array a, add their difference to the running sum.
- Stop the walk immediately the first time this comparison fails, since no further position could help either.

---

## Optimized Solution

### Dry run for arrays 1, 2 and 3, 4 with 1 allowed swap

Sorting array a ascending gives 1, 2, and sorting array b descending gives 4, 3. Comparing the first matched position, 4 exceeds 1, so the sum increases by 3, from a starting sum of 3 up to 6, matching the earlier walkthrough exactly, and the single allowed swap has now been used.

### Why This Works

Since swap positions in both arrays can be chosen entirely freely, the best possible outcome only ever depends on which values end up in array a, never on their original placement, and pairing array a's smallest values against array b's largest values in sorted order always finds the combination of swaps producing the greatest possible total gain, since any other pairing could only ever match a larger a value against a smaller b value, producing a strictly smaller or equal gain instead.

### Code walkthrough

**python**

```python
def solve(n, k, a, b):
    total = sum(a)
    a_sorted = sorted(a)
    b_sorted = sorted(b, reverse=True)

    for i in range(k):
        if b_sorted[i] > a_sorted[i]:
            total += b_sorted[i] - a_sorted[i]
        else:
            break

    return total
```

**java**

```java
static long solve(int n, int k, int[] a, int[] b) {
    long total = 0;
    for (int v : a) total += v;

    int[] aSorted = a.clone();
    Arrays.sort(aSorted);
    Integer[] bSorted = Arrays.stream(b).boxed().toArray(Integer[]::new);
    Arrays.sort(bSorted, Collections.reverseOrder());

    for (int i = 0; i < k; i++) {
        if (bSorted[i] > aSorted[i]) {
            total += bSorted[i] - aSorted[i];
        } else {
            break;
        }
    }
    return total;
}
```

**cpp**

```cpp
long long solve(int n, int k, vector<int> a, vector<int> b) {
    long long total = 0;
    for (int v : a) total += v;

    sort(a.begin(), a.end());
    sort(b.rbegin(), b.rend());

    for (int i = 0; i < k; i++) {
        if (b[i] > a[i]) {
            total += b[i] - a[i];
        } else {
            break;
        }
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since both arrays only ever need to be sorted once, and the comparison walk stops as soon as it stops helping, this approach already runs close to optimal, dominated only by the unavoidable cost of the initial sort.

> **Why There Is Only One Real Rule Here**
> 
> Every value in both arrays must be examined at least once to determine the sorted order, so no approach can do better than 1 full sort of each array.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every combination of swaps) | Combinatorial in array length and swap count | O(array length) | Correct only on tiny inputs, utterly infeasible otherwise. |
| Sort then greedy pairing | O(array length times its logarithm) | O(array length), for the sorted copies | The expected and correct approach, exploiting freely chosen swap positions. |

---

## Key Takeaways

The core idea is that when operations can freely target any position, a problem often reduces entirely to comparing sorted values directly, since positions themselves carry no meaningful information once every position is equally reachable.

### Common Mistakes

- Continuing to swap even after a comparison stops favoring it, accidentally lowering the total sum instead of raising it.
- Sorting array b in the wrong direction, comparing its smallest values instead of its largest.
- Forgetting to cap the comparison walk at the allowed number of swaps, even when more beneficial pairs might otherwise exist.
- Assuming specific positions matter, and unnecessarily tracking which original indices get swapped.

### Edge Cases

| Case | Detail |
|---|---|
| No swaps allowed at all | Correctly results in array a's original sum, unchanged. |
| Every value in array b exceeding every value in array a | Correctly results in every allowed swap being used, up to the full swap limit. |
| Every value in array b already smaller than every value in array a | Correctly results in no swaps being performed, despite swaps being allowed. |
| Arrays containing duplicate values across both a and b | Correctly handled, since the comparison only cares about relative value, not uniqueness. |

### Interview Tips

This problem rewards recognizing that freely chosen operation positions often eliminate the need to reason about placement at all, reducing the problem to a direct comparison of sorted values. Clearly explaining why pairing the smallest values against the largest always maximizes total gain demonstrates a solid grasp of this greedy exchange argument.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if swaps were restricted to matching positions only, think about how the problem would then require comparing each position's own pair directly, rather than freely sorted values.  
>   
> If they say what if you needed to also minimize array b's sum at the same time, think about whether the same greedy pairing already achieves both goals simultaneously.  
>   
> If they say can you also report which specific swaps to perform, think about how the sorted positions used during the comparison already identify them directly.

### Interview Follow up Questions

- How would this approach change if swaps were restricted to matching positions between the 2 arrays only?
- How would you also report the specific swaps performed, not just the resulting maximum sum?
- What would change if you needed to maximize the sum of array a while also minimizing the sum of array b?
- How would you adapt this approach if more than 2 arrays were involved, all able to swap freely with each other?

### Pattern Connections

- Sort then greedy pairing, a foundational pattern whenever freely assignable operations reduce a problem to comparing sorted values directly.
- Exchange argument reasoning, a standard technique for proving that a specific pairing strategy can never be improved upon.
- Early stopping in a greedy scan, a common optimization whenever further steps are guaranteed to stop helping once a threshold condition fails.

> **Complexity Summary**
> 
> The sort then greedy pairing approach runs in O(array length times its logarithm) time, using O(array length) space for the sorted copies.

---

## Final Summary

- Pattern: sort then greedy pairing for freely assignable swap operations.
- Core Idea: pairing array a's smallest values against array b's largest values always maximizes the total achievable gain.
- Time: O(array length times its logarithm), from sorting both arrays once.
- Space: O(array length), for the sorted copies.
- Most Important Observation: since swap positions are chosen freely, only the actual values involved ever matter, never their original placement.
- Interview Difficulty: beginner, a clean introduction to reducing freely assignable operations to sorted comparisons.
- One line memory trick: sort a ascending and b descending, then swap matched positions only while it helps.

---

# Practice in the code editor

## Problem

You are given two arrays a and b, both consisting of n positive integers, and an integer k.

In one move, you can choose two indices i and j (1 <= i, j <= n) and swap a_i and b_j, that is, a_i becomes b_j and b_j becomes a_i. The indices i and j may be equal or different.

Your task is to find the maximum possible sum you can obtain in the array a if you can do no more than k such moves (possibly zero).

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each test case takes three lines: the first contains n and k, the second contains n integers a_1, ..., a_n, and the third contains n integers b_1, ..., b_n.

Output format: for each test case print one line with the maximum possible sum of the array a after at most k swaps.

## Examples

**Example 1**

```
Input:  t = 1, n = 2, k = 1, a = [1,2], b = [3,4]
Output: 6
```

Swap a_1 = 1 with b_2 = 4. Then a = [4,2] and its sum is 6.
**Example 2**

```
Input:  t = 1, n = 5, k = 3, a = [1,2,3,4,5], b = [10,10,10,10,10]
Output: 39
```

Swap the three smallest elements 1, 2 and 3 of a with three 10s of b. Then a = [10,10,10,4,5] and its sum is 39.
**Example 3**

```
Input:  t = 1, n = 4, k = 4, a = [1,1,1,1], b = [10,10,10,10]
Output: 40
```

All four elements can be swapped, so a becomes [10,10,10,10] with sum 40.

## Constraints

- `1 <= t <= 200`
- `1 <= n <= 30`
- `0 <= k <= n`
- `1 <= a_i, b_i <= 30`

## Hints

<details><summary>Hint 1</summary>

Since swap positions are chosen freely, only the values matter, never their original placement.

</details>

<details><summary>Hint 2</summary>

Sort a ascending and b descending, then compare matching positions.

</details>

<details><summary>Hint 3</summary>

Stop the moment a comparison no longer favors swapping.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> a(n), b(n);
    for (auto &v : a) cin >> v;
    for (auto &v : b) cin >> v;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[] a = new int[n], b = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        for (int i = 0; i < n; i++) b[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);
const b = lines[2].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
2 1
1 2
3 4
```

Expected output:

```
6
```

