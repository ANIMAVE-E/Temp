# Jury Meeting

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: math, number-theory, combinatorics · Category: Math And Number Theory

> Count how many orderings of jury members, cycled repeatedly with skipping, never have the same member tell 2 tasks back to back, using a direct formula based on the top 2 distinct task count levels.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1292c-jury-meeting  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1292c-jury-meeting

## Problem Statement

There are n jury members, and the i-th member has a_i tasks to describe. An order is chosen for the members, and the group repeatedly goes around that same order, with each member telling 1 task if they still have any remaining, or being skipped otherwise, continuing until every task from every member has been told. An order is called nice if no member ever tells 2 or more of their own tasks back to back in the overall sequence of tasks told. Count how many orders are nice, reporting the answer modulo 998244353.

![Repeatedly cycling through a chosen order of jury members, skipping anyone with no tasks left, either avoids or eventually causes some member to tell 2 tasks in a row.](../images/cf-1292c-jury-meeting/1786377691419-769687314.png)

*Repeatedly cycling through a chosen order of jury members, skipping anyone with no tasks left, either avoids or eventually causes some member to tell 2 tasks in a row.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many orderings of n jury members, cycled repeatedly with skipping, never have the same member tell 2 tasks back to back. |
| Input | The number of jury members and each member's task count. |
| Output | The number of nice orderings, modulo 998244353. |
| Constraints | The number of jury members stays large enough that trying every possible ordering directly is far too slow. |
| Requirements | The group repeats the same chosen order over and over, skipping any member with no tasks remaining, until everyone is finished. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Boundary case counting, recognizing that within any single pass around the order nobody can repeat, so the only danger is at the seam between 1 pass ending and the next beginning, once most members have run out of tasks. |
| Difficulty | Advanced |
| Tags | Math, Number Theory, Combinatorics |
| Interview Focus | Recognizing that the risk of 2 consecutive tasks by the same member only ever appears once most other members have been exhausted, reducing the whole problem to comparing the largest task count against the next largest. |

---

## Understand the Problem

During any single pass around the chosen order, each member with tasks remaining tells exactly 1 task, so no member can ever tell 2 tasks within the same pass. The only place a repeat can happen is at the seam between the last teller of 1 pass and the first teller of the next pass, and this seam only becomes dangerous once the group of members still having tasks left has shrunk enough that the same member ends up both last in 1 pass and first in the next. This shrinking is entirely governed by how the task counts compare to each other, especially the very largest count against the next largest.

> **A Simple Way to Picture This**
> 
> Picture almost everyone finishing their tasks together after a few rounds, leaving only 1 or 2 people still going. If just 1 person is left going alone for 2 or more further rounds, they are forced to speak twice in a row purely because nobody else remains to separate their turns.

---

## Understand with Examples

### Example: counts 2, 2, 1

2 members share the largest count of 2. Since both of them still have a task remaining together in the final round, they naturally separate each other's turns the entire way through, and every single ordering of the 3 members turns out to be nice, giving all 6 possible orderings as the answer.

![With 2 members tied for the largest count, they always keep each other company through the final rounds, so every ordering avoids any back to back repeat.](../images/cf-1292c-jury-meeting/1786377693414-826346909.png)

*With 2 members tied for the largest count, they always keep each other company through the final rounds, so every ordering avoids any back to back repeat.*

### Example: counts 3, 1

1 member has 3 tasks and the other has only 1. After the first round, the second member is already finished, leaving the first member completely alone for 2 more rounds in a row, which forces that member to tell 2 tasks back to back no matter which of the 2 possible orderings is chosen, giving an answer of 0.

### Example: counts 2, 1, 1

1 member uniquely holds the largest count of 2, while the other 2 members are tied 1 step behind at count 1. After the first round, only the member with 2 tasks remains, telling alone in the second round. This is only safe if that member was not also the very last teller of the first round, which happens in exactly 4 of the 6 possible orderings, giving a final answer of 4.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: within any single pass, nobody can repeat, so only the seam between passes ever matters.  
>   
> Observation 2: once 2 or more members are tied for the single largest task count, they always survive together through the final rounds, keeping each other company, so every ordering is automatically nice.  
>   
> Observation 3: if exactly 1 member uniquely holds the largest count, and it is more than 1 step ahead of the next largest count, that member is forced to go alone for 2 or more full rounds, making every ordering fail.  
>   
> Observation 4: if exactly 1 member uniquely holds the largest count, and it is exactly 1 step ahead of the next largest count, the only danger is that member being the very last teller of the round just before going solo, which can be counted directly.  
>   
> Observation 5: the number of members tied at that next largest count determines exactly what fraction of orderings are safe.

