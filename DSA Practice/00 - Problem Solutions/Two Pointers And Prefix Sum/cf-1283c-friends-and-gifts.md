# Friends and Gifts

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: two-pointers, greedy, constructive-algorithms · Category: Two Pointers And Prefix Sum

> Complete a partial gift-giving assignment into a full derangement by greedily matching free positions with missing values, deferring or swapping to resolve rare self-assignment conflicts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1283c-friends-and-gifts  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1283c-friends-and-gifts

## Problem Statement

There are n friends exchanging gifts, where each friend gives exactly 1 gift and receives exactly 1 gift, and no friend may give a gift to themselves. Some friends already know who they will give a gift to, represented by a positive value f_i, while others are still undecided, represented by f_i equal to 0. All known values are distinct and never equal to their own position. Fill in every undecided value so that the resulting assignment forms a valid gift exchange, where every friend gives and receives exactly 1 gift, and nobody gives themselves a gift. At least 2 friends are guaranteed to still be undecided.

![Some friends already know their gift target, while others remain undecided, and every undecided choice must be filled in without anyone ending up giving themselves a gift.](../images/cf-1283c-friends-and-gifts/1786443832359-601248323.png)

*Some friends already know their gift target, while others remain undecided, and every undecided choice must be filled in without anyone ending up giving themselves a gift.*

| Field | Detail |
|---|---|
| Problem Summary | Complete a partial gift-giving assignment into a full one where every friend gives and receives exactly 1 gift, with nobody giving themselves a gift. |
| Input | The number of friends n, followed by n values f_i, either a specific friend or 0 for undecided. |
| Output | A completed assignment of n values forming a valid gift exchange. |
| Constraints | 2 <= n <= 2*10^5, known values are distinct and never equal to their own position, at least 2 values are 0. |
| Requirements | Every position must end up with a distinct value from 1 to n, and no position may end up equal to its own index. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy completion of a partial permutation into a derangement, recognizing that unfilled positions and unused values can be matched greedily, deferring any accidental self-match to a later position instead. |
| Difficulty | Intermediate |
| Tags | Two Pointers, Greedy, Constructive Algorithms |
| Interview Focus | Handling a constructive matching problem by processing 1 side greedily while carefully resolving the rare case where a direct match would violate a constraint. |

---

## Understand the Problem

Every position with a known non-zero value is already settled and does not need to change. The positions still holding 0 are the free positions, and the values from 1 to n that never appear among the known values are the missing values. Since the final assignment must be a valid permutation, there are exactly as many free positions as missing values, and the task reduces to pairing each free position with a distinct missing value, while making sure no free position ends up paired with a missing value equal to its own index.

> **A Simple Way to Picture This**
> 
> Picture 2 piles, 1 of empty seats still needing a name, and 1 of names still needing a seat, and the task is simply to seat every remaining name into a remaining seat without ever seating someone into their own seat.

---

## Understand with Examples

### Example: n = 5, f = [5, 0, 0, 2, 4]

Positions 2 and 3 are free, and the values not yet used are 1 and 3, since values 5, 2, and 4 already appear. Assigning value 3 to position 2 and value 1 to position 3 completes the array as 5, 3, 1, 2, 4, and neither free position ends up equal to its own index.

![Free positions are matched with missing values 1 at a time, always avoiding a free position receiving a value equal to its own index.](../images/cf-1283c-friends-and-gifts/1786443834526-11696776.png)

*Free positions are matched with missing values 1 at a time, always avoiding a free position receiving a value equal to its own index.*

### Example: n = 5, f = [0, 0, 5, 0, 0]

