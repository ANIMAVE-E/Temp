# Odd-Even Subsequence

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: binary-search, greedy, arrays · Category: Sorting And Searching

> Minimize a subsequence's cost, the smaller of its odd and even position maximums, using binary search on the answer with a greedy feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1370d-odd-even-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1370d-odd-even-subsequence

## Problem Statement

Given an array and a target length, consider every subsequence of that exact length, numbering its positions starting from 1. A subsequence's cost is the smaller of 2 values: the maximum among its values sitting at odd positions, and the maximum among its values sitting at even positions. Find the minimum possible cost over every subsequence of the given target length.

![A subsequence's cost is the smaller of its odd position maximum and its even position maximum, and the goal is to minimize this cost.](../images/cf-1370d-odd-even-subsequence/1786397574470-564459636.png)

*A subsequence's cost is the smaller of its odd position maximum and its even position maximum, and the goal is to minimize this cost.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum possible cost, defined as the smaller of the odd and even position maximums, over every subsequence of a given target length. |
| Input | The array's length, the target subsequence length, and the array itself. |
| Output | The minimum achievable cost. |
| Constraints | The array can be large enough that checking every possible subsequence directly is far too slow. |
| Requirements | Positions within a chosen subsequence are numbered starting from 1, based only on their order within that subsequence, not their original array position. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary search on the answer with a greedy feasibility check, recognizing that achievability only ever gets easier as the candidate cost grows, and that feasibility itself can be checked with a single greedy linear scan. |
| Difficulty | Advanced |
| Tags | Binary Search, Greedy, Arrays |
| Interview Focus | Recognizing when a minimization question has a monotonic achievability structure, allowing binary search on the answer combined with an efficient feasibility check to replace an exhaustive search entirely. |

---

## Understand the Problem

Since a subsequence's cost is the smaller of its odd position maximum and its even position maximum, a candidate cost value is achievable exactly when there exists a subsequence of the target length whose odd position values all stay within that candidate, regardless of the even position values, or whose even position values all stay within that candidate, regardless of the odd position values. This splits the question into 2 separate, simpler feasibility checks for any given candidate value.

> **A Simple Way to Picture This**
> 
> Picture 2 separate games, in 1 only the odd numbered seats have a height limit, in the other only the even numbered seats do, and a candidate cost succeeds if either game can still seat enough people.

---

## Understand with Examples

### Example: array 1, 2, 3, 4, 5, target length 3

Choosing the subsequence 1, 2, 3 gives odd position values 1 and 3, with maximum 3, and an even position value of 2, with maximum 2, so its cost is the smaller of these, 2. No subsequence of length 3 from this array achieves a smaller cost, making 2 the final answer.

![Checking whether a candidate cost is achievable only requires 1 quick pass, constraining either the odd positions or the even positions to that candidate.](../images/cf-1370d-odd-even-subsequence/1786397576681-12479520.png)

*Checking whether a candidate cost is achievable only requires 1 quick pass, constraining either the odd positions or the even positions to that candidate.*

### Example: why achievability is monotonic

If some candidate cost value is already achievable, then any larger candidate value is also achievable, simply by reusing the exact same subsequence, since a larger limit can never make a previously valid choice invalid, confirming that achievability only ever improves as the candidate grows.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a subsequence's cost is the smaller of its odd and even position maximums, so a candidate cost is achievable exactly when 1 of these 2 roles can be kept within that candidate for a subsequence of the target length.  
>   
> Observation 2: checking whether the odd position role can be kept within a candidate value is a purely greedy question, scanning the array once and placing every eligible value as early as possible.  
>   
> Observation 3: the exact same greedy check applies symmetrically to the even position role, just shifted by 1 position.  
>   
> Observation 4: achievability only ever improves as the candidate value grows larger, since any subsequence valid for a smaller candidate remains valid for every larger one too.  
>   
> Observation 5: this monotonic structure means binary searching over candidate values, using the greedy feasibility check at each step, finds the smallest achievable candidate directly.

![Binary searching over candidate cost values, combined with a greedy feasibility check at each step, replaces searching over every possible subsequence directly.](../images/cf-1370d-odd-even-subsequence/1786397578475-722278750.png)

*Binary searching over candidate cost values, combined with a greedy feasibility check at each step, replaces searching over every possible subsequence directly.*

This turns the problem into a binary search over possible values, with a fast greedy check at each step.

---

## Brute Force Solution

A brute force approach might generate every possible subsequence of the target length directly, compute each one's cost, and track the smallest cost found.

### Step by step algorithm

- Generate every possible subsequence of the array with exactly the target length.
- For each subsequence, compute its odd position maximum and its even position maximum.
- Take the smaller of these 2 maximums as this subsequence's cost.
- Compare this cost against the smallest cost found so far.
- Report the smallest cost found across every possible subsequence.

![Generating every possible subsequence directly repeats work that a binary search with a greedy feasibility check would avoid entirely.](../images/cf-1370d-odd-even-subsequence/1786397580099-368664684.png)

*Generating every possible subsequence directly repeats work that a binary search with a greedy feasibility check would avoid entirely.*

**python**

```python
def brute_force(a, k):
    from itertools import combinations

    best = None
    for combo in combinations(a, k):
        odds = combo[0::2]
        evens = combo[1::2]
        cost = min(max(odds), max(evens) if evens else float('inf'))
        if best is None or cost < best:
            best = cost

    return best
```

**java**

```java
static int bruteForce(int[] a, int k) {
    // Generate every possible subsequence directly,
    // far too slow once the array grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a, int k) {
    // Generate every possible subsequence directly,
    // far too slow once the array grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible subsequence is generated directly, guaranteeing correctness by exhaustive search.
- Computing each subsequence's cost matches the problem's own definition exactly.
- This approach works correctly on tiny arrays, but the number of possible subsequences grows explosively as the array grows.

---

## Analyze the Brute Force

Generating every possible subsequence of the target length means the total count grows combinatorially with the array's size, which becomes utterly impractical well before the given limits are reached, especially since achievability against any single candidate cost can already be checked with just 1 quick greedy pass, without ever needing to enumerate subsequences explicitly.

> **Time and Space Complexity**
> 
> Time: O(array length choose target length), from enumerating every subsequence.  
> Space: O(target length), for a single subsequence.

This motivates binary searching over candidate cost values, using a greedy feasibility check at each step.

---

## Optimize the Solution

Binary search over the possible range of cost values. At each candidate value, run a greedy feasibility check for the odd position role, and separately for the even position role, each scanning the array once and placing an eligible value into the subsequence whenever it fits the currently required role. If either check reaches the target length, the candidate is achievable, and the search continues toward smaller values; otherwise it moves toward larger ones.

![Binary searching over cost values, combined with a fast greedy feasibility check per role, replaces enumerating every subsequence directly.](../images/cf-1370d-odd-even-subsequence/1786397581856-943137413.png)

*Binary searching over cost values, combined with a fast greedy feasibility check per role, replaces enumerating every subsequence directly.*

- Set the search range from the smallest to the largest value present in the array.
- At each candidate value during the binary search, run a greedy scan constraining only the odd positions to that candidate, counting how long a subsequence can be built this way.
- Run the same greedy scan again, this time constraining only the even positions instead.
- If either scan reaches the target length, mark this candidate as achievable and continue searching for a smaller one.
- Otherwise, mark this candidate as not achievable and search for a larger one, until the smallest achievable candidate is found.

---

## Optimized Solution

### Dry run for array 1, 2, 3, 4, 5, target length 3

Checking the candidate value 2, the greedy scan constraining odd positions places 1 at the first position, since it is within 2, then any value at the second position, then needs another value within 2 at the third position, which the 2 itself provides, reaching the target length of 3 and confirming achievability, matching the earlier walkthrough exactly.

### Why This Works

Since a subsequence's cost is the smaller of its 2 role maximums, a candidate cost is achievable exactly when 1 of these 2 roles can be satisfied for a subsequence of the target length, and greedily placing every eligible value as early as possible while scanning the array once is guaranteed to build the longest possible subsequence for that role, since delaying a valid placement can never help and might cause a later opportunity to be missed, making the binary search over candidates correctly converge to the true minimum achievable cost.

### Code walkthrough

**python**

```python
def is_feasible(a, k, x, start_odd):
    length = 0
    for v in a:
        needs_limit = (length % 2 == 0) if start_odd else (length % 2 == 1)
        if needs_limit:
            if v <= x:
                length += 1
        else:
            length += 1
        if length == k:
            return True
    return length >= k

def solve(a, k):
    lo, hi = min(a), max(a)
    while lo < hi:
        mid = (lo + hi) // 2
        if is_feasible(a, k, mid, True) or is_feasible(a, k, mid, False):
            hi = mid
        else:
            lo = mid + 1
    return lo
```

**java**

```java
static boolean isFeasible(int[] a, int k, int x, boolean startOdd) {
    int length = 0;
    for (int v : a) {
        boolean needsLimit = startOdd ? (length % 2 == 0) : (length % 2 == 1);
        if (needsLimit) {
            if (v <= x) length++;
        } else {
            length++;
        }
        if (length == k) return true;
    }
    return length >= k;
}

static int solve(int[] a, int k) {
    int lo = Arrays.stream(a).min().getAsInt();
    int hi = Arrays.stream(a).max().getAsInt();
    while (lo < hi) {
        int mid = lo + (hi - lo) / 2;
        if (isFeasible(a, k, mid, true) || isFeasible(a, k, mid, false)) {
            hi = mid;
        } else {
            lo = mid + 1;
        }
    }
    return lo;
}
```

**cpp**

```cpp
bool isFeasible(vector<int>& a, int k, int x, bool startOdd) {
    int length = 0;
    for (int v : a) {
        bool needsLimit = startOdd ? (length % 2 == 0) : (length % 2 == 1);
        if (needsLimit) {
            if (v <= x) length++;
        } else {
            length++;
        }
        if (length == k) return true;
    }
    return length >= k;
}

int solve(vector<int>& a, int k) {
    int lo = *min_element(a.begin(), a.end());
    int hi = *max_element(a.begin(), a.end());
    while (lo < hi) {
        int mid = lo + (hi - lo) / 2;
        if (isFeasible(a, k, mid, true) || isFeasible(a, k, mid, false)) {
            hi = mid;
        } else {
            lo = mid + 1;
        }
    }
    return lo;
}
```

---

## Further Optimization (If Possible)

Since each feasibility check already runs in a single linear pass over the array, and binary search only needs a logarithmic number of these checks, this approach already runs close to optimal, dominated only by the unavoidable cost of scanning the array during each check.

> **Why There Is Only One Real Rule Here**
> 
> Every candidate cost during the binary search must be checked with at least 1 full pass over the array, so no approach can skip this scanning step entirely.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every subsequence) | O(array length choose target length) | O(target length) | Correct only on tiny inputs, hopelessly slow otherwise. |
| Binary search with greedy feasibility check | O(array length times the logarithm of the value range) | O(1) additional space | The expected and correct approach, exploiting monotonic achievability. |

---

## Key Takeaways

The core idea is that when a minimization question has a monotonic achievability structure, binary searching over candidate answers, combined with an efficient greedy feasibility check at each step, replaces an otherwise exhaustive search over every possible configuration.

### Common Mistakes

- Checking only the odd position role or only the even position role, forgetting that either 1 succeeding is enough to make a candidate achievable.
- Greedily requiring every single array value to satisfy the current role's limit, instead of only the values landing in the constrained positions.
- Setting the binary search range incorrectly, such as starting below the array's true minimum or above its true maximum.
- Forgetting that positions are numbered based on their order within the chosen subsequence, not their original position in the array.

### Edge Cases

| Case | Detail |
|---|---|
| Target length equal to 2 | Correctly handled, since 1 role has only a single constrained position to satisfy. |
| Every array value identical | Correctly results in that shared value as the minimum achievable cost. |
| Target length equal to the full array length | Correctly reduces to directly computing the cost of the entire array taken as 1 subsequence. |
| The array's minimum value already appearing early enough to satisfy 1 role easily | Correctly identified quickly during the binary search's lower range checks. |

### Interview Tips

This problem rewards recognizing that achievability against a candidate value only ever improves as that candidate grows, a hallmark of problems suited to binary search on the answer. Clearly explaining why the odd and even position roles can be checked entirely independently, and why either succeeding is sufficient, demonstrates a strong grasp of decomposing a combined condition into separate, simpler checks.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the cost were defined as the larger of the 2 maximums instead of the smaller, think about how the binary search direction and feasibility combination would need to change.  
>   
> If they say what if 3 alternating roles were used instead of just 2, think about how the greedy feasibility check would need to track position modulo 3 instead of modulo 2.  
>   
> If they say can you also reconstruct the actual subsequence achieving the minimum cost, think about how rerunning the successful greedy check at the final answer already identifies it directly.

### Interview Follow up Questions

- How would this approach change if the cost were defined as the larger of the 2 maximums instead of the smaller?
- How would you extend this approach to 3 or more alternating positional roles instead of just 2?
- What would change if you needed to reconstruct the actual subsequence achieving the minimum cost, not just its value?
- How would you adapt this approach if the array could be updated between repeated queries?

### Pattern Connections

- Binary search on the answer, a foundational technique whenever a minimization or maximization question has a monotonic achievability structure.
- Greedy feasibility checking, a common building block whenever a fixed threshold's achievability can be verified with a single pass.
- Decomposing a combined condition into independent checks, a widely applicable strategy whenever a value is defined as the best or worst of several separate roles.

> **Complexity Summary**
> 
> The binary search with greedy feasibility check approach runs in O(array length times the logarithm of the value range) time, using O(1) additional space.

---

## Final Summary

- Pattern: binary search on the answer with a greedy feasibility check.
- Core Idea: a candidate cost is achievable exactly when either the odd position role or the even position role can be satisfied for a subsequence of the target length.
- Time: O(array length times the logarithm of the value range), from the binary search and its greedy checks.
- Space: O(1) additional space.
- Most Important Observation: achievability only ever improves as the candidate cost value grows larger.
- Interview Difficulty: advanced, a rewarding exercise in combining binary search with a greedy feasibility check.
- One line memory trick: binary search the cost, greedily check both the odd role and the even role at each step.

---

# Practice in the code editor

## Problem

Ashish has an array a of size n.

A subsequence of a is a sequence that can be obtained from a by deleting some elements (possibly none) without changing the order of the remaining elements.

Consider a subsequence s of a. Its cost is the minimum of the following two values:
- the maximum among all elements at odd indices of s,
- the maximum among all elements at even indices of s.

The index of an element is its position in s, not its position in a, and positions are numbered from 1. So the cost of s is min(max(s_1, s_3, s_5, ...), max(s_2, s_4, s_6, ...)). For example, the cost of [7,5,6] is min(max(7,6), max(5)) = min(7,5) = 5.

Help Ashish find the minimum cost of a subsequence of size exactly k.

Input format:
The first line contains two integers n and k. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
Print a single integer, the minimum cost of a subsequence of size k.

## Examples

**Example 1**

```
Input:  n = 5, k = 3, a = [1,2,3,4,5]
Output: 2
```

Take the subsequence [1,2,3]. The odd positions hold 1 and 3, the even position holds 2, so the cost is min(3, 2) = 2. A cost of 1 is impossible because only one element equals 1, while either both odd positions or the even position (which needs an element before it) would have to be at most 1.
**Example 2**

```
Input:  n = 2, k = 2, a = [5,1]
Output: 1
```

The only subsequence of size 2 is [5,1], whose cost is min(5, 1) = 1.
**Example 3**

```
Input:  n = 6, k = 2, a = [9,9,9,9,9,1]
Output: 1
```

Take [9,1]. Its cost is min(9, 1) = 1.

## Constraints

- `2 <= k <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A candidate cost is achievable when either the odd positions or the even positions of some length k subsequence can stay within it.

</details>

<details><summary>Hint 2</summary>

Checking a single candidate against 1 role is a greedy linear scan.

</details>

<details><summary>Hint 3</summary>

Achievability only improves as the candidate grows, so binary search the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> a(n);
    for (auto &v : a) cin >> v;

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 3
1 2 3 4 5
```

Expected output:

```
2
```