![The entire outcome is governed by just 2 numbers, how many members share the largest count and how far behind the next largest count sits.](../images/cf-1292c-jury-meeting/1786377695229-494091230.png)

*The entire outcome is governed by just 2 numbers, how many members share the largest count and how far behind the next largest count sits.*

This turns a problem about an entire simulated process into a direct comparison between the top 2 distinct task counts and how many members occupy each.

---

## Brute Force Solution

A brute force approach might try every possible ordering of the jury members directly, simulating the entire round robin telling process for each one, and counting how many orderings never have the same member tell 2 tasks back to back.

### Step by step algorithm

- Generate every possible ordering of the n jury members.
- For each ordering, simulate the repeated round robin process, tracking each member's remaining task count.
- During the simulation, track who told the most recent task, and check whether the next teller is ever the same member.
- If no repeat ever occurs across the whole simulation, count this ordering as nice.
- Report the total count of nice orderings found across every possible ordering tried.

![Simulating the full process for every possible ordering repeats an enormous amount of shared structure across similar orderings.](../images/cf-1292c-jury-meeting/1786377697043-204233951.png)

*Simulating the full process for every possible ordering repeats an enormous amount of shared structure across similar orderings.*

**python**

```python
def brute_force(a):
    from itertools import permutations
    n = len(a)
    count = 0

    for p in permutations(range(n)):
        remaining = a[:]
        last_teller = None
        total = sum(a)
        told = 0
        nice = True
        while told < total and nice:
            progressed = False
            for idx in p:
                if remaining[idx] > 0:
                    if last_teller == idx:
                        nice = False
                        break
                    remaining[idx] -= 1
                    last_teller = idx
                    told += 1
                    progressed = True
            if not progressed:
                break
        if nice:
            count += 1

    return count
```

**java**

```java
static long bruteForce(int[] a) {
    // Try every possible ordering directly, simulating the full round
    // robin process and checking for any back to back repeat.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a) {
    // Try every possible ordering directly, simulating the full round
    // robin process and checking for any back to back repeat.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible ordering is simulated directly, guaranteeing the correct count by exhaustive search.
- The simulation tracks the most recent teller explicitly, matching the definition of a nice ordering exactly.
- This approach works correctly on tiny numbers of jury members, but the number of orderings grows factorially, far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Trying every possible ordering means the number of cases to check grows factorially with the number of jury members, and simulating the full round robin process for each one adds further work on top of that, making this approach completely impractical once the number of jury members reaches anywhere near the actual problem's guaranteed scale of up to 200000.

> **Time and Space Complexity**
> 
> Time: factorial in the number of jury members, from trying every possible ordering.  
> Space: proportional to the number of jury members for each simulated ordering.

This motivates identifying the exact structural condition that makes an ordering nice, replacing the exhaustive search with a direct formula based on the top 2 distinct task counts.

---

## Optimize the Solution

Find the single largest task count and how many members share it, along with the next largest distinct task count and how many members share that, then apply a direct formula based on how these 2 counts compare.

![Comparing just the top 2 distinct task counts, and how many members occupy each, is enough to determine the entire answer.](../images/cf-1292c-jury-meeting/1786377698741-157401832.png)

*Comparing just the top 2 distinct task counts, and how many members occupy each, is enough to determine the entire answer.*

- Find the largest task count present among all members, and count how many members hold exactly that count.
- If 2 or more members hold that largest count, every possible ordering is nice, so the answer is the factorial of the number of members.
- Otherwise, find the next largest distinct task count, and count how many members hold exactly that count.
- If the largest count is more than 1 greater than this next largest count, no ordering can ever be nice, so the answer is 0.
- Otherwise, the largest count is exactly 1 greater than the next largest count, and the answer is the factorial of the number of members multiplied by the count of members at the next largest level, divided by 1 more than that count, all under the given modulus.

---

## Optimized Solution

### Dry run for counts 2, 1, 1

The largest count is 2, held by exactly 1 member. The next largest distinct count is 1, held by 2 members. Since 2 is exactly 1 greater than 1, the formula applies directly: the factorial of 3 members is 6, multiplied by 2, the number of members at the next largest level, divided by 3, 1 more than that count, giving 6 times 2 divided by 3, which equals 4, matching the earlier worked example exactly.

### Why This Works

When 2 or more members share the largest count, they remain active together through every remaining round until the very end, so neither of them can ever be forced into isolation, making every ordering automatically nice. When exactly 1 member uniquely holds the largest count, that member eventually becomes the sole surviving teller once every member at the next lower level has finished, and the only danger is that member also happening to be the very last teller of the round immediately before going solo. Whether that danger occurs depends only on the relative order between the unique top member and the group tied at the next level, and counting how often the top member ends up last among that specific group, relative to the group's own arrangement, produces the exact fraction that the formula captures.

![The fraction of safe orderings depends only on how the unique top member's position compares to the group tied just below it.](../images/cf-1292c-jury-meeting/1786377700457-305813120.png)

*The fraction of safe orderings depends only on how the unique top member's position compares to the group tied just below it.*

### Code walkthrough

**python**

```python
MOD = 998244353