Here positions 1, 2, 4, and 5 are free, and the missing values are 1, 2, 3, and 4. Taking the largest remaining missing value, 4, for the first free position, 1, works fine since 4 does not equal 1. Continuing this way, taking the next largest remaining value each time and only deferring a value when it happens to match the current position exactly, keeps every assignment safe throughout.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: collect every free position, in order, and every missing value, and note that these 2 collections always have exactly the same size.  
>   
> Observation 2: process free positions 1 at a time, always taking the currently largest remaining missing value as the candidate assignment.  
>   
> Observation 3: if this candidate value happens to equal the current free position itself, it cannot be assigned here, so instead take the next largest remaining value for this position, and put the problematic value back to be tried again at a later free position.  
>   
> Observation 4: the only tricky case is when the problematic value is the very last one remaining, leaving no later free position to defer it to, which is instead resolved by swapping it with the value already assigned to an earlier free position.

![Deferring a problematic value to a later free position resolves almost every conflict, except when it is the very last value remaining.](../images/cf-1283c-friends-and-gifts/1786443836247-766816695.png)

*Deferring a problematic value to a later free position resolves almost every conflict, except when it is the very last value remaining.*

This turns the problem into 1 pass over the free positions, greedily assigning missing values while carefully handling the rare conflict case.

---

## Brute Force Solution

A brute force approach might try every possible way of pairing free positions with missing values, checking each complete pairing to see whether it avoids every self-assignment.

### Step by step algorithm

- Generate every possible bijection between the free positions and the missing values.
- For each candidate bijection, check whether any free position ends up equal to its own assigned value.
- Discard any candidate bijection that violates this condition.
- Return the first valid candidate bijection found.

![Generating every possible pairing between free positions and missing values grows factorially with the number of free positions.](../images/cf-1283c-friends-and-gifts/1786443838159-976642132.png)

*Generating every possible pairing between free positions and missing values grows factorially with the number of free positions.*

**python**

```python
def brute_force(free_positions, missing_values):
    # Try every possible bijection between free positions
    # and missing values, checking each for validity.
    # Omitted here for brevity, since the number of possible
    # bijections grows factorially with the input size.
    pass
```

**java**

```java
static int[] bruteForce(int[] freePositions, int[] missingValues) {
    // Try every possible bijection between free positions
    // and missing values, checking each for validity.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return freePositions;
}
```

**cpp**

```cpp
vector<int> bruteForce(vector<int>& freePositions, vector<int>& missingValues) {
    // Try every possible bijection between free positions
    // and missing values, checking each for validity.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return freePositions;
}
```

### Why the code is written this way

- Every possible pairing is generated, matching the problem's requirement of finding some valid completed assignment.
- Each candidate pairing is validated against the no-self-assignment rule directly.
- This approach could work in principle on tiny inputs, but the factorial number of possible pairings makes it completely infeasible once the free position count grows.

---

## Analyze the Brute Force

Since the number of possible bijections between free positions and missing values grows factorially with their count, this approach becomes completely infeasible almost immediately, especially since it ignores the fact that a simple greedy pass, deferring only rare conflicts, can construct a valid pairing directly.

> **Time and Space Complexity**
> 
> Time: factorial in the number of free positions, infeasible beyond very small inputs.  
> Space: proportional to the number of free positions, for storing each candidate pairing.

This motivates building the pairing directly through a single greedy pass, resolving conflicts as they arise instead of searching blindly.

---

## Optimize the Solution

Collect the free positions in order and the missing values, then process each free position 1 at a time, always taking the currently largest remaining missing value. If it equals the current position, defer it back into the pool and take the next largest value instead, except when it is the very last remaining value, in which case swap it with an already assigned earlier free position's value instead.

![A single greedy pass, deferring rare conflicts to later positions or swapping with an earlier one, replaces searching through every possible pairing.](../images/cf-1283c-friends-and-gifts/1786443839937-475100337.png)

*A single greedy pass, deferring rare conflicts to later positions or swapping with an earlier one, replaces searching through every possible pairing.*

- Read the array and collect the list of free positions, in order.
- Collect the list of missing values, those never used among the known non-zero entries.
- For each free position, take the currently largest remaining missing value as a candidate.
- If the candidate does not equal the current position, assign it directly.
- If it does equal the current position, and more missing values remain, take the next largest value instead, and put the candidate back into the pool.
- If it does equal the current position and no other missing values remain, swap it with the value already assigned to an earlier free position instead.

