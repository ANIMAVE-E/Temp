# Burst Balloons

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic programming, interval dp · Category: Dynamic Programming

> Brute force to optimized: trying every bursting order directly versus interval DP reasoning about the last balloon burst.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/burst-balloons  
Code editor: https://algorithmxlr8.io/solve-dsa/burst-balloons

## 1. Problem Statement

**Problem Summary:** Given n balloons with numbers, bursting balloon i earns nums[left] times nums[i] times nums[right] coins, where left and right are the CURRENTLY adjacent balloons at the moment of bursting (using 1 if an index is out of bounds). Return the maximum coins obtainable by bursting all balloons, choosing the order.

![](../images/burst-balloons/1785433772262-451156802.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums array |
| Output | Maximum total coins from bursting all balloons in some order |
| Key Insight | Thinking about which balloon is burst LAST within a range (not first) cleanly splits the range into two independent sub-ranges |
| Constraints | Up to 300 balloons |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Bursting a balloon depends on its CURRENT neighbors, which change as other balloons are removed" | A classic interval DP problem, best solved by reasoning about which balloon is burst LAST within a range, rather than first |

---

## 3. Understand the Problem

Thinking about the FIRST balloon to burst in a range is awkward, since the "left" and "right" neighbors used in its coin formula depend on which OTHER balloons still remain, a constantly shifting set. Instead, thinking about which balloon is burst LAST within a range (left, right) is much cleaner: at the moment it is burst, ALL other balloons within (left, right) have already been removed, so its neighbors are GUARANTEED to be exactly the fixed boundary balloons at left and right, regardless of the order everything else was removed in. This cleanly splits the problem into two independent sub-ranges on either side of that last balloon.

> **Analogy: Deciding Which Wall to Demolish Last When Clearing a Room**
> 
> Picture clearing a room of internal walls one at a time, where demolishing a wall earns a reward based on its two CURRENTLY adjacent walls at the time. Instead of guessing which wall to knock down first (whose neighbors keep shifting unpredictably), deciding which wall is knocked down LAST is cleaner, since its final neighbors are guaranteed to be the two boundary walls of the room, no matter what order the others were removed in.

![](../images/burst-balloons/1785433774393-58830888.png)

*Reason about which balloon is burst LAST within a range, splitting it into two independent sub-ranges*

---

## 4. Understand with Examples

### Example: nums = [3, 1, 5, 8]

Result: 167 (bursting in the order 1, 5, 3, 8 achieves this maximum).

### Example: nums = [1, 5]

Result: 10.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Pad the array with a 1 on both ends (representing "virtual" boundary balloons that are never actually burst), turning the problem into finding the best way to burst everything STRICTLY BETWEEN two fixed boundary positions.  
>   
> Observation 2: Define dp[left][right] as the maximum coins obtainable from bursting every balloon strictly between positions left and right (exclusive), where left and right themselves are never burst and remain fixed.  
>   
> Observation 3: For a given range (left, right), try EVERY possible balloon k strictly between them as the LAST one burst in that range; when it is burst last, its neighbors are guaranteed to be exactly balloons at left and right (everything else in between is already gone), earning balloons[left] times balloons[k] times balloons[right] coins, PLUS whatever was earned bursting everything in (left, k) and everything in (k, right), both independent smaller sub-problems.  
>   
> Observation 4: dp[left][right] is the MAXIMUM of this quantity over every choice of k, and the final answer is dp[0][n-1] where n is the padded array's length.

This leads to an interval DP over dp[left][right], trying every possible LAST-burst balloon within each range, building from smaller ranges to larger ones.

---

## 6. Brute Force Solution

Conceptually, try every possible ORDER of bursting all balloons directly, computing the total coins for each complete ordering and keeping the best.

**python**

```python
# Conceptually: try every permutation (ordering) of bursting all n
# balloons directly, computing the total coins earned for each complete
# ordering (tracking each balloon's CURRENT neighbors as others are
# removed), and keep the best total found. Correct, but there are n!
# possible orderings, utterly infeasible for n up to 300.
```

**java**

```java
// Conceptually: try every permutation (ordering) of bursting all n
// balloons directly, computing the total coins for each ordering, and
// keep the best. Correct, but n! orderings is utterly infeasible.
```

### Why the code is written this way

- Trying every ordering directly implements the definition of "choose the best order" literally.
- This costs O(n factorial), utterly infeasible for even moderately sized inputs; reasoning about the LAST balloon burst per range brings this down to a polynomial interval DP instead.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n factorial) to try every ordering.  
> **Space:** O(n) per ordering to track current neighbors.

