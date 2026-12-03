# Adding Powers

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: math, number-theory, bitmasks, greedy · Category: Binary Search

> Decide whether a target array can be built by distributing distinct powers of k among its positions, using base-k digit analysis with a shared-usage conflict check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1312c-adding-powers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1312c-adding-powers

## Problem Statement

There is an array v of n values, all starting at zero. At step i, starting from i equal to 0, you may either pick one position and add k raised to the power i to it, or skip that step entirely and add nothing anywhere. You control how many steps to take and what to do at each one. Given a target array a, determine whether v can be made exactly equal to a after some number of steps.

![Each step contributes one power of k to at most one position, and every power can only ever be used once in total.](../images/cf-1312c-adding-powers/1786229167931-136516943.png)

*Each step contributes one power of k to at most one position, and every power can only ever be used once in total.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether the target array a can be built by distributing distinct powers of k, each used at most once total, among its positions. |
| Input | Several test cases, each with n and k, followed by n target values. |
| Output | For each test case, print YES if the target is achievable, otherwise NO. |
| Constraints | n is up to 30, k is between 2 and 100, and each target value is up to 10 to the 16th power. |
| Requirements | Every power of k, k to the 0, k to the 1, and so on, can be assigned to at most one position across the entire process. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Base-k digit analysis with a shared-usage conflict check. |
| Difficulty | Intermediate |
| Tags | Math, Number Theory, Bitmasks, Greedy |
| Interview Focus | Recognizing that each target value must use only digits 0 or 1 in base k, and additionally that no single power of k can be claimed by two different positions. |

---

## Understand the Problem

Every value ever added to a position is some power of k, and across the whole process, each specific power of k, like k squared or k cubed, is used at most once in total, going to at most one position. This means each target value a[j] must be expressible as a sum of distinct powers of k, which is exactly the same as saying a[j], written in base k, uses only the digits 0 and 1. But that alone is not enough, since two different positions can never both claim the same power of k, so the same exact power cannot appear as a digit of 1 in more than one target value at once.

> **A Simple Way to Picture This**
> 
> Picture a set of numbered tickets, one for each power of k, k to the 0, k to the 1, and so on. Each ticket can be handed to at most one position, or thrown away entirely. A position's final value is the sum of the powers written on whichever tickets it received. Two positions can never both hold the same ticket, since only one copy of each ticket exists.

---

## Understand with Examples

### Example: n = 3, k = 2, a = 0 1 3

Here a[2] equals 1, which in base 2 is just the digit 1 at power 0, so it needs the ticket for k to the 0. But a[3] equals 3, which in base 2 is 11, needing both the ticket for k to the 0 and the ticket for k to the 1. Both a[2] and a[3] need the same ticket, k to the 0, and since only one copy of that ticket exists, this target is impossible. The answer is NO, even though the digits of each individual value look fine on their own.

![Both a 2  and a 3  need the same ticket for k to the 0, but only one copy of that ticket exists.](../images/cf-1312c-adding-powers/1786229170153-192794652.png)

*Both a[2] and a[3] need the same ticket for k to the 0, but only one copy of that ticket exists.*

### Example: n = 3, k = 9, a = 0 59049 810

Here 59049 equals 9 to the power 5, using only the ticket for k to the 5. And 810 equals 9 squared plus 9 cubed, which is 81 plus 729, using the tickets for k to the 2 and k to the 3. None of these tickets overlap between the two nonzero values, so every needed ticket is available and unique. The answer is YES.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: writing a target value in base k directly tells us which powers of k it would need, one ticket for every digit position that is 1.  
>   
> Observation 2: if any target value has a digit of 2 or more in base k, that value alone would need the very same power ticket more than once, which is never allowed even before comparing it to any other value.  
>   
> Observation 3: once every target value passes that first check individually, we must additionally make sure no two different target values ever claim the very same power ticket.  
>   
> Observation 4: this second check can be done by keeping one counter per power of k, incrementing it whenever some target value has a digit of 1 at that power, and failing the moment any counter would need to reach 2.

