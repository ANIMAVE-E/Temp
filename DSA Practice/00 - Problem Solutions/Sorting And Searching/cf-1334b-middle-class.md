# Middle Class

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: greedy, sorting, prefix-sum · Category: Sorting And Searching

> Maximize how many people can be made wealthy through 1 redistribution of a chosen subset's savings, by sorting once and greedily growing a prefix.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1334b-middle-class  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1334b-middle-class

## Problem Statement

There are n people, each with some amount of savings, and a target amount that defines being wealthy. Any subset of people may be chosen, their combined savings pooled together, and then redistributed equally back among exactly that same subset. Determine the maximum possible number of people who can end up with at least the target amount after 1 such redistribution.

![Redistributing a chosen subset's savings equally among themselves makes every person in that subset wealthy exactly when their combined average reaches the target.](../images/cf-1334b-middle-class/1786393048941-654506705.png)

*Redistributing a chosen subset's savings equally among themselves makes every person in that subset wealthy exactly when their combined average reaches the target.*

| Field | Detail |
|---|---|
| Problem Summary | Choose a subset of people to redistribute savings equally among, maximizing how many end up with at least a target amount. |
| Input | The count of people, the target amount, and each person's savings. |
| Output | The maximum number of people who can be made wealthy through 1 redistribution. |
| Constraints | The number of people stays large enough that checking every possible subset directly is far too slow. |
| Requirements | Every person in a chosen subset receives the exact same amount after redistribution, equal to that subset's average. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy prefix after sorting, recognizing that redistributing a subset only helps when its average reaches the target, and that richer people should always be preferred first when building the largest such subset. |
| Difficulty | Beginner |
| Tags | Greedy, Sorting, Prefix Sum |
| Interview Focus | Recognizing that an averaging based condition is best explored by sorting first and greedily growing a prefix, since including a smaller value can never help an average unless it is already supported by larger values already included. |

---

## Understand the Problem

Since redistribution splits a chosen subset's total savings equally among its own members, every person in that subset ends up with exactly the subset's average, meaning the subset makes all of its members wealthy at once if and only if its average reaches the target, or makes none of them wealthy otherwise. The goal becomes finding the largest subset whose average is at least the target amount.

> **A Simple Way to Picture This**
> 
> Picture pooling a group's money into 1 shared pot and splitting it back evenly, everyone in that group becomes wealthy together only if the pot, divided by the group's size, still reaches the target.

---

## Understand with Examples

### Example: savings 5, 1, 2, 1

Pooling the savings of the 1st and 3rd people, worth 5 and 2, gives a total of 7, which splits into 3.5 each, making both of them wealthy if the target is at most 3.5, illustrating how a smaller subset chosen from the richer members can still reach a given target even though the full group's overall average might not.

![Sorting people from richest to poorest and growing a prefix 1 person at a time finds the largest subset whose average still reaches the target.](../images/cf-1334b-middle-class/1786393051343-569982444.png)

*Sorting people from richest to poorest and growing a prefix 1 person at a time finds the largest subset whose average still reaches the target.*

### Example: why the poorest person rarely helps

Including the poorest available person into an already qualifying subset can only ever lower or maintain that subset's average, never raise it, so a poorer person is only ever worth including once every richer person has already been included and the average still has enough room to spare.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: after redistribution, everyone in a chosen subset ends up with exactly that subset's average savings.  
>   
> Observation 2: the subset is only useful if this average reaches the target, since otherwise none of its members become wealthy.  
>   
> Observation 3: the goal is therefore to find the largest possible subset whose average is at least the target.  
>   
> Observation 4: sorting everyone from richest to poorest and always preferring richer people first can never hurt, since a richer person contributes at least as much to the average as any poorer alternative of the same rank.  
>   
> Observation 5: growing a prefix of richest people 1 at a time and tracking the largest prefix whose running average still meets the target directly finds the answer.

![Growing a prefix of the richest people 1 at a time and tracking the largest prefix whose average still meets the target directly finds the maximum wealthy count.](../images/cf-1334b-middle-class/1786393053399-429543251.png)

*Growing a prefix of the richest people 1 at a time and tracking the largest prefix whose average still meets the target directly finds the maximum wealthy count.*

This turns the problem into 1 sort, followed by a single pass tracking a running sum.

---

## Brute Force Solution

A brute force approach might consider every possible subset of people directly, computing each subset's average and checking whether it reaches the target, then tracking the largest subset size for which this holds.

### Step by step algorithm

- Consider every possible subset of the given people.
- For each subset, compute the sum of its members' savings.
- Divide this sum by the subset's size to get its average.
- If this average is at least the target amount, compare the subset's size against the best size found so far.
- Report the largest subset size found across every possible subset.

![Testing every possible subset directly repeats work that sorting once and growing a prefix would avoid entirely.](../images/cf-1334b-middle-class/1786393055322-534568177.png)

*Testing every possible subset directly repeats work that sorting once and growing a prefix would avoid entirely.*

**python**

```python
def brute_force(a, x):
    from itertools import combinations

    n = len(a)
    best = 0

    for size in range(1, n + 1):
        for combo in combinations(a, size):
            if sum(combo) >= x * size:
                best = max(best, size)

    return best
```

**java**

```java
static int bruteForce(int[] a, int x) {
    // Try every possible subset directly, far too slow
    // once the number of people grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a, int x) {
    // Try every possible subset directly, far too slow
    // once the number of people grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible subset is considered directly, guaranteeing correctness by exhaustive search.
- Computing each subset's average matches the problem's own redistribution rule exactly.
- This approach works correctly on tiny inputs, but the number of possible subsets grows explosively as the number of people grows.

---

## Analyze the Brute Force

Considering every possible subset means the total work grows exponentially with the number of people, which becomes utterly impractical well before the given limits are reached, especially since always preferring richer people first, without ever needing to consider poorer alternatives out of order, already identifies the best possible subset directly.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of the number of people).  
> Space: O(number of people), for tracking a subset.

This motivates sorting everyone by savings and greedily growing a prefix instead of searching over every possible subset.

---

## Optimize the Solution

Sort everyone from richest to poorest, then grow a prefix of this sorted order 1 person at a time, maintaining a running sum, and track the largest prefix length whose running sum divided by its length still reaches the target amount.

![Sorting once and growing a prefix while tracking the running average replaces testing every possible subset directly.](../images/cf-1334b-middle-class/1786393057187-478262401.png)

*Sorting once and growing a prefix while tracking the running average replaces testing every possible subset directly.*

- Sort every person's savings from richest to poorest.
- Start a running sum at 0 and a best count at 0.
- Walk through the sorted order 1 person at a time, adding each person's savings to the running sum.
- After each addition, check whether the running sum, divided by how many people have been added so far, is at least the target amount.
- Whenever this check passes, update the best count to the current number of people added.

---

## Optimized Solution

### Dry run for savings 5, 1, 2, 1 and target 3

Sorting gives 5, 2, 1, 1. Adding just the 5 gives an average of 5, at least 3, so the best count becomes 1. Adding the 2 as well gives a sum of 7 over 2 people, an average of 3.5, still at least 3, so the best count becomes 2. Adding the next 1 gives a sum of 8 over 3 people, an average of about 2.67, below the target, so the best count stays at 2, the final answer.

### Why This Works

Since redistribution always gives every member of a chosen subset exactly that subset's own average, and richer people always contribute at least as favorably to any average as poorer ones of the same rank would, the largest subset whose average reaches the target is always found among the richest people taken together, so checking the running average of the sorted prefix at every step is guaranteed to find that best possible subset size without ever needing to consider a subset built out of order.

### Code walkthrough

**python**

```python
def solve(a, x):
    a = sorted(a, reverse=True)
    n = len(a)
    running_sum = 0
    best = 0

    for i in range(n):
        running_sum += a[i]
        if running_sum >= x * (i + 1):
            best = i + 1

    return best
```

**java**

```java
static int solve(int[] a, int x) {
    Integer[] boxed = Arrays.stream(a).boxed().toArray(Integer[]::new);
    Arrays.sort(boxed, Collections.reverseOrder());

    long runningSum = 0;
    int best = 0;
    for (int i = 0; i < boxed.length; i++) {
        runningSum += boxed[i];
        if (runningSum >= (long) x * (i + 1)) {
            best = i + 1;
        }
    }
    return best;
}
```

**cpp**

```cpp
int solve(vector<int> a, int x) {
    sort(a.rbegin(), a.rend());

    long long runningSum = 0;
    int best = 0;
    for (int i = 0; i < (int)a.size(); i++) {
        runningSum += a[i];
        if (runningSum >= (long long)x * (i + 1)) {
            best = i + 1;
        }
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since the prefix only ever needs to be scanned once after sorting, with each step doing a constant amount of work, this approach already runs close to optimal, dominated only by the unavoidable cost of the initial sort.

> **Why There Is Only One Real Rule Here**
> 
> Every person's savings must be examined at least once to determine the sorted order, so no approach can do better than 1 full sort followed by 1 linear scan.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every possible subset) | O(2 to the power of the number of people) | O(number of people) | Correct only on tiny inputs, hopelessly slow otherwise. |
| Sort once, grow a prefix | O(number of people times its logarithm) | O(number of people), for the sorted copy | The expected and correct approach, exploiting the greedy richest first ordering. |

---

## Key Takeaways

The core idea is that redistributing a subset only helps when its average reaches the target, and the best such subset is always found by greedily including the richest people first, since a poorer person can never improve an average that a richer alternative would not already support.

### Common Mistakes

- Sorting in the wrong order, ascending instead of descending, and missing the greedy richest first structure entirely.
- Comparing the running sum against the target directly instead of against the target multiplied by the current prefix length.
- Stopping the scan as soon as the running average first fails the target, instead of continuing to check every remaining prefix length.
- Forgetting that a prefix failing the target at 1 length does not mean every longer prefix will also fail it.

### Edge Cases

| Case | Detail |
|---|---|
| Every person's savings already at least the target | Correctly results in every single person being counted as wealthy. |
| No possible subset reaching the target, even the richest individual alone | Correctly results in an answer of 0. |
| Only 1 person given | Correctly reduces to simply checking whether that person's own savings meet the target. |
| Every person sharing identical savings | Correctly handled, since the running average stays constant throughout the scan. |

### Interview Tips

This problem rewards recognizing that an averaging based condition is best explored through a sorted greedy prefix, since including elements out of sorted order can never improve on the best prefix found. Clearly explaining why a poorer person can never help an average that a richer one would not already support demonstrates a solid grasp of greedy exchange style reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if multiple separate redistributions were allowed instead of just 1, think about whether repeating this same greedy process on the remaining people could ever help further.  
>   
> If they say what if the target itself varied per person, think about why the simple richest first greedy order would no longer directly apply.  
>   
> If they say can you also report which people end up wealthy, not just the count, think about how the same sorted prefix already identifies them directly.

### Interview Follow up Questions

- How would this approach change if 2 separate redistributions were allowed instead of just 1?
- How would you prove that the richest first greedy order always finds the optimal subset?
- What would change if each person had their own individual wealthy threshold instead of 1 shared target?
- How would you adapt this approach to report the actual list of people who end up wealthy?

### Pattern Connections

- Greedy prefix after sorting, a foundational pattern whenever an averaging or ratio based condition needs to be maximized over a chosen subset.
- Exchange argument reasoning, a standard technique for proving a greedy choice can never be improved by swapping in a worse alternative.
- Running sum tracking, a common building block across many prefix based scanning problems.

> **Complexity Summary**
> 
> The sort once, grow a prefix approach runs in O(number of people times its logarithm) time, using O(number of people) space for the sorted list.

---

## Final Summary

- Pattern: greedy prefix after sorting for an averaging based maximization.
- Core Idea: the largest subset whose average reaches the target is always found among the richest people, taken together.
- Time: O(number of people times its logarithm), from 1 sort and 1 linear scan.
- Space: O(number of people), for the sorted list.
- Most Important Observation: a poorer person can never improve an average that a richer alternative would not already support.
- Interview Difficulty: beginner, a clean introduction to greedy prefix reasoning over sorted data.
- One line memory trick: sort richest first, then keep the longest prefix whose running average still meets the target.

---

# Practice in the code editor

## Problem

Many years ago Berland was a small country where only n people lived. Each person had some savings: the i-th one had a_i burles.

The government considered a person wealthy if he had at least x burles. To increase the number of wealthy people, Berland decided to carry out several reforms. Each reform looked like this:
- the government chooses some subset of people (maybe all of them);
- the government takes all savings from the chosen people and redistributes them among the chosen people equally.

For example, with savings [5,1,2,1], if the government chooses the 1st and the 3rd persons, it takes 5 + 2 = 7 burles and returns 3.5 burles to each of them. As a result the savings become [3.5,1,3.5,1]. Savings do not have to stay integers.

Calculate the maximum possible number of wealthy people after several (maybe zero) reforms.

The original Codeforces problem has several test cases per input; this version reads a single test case.

Input format: the first line contains two integers n and x. The second line contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format: print a single integer, the maximum possible number of wealthy people.

## Examples

**Example 1**

```
Input:  n = 4, x = 3, a = [5,1,2,1]
Output: 2
```

Redistributing between the 1st and 3rd persons gives [3.5,1,3.5,1], so 2 people have at least 3 burles. Making 3 people wealthy would need at least 9 burles among the 3 richest, but they only have 5 + 2 + 1 = 8.
**Example 2**

```
Input:  n = 1, x = 5, a = [3]
Output: 0
```

The only person has 3 burles, and no reform can change that, so nobody is wealthy.

## Constraints

- `1 <= n <= 10^5`
- `1 <= x <= 10^9`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

After redistribution, everyone in a chosen subset ends up with exactly that subset's average.

</details>

<details><summary>Hint 2</summary>

Richer people should always be preferred first when building the largest qualifying subset.

</details>

<details><summary>Hint 3</summary>

Sort from richest to poorest, then track the largest prefix whose running average still meets the target.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long x;
    cin >> n >> x;
    vector<long long> a(n);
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
        long x = sc.nextLong();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, x = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, x] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 3
5 1 2 1
```

Expected output:

```
2
```

