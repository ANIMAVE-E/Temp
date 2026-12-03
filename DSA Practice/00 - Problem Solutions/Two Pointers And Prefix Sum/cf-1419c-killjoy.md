# Killjoy

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: prefix-sum, greedy, constructive-algorithms · Category: Two Pointers And Prefix Sum

> Find the minimum number of zero-sum contests needed to bring every account's rating to match a fixed target, using a simple 3-way case check based on the total distance from the target.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1419c-killjoy  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1419c-killjoy

## Problem Statement

Killjoy has created a virus on an account with rating x, and this account starts already infected. There are n other Codeforces accounts, with ratings a_1 through a_n. Any infected account instantly infects any uninfected account the moment their ratings become equal. Codeforces contests can be used to change ratings, where in each single contest, some subset of the n accounts, never Killjoy's, participate, and their ratings change however desired, as long as the sum of all rating changes within that single contest equals exactly 0. Determine the minimum number of contests needed to infect all n accounts.

![Accounts become infected the instant their rating matches an infected account's rating, and each contest may change participants' ratings as long as the changes sum to 0.](../images/cf-1419c-killjoy/1786444629630-928043751.png)

*Accounts become infected the instant their rating matches an infected account's rating, and each contest may change participants' ratings as long as the changes sum to 0.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of contests needed to bring every account's rating to match the virus's fixed rating x, given each contest's changes must sum to 0. |
| Input | The number of accounts n and the virus rating x, followed by the n account ratings. |
| Output | The minimum number of contests required to infect all accounts. |
| Constraints | 2 <= n <= 1000, -4000 <= x, a_i <= 4000. |
| Requirements | Every contest's total rating change across its participants must sum to exactly 0. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix sum style total-balance reasoning, recognizing that a single contest's zero-sum constraint determines exactly when 1 step suffices, and that a clever balancing trick always makes 2 steps enough otherwise. |
| Difficulty | Intermediate |
| Tags | Prefix Sum, Greedy, Constructive Algorithms |
| Interview Focus | Recognizing a global sum constraint as the deciding factor between a 0, 1, or 2 step answer, and constructing an explicit strategy for each case. |

---

## Understand the Problem

Since every account needs to reach rating x to become infected, and a single contest can change any subset of accounts as long as the total change sums to 0, the entire problem reduces to a small number of distinct cases based on how far the current ratings already are from a valid single-step or zero-step solution. If every account already equals x, no contest is needed at all, and if the total amount by which all accounts collectively differ from x already balances out to 0, a single contest can move everyone to x simultaneously.

> **A Simple Way to Picture This**
> 
> Picture every account's distance from rating x as a small weight, some positive and some negative, and ask whether these weights already balance perfectly on a scale, since that balance is exactly what 1 contest can exploit.

---

## Understand with Examples

### Example: x = 69, accounts [68, 70]

The distances from x are negative 1 and positive 1, which sum to exactly 0, so a single contest can change the first account by positive 1 and the second by negative 1, bringing both to rating 69 simultaneously, infecting both accounts at once.

![Whenever the total distance from x across all accounts sums to exactly 0, a single contest can bring every account to x simultaneously.](../images/cf-1419c-killjoy/1786444632706-134391586.png)

*Whenever the total distance from x across all accounts sums to exactly 0, a single contest can bring every account to x simultaneously.*

### Example: x = 38, accounts [-21, 83, 50, -59, -77, 15, -71, -78, 20]

Here the distances from x do not sum to 0, so a single contest cannot bring every account to x at once. Instead, 2 contests are needed, the first correcting just 1 account to x while balancing the sum with a temporary partner adjustment, and the second correcting every remaining account using that now-infected account as a flexible balancer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: if every account already equals x, the answer is simply 0, since the virus's own infected account already matches everyone.  
>   
> Observation 2: a single contest can bring every account to x at once exactly when the sum of every account's distance from x already equals 0, since that is precisely the zero-sum requirement a contest enforces.  
>   
> Observation 3: whenever this sum is not 0, a clever 2-step construction always works, first infecting just 1 account using a temporary partner to balance that contest's sum, then infecting every remaining account in a second contest, using the now-infected account as a flexible balancer whose own final rating no longer matters.  
>   
> Observation 4: since the already-infected balancer account can absorb any leftover imbalance in the second contest, the sum constraint is never a problem for that second contest, guaranteeing 2 contests always suffice when needed.

