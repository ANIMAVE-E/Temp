# Minimum Cost to Merge Stones

Difficulty: **Advanced** · Level 3 · 12 min read · Tags: dynamic programming, interval dp, prefix sum · Category: Dynamic Programming

> Brute force to optimized: trying every merge order versus interval dynamic programming that splits off the first final pile of each range.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-cost-to-merge-stones  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-cost-to-merge-stones

## 1. Problem Statement

**Problem Summary:** Piles of stones lie in a row. One move merges exactly k neighbouring piles into one and costs the total number of stones in them. Return the minimum total cost to end with a single pile, or -1 if that can never happen.

| Aspect | Detail |
|---|---|
| Input | An array stones with 1 to 30 piles and an integer k with 2 <= k <= 30 |
| Output | The minimum total cost to end with one pile, or -1 |
| Key Insight | A range of length L always ends as (L - 1) % (k - 1) + 1 piles, and its leftmost final pile comes from a prefix of the range |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Merge consecutive piles" with a cost equal to their sum | Interval dynamic programming, like merging adjacent piles |
| Each move removes exactly k - 1 piles | A divisibility check decides if the answer is -1 |
| n up to 30 | O(n^3) work is tiny |

---

## 3. Understand the Problem

Look at what happens to one range of piles stones[i..j] in a full plan. Every merge inside it removes k - 1 piles, so no matter what you do, the range can at best shrink to (j - i) % (k - 1) + 1 piles. When that number is 1, the very last move inside the range merges k piles into one and always costs the full sum of the range. Before that last move, the range is cut into k parts that were each merged into one pile on their own. So the cost of a range depends only on how it is cut, and each part is a smaller instance of the same question.

> **Analogy: Gluing Blocks in Groups**
> 
> Imagine blocks in a row that you may only glue together k at a time, paying for the weight of everything you glue. The last glue step always joins k big pieces, and its price is the total weight, whatever you did before. So the real decision is where to draw the borders between those k pieces, and every piece is planned the same way.

---

## 4. Understand with Examples

### Example: stones = [3,5,1,2,6], k = 3

Five piles shrink to three after one merge and to one after two merges. Merging [5,1,2] first costs 8 and leaves [3,8,6]. The last merge always costs the full sum 17, so the total is 25. Merging [3,5,1] first would cost 9 instead of 8, so it is worse.

### Example: stones = [3,2,4,1], k = 3

Four piles become two after one merge, and two piles can never be merged with k = 3. Because (4 - 1) % (3 - 1) = 1, which is not 0, the answer is -1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Each move lowers the pile count by exactly k - 1, so one final pile is possible only when (n - 1) % (k - 1) == 0.  
>   
> Observation 2: The final merge of any range that ends as one pile costs the sum of that range, whatever happened before it.  
>   
> Observation 3: In any range, the leftmost pile that is left at the end was built from a prefix stones[i..mid] alone, and that prefix has a length of the form 1 + t * (k - 1).

So the state is a range [i, j], the choice is where its first final pile ends, and the sum of the range is added exactly when the range can collapse into one pile.

---

## 6. Brute Force Solution

Simulate the process. From the current row of piles, try every position where k consecutive piles can be merged, pay their sum, and recurse on the shorter row. When one pile is left, record the total cost. If the row has more than one pile but fewer than k, that branch is a dead end. The smallest recorded cost is the answer, or -1 if no branch ever reached one pile.

**python**

```python
def merge_stones(stones, k):
    best = [float("inf")]

    def search(piles, cost):
        if len(piles) == 1:
            best[0] = min(best[0], cost)
            return
        for i in range(len(piles) - k + 1):
            merged = sum(piles[i:i + k])
            search(piles[:i] + [merged] + piles[i + k:], cost + merged)

    search(stones, 0)
    return -1 if best[0] == float("inf") else best[0]
```

**java**