def solve(a):
    n = len(a)
    fact = 1
    for i in range(1, n + 1):
        fact = fact * i % MOD

    mx = max(a)
    cnt_mx = a.count(mx)
    if cnt_mx >= 2:
        return fact

    rest_max = max(v for v in a if v != mx)
    cnt_rest = a.count(rest_max)
    if mx - rest_max >= 2:
        return 0

    inv = pow(cnt_rest + 1, MOD - 2, MOD)
    return fact * cnt_rest % MOD * inv % MOD
```

**java**

```java
static final long MOD = 998244353;

static long solve(int[] a) {
    int n = a.length;
    long fact = 1;
    for (int i = 1; i <= n; i++) fact = fact * i % MOD;

    int mx = 0;
    for (int v : a) mx = Math.max(mx, v);
    int cntMx = 0;
    for (int v : a) if (v == mx) cntMx++;
    if (cntMx >= 2) return fact;

    int restMax = 0;
    for (int v : a) if (v != mx) restMax = Math.max(restMax, v);
    int cntRest = 0;
    for (int v : a) if (v == restMax) cntRest++;
    if (mx - restMax >= 2) return 0;

    long inv = modPow(cntRest + 1, MOD - 2, MOD);
    return fact * cntRest % MOD * inv % MOD;
}

