# Polycarp's Practice

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: greedy, sorting, dynamic-programming · Category: Dynamic Programming

> Split n problems into k contiguous groups maximizing the sum of each group's maximum difficulty, using greedy selection of the k largest difficulties and splitting right after each chosen position.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1006b-polycarp-training  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1006b-polycarp-training

## Problem Statement

Given a list of n problem difficulties, split them into exactly k contiguous, non empty groups in order, without skipping or reordering any problem. Every group's profit is the maximum difficulty within it, and the total profit is the sum of every group's profit. Find the maximum possible total profit, along with 1 valid way to split the problems achieving it.

![Choosing which problems become each day's maximum value, then splitting right after each chosen problem, directly determines the total profit achievable.](../images/cf-1006b-polycarp-training/1786305956728-804299647.png)

*Choosing which problems become each day's maximum value, then splitting right after each chosen problem, directly determines the total profit achievable.*

| Field | Detail |
|---|---|
| Problem Summary | Split n problems into k contiguous groups in order, maximizing the sum of each group's maximum difficulty. |
| Input | The number of problems and days, followed by every problem's difficulty in order. |
| Output | The maximum total profit, followed by the size of each of the k groups achieving it. |
| Constraints | n and k each up to 2000, with difficulties up to 2000, and k at most n. |
| Requirements | Every group must be non empty and contiguous, covering the entire list in the original order. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy selection of the k largest difficulties, splitting the list right after each selected position, since this always achieves the maximum possible total profit. |
| Difficulty | Intermediate |
| Tags | Greedy, Sorting, Dynamic Programming |
| Interview Focus | Recognizing that the maximum achievable total profit is always exactly the sum of the k largest difficulties in the entire list, and that a valid grouping achieving this can be constructed directly by splitting right after each of these k chosen positions. |

---

## Understand the Problem

Every group's profit is determined entirely by its single largest difficulty, so maximizing the total profit really means choosing which k difficulties get to serve as their own group's maximum. Since every other difficulty not chosen this way simply gets absorbed into whichever group its chosen maximum belongs to, the best possible strategy is to choose the k largest difficulties in the entire list to serve as the k group maximums, since this guarantees the highest possible sum among any valid choice of k representative maximums. Splitting the list right after each of these k chosen positions, in their original order, then produces a fully valid grouping that achieves exactly this maximum total profit.

> **A Simple Way to Picture This**
> 
> Picture choosing which k people in a line get to be their own team's tallest member, where every other person simply joins whichever tallest member's team comes right after them. Choosing the k genuinely tallest people in the entire line to be these team leaders always gives the highest possible combined height total among any valid choice.

---

## Understand with Examples

### Example: n equals 8, k equals 3, difficulties [5, 4, 2, 6, 5, 1, 9, 2]

The 3 largest difficulties in this list are 9, 6, and 5, appearing at positions 7, 4, and either position 1 or position 5. Choosing these as the 3 group maximums and splitting the list right after each chosen position, in order, produces a valid grouping whose total profit is 9 plus 6 plus 5, which is exactly 20, matching the maximum profit described for this example.

![Choosing the 3 largest difficulties as group maximums and splitting right after each one produces a grouping achieving the maximum possible total profit.](../images/cf-1006b-polycarp-training/1786305959163-518167110.png)

*Choosing the 3 largest difficulties as group maximums and splitting right after each one produces a grouping achieving the maximum possible total profit.*

### Example: n equals 4, k equals 2, difficulties [1, 2000, 2000, 2]

The 2 largest difficulties in this list are both equal to 2000, appearing at positions 2 and 3. Choosing these as the 2 group maximums and splitting right after each chosen position produces the grouping 1 and 2000 together, then 2000 and 2 together, giving a total profit of 2000 plus 2000, which is exactly 4000, matching the maximum profit described for this example.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every group's profit depends entirely on its single largest difficulty, meaning the total profit is fully determined by which k difficulties get chosen to serve as group maximums.  
>   
> Observation 2: since every group must contain at least 1 problem and the groups must remain contiguous and in order, any valid choice of k positions to serve as maximums can always be realized by splitting the list right after each chosen position.  
>   
> Observation 3: to maximize the total profit, the best possible choice of k group maximums is always simply the k largest difficulties available anywhere in the entire list, since no other choice of k values could ever produce a larger sum.  
>   
> Observation 4: sorting the difficulties to find the k largest, then splitting the original list right after each of their positions in order, directly constructs both the maximum total profit and a valid grouping achieving it.

![Selecting the k largest difficulties as group maximums and splitting right after each one directly achieves the maximum possible total profit.](../images/cf-1006b-polycarp-training/1786305961120-926881559.png)

*Selecting the k largest difficulties as group maximums and splitting right after each one directly achieves the maximum possible total profit.*

This turns the whole problem into a greedy selection of the k largest difficulties, followed by a direct construction of the grouping by splitting right after each selected position.

---

## Brute Force Solution

A more roundabout way to solve this is to build a dynamic programming table tracking the best possible total profit using some number of problems split into some number of groups, trying every possible position for the final group's starting point at each step.

### Step by step algorithm

- Define a table where each entry represents the best total profit achievable using the first several problems split into some specific number of groups.
- For every number of problems and every number of groups, try every possible starting position for the final group, computing that group's maximum difficulty directly.
- Update the table entry using whichever starting position produces the highest combined profit, combining the best profit from before that starting position with the final group's own maximum.
- The final answer is found in the table entry using every problem split into exactly k groups.

![Trying every possible final group starting position at every single step works correctly but examines a large number of overlapping possibilities.](../images/cf-1006b-polycarp-training/1786305962924-940984850.png)

*Trying every possible final group starting position at every single step works correctly but examines a large number of overlapping possibilities.*

**python**

```python
def brute_force(n, k, a):
    NEG_INF = float('-inf')
    dp = [[NEG_INF] * (k + 1) for _ in range(n + 1)]
    dp[0][0] = 0

    for i in range(1, n + 1):
        for j in range(1, min(i, k) + 1):
            best = NEG_INF
            cur_max = 0
            for start in range(i, 0, -1):
                cur_max = max(cur_max, a[start - 1])
                if dp[start - 1][j - 1] != NEG_INF:
                    best = max(best, dp[start - 1][j - 1] + cur_max)
            dp[i][j] = best

    return dp[n][k]
```

**java**

```java
static int bruteForce(int n, int k, int[] a) {
    // Build a DP table trying every possible final group starting
    // position at each step.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int k, vector<int>& a) {
    // Build a DP table trying every possible final group starting
    // position at each step.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

### Why the code is written this way

- Every combination of problems used and groups formed is tracked directly in the DP table.
- For each table entry, every possible starting position for the current final group is directly tried, recomputing that group's maximum along the way.
- The final answer is read directly from the table entry representing every problem split into exactly k groups.

---

## Analyze the Brute Force

This method is correct but slow, since trying every possible starting position for the final group at every single table entry costs time proportional to the cube of the input size in the worst case, becoming noticeably slow as n and k both approach this problem's upper constraint.

> **Time and Space Complexity**
> 
> Time: O(n squared times k) in the worst case.  
> Space: O(n times k) for storing the full DP table.

The repeated recomputation across many overlapping starting positions is the clear bottleneck, and recognizing that the entire problem reduces to a simple greedy selection of the k largest values avoids needing this heavier dynamic programming structure at all.

---

## Optimize the Solution

Sort the difficulties to find the k largest ones, note their original positions, sort these positions back into their original order, then construct the grouping by splitting right after each selected position.

- Pair every difficulty with its original position in the list.
- Sort these pairs by difficulty in decreasing order, and select the first k pairs as the chosen group maximums.
- Sort the selected positions back into increasing order to determine the correct grouping sequence.
- Construct each group's size as the gap between consecutive selected positions, with the total profit being the sum of the selected difficulties.

---

## Optimized Solution

### Dry run for difficulties [5, 4, 2, 6, 5, 1, 9, 2], with k equal to 3

Sorting every difficulty alongside its position and selecting the 3 largest gives difficulty 9 at position 7, difficulty 6 at position 4, and difficulty 5 at position 1. Sorting these chosen positions back into increasing order gives 1, 4, and 7. Splitting the original list right after each of these positions produces groups of sizes 1, 3, and 4, corresponding to problems 1 through 1, 2 through 4, and 5 through 8, with a total profit of 5 plus 6 plus 9, which is exactly 20, matching the maximum profit described for this example.

### Why This Works

Since every group's profit is entirely determined by its own maximum difficulty, and the total profit is simply the sum of these k chosen maximums, no valid choice of k group maximums could ever produce a higher sum than choosing the k largest difficulties available anywhere in the entire list. Splitting the original list right after each of these chosen positions, in their natural order, always produces a fully valid grouping, since every unchosen difficulty is guaranteed to be no larger than every chosen one, meaning it can never accidentally become a group's true maximum instead of its intended chosen representative.

![Selecting the k largest difficulties and splitting right after each one always achieves the true maximum possible total profit.](../images/cf-1006b-polycarp-training/1786305964579-395545988.png)

*Selecting the k largest difficulties and splitting right after each one always achieves the true maximum possible total profit.*

### Code walkthrough

**python**

```python
def solve(n, k, a):
    order = sorted(range(n), key=lambda i: (-a[i], i))
    chosen = sorted(order[:k])

    total = sum(a[i] for i in chosen)
    lengths = []
    prev = -1
    for idx in chosen[:-1]:
        lengths.append(idx - prev)
        prev = idx
    lengths.append(n - 1 - prev)

    return total, lengths
```

**java**

```java
static int[] solve(int n, int k, int[] a) {
    // Select the k largest difficulties with their positions, sort
    // the chosen positions, then construct group sizes from the
    // gaps between them.
    // Omitted here for brevity, mirrors the logic described above.
    return new int[]{0};
}
```

**cpp**

```cpp
pair<long long, vector<int>> solve(int n, int k, vector<int>& a) {
    // Select the k largest difficulties with their positions, sort
    // the chosen positions, then construct group sizes from the
    // gaps between them.
    // Omitted here for brevity, mirrors the logic described above.
    return {0, {}};
}
```

---

## Further Optimization (If Possible)

Since sorting the difficulties alongside their positions costs O(n log n), and constructing the final grouping from the sorted selection only requires a single additional linear pass, this approach already runs efficiently enough to comfortably handle this problem's largest allowed constraints, with sorting being the dominant remaining cost.

> **Why There Is Only One Real Rule Here**
> 
> Once the k largest difficulties and their positions are correctly identified and sorted, constructing the grouping by splitting right after each one is already the simplest possible way to achieve the maximum total profit.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (dynamic programming over problems and groups) | O(n squared times k) | O(n times k) | Correct but noticeably slower than necessary at this problem's scale. |
| Optimized (greedy selection of the k largest difficulties) | O(n log n) | O(n) | The expected answer, cleanly demonstrating a greedy simplification of the underlying DP structure. |

---

## Key Takeaways

The core idea is that the total profit is entirely determined by which k difficulties get chosen as group maximums, and choosing the k largest difficulties available in the entire list always achieves the true maximum possible total profit, constructible directly by splitting right after each chosen position.

### Common Mistakes

- Reaching immediately for a heavier dynamic programming solution without first recognizing the much simpler greedy selection insight.
- Forgetting to sort the chosen positions back into their original order before constructing the final grouping.
- Miscomputing group sizes from the gaps between chosen positions, leading to an invalid partition that does not sum to n.
- Assuming ties between equal difficulties matter for the total profit, when any valid choice among tied values produces the same correct total.

### Edge Cases

| Case | Detail |
|---|---|
| k equal to n | Every problem forms its own individual group, and the total profit is simply the sum of every single difficulty. |
| k equal to 1 | All problems form a single group, and the total profit is simply the overall maximum difficulty. |
| Multiple difficulties tied for the k th largest value | Any valid choice among the tied values produces the same correct maximum total profit. |
| The largest difficulties are clustered closely together in the list | The resulting grouping may naturally produce some very small groups right next to each other. |

### Interview Tips

This problem rewards recognizing that a seemingly sequential partitioning problem, which might initially suggest a dynamic programming approach, actually reduces to a much simpler greedy selection once the true dependency, only the chosen maximums matter, is correctly identified. Clearly explaining why any choice of k group maximums other than the true k largest values could never beat the greedy selection demonstrates solid optimality reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the profit were instead the sum, not the maximum, of each group's difficulties, think about how this would trivially make every valid partition achieve the exact same total profit, removing any need for optimization at all.  
>   
> If they say can you also handle very large values of n efficiently, think about how the greedy sorting based approach already scales comfortably to much larger inputs than a heavier dynamic programming table would.  
>   
> If they say what if k could exceed n, think about why this would make a valid partition impossible, since every group must contain at least 1 problem.

### Interview Follow up Questions

- How would this problem change if the profit were the sum, rather than the maximum, of each group's difficulties?
- Can you explain precisely why choosing the k largest difficulties always beats every other possible choice of k group maximums?
- What if k could be larger than n, why would this make a valid partition impossible?
- How would you adapt this approach if difficulties needed to be processed as a stream, without knowing the full list in advance?

### Pattern Connections

- Greedy selection of extreme values, a recurring technique whenever an aggregate result depends only on a chosen subset's extreme members.
- Simplifying an initial dynamic programming formulation into a more efficient greedy solution once the true underlying structure is recognized.
- Partitioning a sequence into contiguous groups to optimize some aggregate function, a common theme across many array based interview problems.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time dominated by sorting, using O(n) space to store the difficulties alongside their original positions.

---

## Final Summary

- Pattern: greedy selection of the k largest difficulties, constructing the grouping by splitting right after each chosen position.
- Core Idea: the total profit is entirely determined by which k difficulties are chosen as group maximums, so choosing the largest k always wins.
- Time: O(n log n) for the optimized method, compared to O(n squared times k) for the brute force dynamic programming.
- Space: O(n) for the optimized method.
- Most Important Observation: every unchosen difficulty is guaranteed smaller than every chosen one, keeping the constructed grouping always valid.
- Interview Difficulty: intermediate, requiring the specific insight simplifying an apparent DP problem into greedy selection.
- One line memory trick: pick the k largest values with their positions, sort the positions, split right after each one.

---

# Practice in the code editor

## Problem

Polycarp is practicing his problem solving skill. He has a list of n problems with difficulties a_1, a_2, ..., a_n. He plans to practice for exactly k days. Each day he must solve at least one problem. He solves the problems in the order they are given in the list, without skipping any problem and without solving any problem twice, and he must solve all n problems in exactly k days.

So each day Polycarp solves a contiguous block of consecutive problems, and the k blocks together cover the whole list in order.

The profit of a day is the maximum difficulty among the problems solved that day. The total profit is the sum of the profits of all k days. Distribute the n problems between the k days so that the total profit is as large as possible.

Several distributions can reach the maximum, and this version expects the following one. Take the k largest values of the array, breaking ties between equal values in favour of the smaller index, and let their positions in increasing order be p_1 < p_2 < ... < p_k. The first k - 1 days end exactly at positions p_1, p_2, ..., p_{k-1}, and the last day ends at position n. This distribution is always optimal.

Input format: The first line contains two integers n and k. The second line contains n integers a_1, a_2, ..., a_n.

Output format: On the first line print the maximum possible total profit. On the second line print k positive integers t_1, t_2, ..., t_k with t_1 + t_2 + ... + t_k = n, where t_j is the number of problems solved on day j in the distribution described above.

## Examples

**Example 1**

```
Input:  n = 8, k = 3, a = [5,4,2,6,5,1,9,2]
Output: 20
1 3 4
```

The three largest values are 9 (position 7), 6 (position 4) and 5 (position 1, preferred over the 5 at position 5). The days are [5], [4,2,6] and [5,1,9,2] with profits 5 + 6 + 9 = 20, so the sizes are 1 3 4.
**Example 2**

```
Input:  n = 4, k = 2, a = [1,2000,2000,2]
Output: 4000
2 2
```

The two largest values are the 2000s at positions 2 and 3. The days are [1,2000] and [2000,2], with total profit 4000 and sizes 2 2.

## Constraints

- `1 <= k <= n <= 2000`
- `1 <= a_i <= 2000`

## Hints

<details><summary>Hint 1</summary>

The total profit is the sum of the k values chosen as group maximums.

</details>

<details><summary>Hint 2</summary>

The best choice is always the k largest difficulties in the entire list.

</details>

<details><summary>Hint 3</summary>

Split the list right after each chosen position, sorted in original order.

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
    for (auto &x : a) cin >> x;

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
8 3
5 4 2 6 5 1 9 2
```

Expected output:

```
20
1 3 4
```
**Test 2**

Input:

```
4 2
1 2000 2000 2
```

Expected output:

```
4000
2 2
```