---

## Optimized Solution

### Dry run for n = 7, f = [7, 0, 0, 1, 4, 0, 6]

The free positions, in order, are 2, 3, and 6, and the missing values are 2, 3, and 5, since 7, 1, 4, and 6 already appear. Taking the largest remaining missing value, 5, for the first free position, 2, works fine, since 5 does not equal 2. Taking the next largest remaining value, 3, for the second free position, 3, would create a self-match, so instead the next largest remaining value, 2, is taken for position 3, and 3 is put back into the pool. For the final free position, 6, the only remaining value, 3, is taken, which does not equal 6, so it is assigned directly. The completed array becomes 7, 5, 2, 1, 4, 3, 6, and every check confirms no self-assignment occurs.

### Why This Works

Since every known value already avoids its own position by the problem's guarantee, only the newly assigned free positions could ever risk a self-match, and always preferring the currently largest remaining missing value keeps assignments as far as possible from small position indices, making conflicts rare. Whenever a conflict does arise, deferring it to a later free position works because that later position is guaranteed distinct from the current one, and the only case where no later position exists, the very last remaining value, is safely resolved by swapping with an already assigned earlier position, which is guaranteed different from both the swapped value and its own original assignment.

### Code walkthrough

**python**

```python
def solve(f):
    n = len(f)
    a = [0] * (n + 1)
    for i in range(1, n + 1):
        a[i] = f[i - 1]

    used = [False] * (n + 1)
    free_positions = []
    for i in range(1, n + 1):
        if a[i] == 0:
            free_positions.append(i)
        else:
            used[a[i]] = True

    missing_values = [v for v in range(1, n + 1) if not used[v]]

    for i, curr in enumerate(free_positions):
        candidate = missing_values.pop()
        if candidate != curr:
            a[curr] = candidate
        elif len(missing_values) == 0:
            prev = free_positions[i - 1]
            if candidate != prev:
                a[curr] = a[prev]
                a[prev] = candidate
            else:
                prev2 = free_positions[i - 2]
                a[curr] = a[prev2]
                a[prev2] = candidate
        else:
            next_candidate = missing_values.pop()
            a[curr] = next_candidate
            missing_values.append(candidate)

    return a[1:]
```

**java**

```java
static int[] solve(int[] f) {
    int n = f.length;
    int[] a = new int[n + 1];
    for (int i = 1; i <= n; i++) a[i] = f[i - 1];

    boolean[] used = new boolean[n + 1];
    List<Integer> freePositions = new ArrayList<>();
    for (int i = 1; i <= n; i++) {
        if (a[i] == 0) freePositions.add(i);
        else used[a[i]] = true;
    }

    Deque<Integer> missingValues = new ArrayDeque<>();
    for (int v = 1; v <= n; v++) if (!used[v]) missingValues.addLast(v);

    for (int i = 0; i < freePositions.size(); i++) {
        int curr = freePositions.get(i);
        int candidate = missingValues.pollLast();
        if (candidate != curr) {
            a[curr] = candidate;
        } else if (missingValues.isEmpty()) {
            int prev = freePositions.get(i - 1);
            if (candidate != prev) {
                a[curr] = a[prev];
                a[prev] = candidate;
            } else {
                int prev2 = freePositions.get(i - 2);
                a[curr] = a[prev2];
                a[prev2] = candidate;
            }
        } else {
            int nextCandidate = missingValues.pollLast();
            a[curr] = nextCandidate;
            missingValues.addLast(candidate);
        }
    }

    return Arrays.copyOfRange(a, 1, n + 1);
}
```

**cpp**