static long modPow(long base, long exp, long mod) {
    long result = 1;
    base %= mod;
    while (exp > 0) {
        if ((exp & 1) == 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}
```

**cpp**

```cpp
const long long MOD = 998244353;

long long modPow(long long base, long long exp, long long mod) {
    long long result = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}

long long solve(vector<int>& a) {
    int n = a.size();
    long long fact = 1;
    for (int i = 1; i <= n; i++) fact = fact * i % MOD;

    int mx = *max_element(a.begin(), a.end());
    int cntMx = count(a.begin(), a.end(), mx);
    if (cntMx >= 2) return fact;

    int restMax = 0;
    for (int v : a) if (v != mx) restMax = max(restMax, v);
    int cntRest = count(a.begin(), a.end(), restMax);
    if (mx - restMax >= 2) return 0;

    long long inv = modPow(cntRest + 1, MOD - 2, MOD);
    return fact * cntRest % MOD * inv % MOD;
}
```

---

## Further Optimization (If Possible)

Since the answer only depends on the largest count, the next largest distinct count, and how many members occupy each, all of which can be found with a single pass over the task counts, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every member's task count must be examined at least once to find the top 2 distinct levels, which is already achieved in a single pass, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every ordering) | Factorial in the number of jury members | O(n) per simulated ordering | Correct on tiny cases only, completely impractical at the actual problem's scale. |
| Top 2 level comparison formula | O(n) | O(1) additional space | The expected and correct approach, built directly from the boundary analysis. |

---

## Key Takeaways

The core idea is that repeats can only ever happen at the seam between rounds, and once the largest and second largest task counts, along with how many members occupy each, are known, the entire answer follows directly, either as every ordering, no ordering, or a specific fraction of orderings.

### Common Mistakes

- Forgetting that a tie for the largest count always makes every ordering safe, regardless of how far behind everyone else is.
- Miscounting the gap between the largest and next largest count, especially when several distinct values are close together.
- Forgetting to compute a modular inverse when dividing under the given modulus, instead of using ordinary integer division.
- Only considering the largest and second largest values without correctly counting how many members occupy each level.

### Edge Cases

| Case | Detail |
|---|---|
| Every member has the exact same task count | Correctly results in every possible ordering being nice. |
| Exactly 2 members, with different counts differing by more than 1 | Correctly results in 0 nice orderings. |
| The second largest count is shared by every remaining member | Correctly handled by the same single formula, with count of members at that level as large as needed. |
| The largest count exceeds the second largest by exactly 1, with only 1 other member | Correctly reduces to half of all possible orderings being nice. |

### Interview Tips

This problem rewards recognizing that a seemingly complicated simulated process only has 1 real point of failure, right where the group of still active participants shrinks down to almost nobody. Clearly explaining why ties at the top level are always safe, and why the danger reduces to a clean combinatorial count once the gap is exactly 1, demonstrates strong structural reasoning under a modular arithmetic setting.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if 2 members were allowed to tell tasks back to back as long as it only happened once, think about how the counting argument would need to allow exactly 1 boundary violation instead of none.  
>   
> If they say what if members could tell more than 1 task per turn, think about how the notion of a round and a boundary seam would need to be redefined entirely.  
>   
> If they say can you explain why ties at the very top level are always completely safe, think about how those tied members always survive every remaining round together, never leaving anyone isolated.

### Interview Follow up Questions

- How would you adapt this approach if a small number of back to back repeats were allowed instead of none at all?
- Can you explain why a gap of exactly 1 between the top 2 levels produces a clean fractional formula rather than a more complicated expression?
- How would you compute this answer without precomputing factorials in advance, given many test cases share the same upper bound on n?
- What would change if members could leave and rejoin the process partway through with new tasks?

### Pattern Connections

- Boundary case counting, a pattern that appears whenever a repeated cyclic process only risks failure at a specific seam.
- Modular combinatorics, combining factorial counting with modular inverses under a fixed prime modulus.
- Reducing a full simulation to a small number of aggregate statistics, a valuable general technique for large scale counting problems.

> **Complexity Summary**
> 
> The top 2 level comparison formula runs in O(n) time, from a single pass to find the largest and next largest counts, using O(1) additional space beyond the factorial precomputation.

---

## Final Summary

- Pattern: boundary case counting based on the top 2 distinct task count levels.
- Core Idea: repeats can only happen at the seam between rounds, and this seam is only dangerous when exactly 1 member uniquely holds the largest count with a gap of exactly 1 to the next level.
- Time: O(n), from a single pass to find the relevant counts.
- Space: O(1) additional space beyond factorial precomputation.
- Most Important Observation: a tie for the largest count always makes every ordering safe, since tied members always survive the final rounds together.
- Interview Difficulty: advanced, since identifying the exact boundary condition and deriving its fractional formula takes real combinatorial insight.
- One line memory trick: ties at the top are always safe, a gap of 2 or more is always impossible, and a gap of exactly 1 scales with how crowded the next level is.

---

# Practice in the code editor

## Problem

n people came to a jury meeting, and the i-th jury member came up with a_i interesting tasks to discuss.

First an order of the jury members is chosen: a permutation p of the n members. Then the following procedure is repeated: the members tell their tasks one after another in the order p, first p_1, then p_2, ..., then p_n, then p_1 again, and so on. In each turn a member tells exactly one of his remaining tasks; a member with no tasks left is skipped. The procedure ends when all tasks have been told.

A permutation p is called nice if no jury member tells two or more of his own tasks in a row, that is, two tasks of the same member are never told one right after the other.

Count the number of nice permutations. Since the answer can be very large, print it modulo 998244353.

This version has a single test case per input.

Input format: the first line contains an integer n, the number of jury members. The second line contains n integers a_1, a_2, ..., a_n.

Output format: print a single integer, the number of nice permutations modulo 998244353.

## Examples

**Example 1**

```
Input:  a = [2,1,1]
Output: 4
```

Member 1 has 2 tasks and the others have 1. After the first round only member 1 has a task left, so if member 1 is the last in the order, his two tasks are told back to back. The order is nice exactly when member 1 is not last: 3! - 2 = 4 permutations.
**Example 2**

```
Input:  a = [3,1]
Output: 0
```

After member 2 has told his only task, member 1 still has at least 2 tasks and tells them in a row, whatever the order. No permutation is nice.
**Example 3**

```
Input:  a = [2,2,1]
Output: 6
```

Members 1 and 2 both have the maximum of 2 tasks, so in the last round both of them still speak and their tasks always alternate with someone else's. All 3! = 6 permutations are nice.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Within a single pass around the order, nobody can repeat, so only the seam between passes matters.

</details>

<details><summary>Hint 2</summary>

If 2 or more members share the largest count, they always survive together, and every ordering is safe.

</details>

<details><summary>Hint 3</summary>

If exactly 1 member uniquely holds the largest count, compare it against the next largest count and how many members share that level.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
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
        int n = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
2 1 1
```

Expected output:

```
4
```