**Limitation:** reasoning about which balloon is burst LAST (not first) within a range collapses the ordering choice into an interval DP with polynomial states.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Pad nums with a 1 at both ends, forming balloons. Build a 2D DP table dp[left][right], filled by increasing RANGE LENGTH: for every range (left, right) with at least one balloon strictly between them, try every possible k in that open interval as the LAST balloon burst there, computing balloons[left]*balloons[k]*balloons[right] + dp[left][k] + dp[k][right], and take the maximum over all k. The final answer is dp[0][n-1] for the padded array of length n.

Use interval DP, filling ranges by increasing length, trying every possible last-burst balloon within each range.

---

## 9. Optimized Solution

### Dry run intuition for nums = [3,1,5,8] (padded to [1,3,1,5,8,1])

| Range (left, right) | Try each k as last burst | Contribution |
|---|---|---|
| (0,2), balloons 1,3,1 | k=1 (value 3) | 1*3*1 + 0 + 0 = 3 |
| Larger ranges built similarly | combining smaller dp values | eventually reaching dp[0][5] = 167 |

**python**

```python
def max_coins(nums):
    balloons = [1] + nums + [1]
    n = len(balloons)
    dp = [[0] * n for _ in range(n)]
    for length in range(2, n):                              # range length, smallest first
        for left in range(n - length):
            right = left + length
            best = 0
            for k in range(left + 1, right):                    # try every LAST-burst balloon
                coins = balloons[left] * balloons[k] * balloons[right] + dp[left][k] + dp[k][right]
                best = max(best, coins)
            dp[left][right] = best
    return dp[0][n - 1]
```

**java**

```java
public class Main {
    static int maxCoins(int[] nums) {
        int n = nums.length + 2;
        int[] balloons = new int[n];
        balloons[0] = balloons[n - 1] = 1;
        for (int i = 0; i < nums.length; i++) balloons[i + 1] = nums[i];
        int[][] dp = new int[n][n];
        for (int length = 2; length < n; length++) {              // range length, smallest first
            for (int left = 0; left + length < n; left++) {
                int right = left + length;
                int best = 0;
                for (int k = left + 1; k < right; k++) {              // try every LAST-burst balloon
                    int coins = balloons[left] * balloons[k] * balloons[right] + dp[left][k] + dp[k][right];
                    best = Math.max(best, coins);
                }
                dp[left][right] = best;
            }
        }
        return dp[0][n - 1];
    }
}
```

**cpp**

```cpp
int maxCoins(vector<int>& nums) {
    int n = nums.size() + 2;
    vector<int> balloons(n);
    balloons[0] = balloons[n - 1] = 1;
    for (int i = 0; i < (int)nums.size(); i++) balloons[i + 1] = nums[i];
    vector<vector<int>> dp(n, vector<int>(n, 0));
    for (int length = 2; length < n; length++) {                   // range length, smallest first
        for (int left = 0; left + length < n; left++) {
            int right = left + length;
            int best = 0;
            for (int k = left + 1; k < right; k++) {                   // try every LAST-burst balloon
                int coins = balloons[left] * balloons[k] * balloons[right] + dp[left][k] + dp[k][right];
                best = max(best, coins);
            }
            dp[left][right] = best;
        }
    }
    return dp[0][n - 1];
}
```

### Why This Works

By reasoning about the LAST balloon burst within a range rather than the first, its neighbors are GUARANTEED to be the fixed boundary balloons at left and right, since everything else strictly between them has already been removed by that point, regardless of the specific order used to remove them; this correctly and cleanly splits the problem into two fully independent smaller sub-ranges, avoiding ever needing to track a constantly shifting set of "current neighbors" directly.

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), trying every range and every possible last-burst position within it.  
> **Space:** O(n squared) for the DP table.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every ordering directly | O(n!) | O(n) per ordering | Correct, but utterly infeasible. |
| Interval DP, last-burst reasoning | O(n cubed) | O(n squared) | The expected, efficient solution. |