![Checking each value's own digits first, then checking for shared tickets across all values, covers every requirement.](../images/cf-1312c-adding-powers/1786229172071-610500568.png)

*Checking each value's own digits first, then checking for shared tickets across all values, covers every requirement.*

This turns the whole problem into converting every value to base k, rejecting immediately if any digit is 2 or more, and otherwise tracking which power tickets have already been claimed by an earlier value.

---

## Brute Force Solution

A more roundabout way to solve this is to simulate the process directly, trying every choice of skipping or assigning each power of k to some position, searching for any sequence of choices that reproduces the target array exactly.

### Step by step algorithm

- Starting at power 0, consider two options at each step, skip this power entirely, or assign it to one of the n positions.
- Track how much of each target value still remains to be filled as the search proceeds.
- Recurse through increasing powers of k, trying every choice at each step, until either every remaining amount reaches zero, meaning success, or a safe upper bound on the number of steps is reached without success.
- Report YES if any sequence of choices reaches an exact match, otherwise report NO.

![Trying every choice of skipping or assigning each power of k eventually finds a matching sequence, if one exists.](../images/cf-1312c-adding-powers/1786229174136-375256396.png)

*Trying every choice of skipping or assigning each power of k eventually finds a matching sequence, if one exists.*

**python**

```python
def brute_force(n, k, a, max_steps):
    remaining = list(a)

    def backtrack(i):
        if all(r == 0 for r in remaining):
            return True
        if i >= max_steps:
            return False
        if backtrack(i + 1):
            return True
        val = k ** i
        for p in range(n):
            if remaining[p] >= val:
                remaining[p] -= val
                if backtrack(i + 1):
                    remaining[p] += val
                    return True
                remaining[p] += val
        return False

    return backtrack(0)
```

**java**

```java
static boolean bruteForce(int n, long k, long[] remaining, int i, int maxSteps) {
    boolean allZero = true;
    for (long r : remaining) if (r != 0) allZero = false;
    if (allZero) return true;
    if (i >= maxSteps) return false;
    if (bruteForce(n, k, remaining, i + 1, maxSteps)) return true;
    long val = (long) Math.pow(k, i);
    for (int p = 0; p < n; p++) {
        if (remaining[p] >= val) {
            remaining[p] -= val;
            if (bruteForce(n, k, remaining, i + 1, maxSteps)) { remaining[p] += val; return true; }
            remaining[p] += val;
        }
    }
    return false;
}
```

**cpp**

```cpp
bool bruteForce(int n, long long k, vector<long long>& remaining, int i, int maxSteps) {
    bool allZero = true;
    for (long long r : remaining) if (r != 0) allZero = false;
    if (allZero) return true;
    if (i >= maxSteps) return false;
    if (bruteForce(n, k, remaining, i + 1, maxSteps)) return true;
    long long val = (long long) pow((double)k, i);
    for (int p = 0; p < n; p++) {
        if (remaining[p] >= val) {
            remaining[p] -= val;
            if (bruteForce(n, k, remaining, i + 1, maxSteps)) { remaining[p] += val; return true; }
            remaining[p] += val;
        }
    }
    return false;
}
```

### Why the code is written this way

- Every power of k is tried both ways, skipped or assigned, mirroring exactly what the process allows at each step.
- The remaining amounts are updated and restored as the search backtracks, exploring every reachable combination.
- The search halts once every remaining amount reaches zero, confirming a full match was found.

---

## Analyze the Brute Force

This method is correct, since it explores every possible sequence of choices. But the number of steps needed can be large, since target values reach up to 10 to the 16th power, and branching over n positions at every one of those steps grows completely out of control.

> **Time and Space Complexity**
> 
> Time: exponential in the number of steps and positions, completely infeasible for the given constraints.  
> Space: O(n) for the recursion, plus O(steps) for the recursion depth.

The brute force wastes enormous effort searching through combinations that a simple digit analysis can rule out instantly. Converting every value to base k directly removes the need for any search.

---

## Optimize the Solution

Convert every target value to base k. If any single value has a digit of 2 or more, the answer is immediately NO. Otherwise, track which power positions have already been used by an earlier value, and fail the moment two different values both need the same power.

- For each target value, repeatedly divide by k, recording the remainder as a digit, until the value becomes zero.
- If any recorded digit is 2 or more, report NO immediately, since that single value alone cannot be built.
- Otherwise, for every digit equal to 1, check whether that same power has already been claimed by an earlier target value.
- If a power is claimed twice, report NO, otherwise mark it as claimed and continue.
- If every value passes both checks, report YES.

---

## Optimized Solution

### Dry run for 0 1 3, k = 2

The first value, 0, has no digits at all, contributing nothing. The second value, 1, in base 2 is just the digit 1 at power 0, which is claimed for the first time, so it passes. The third value, 3, in base 2 is 1 1, needing power 0 and power 1. Power 0 was already claimed by the second value, so this immediately fails. The answer is NO, matching what we found earlier by hand.

### Why This Works

Since each power of k is a single indivisible resource that can go to at most one position, a target value can only be built from a subset of powers that nothing else has claimed. Checking each value's own digits first guarantees the value itself is achievable in isolation, using only digits 0 or 1 since any digit of 2 or more would require using one power twice within that value alone. Checking claimed powers across all values afterward guarantees the resource-sharing constraint is respected globally, and together these two checks are exactly equivalent to actually simulating the entire process.

![Digit checking within each value, plus a shared claim tracker across all values, together decide the whole answer.](../images/cf-1312c-adding-powers/1786229176193-315573314.png)

*Digit checking within each value, plus a shared claim tracker across all values, together decide the whole answer.*

### Code walkthrough

**python**

```python
def solve(n, k, a):
    used_powers = set()
    for value in a:
        power = 0
        v = value
        while v > 0:
            digit = v % k
            if digit > 1:
                return "NO"
            if digit == 1:
                if power in used_powers:
                    return "NO"
                used_powers.add(power)
            v //= k
            power += 1
    return "YES"
```

**java**

```java
static String solve(int n, long k, long[] a) {
    Set<Integer> usedPowers = new HashSet<>();
    for (long value : a) {
        int power = 0;
        long v = value;
        while (v > 0) {
            long digit = v % k;
            if (digit > 1) return "NO";
            if (digit == 1) {
                if (!usedPowers.add(power)) return "NO";
            }
            v /= k;
            power++;
        }
    }
    return "YES";
}
```

**cpp**

```cpp
string solve(int n, long long k, vector<long long>& a) {
    unordered_set<int> usedPowers;
    for (long long value : a) {
        int power = 0;
        long long v = value;
        while (v > 0) {
            long long digit = v % k;
            if (digit > 1) return "NO";
            if (digit == 1) {
                if (!usedPowers.insert(power).second) return "NO";
            }
            v /= k;
            power++;
        }
    }
    return "YES";
}
```

---

## Further Optimization (If Possible)

Since each value is converted to base k in a number of steps proportional to the logarithm of its size, and each digit is checked in constant time using a hash set, this approach is already close to the fastest possible. Since every digit of every value must be inspected at least once to be sure no digit is 2 or more and no power repeats, this is essentially optimal.

> **Why There Is Only One Real Rule Here**
> 
> The two checks, digits within a value and shared claims across values, are both necessary and together sufficient. There is no further shortcut once both are being tracked correctly.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every choice) | Exponential in the number of steps and positions | O(steps) | Correct in principle, but hopelessly slow for the given constraints. |
| Optimized (base-k digit and claim checking) | O(n times log of the maximum value, base k) | O(log of the maximum value) | The expected answer, a direct digit analysis with no search involved. |