```java
import java.util.*;

class Solution {
    private int best = Integer.MAX_VALUE;
    private int k;

    private void search(List<Integer> piles, int cost) {
        if (piles.size() == 1) {
            best = Math.min(best, cost);
            return;
        }
        for (int i = 0; i + k <= piles.size(); i++) {
            int merged = 0;
            for (int t = i; t < i + k; t++) merged += piles.get(t);
            List<Integer> next = new ArrayList<>(piles.subList(0, i));
            next.add(merged);
            next.addAll(piles.subList(i + k, piles.size()));
            search(next, cost + merged);
        }
    }

    public int mergeStones(int[] stones, int k) {
        this.k = k;
        List<Integer> piles = new ArrayList<>();
        for (int s : stones) piles.add(s);
        search(piles, 0);
        return best == Integer.MAX_VALUE ? -1 : best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int best = INT_MAX;
    int k = 2;

    void search(const vector<int>& piles, int cost) {
        if (piles.size() == 1) {
            best = min(best, cost);
            return;
        }
        for (int i = 0; i + k <= (int)piles.size(); i++) {
            int merged = 0;
            for (int t = i; t < i + k; t++) merged += piles[t];
            vector<int> next(piles.begin(), piles.begin() + i);
            next.push_back(merged);
            next.insert(next.end(), piles.begin() + i + k, piles.end());
            search(next, cost + merged);
        }
    }
public:
    int mergeStones(vector<int>& stones, int k) {
        this->k = k;
        search(stones, 0);
        return best == INT_MAX ? -1 : best;
    }
};
```

### Why the code is written this way

- Every legal move merges a window of exactly k neighbouring piles, and the loop tries each such window, so every possible order of moves is explored.
- The new pile is put back in the same place, which keeps the row order exactly as the rules say.
- A row with more than one pile but fewer than k has no window, so the loop does nothing and the branch ends without recording a cost.
- If no branch reaches one pile, best is never updated and the answer is -1.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** Exponential. With k = 2 there are (n - 1)! different merge orders, each step also copies the row, so roughly O(n! * n).  
> **Space:** O(n^2): the recursion is at most n levels deep and each level holds a copy of the row.

**Limitation:** with 30 piles and k = 2 there are 29! merge orders, far beyond any time limit. Many orders lead to the same row of piles, and the same range of original stones gets merged in the same way again and again in different branches.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> First reject the impossible case: if (n - 1) % (k - 1) != 0, return -1. Then work on ranges. Let dp[i][j] be the minimum cost to merge stones[i..j] into as few piles as possible, which is (j - i) % (k - 1) + 1 piles. A single pile costs 0, and so does any range shorter than k because no move fits in it. For a longer range, the leftmost final pile comes from a prefix stones[i..mid] merged into exactly one pile, so mid - i must be a multiple of k - 1. The rest stones[mid + 1..j] is reduced as far as it can go. That gives dp[i][j] = min over mid = i, i + (k - 1), i + 2(k - 1), ... < j of dp[i][mid] + dp[mid + 1][j]. If (j - i) % (k - 1) == 0 the range now holds exactly k piles, and one more merge turns them into one, so add sum(stones[i..j]) using prefix sums. Fill the table by increasing length and return dp[0][n - 1].

Splitting each range at the end of its first final pile, and paying the range sum only when it collapses to one pile, turns the exponential search into an O(n^3 / k) interval DP.

---

## 9. Optimized Solution

### Dry run for stones = [3,5,1,2,6], k = 3

| Range [i, j] | Stones | Splits tried (mid steps by 2) | Collapses to one pile? | dp[i][j] |
|---|---|---|---|---|
| every [i, i] | one pile | none | already one pile | 0 |
| every length 2 | for example [3,5] | mid = i: 0 + 0 | no, 2 piles stay | 0 |
| [0, 2] | [3,5,1] | mid = 0: 0 + 0 = 0 | yes, add sum 9 | 9 |
| [1, 3] | [5,1,2] | mid = 1: 0 + 0 = 0 | yes, add sum 8 | 8 |
| [2, 4] | [1,2,6] | mid = 2: 0 + 0 = 0 | yes, add sum 9 | 9 |
| [0, 3] | [3,5,1,2] | mid = 0: 0 + 8 = 8, mid = 2: 9 + 0 = 9 | no, 2 piles stay | 8 |
| [1, 4] | [5,1,2,6] | mid = 1: 0 + 9 = 9, mid = 3: 8 + 0 = 8 | no, 2 piles stay | 8 |
| [0, 4] | [3,5,1,2,6] | mid = 0: 0 + 8 = 8, mid = 2: 9 + 0 = 9 | yes, add sum 17 | 8 + 17 = 25 |