![An already infected account can be reused as a flexible balancer in a later contest, since its own rating no longer needs to stay at x once it is infected.](../images/cf-1419c-killjoy/1786444635165-871487955.png)

*An already infected account can be reused as a flexible balancer in a later contest, since its own rating no longer needs to stay at x once it is infected.*

This turns the problem into a simple 3-way case check, comparing the current ratings against x and against each other through a single total-sum computation.

---

## Brute Force Solution

A brute force approach might try every possible combination of which accounts participate in which contest and by how much their ratings change, searching across multiple contests for the shortest sequence that infects everyone.

### Step by step algorithm

- Consider using 0 contests, checking whether every account already equals x.
- If not, consider every possible way to select participants and rating changes for a single contest summing to 0.
- Check whether any such single contest brings every account to x.
- If not, consider every possible combination across 2 contests, searching for some sequence that succeeds.
- Return the smallest number of contests found to succeed.

![Searching across every possible combination of participants and rating changes across multiple contests explores an enormous space of possibilities.](../images/cf-1419c-killjoy/1786444637018-259564438.png)

*Searching across every possible combination of participants and rating changes across multiple contests explores an enormous space of possibilities.*

**python**

```python
def brute_force(x, a):
    # Try every possible combination of rating changes across
    # multiple contests, searching for the shortest sequence.
    # Omitted here for brevity, since the space of possible
    # rating changes is effectively unbounded.
    pass
```

**java**

```java
static int bruteForce(int x, int[] a) {
    // Try every possible combination of rating changes across
    // multiple contests, searching for the shortest sequence.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int x, vector<int>& a) {
    // Try every possible combination of rating changes across
    // multiple contests, searching for the shortest sequence.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return -1;
}
```

### Why the code is written this way

- Every possible combination of contests and rating changes is considered, matching the problem's open-ended nature.
- The search checks for success after each additional contest considered.
- This approach could work in principle on tiny inputs, but the space of possible rating changes is effectively unbounded, making direct search infeasible.

---

## Analyze the Brute Force

Since rating changes can be any integers as long as a single contest's total sums to 0, there is no bounded search space to explore directly, making this approach fundamentally infeasible, especially since the answer is always 0, 1, or 2, a fact that a simple sum-based check reveals directly without any search at all.

> **Time and Space Complexity**
> 
> Time: unbounded, since the space of possible rating changes has no natural limit.  
> Space: not meaningfully defined without a bounded search space.

This motivates recognizing the small, fixed set of possible answers, and checking directly which case applies through a single sum computation.

---

## Optimize the Solution

Check whether every account already equals x, giving an answer of 0. Otherwise, compute the sum of every account's distance from x, and if this sum equals 0, a single contest suffices. Otherwise, the answer is always 2, achievable through the described 2-step construction.

![A single sum computation directly determines which of the 3 possible answers applies, without any search.](../images/cf-1419c-killjoy/1786444638841-616934126.png)

*A single sum computation directly determines which of the 3 possible answers applies, without any search.*

- Read the number of accounts n, the virus rating x, and the account ratings.
- Check whether every account already equals x, and if so, output 0.
- Otherwise, compute the sum of a_i minus x across all accounts.
- If this sum equals 0, output 1.
- Otherwise, output 2.

---

## Optimized Solution

### Dry run for x = 4, accounts [4, 4, 4, 4, 4, 4]

Every account already equals 4, matching the virus's rating exactly, so the answer is immediately 0, with no contest needed at all.

### Why This Works