---

## Key Takeaways

The core idea is that every target value must use only digits 0 or 1 in base k, and additionally no power of k can ever be shared between two different values, since each power is a single indivisible resource used at most once across the whole process.

### Common Mistakes

- Checking only the sum of all target values for base-k digits of 0 or 1, which misses conflicts hidden by carrying during addition.
- Forgetting to check a value's own digits individually before checking for conflicts with other values.
- Using the wrong base when converting values, mixing up k with some other constant.
- Not handling the value 0 correctly, which should trivially pass since it needs no powers at all.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All target values are 0 | Always YES, since nothing needs to be added anywhere. |
| A single value with a digit of 2 or more in base k | Always NO, regardless of any other values. |
| Two different values needing the exact same power | Always NO, even if each value individually looks fine. |
| Large values up to 10 to the 16th power | Handled correctly as long as 64-bit integers are used throughout. |

### Interview Tips

This problem rewards catching the subtle difference between checking a sum's digits and checking each value's digits individually. Explaining clearly why summing first and checking afterward can hide real conflicts, due to carrying during addition, demonstrates a solid understanding of why the direct per-value and per-power tracking approach is the only fully correct one.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if a power of k could be shared between exactly two positions instead of just one, think about how the claim counter would need to allow counts up to two instead of failing immediately at two.  
>   
> If they say can you also report which power caused the conflict, think about returning the specific power index instead of just a yes or no answer.  
>   
> If they say what if k could be 1, think about why that case would need special handling, since every power of 1 equals 1, immediately causing conflicts.

### Interview Follow up Questions

- How would you modify this if a power of k could be assigned to up to two positions instead of just one?
- Can you construct an explicit assignment of powers to positions when the answer is YES, not just decide feasibility?
- What changes if the values could also be negative, using an operation that subtracts a power instead of only adding?
- How would you handle extremely large values that no longer fit in a standard 64-bit integer?

### Pattern Connections