```cpp
vector<int> solve(vector<int>& f) {
    int n = f.size();
    vector<int> a(n + 1);
    for (int i = 1; i <= n; i++) a[i] = f[i - 1];

    vector<bool> used(n + 1, false);
    vector<int> freePositions;
    for (int i = 1; i <= n; i++) {
        if (a[i] == 0) freePositions.push_back(i);
        else used[a[i]] = true;
    }

    vector<int> missingValues;
    for (int v = 1; v <= n; v++) if (!used[v]) missingValues.push_back(v);

    for (int i = 0; i < (int)freePositions.size(); i++) {
        int curr = freePositions[i];
        int candidate = missingValues.back();
        missingValues.pop_back();
        if (candidate != curr) {
            a[curr] = candidate;
        } else if (missingValues.empty()) {
            int prev = freePositions[i - 1];
            if (candidate != prev) {
                a[curr] = a[prev];
                a[prev] = candidate;
            } else {
                int prev2 = freePositions[i - 2];
                a[curr] = a[prev2];
                a[prev2] = candidate;
            }
        } else {
            int nextCandidate = missingValues.back();
            missingValues.pop_back();
            a[curr] = nextCandidate;
            missingValues.push_back(candidate);
        }
    }

    return vector<int>(a.begin() + 1, a.end());
}
```

---

## Further Optimization (If Possible)

Since every free position and every missing value must be examined at least once to construct a valid completed assignment, this single greedy pass already runs in the fastest possible time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every free position needs some value assigned to it, so no approach can process fewer than the total number of free positions.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible pairing) | Factorial in the number of free positions | Proportional to the free position count | Completely infeasible beyond tiny inputs. |
| Greedy pass with deferred conflict handling | O(n) | O(n), for the free position and missing value lists | The expected and correct approach, resolving conflicts directly as they arise. |

---

## Key Takeaways

The core idea is that completing a partial permutation into a full derangement can be done through a single greedy pass, deferring any accidental self-match to a later position, and handling the rare final-value case by swapping with an already resolved earlier position.

### Common Mistakes

- Forgetting to defer a conflicting value back into the pool, instead assigning it directly and violating the no-self-assignment rule.
- Not separately handling the case where the conflicting value is the very last one remaining, leaving no later position to defer it to.
- Using the wrong earlier free position when swapping to resolve the final-value conflict.
- Overwriting an already-known non-zero value instead of only ever modifying the free positions.

### Edge Cases

| Case | Detail |
|---|---|
| Exactly 2 free positions | Correctly handled, since the swap fallback always has at least 1 earlier free position available when needed. |
| The final missing value coinciding with the very last free position | Correctly handled through the dedicated swap-with-earlier-position fallback. |
| All positions being free at once | Correctly handled, since the greedy pass processes them in order exactly as with any partial input. |
| No known values at all being close to n in value | Correctly handled, since candidates are always drawn from the true remaining missing value pool. |

### Interview Tips

This problem rewards recognizing that most positions can be filled greedily and safely, with only a narrow, well-defined conflict case needing special handling. Clearly explaining why deferring a conflicting value works, and why the very last value needs a different fallback, demonstrates strong constructive algorithm reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if more than 1 value could be deferred at once, think about whether the same deferral idea still resolves every conflict correctly with multiple pending values.  
>   
> If they say what if friends could give gifts to themselves in special cases, think about how removing that restriction would eliminate the need for the conflict handling entirely.  
>   
> If they say can you prove the swap fallback never introduces a new conflict, think about explaining why the earlier position's own assigned value is already guaranteed different from both itself and the new value.

### Interview Follow up Questions

- How would you prove that the swap fallback used for the last remaining value never introduces a new self-assignment?
- How would this approach change if multiple friends were each allowed to give more than 1 gift?
- What would change if the restriction were relaxed to allow at most 1 friend to give themselves a gift?
- How would you verify a completed assignment is correct without redoing the entire construction?

### Pattern Connections

