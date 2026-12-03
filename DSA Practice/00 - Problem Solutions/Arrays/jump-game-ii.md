# Jump Game II

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: arrays, greedy, dynamic-programming · Category: Arrays

> Brute force to optimized: dynamic programming over every reachable pair versus greedy level by level boundary expansion.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/jump-game-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/jump-game-ii

## 1. Problem Statement

**Problem Summary:** Given an array nums where nums[i] represents the maximum number of steps that can be jumped forward from index i, return the minimum number of jumps needed to reach the last index. It is guaranteed the last index is always reachable.

![](../images/jump-game-ii/1784799186773-648517366.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the minimum number of jumps needed to travel from index 0 to the last index of nums. |
| Input | nums, an array of n non negative integers, nums[i] is the farthest forward step size allowed from index i. |
| Output | A single integer, the minimum number of jumps required. |
| Constraints | 1 <= nums.length <= 10000, the last index is always guaranteed reachable. |
| Requirements | Starting at index 0 already counts as being there with 0 jumps if the array has only one element. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy level by level boundary expansion, the array equivalent of breadth first search layer by layer. |
| Difficulty | Advanced |
| Tags | Arrays, Greedy, Dynamic Programming |
| Interview Focus | Recognizing that only the farthest reach achieved so far ever matters, not the full history of which earlier index can reach which later one. |

---

## 3. Understand the Problem

Given an array **nums** where nums[i] represents the maximum number of steps that can be jumped forward from index i, return the minimum number of jumps needed to reach the last index. It is guaranteed the last index is always reachable.

> **Analogy: Stepping Stones Across a River**
> 
> Like crossing a river on stepping stones where each stone shows how far forward it can launch a jump. The goal is not just to reach the far bank, but to do it using as few stones as possible along the way.

![](../images/jump-game-ii/1784664652519-304380639.png)

*Reach the last index using the fewest possible jumps*

---

## 4. Understand with Examples

### Example: nums = [2, 3, 1, 1, 4]

| Step | Result | Why |
|---|---|---|
| Jump 1: from index 0, jump 1 step to index 1 | index 1 reached (could jump up to 2) | jumping to index 1 keeps the largest possible reach available for the next jump |
| Jump 2: from index 1, jump 3 steps to index 4 | index 4 (the last index) reached | index 1 allows a jump of up to 3, which reaches the last index directly |
| Answer | 2 jumps | no sequence of jumps reaches the last index in fewer than 2 steps |

### Example: nums = [2, 3, 0, 1, 4]

| Step | Result | Why |
|---|---|---|
| Jump 1: from index 0, jump 1 step to index 1 | index 1 reached | jumping to index 1 keeps the largest possible reach available for the next jump |
| Jump 2: from index 1, jump 3 steps to index 4 | index 4 (the last index) reached | index 1 allows a jump of up to 3, which reaches the last index directly, bypassing the 0 at index 2 |
| Answer | 2 jumps | no sequence of jumps reaches the last index in fewer than 2 steps |

### Edge case: nums = [1] (a single element)

The starting position is already the last index, so **0** jumps are needed at all.

---

## 5. How Should We Think?

It is worth asking exactly what information about earlier indices actually still matters once a later index is reached.

> 💡 **How Should We Think?**
> 
> Observation 1: The dynamic programming brute force correctly checks every earlier index that could reach the current one, but most of that history is irrelevant, only the single farthest point reachable so far ever changes what happens next.  
>   
> Observation 2: Best Time to Buy and Sell Stock already showed that a single running value, swept forward in one pass, can replace checking every earlier index individually.  
>   
> Observation 3: Reframing the walk as expanding one full jump "level" at a time makes this concrete: this is exactly breadth first search explored layer by layer, where the current boundary marks how far the current number of jumps has already secured.  
>   
> Observation 4: Tracking the single farthest index reachable while scanning within the current boundary, and only incrementing the jump count once that boundary itself is reached, correctly reproduces the DP answer, confirmed by tracing nums equal to [2, 3, 1, 1, 4] through to the correct answer, 2.

Recognizing this as breadth first search by levels, where the current boundary marks the edge of the current level, is what replaces a full history of reachability with two running integers.

---

## 6. Brute Force Solution

Use dynamic programming: for every index, its minimum jump count is 1 plus the smallest minimum jump count among every earlier index that can reach it directly.

### Step by step algorithm

- Create a dp array where dp[i] holds the minimum number of jumps to reach index i, starting with dp[0] equal to 0.
- For every index i, look at every earlier index j that can jump far enough to reach i.
- Set dp[i] to 1 plus the smallest dp[j] among all such j.
- Return dp at the last index.

**python**

```python
def jump(nums):
    n = len(nums)
    dp = [float('inf')] * n
    dp[0] = 0
    for i in range(1, n):
        for j in range(i):                                     # check every earlier index that could reach i
            if j + nums[j] >= i:
                dp[i] = min(dp[i], dp[j] + 1)
    return dp[n - 1]


if __name__ == "__main__":
    nums = [2, 3, 1, 1, 4]
    print(jump(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int jump(int[] nums) {
        int n = nums.length;
        int[] dp = new int[n];
        Arrays.fill(dp, Integer.MAX_VALUE);
        dp[0] = 0;
        for (int i = 1; i < n; i++) {
            for (int j = 0; j < i; j++) {                             // check every earlier index that could reach i
                if (j + nums[j] >= i && dp[j] != Integer.MAX_VALUE) {
                    dp[i] = Math.min(dp[i], dp[j] + 1);
                }
            }
        }
        return dp[n - 1];
    }

    public static void main(String[] args) {
        int[] nums = {2, 3, 1, 1, 4};
        Main solution = new Main();
        System.out.println(solution.jump(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int jump(vector<int>& nums) {
    int n = (int)nums.size();
    vector<int> dp(n, INT_MAX);
    dp[0] = 0;
    for (int i = 1; i < n; i++) {
        for (int j = 0; j < i; j++) {                              // check every earlier index that could reach i
            if (j + nums[j] >= i && dp[j] != INT_MAX) {
                dp[i] = min(dp[i], dp[j] + 1);
            }
        }
    }
    return dp[n - 1];
}

int main() {
    vector<int> nums = {2, 3, 1, 1, 4};
    cout << jump(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- dp[0] is seeded at 0 since reaching the starting index needs no jumps at all.
- Every index i checks every earlier index j individually to see if j's jump range covers i, then takes the best, smallest, dp[j] among all qualifying j.
- This directly implements the definition of minimum jumps as a shortest path style recurrence, but re-examines the full history of earlier indices for every single position.

---

## 7. Analyze the Brute Force

Every index correctly considers every earlier index that could reach it, so the minimum jump count is found accurately.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), checking every pair of indices.  
> **Space:** O(n), for the dp array.

**Limitation:** most of these pairwise checks are unnecessary. What actually matters at each point is only how far the current jump can reach, not the full history of every index that could reach here.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it stores and reconsiders a full minimum jump count for every earlier index, even though only the single farthest reachable point among them ever influences what comes next.  
>   
> What tracking a single running farthest point fixes directly: while scanning forward, keeping just the largest i plus nums[i] seen so far captures everything relevant about every index visited within the current jump.  
>   
> What triggers a new jump: once the scan reaches the current boundary, meaning every index within the current jump's reach has been considered, a new jump must be taken, and the boundary extends to the farthest point found during that stretch.  
>   
> The core idea: treat each jump as one full breadth first search level, expanding the boundary outward one level at a time instead of tracking a full per-index jump count.

Think of the walk as expanding one jump at a time, like exploring level by level. Track the farthest index reachable using the jumps taken so far (the current boundary), and separately track the farthest index reachable from anywhere within the current level while scanning forward. The moment the scan reaches the current boundary, a new jump must be taken, so the jump count increases and the boundary extends to the farthest reachable point found during that level.

---

## 9. Optimized Solution

Walk through the array once, tracking the current jump's boundary and the farthest reachable point seen so far.

### Dry run for nums = [2, 3, 1, 1, 4]

| Index | nums[i] | Farthest reachable so far | Current boundary | Action |
|---|---|---|---|---|
| 0 | 2 | 2 | 0 | reached boundary, jump: jumps = 1, boundary becomes 2 |
| 1 | 3 | 4 | 2 | still within boundary, keep scanning |
| 2 | 1 | 4 | 2 | reached boundary, jump: jumps = 2, boundary becomes 4 |
| 3 | 1 | 4 | 4 | not yet at the boundary, no jump needed, loop ends here |

![](../images/jump-game-ii/1784664655072-652779319.png)

*Optimized: expand level by level, jumping only when the current boundary is reached*

**python**

```python
def jump(nums):
    n = len(nums)
    jumps = 0
    current_boundary = 0
    farthest = 0
    for i in range(n - 1):
        farthest = max(farthest, i + nums[i])                    # farthest reachable from within this level
        if i == current_boundary:
            jumps += 1                                              # this level is exhausted, take a jump
            current_boundary = farthest
    return jumps


if __name__ == "__main__":
    nums = [2, 3, 1, 1, 4]
    print(jump(nums))
```

**java**

```java
public class Main {
    int jump(int[] nums) {
        int n = nums.length;
        int jumps = 0;
        int currentBoundary = 0;
        int farthest = 0;
        for (int i = 0; i < n - 1; i++) {
            farthest = Math.max(farthest, i + nums[i]);                  // farthest reachable from within this level
            if (i == currentBoundary) {
                jumps++;                                                    // this level is exhausted, take a jump
                currentBoundary = farthest;
            }
        }
        return jumps;
    }

    public static void main(String[] args) {
        int[] nums = {2, 3, 1, 1, 4};
        Main solution = new Main();
        System.out.println(solution.jump(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int jump(vector<int>& nums) {
    int n = (int)nums.size();
    int jumps = 0;
    int currentBoundary = 0;
    int farthest = 0;
    for (int i = 0; i < n - 1; i++) {
        farthest = max(farthest, i + nums[i]);                        // farthest reachable from within this level
        if (i == currentBoundary) {
            jumps++;                                                      // this level is exhausted, take a jump
            currentBoundary = farthest;
        }
    }
    return jumps;
}

int main() {
    vector<int> nums = {2, 3, 1, 1, 4};
    cout << jump(nums) << endl;
    return 0;
}
```

### Why This Works

This works because the current boundary always marks the farthest point reachable using the jumps counted so far, so reaching that boundary while scanning means every option within the current jump has been considered, and the farthest point found during that scan is exactly the best possible reach for the next jump.

| Case | What Happens | Result |
|---|---|---|
| The scan index has not yet reached the current boundary | The farthest reachable value keeps updating without incrementing the jump count | Every option within the current jump is considered before committing to a new one |
| The scan index reaches the current boundary exactly | The jump count increases and the boundary is extended to the farthest value found | A new jump begins exactly when the previous one is fully exhausted |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant work per index.  
> **Space:** O(1), only a few running values are kept.

---

## 10. Complexity Comparison

| Solution | Time | Space | Tracks | Interview Recommendation |
|---|---|---|---|---|
| Brute force (dynamic programming over pairs) | O(n squared) | O(n) | A full minimum jump count per index | Correct, but reconsiders far more history than necessary. |
| Optimized (greedy level by level expansion) | O(n) | O(1) | Only the current boundary and the farthest reach seen | The expected answer, the standard implicit BFS pattern for this problem. |

---

## 11. Key Takeaways

This is the "implicit BFS by levels" pattern applied to an array instead of a graph: the current boundary marks the edge of the current BFS level, and crossing it always means a new level (a new jump) has begun.

### Common Mistakes

- Incrementing the jump count for every step instead of only when the current boundary is actually reached.
- Forgetting to stop the loop one index early (at n minus 2, not n minus 1), since a jump taken exactly from the last index should never be counted.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single element array | Needs 0 jumps since the start is already the end. |
| An array where nums[0] alone can reach the last index directly | Correctly returns 1 jump. |

### Interview Tips

Explicitly connect this greedy boundary expansion approach to breadth first search, describing each jump as fully exploring one BFS level before moving to the next, since interviewers often want to hear that connection made out loud.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid the full dp array"**, think: greedy level by level expansion, tracking only the current boundary and the farthest reach seen.  
> If the interviewer says **"how is this related to BFS"**, think: each jump corresponds exactly to fully exploring one BFS level before advancing to the next.  
> If the interviewer says **"what if you also needed the actual sequence of jumps"**, think: record the index where each new boundary was set, then reconstruct the path backward from those markers.

### Interview Follow-up Questions

- Why does the greedy boundary expansion always produce the true minimum number of jumps?
- How is this problem related to breadth first search on an implicit graph?
- How would you modify this approach to also return the actual sequence of indices jumped through?
- What would change if some values in nums could be 0, making certain indices unable to jump at all?
- How would you solve the simpler Jump Game variant, which only asks whether the last index is reachable at all, not the minimum number of jumps?

### Pattern Connections

- Best Time to Buy and Sell Stock, whose single running value swept in one pass is the same instinct behind tracking only the current boundary and farthest reach here.
- Breadth first search on graphs, whose level by level expansion this greedy approach mirrors exactly, using array indices in place of graph nodes.
- Any "minimum steps to reach the end" problem framed over an array or implicit graph, where recognizing the level structure often replaces a full dynamic programming table with a simple greedy scan.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** greedy level by level boundary expansion, the array equivalent of breadth first search layer by layer.
- **Core Idea:** only the farthest reachable point matters at any moment, so tracking a current boundary and the farthest reach seen while scanning within it reproduces the true minimum jump count without a full dynamic programming table.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(n) for the brute force's dp array, O(1) for the optimized approach.
- **Most Important Observation:** this is breadth first search in disguise, each jump is exactly one fully explored BFS level.
- **Interview Difficulty:** the dynamic programming formulation is intuitive; recognizing and articulating the BFS-by-levels greedy reduction is what shows real depth.
- **One line memory trick:** track the current boundary and the farthest reach, jump only when the boundary is reached.

---

# Practice in the code editor

## Problem

You are given a 0-indexed array of integers nums of length n. You are initially positioned at index 0.

Each element nums[i] represents the maximum length of a forward jump from index i. In other words, if you are at index i, you can jump to any index (i + j) where:
- 0 <= j <= nums[i] and
- i + j < n

Return the minimum number of jumps to reach index n - 1. The test cases are generated such that you can reach index n - 1.

Notes:
- You do not have to use the full jump length at each position.
- When n is 1 you are already at the last index, so the answer is 0.

Input format: the first line contains an integer n. The second line contains n space separated integers, the elements of nums.

Output format: print a single integer, the minimum number of jumps needed to reach index n - 1.

## Examples

**Example 1**

```
Input:  nums = [2,3,1,1,4]
Output: 2
```

The minimum number of jumps to reach the last index is 2. Jump 1 step from index 0 to 1, then 3 steps to the last index.
**Example 2**

```
Input:  nums = [2,3,0,1,4]
Output: 2
```

Jump from index 0 to index 1, then from index 1 jump 3 steps to the last index. Landing on index 2 would be a dead end, but it is not needed.
**Example 3**

```
Input:  nums = [0]
Output: 0
```

The array has one element, so you start at the last index and need 0 jumps.

## Constraints

- `1 <= nums.length <= 10^4`
- `0 <= nums[i] <= 1000`
- `It's guaranteed that you can reach nums[n - 1]`

## Hints

<details><summary>Hint 1</summary>

Think of this like exploring a graph level by level (breadth-first search), where each 'level' is everything reachable within one additional jump from the current level.

</details>

<details><summary>Hint 2</summary>

While scanning through the current level's range of indices, track the farthest index reachable from ANY position in that level using one more jump.

</details>

<details><summary>Hint 3</summary>

Once you reach the end of the current level's range, that farthest reachable index becomes the end of the NEXT level, and the jump count increases by one, without needing to actually simulate individual jumps one at a time.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the minimum number of jumps needed to reach the last index,
    // starting from index 0.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print the minimum number of jumps needed to reach the last index,
        // starting from index 0.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum number of jumps needed to reach the last index,
    # starting from index 0.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum number of jumps needed to reach the last index,
// starting from index 0.

```

## Sample test cases

**Test 1**

Input:

```
5
2 3 1 1 4
```

Expected output:

```
2
```
**Test 2**

Input:

```
5
2 3 0 1 4
```

Expected output:

```
2
```