The 0-contest case is immediate, since infection only requires a rating match, which already holds everywhere. The 1-contest case works because a contest's only requirement is that its total rating change sums to 0, and moving every account directly to x requires a total change of exactly the negative of the total distance from x, so this succeeds precisely when that total distance is already 0. When it is not 0, the 2-contest construction always succeeds because the second contest can use any already-infected account as a flexible balancer, letting every other account move to x directly while that balancer absorbs whatever imbalance remains, a trick that removes the sum constraint as an obstacle entirely once at least 1 account is already infected.

### Code walkthrough

**python**

```python
def solve(n, x, a):
    if all(v == x for v in a):
        return 0
    if sum(v - x for v in a) == 0:
        return 1
    return 2
```

**java**

```java
static int solve(int n, int x, int[] a) {
    boolean allEqual = true;
    long total = 0;
    for (int v : a) {
        if (v != x) allEqual = false;
        total += v - x;
    }
    if (allEqual) return 0;
    if (total == 0) return 1;
    return 2;
}
```

**cpp**

```cpp
int solve(int n, int x, vector<int>& a) {
    bool allEqual = true;
    long long total = 0;
    for (int v : a) {
        if (v != x) allEqual = false;
        total += v - x;
    }
    if (allEqual) return 0;
    if (total == 0) return 1;
    return 2;
}
```

---

## Further Optimization (If Possible)

Since every account must be examined at least once to check whether it equals x and to compute the total distance from x, this single pass already runs in the fastest possible time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every account must be checked at least once to determine whether it already equals x, so no approach can process fewer than n accounts.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search all possible contest sequences) | Unbounded, infeasible | Not meaningfully defined | Not viable, since rating changes have no natural bound. |
| Direct 3-way case check using a total sum | O(n) | O(1) | The expected and correct approach, exploiting the zero-sum contest rule directly. |

---

## Key Takeaways

The core idea is that a global zero-sum constraint on each contest reduces an apparently open-ended search problem into a simple 3-way case check, and that reusing an already-infected account as a flexible balancer guarantees a 2-step solution always exists when a 1-step solution does not.

### Common Mistakes

- Forgetting to check the 0-contest case first, before checking whether the sum condition allows a 1-contest solution.
- Computing the sum of a_i instead of the sum of a_i minus x, missing the correct zero-sum condition.
- Assuming more than 2 contests could ever be needed, without recognizing the always-available balancer construction.
- Overlooking that Killjoy's own account rating x never changes and never participates in any contest.

### Edge Cases

| Case | Detail |
|---|---|
| Every account already equal to x | Correctly handled, giving an answer of 0 immediately. |
| Exactly 2 accounts whose distances from x are exact opposites | Correctly handled, giving an answer of 1 since their distances cancel out. |
| All accounts sharing the exact same nonzero distance from x | Correctly handled, since unless that shared distance is 0 for every account, the sum condition fails and the answer becomes 2. |
| The minimum possible n of 2 accounts | Correctly handled, since the case logic and the 2-contest construction both work correctly regardless of how small n is, as long as it meets the given constraint. |

### Interview Tips

This problem rewards recognizing that a strict zero-sum constraint on a single operation often reduces a search problem to a simple arithmetic check. Clearly explaining why an already-infected account can serve as a consequence-free balancer in a later step demonstrates strong constructive reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if Killjoy's own account could also change rating, think about how that would remove the fixed reference point the whole solution relies on.  
>   
> If they say what if a contest could involve a subset of accounts with additional constraints, think about how the flexible balancer trick might need to be adapted to respect those constraints.  
>   
> If they say can you prove 2 contests are always enough, think about explaining the balancer construction explicitly, showing how it works regardless of the specific rating values involved.

### Interview Follow up Questions

- How would you prove rigorously that 2 contests are always sufficient whenever 1 contest does not work?
- How would this problem change if Killjoy's own rating x could also be modified by contests?
- What would change if a contest were limited to at most k participants instead of allowing any subset?
- How would you adapt this approach if there were multiple initially infected accounts with different fixed ratings?

### Pattern Connections