- Greedy completion of partial permutations, a recurring technique whenever a partially fixed bijection needs to be completed under a constraint like no self-mapping.
- Deferred conflict resolution, a widely useful idea whenever a direct greedy choice occasionally needs to be postponed to a later step instead of abandoned.
- Constructive algorithms with a narrow fallback case, a common theme whenever a simple rule handles almost every case except 1 specific, well-understood exception.

> **Complexity Summary**
> 
> The greedy pass with deferred conflict handling runs in O(n) time, using O(n) space for the free position and missing value lists.

---

## Final Summary

- Pattern: greedy completion of a partial permutation into a full derangement.
- Core Idea: match free positions with missing values greedily, deferring any self-match to a later position, and swapping with an earlier position only for the rare final-value case.
- Time: O(n), from 1 pass over the free positions and missing values.
- Space: O(n), for the free position and missing value lists.
- Most Important Observation: only the assignment of newly filled positions can ever create a self-match, and deferring or swapping always resolves it.
- Interview Difficulty: intermediate, a solid introduction to constructive greedy algorithms with a narrow special case.
- One line memory trick: take the largest missing value each time, defer it if it matches the position, swap with an earlier one if it is the last value left.

---

# Practice in the code editor

## Problem

There are n friends who want to give New Year gifts to each other. Each friend must give exactly one gift and receive exactly one gift, and no friend may give a gift to himself.

For each friend the value f_i is known: f_i = 0 means the i-th friend has not decided whom to give the gift to, and 1  h_2 > ... > h_r be the friends that nobody gives a gift to yet, in decreasing order. Pair g_j with h_j. At most one j can have g_j = h_j (a friend paired with himself); if this happens, swap h_j with h_{j+1}, or with h_{j-1} if j is the last index. Then set f_{g_j} = h_j for every j.

Input format: the first line contains an integer n, the number of friends. The second line contains n integers f_1, f_2, ..., f_n separated by spaces.

Output format: print n integers separated by spaces, the completed values f_1, f_2, ..., f_n.

## Examples

**Example 1**

```
Input:  f = [5,0,0,2,4]
Output: [5,3,1,2,4]
```

Friends 2 and 3 have not decided, and friends 1 and 3 receive no gift yet. Pairing increasing [2, 3] with decreasing [3, 1] gives f_2 = 3 and f_3 = 1. Nobody gives to himself, and every friend now receives exactly one gift.
**Example 2**

```
Input:  f = [7,0,0,1,4,0,6]
Output: [7,5,2,1,4,3,6]
```

Undecided friends are [2, 3, 6] and friends without a gift are [5, 3, 2] in decreasing order. The pairing would give f_3 = 3, so the receivers of positions 2 and 3 are swapped to [5, 2, 3], which gives f_2 = 5, f_3 = 2 and f_6 = 3.
**Example 3**

```
Input:  f = [0,0,5,0,0]
Output: [4,3,5,2,1]
```

Undecided friends are [1, 2, 4, 5] and friends without a gift are [4, 3, 2, 1]. Pairing them gives f_1 = 4, f_2 = 3, f_4 = 2 and f_5 = 1, and nobody gets himself.

## Constraints

- `2 <= n <= 2 * 10^5`
- `0 <= f_i <= n`
- `f_i != i`
- `All non-zero f_i are distinct`
- `At least two values f_i are 0`

## Hints

<details><summary>Hint 1</summary>

Collect free positions (where f_i = 0) and missing values (never used as any f_i).

</details>

<details><summary>Hint 2</summary>

Greedily assign the largest remaining missing value to each free position, in order.

</details>

<details><summary>Hint 3</summary>

If it equals the current position, defer it to a later position, or swap with an earlier one if it is the last value left.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> f(n);
    for (auto &x : f) cin >> x;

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
        int n = sc.nextInt();
        int[] f = new int[n];
        for (int i = 0; i < n; i++) f[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    f = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const f = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
5 0 0 2 4
```

Expected output:

```
5 3 1 2 4
```
**Test 2**

Input:

```
7
7 0 0 1 4 0 6
```

Expected output:

```
7 5 2 1 4 3 6
```