**python**

```python
def merge_stones(stones, k):
    n = len(stones)
    if (n - 1) % (k - 1):
        return -1
    prefix = [0] * (n + 1)
    for i, x in enumerate(stones):
        prefix[i + 1] = prefix[i] + x
    dp = [[0] * n for _ in range(n)]
    for length in range(k, n + 1):
        for i in range(n - length + 1):
            j = i + length - 1
            dp[i][j] = min(dp[i][mid] + dp[mid + 1][j] for mid in range(i, j, k - 1))
            if (j - i) % (k - 1) == 0:
                dp[i][j] += prefix[j + 1] - prefix[i]
    return dp[0][n - 1]
```

**java**

```java
class Solution {
    public int mergeStones(int[] stones, int k) {
        int n = stones.length;
        if ((n - 1) % (k - 1) != 0) return -1;
        int[] prefix = new int[n + 1];
        for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + stones[i];
        int[][] dp = new int[n][n];
        for (int length = k; length <= n; length++) {
            for (int i = 0; i + length <= n; i++) {
                int j = i + length - 1;
                int best = Integer.MAX_VALUE;
                for (int mid = i; mid < j; mid += k - 1) {
                    best = Math.min(best, dp[i][mid] + dp[mid + 1][j]);
                }
                if ((j - i) % (k - 1) == 0) best += prefix[j + 1] - prefix[i];
                dp[i][j] = best;
            }
        }
        return dp[0][n - 1];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int mergeStones(vector<int>& stones, int k) {
        int n = stones.size();
        if ((n - 1) % (k - 1) != 0) return -1;
        vector<int> prefix(n + 1, 0);
        for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + stones[i];
        vector<vector<int>> dp(n, vector<int>(n, 0));
        for (int length = k; length <= n; length++) {
            for (int i = 0; i + length <= n; i++) {
                int j = i + length - 1;
                int best = INT_MAX;
                for (int mid = i; mid < j; mid += k - 1) {
                    best = min(best, dp[i][mid] + dp[mid + 1][j]);
                }
                if ((j - i) % (k - 1) == 0) best += prefix[j + 1] - prefix[i];
                dp[i][j] = best;
            }
        }
        return dp[0][n - 1];
    }
};
```

### Why This Works

Merges never mix piles from outside a range with piles inside it until the range is finished, so in an optimal plan each final pile of a range [i, j] is built from its own block of consecutive stones. The leftmost of those blocks is a prefix [i, mid] that was merged into exactly one pile, which forces mid - i to be a multiple of k - 1, and the rest [mid + 1, j] is reduced on its own as far as it can go. Trying every such mid therefore covers every plan, and dp[i][mid] + dp[mid + 1][j] is the cheapest way for each split. When (j - i) % (k - 1) == 0 the range ends with exactly k piles, and the one merge that remains costs the range sum no matter how it was reached. Shorter ranges are filled first, so every value used is already final.

> **Time and Space Complexity**
> 
> **Time:** O(n^3 / k): O(n^2) ranges, each trying about n / (k - 1) split points.  
> **Space:** O(n^2) for the table plus O(n) for the prefix sums.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every merge order | Exponential, about O(n! * n) | O(n^2) | Only for tiny inputs or to explain the rules. |
| 3D DP dp[i][j][p] (range into p piles) | O(n^3 * k) | O(n^2 * k) | Correct and easier to derive, but slower and heavier. |
| 2D interval DP with split steps of k - 1 | O(n^3 / k) | O(n^2) | Recommended. |

---

## 11. Key Takeaways

When a merge always costs the sum of what it joins, the last merge of a range has a fixed price, and the real decision is how to cut the range. If each move removes a fixed number of items, a quick divisibility check settles impossible cases and tells you which split points are legal.

### Common Mistakes

- Forgetting the (n - 1) % (k - 1) check and returning a cost for an impossible input.
- Adding the range sum to every range, instead of only those with (j - i) % (k - 1) == 0.
- Trying every mid from i to j - 1 instead of stepping by k - 1, which lets a prefix count as one pile when it cannot be.
- Using the k = 2 formula (merge any two neighbours) for every k.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | Already one pile, the answer is 0. |
| n == k | One merge of everything, the answer is the total sum. |
| (n - 1) % (k - 1) != 0 | -1, for example 4 piles with k = 3. |
| k = 2 | Always possible; the DP becomes the classic merge adjacent piles problem. |