- Base-k digit analysis problems, where converting values to a different base exposes hidden structure.
- Resource claiming problems, where a shared pool of indivisible resources must be distributed without conflict.
- Any problem where checking a combined total is not enough, and each individual contributor must also be checked separately.

> **Complexity Summary**
> 
> The optimized method runs in O(n times log of the maximum value, base k) time and O(log of the maximum value) space, dominated by converting each value to base k.

---

## Final Summary

- Pattern: base-k digit analysis with a shared-usage conflict check.
- Core Idea: every target value must use only digits 0 or 1 in base k, and no power of k can ever be claimed by more than one value.
- Time: O(n times log of the maximum value, base k) for the optimized method. Exponential for the brute force simulation.
- Space: O(log of the maximum value) for the optimized method, to track claimed powers.
- Most Important Observation: checking the sum of all values is not enough, since carrying during addition can hide real conflicts between individual values.
- Interview Difficulty: medium, a clean example of why individual structure can matter more than an aggregate total.
- One line memory trick: every digit must be 0 or 1, and every power can only ever belong to one value.

---

# Practice in the code editor

## Problem

Suppose you are performing the following algorithm. There is an array v_1, v_2, ..., v_n filled with zeroes at the start. Then the following operation is applied several times: at the i-th step (0-indexed) you can either choose a position pos (1 <= pos <= n) and increase v_pos by k^i, or not choose any position and skip this step.

You decide how the algorithm behaves on every step and when to stop it. The question is: can you make the array v equal to a given array a (v_j = a_j for every j) after some step?

In other words, each power k^0, k^1, k^2, ... can be added at most once in total over the whole array, and you must decide whether every a_j can be written as a sum of distinct powers of k with no power used for two different positions.

You have to answer T independent test cases.

Input format: the first line contains an integer T, the number of test cases. Each test case takes two lines: the first contains two integers n and k, and the second contains n integers a_1, a_2, ..., a_n.

Output format: for each test case print one line with YES if the array v can be made equal to a, otherwise NO.

## Examples

**Example 1**

```
Input:  T = 5, cases = [[n = 4, k = 100, a = [0,0,0,0]], [n = 1, k = 2, a = [1]], [n = 3, k = 4, a = [1,4,1]], [n = 3, k = 2, a = [0,1,3]], [n = 3, k = 9, a = [0,59049,810]]]
Output: [YES,YES,NO,NO,YES]
```

Case 1: skip every step. Case 2: add 2^0 = 1 at step 0. Case 3: both a_1 and a_3 need 4^0 = 1, which can be used only once. Case 4: 1 = 2^0 and 3 = 2^0 + 2^1 both need 2^0. Case 5: 59049 = 9^5 and 810 = 9^3 + 9^2, all different powers.
**Example 2**

```
Input:  T = 1, n = 2, k = 3, a = [3,9]
Output: YES
```

3 = 3^1 and 9 = 3^2 use different powers, so add 3^1 to v_1 at step 1 and 3^2 to v_2 at step 2.
**Example 3**

```
Input:  T = 1, n = 2, k = 2, a = [2,2]
Output: NO
```

Each value 2 can only be written as 2^1, and that power can be used only once.

## Constraints

- `1 <= T <= 1000`
- `1 <= n <= 30`
- `2 <= k <= 100`
- `0 <= a_i <= 10^16`

## Hints

<details><summary>Hint 1</summary>

Convert each target value to base k. Any digit of 2 or more makes that value impossible on its own.

</details>

<details><summary>Hint 2</summary>

Checking only the sum of all values is not enough, since carrying during addition can hide real conflicts.

</details>

<details><summary>Hint 3</summary>

Track which powers of k have already been claimed by an earlier value, and fail the moment a power would be claimed twice.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        long long k;
        cin >> n >> k;
        vector<long long> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
        // Convert each value to base k, check digits are 0/1 and no power repeats.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            StringTokenizer st = new StringTokenizer(sc.nextLine());
            int n = Integer.parseInt(st.nextToken());
            long k = Long.parseLong(st.nextToken());
            StringTokenizer st2 = new StringTokenizer(sc.nextLine());
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = Long.parseLong(st2.nextToken());

            // Write your solution here.
            // Convert each value to base k, check digits are 0/1 and no power repeats.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, k = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.
        # Convert each value to base k, check digits are 0/1 and no power repeats.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, k] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Convert each value to base k, check digits are 0/1 and no power repeats.
}

```

## Sample test cases

**Test 1**

Input:

```
5
4 100
0 0 0 0
1 2
1
3 4
1 4 1
3 2
0 1 3
3 9
0 59049 810
```

Expected output:

```
YES
YES
NO
NO
YES
```