- Zero-sum constraint reasoning, a recurring technique whenever an operation's total change is forced to balance to 0, turning search problems into arithmetic checks.
- Constructive proofs using a flexible helper element, a widely useful idea whenever 1 already-solved piece can absorb imbalance for the rest of a construction.
- Small fixed-answer-set problems, a common theme whenever careful case analysis reveals the answer can only ever take a few possible values.

> **Complexity Summary**
> 
> The direct 3-way case check approach runs in O(n) time, using O(1) extra space beyond the input.

---

## Final Summary

- Pattern: zero-sum constraint reasoning combined with a constructive balancer trick.
- Core Idea: the answer is 0 if all accounts already match x, 1 if their total distance from x sums to 0, and always 2 otherwise.
- Time: O(n), from 1 pass checking equality and summing distances from x.
- Space: O(1), beyond the input itself.
- Most Important Observation: an already-infected account can always absorb leftover imbalance in a later contest, guaranteeing 2 contests always suffice.
- Interview Difficulty: intermediate, a clean introduction to zero-sum constraint reasoning and constructive proofs.
- One line memory trick: check all-equal for 0, check sum of differences for 1, otherwise the answer is always 2.

---

# Practice in the code editor

## Problem

A new agent called Killjoy invented a virus that infects accounts on Codeforces. Each account has a rating, an integer that can be negative or very large.

Killjoy's account is already infected and has rating x. Its rating never changes. There are n other accounts, numbered from 1 to n, and the i-th account's initial rating is a_i. Any infected account instantly infects any uninfected account whose rating is equal to its own. This can happen at the beginning (before any rating changes) and after each contest. An infected account can never be healed.

Contests are held regularly. In each contest any of the n accounts (including infected ones) can participate; Killjoy cannot. After a contest each participant's rating changes by an integer, but the sum of all changes must be zero. New ratings can be any integers.

Find the minimal number of contests needed to infect all n accounts. You choose which accounts participate in each contest and how their ratings change.

Notes:
- If every rating already equals x, no contest is needed.
- If some rating equals x, or the sum of all (a_i - x) is zero, one contest is enough; otherwise two contests are always enough.
- The original Codeforces problem has several test cases; this version reads a single test case.

Input format:
The first line contains two integers n and x. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
Print a single integer, the minimal number of contests needed to infect all accounts.

## Examples

**Example 1**

```
Input:  n = 2, x = 69, a = [68,70]
Output: 1
```

In one contest the first account gains 1 and the second loses 1. Both ratings become 69 and both accounts get infected.
**Example 2**

```
Input:  n = 6, x = 4, a = [4,4,4,4,4,4]
Output: 0
```

Every account already has rating 4, so all are infected at the start and no contest is needed.
**Example 3**

```
Input:  n = 9, x = 38, a = [-21,83,50,-59,-77,15,-71,-78,20]
Output: 2
```

No rating equals 38 and the changes needed to reach 38 sum to -480, not zero, so one contest is not enough. In the first contest set eight accounts to 38 and let the ninth absorb the balance; in the second contest move the ninth account to 38 while an infected account absorbs the change. Total 2.

## Constraints

- `2 <= n <= 1000`
- `-4000 <= x <= 4000`
- `-4000 <= a_i <= 4000`

## Hints

<details><summary>Hint 1</summary>

If every account already equals x, the answer is 0.

</details>

<details><summary>Hint 2</summary>

If the sum of (a_i - x) over all accounts is 0, a single contest can move everyone to x at once.

</details>

<details><summary>Hint 3</summary>

Otherwise, the answer is always 2, using an already-infected account as a flexible balancer in the second contest.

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
        int n, x;
        cin >> n >> x;
        vector<int> a(n);
        for (auto &v : a) cin >> v;

        // Write your solution here.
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
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            int x = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, x = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let i = 0; i < t; i++) {
  const [n, x] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
2 69
68 70
```

Expected output:

```
1
```
**Test 2**

Input:

```
6 4
4 4 4 4 4 4
```

Expected output:

```
0
```
**Test 3**

Input:

```
9 38
-21 83 50 -59 -77 15 -71 -78 20
```

Expected output:

```
2
```