### Interview Tips

Open with the counting argument: every merge removes k - 1 piles, so the answer is -1 unless (n - 1) % (k - 1) == 0. Then explain that the last merge of a range always costs its sum, and that the only choice is where the first final pile ends. The interviewer will usually accept the 3D DP as a first version, and you can then show the 2D refinement.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"any k piles may be merged, not just neighbours"**, think: the order no longer matters, so it becomes a k-ary Huffman problem solved greedily with a min heap after padding with zero piles so that (n - 1) % (k - 1) == 0.

### Interview Follow-up Questions

- How would you write the 3D version dp[i][j][p], where p is the number of piles the range is merged into?
- How would you print the merges in an optimal order?
- What if the piles stand in a circle instead of a row?

### Pattern Connections

- Burst Balloons (interval DP with a fixed cost for the last action).
- Minimum Cost to Cut a Stick (the same split structure in reverse).
- Minimum Score Triangulation of Polygon (interval DP over a range and a split point).

> **Complexity Summary**
> 
> Trying every merge order is exponential; the 3D DP is O(n^3 * k), and the 2D interval DP that splits off the first final pile is O(n^3 / k) time and O(n^2) space.

---

## 12. Final Summary

- **Pattern:** interval DP over ranges of piles.
- **Check:** (n - 1) % (k - 1) == 0, otherwise -1.
- **Rule:** split at mid in steps of k - 1, add the range sum when it collapses to one pile.
- **Time:** O(n^3 / k); **Space:** O(n^2).

---

# Practice in the code editor

## Problem

There are n piles of stones arranged in a row. The ith pile has stones[i] stones.

A move consists of merging exactly k consecutive piles into one pile, and the cost of this move is equal to the total number of stones in these k piles.

Return the minimum cost to merge all piles of stones into one pile. If it is impossible, return -1.

The new pile takes the place of the k piles it was made from, so the order of the other piles does not change and the new pile can take part in later merges. Every move must use exactly k piles that are next to each other, never fewer and never more.

Input format: the first line is n. The second line has the n values of stones. The third line is k.

Output format: a single integer, the minimum total cost to end with one pile, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  stones = [3,2,4,1], k = 2
Output: 20
```

We start with [3, 2, 4, 1]. We merge [3, 2] for a cost of 5, and we are left with [5, 4, 1]. We merge [4, 1] for a cost of 5, and we are left with [5, 5]. We merge [5, 5] for a cost of 10, and we are left with [10]. The total cost was 20, and this is the minimum possible.
**Example 2**

```
Input:  stones = [3,2,4,1], k = 3
Output: -1
```

After any merge operation, there are 2 piles left, and we can't merge anymore. So the task is impossible.
**Example 3**

```
Input:  stones = [3,5,1,2,6], k = 3
Output: 25
```

We start with [3, 5, 1, 2, 6]. We merge [5, 1, 2] for a cost of 8, and we are left with [3, 8, 6]. We merge [3, 8, 6] for a cost of 17, and we are left with [17]. The total cost was 25, and this is the minimum possible.

## Constraints

- `n == stones.length`
- `1 <= n <= 30`
- `1 <= stones[i] <= 100`
- `2 <= k <= 30`

## Hints

<details><summary>Hint 1</summary>

Every merge turns k piles into 1, so the number of piles drops by exactly k - 1. Ending with one pile is possible only when (n - 1) % (k - 1) == 0.

</details>

<details><summary>Hint 2</summary>

Think about ranges: let dp[i][j] be the minimum cost to merge stones[i..j] into as few piles as possible, which is (j - i) % (k - 1) + 1 piles.

</details>

<details><summary>Hint 3</summary>

Split [i..j] at mid so that [i..mid] becomes exactly one pile, which means mid moves in steps of k - 1. When (j - i) % (k - 1) == 0 the range ends as a single pile, so add the sum of stones[i..j] for the final merge.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
3 2 4 1
2
```

Expected output:

```
20
```
**Test 2**

Input:

```
4
3 2 4 1
3
```

Expected output:

```
-1
```
**Test 3**

Input:

```
5
3 5 1 2 6
3
```

Expected output:

```
25
```