---

## 11. Key Takeaways

Burst Balloons is the canonical "think backward, about what happens LAST" interval DP problem: reversing the natural forward framing is the key unlock.

### Common Mistakes

- Trying to reason about which balloon is burst FIRST, which leads to a constantly shifting, hard-to-define neighbor relationship.
- Forgetting to pad the array with virtual 1-valued boundary balloons, which simplifies the boundary conditions considerably.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single balloon | Bursting it earns 1 times its value times 1 (the virtual boundaries). |
| All balloon values are 1 | The total coins earned equals the number of balloons. |

### Interview Tips

Explicitly stating "think about which balloon is burst LAST in a range, not first" is the single most important reframing needed to unlock this problem's clean interval DP structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"an item's value depends on its CURRENT neighbors, which shift as other items are removed"**, think: interval DP reasoning about what happens LAST, not first.

### Interview Follow-up Questions

- How would you also reconstruct the actual bursting order that achieves the maximum, not just the coin total?

### Pattern Connections

- Matrix Chain Multiplication and Minimum Cost to Merge Stones, other classic interval DP problems built on the same "combine two sub-ranges" structure.

> **Complexity Summary**
> 
> The brute force ordering search costs O(n factorial), utterly infeasible; the interval DP costs O(n cubed), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** interval dynamic programming, reasoning about what happens LAST within a range rather than first.
- **Core Idea:** pad with virtual boundary balloons; dp[left][right] tries every possible last-burst balloon, combining two independent sub-ranges.
- **Time:** O(n factorial) for the brute force, O(n cubed) for the interval DP.
- **Space:** O(n) per ordering for the brute force, O(n squared) for the interval DP.
- **Most Important Observation:** the LAST balloon burst in a range has guaranteed, fixed neighbors, unlike the first.
- **Interview Difficulty:** a hard, classic interval DP problem with a clever reframing trick.
- **One line memory trick:** think about what is destroyed last, not first.

---

# Practice in the code editor

## Problem

You are given n balloons, indexed from 0 to n - 1. Each balloon is painted with a number on it represented by an array nums. You are asked to burst all the balloons. If you burst the ith balloon, you will get nums[i - 1] * nums[i] * nums[i + 1] coins. If i - 1 or i + 1 goes out of bounds of the array, then treat it as if there is a balloon with a 1 painted on it.

Return the maximum coins you can collect by bursting the balloons wisely.

The neighbors are the balloons that are adjacent at the moment of bursting: once a balloon bursts, the balloons on its left and right become adjacent. The order in which you burst the balloons decides the total, and every balloon must be burst exactly once. A useful way to think about it is to choose which balloon in a range is burst last, because its neighbors at that moment are the balloons just outside the range.

Input format: the first line contains an integer n, the number of balloons. The second line contains the n numbers of nums separated by spaces.

Output format: print a single integer, the maximum number of coins.

## Examples

**Example 1**

```
Input:  nums = [3,1,5,8]
Output: 167
```

nums = [3,1,5,8] --> [3,5,8] --> [3,8] --> [8] --> []. coins = 3*1*5 + 3*5*8 + 1*3*8 + 1*8*1 = 15 + 120 + 24 + 8 = 167.
**Example 2**

```
Input:  nums = [1,5]
Output: 10
```

Burst 1 first for 1*1*5 = 5 coins, then 5 for 1*5*1 = 5 coins. Total 10.

## Constraints

- `n == nums.length`
- `1 <= n <= 300`
- `0 <= nums[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Pad the array with a virtual 1-valued boundary balloon on each end.

</details>

<details><summary>Hint 2</summary>

dp[left][right] is the best coins from bursting everything strictly between left and right.

</details>

<details><summary>Hint 3</summary>

Try every k strictly between left and right as the LAST balloon burst in that range.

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
3 1 5 8
```

Expected output:

```
167
```

