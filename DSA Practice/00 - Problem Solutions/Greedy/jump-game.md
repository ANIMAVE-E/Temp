# Jump Game

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: greedy, array · Category: Greedy

> Brute force to optimized: recursively exploring every jump path versus tracking a single running maximum reach in one pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/jump-game  
Code editor: https://algorithmxlr8.io/solve-dsa/jump-game

## 1. Problem Statement

**Problem Summary:** Given an array nums where nums[i] represents the maximum jump length from index i, starting at index 0, determine if you can reach the last index.

![](../images/jump-game/1785421790488-886781294.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, where nums[i] is the max jump length from index i |
| Output | true if the last index is reachable from index 0, false otherwise |
| Goal | Determine reachability in a single pass, tracking the farthest reachable index |
| Constraints | 1 <= nums.length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Maximum jump length from each position, reach the end?" | Track the farthest reachable index in a single greedy pass |
| Only REACHABILITY matters, not the specific path taken | No need to track individual jump sequences, just the frontier of reachability |

---

## 3. Understand the Problem

Since only whether the last index is reachable matters (not the specific sequence of jumps), tracking the single farthest index reachable so far, updated as each position is visited, is sufficient: if the current position is ever beyond this farthest reach, it means no earlier jump could get here, so the end is unreachable.

> **Analogy: Stepping Stones Across a River With Varying Jump Distances**
> 
> Picture stepping stones across a river, where each stone lets you jump at most a certain distance further. Rather than tracking every possible path, you can just track the FARTHEST point reachable so far as you walk across; if you ever reach a stone beyond that farthest point without having stepped on it, you are stuck.

![](../images/jump-game/1785421792247-417479016.png)

*Track the farthest reachable index; if the current index ever exceeds it, reaching the end is impossible*

---

## 4. Understand with Examples

### Example: nums = [2, 3, 1, 1, 4]

Result: true. From index 0 (jump up to 2), reach index 1 (jump up to 3), reaching index 4, the last index.

---

## 5. How Should We Think?

Before trying every possible sequence of jumps, notice that only the FARTHEST reachable index matters at any point, since reaching further is always at least as good as reaching less far, regardless of which specific path got you there.

> 💡 **Building the Intuition**
> 
> Observation 1: If the current index i is beyond the farthest reachable index tracked so far, no sequence of jumps from index 0 could have reached i, so the whole array is unreachable beyond this point.  
>   
> Observation 2: Otherwise, index i IS reachable, and jumping from it can extend the farthest reachable index to i + nums[i] (if this is larger than the current farthest reach).  
>   
> Observation 3: Processing indices left to right, updating this single farthest-reach value, correctly captures whether every subsequent index (up to and including the last) is reachable.  
>   
> Observation 4: The moment the farthest reach reaches or exceeds the last index, success is guaranteed (though the loop can also simply continue and finish naturally, since past that point the check always passes).

This leads to a single pass: track the farthest reachable index; if the current index ever exceeds it, return false; otherwise, extend the farthest reach using the current index's jump length.

---

## 6. Brute Force Solution

Recursively try every possible jump length from each index, checking if ANY resulting path reaches the last index.

### Step by step algorithm

- From the current index, try every possible jump length from 1 up to nums[index].
- Recursively check if any of the resulting positions can eventually reach the last index.
- Return true if any recursive path succeeds, false if all fail.

**python**

```python
def can_jump_brute(nums):
    n = len(nums)

    def helper(pos):
        if pos >= n - 1:
            return True
        for jump in range(1, nums[pos] + 1):               # try every possible jump length
            if helper(pos + jump):
                return True
        return False

    return helper(0)
```

**java**

```java
public class Main {
    static boolean canJumpBrute(int[] nums) {
        return helper(nums, 0);
    }
    static boolean helper(int[] nums, int pos) {
        if (pos >= nums.length - 1) return true;
        for (int jump = 1; jump <= nums[pos]; jump++) {          // try every possible jump length
            if (helper(nums, pos + jump)) return true;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool helper(vector<int>& nums, int pos) {
    if (pos >= (int)nums.size() - 1) return true;
    for (int jump = 1; jump <= nums[pos]; jump++) {              // try every possible jump length
        if (helper(nums, pos + jump)) return true;
    }
    return false;
}

bool canJumpBrute(vector<int>& nums) {
    return helper(nums, 0);
}
```

### Why the code is written this way

- Trying every possible jump length recursively explores every possible path directly.
- This can revisit the same positions many times via different jump sequences, costing exponential time in the worst case.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential in the worst case (each position can branch into up to nums[i] recursive calls).  
> **Space:** O(n) recursion depth.

**Limitation:** since only reachability (not the specific path) matters, tracking a single "farthest reachable index" value in one greedy pass achieves O(n) instead of exponential time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why trying every jump path is unnecessary: the SPECIFIC sequence of jumps taken to reach some index never matters, only WHETHER it is reachable, and by how far a jump from it could extend reach.  
>   
> The single greedy pass: maintain one value, the farthest index reachable so far; process indices left to right, and at each reachable index, extend this farthest reach using that index's jump length.  
>   
> Detecting failure: if the current index ever exceeds the farthest reach tracked so far, it means no path could have reached this index, so the end is definitively unreachable.  
>   
> The core idea: reduce the entire reachability question to tracking one running maximum, updated in a single linear pass.

Track a single "reach" value, initialized to 0. For each index i (left to right), if i exceeds reach, return false; otherwise, update reach to the maximum of its current value and i + nums[i].

---

## 9. Optimized Solution

### Dry run for nums = [2, 3, 1, 1, 4]

| i | reach before | i > reach? | reach after |
|---|---|---|---|
| 0 | 0 | no | max(0, 0+2)=2 |
| 1 | 2 | no | max(2, 1+3)=4 |
| 2 | 4 | no | max(4, 2+1)=4 |
| 3 | 4 | no | max(4, 3+1)=4 |
| 4 | 4 | no (last index reached) | loop ends, return true |

![](../images/jump-game/1785421795408-338610870.png)

*A single running "reach" value tracks the farthest index reachable so far*

**python**

```python
def can_jump(nums):
    reach = 0
    for i in range(len(nums)):
        if i > reach:                                # this index is unreachable
            return False
        reach = max(reach, i + nums[i])                # extend the farthest reach
    return True
```

**java**

```java
public class Main {
    static boolean canJump(int[] nums) {
        int reach = 0;
        for (int i = 0; i < nums.length; i++) {
            if (i > reach) return false;                   // this index is unreachable
            reach = Math.max(reach, i + nums[i]);             // extend the farthest reach
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canJump(vector<int>& nums) {
    int reach = 0;
    for (int i = 0; i < (int)nums.size(); i++) {
        if (i > reach) return false;                          // this index is unreachable
        reach = max(reach, i + nums[i]);                        // extend the farthest reach
    }
    return true;
}
```

### Why This Works

The running "reach" value at any point in the pass correctly represents the farthest index reachable using ANY sequence of jumps from index 0 up through the indices already processed. If the current index ever exceeds this value, it proves no reachable earlier index could jump far enough to reach it, making the end definitively unreachable; otherwise, extending reach using the current (definitely reachable) index's jump length correctly maintains this invariant for the next index.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive path exploration | exponential | O(n) recursion depth | Correct, but far too slow for n up to 10^4. |
| Single-pass max reach tracking | O(n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Jump Game is the foundational "track a single running frontier of reachability" greedy problem, a technique reused across the entire Jump Game family and many reachability problems.

### Common Mistakes

- Checking i >= reach instead of i > reach, which would incorrectly reject the exact boundary case where a jump lands exactly at the current farthest reach.
- Trying to track the actual jump PATH instead of just the reach value, adding unnecessary complexity.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| nums has a single element | Trivially true, already at the last index. |
| A 0 appears before the last index is reachable, with no way to jump over it | Correctly detected as unreachable once that index is passed without extending reach past it. |

### Interview Tips

Explicitly stating "only reachability matters, not the specific path, so track just the farthest reach" clarifies why the greedy single-pass approach is both correct and sufficient.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you reach the end, given variable jump lengths from each position"**, think: track the single farthest reachable index in one greedy pass.

### Interview Follow-up Questions

- How would you extend this to Jump Game II, finding the MINIMUM number of jumps needed?
- How would you adapt this if jumps could also go backward?

### Pattern Connections

- Jump Game II, Minimum Number of Taps to Open to Water a Garden, and Video Stitching, all extending this same "track the farthest reach" greedy technique.
- Any "can you reach the end given variable step sizes" reachability problem.

> **Complexity Summary**
> 
> Recursive path exploration costs exponential time; the single-pass max-reach tracking approach costs O(n) time and O(1) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** track a single running "farthest reachable index" in one greedy pass.
- **Core Idea:** if the current index ever exceeds the farthest reach so far, the end is unreachable; otherwise, extend the reach using the current index's jump length.
- **Time:** exponential for recursive path exploration, O(n) for the optimized single pass.
- **Space:** O(n) recursion depth versus O(1) extra.
- **Most Important Observation:** only reachability matters, not the specific jump sequence, so a single running maximum suffices.
- **Interview Difficulty:** a foundational greedy reachability problem, the basis for the entire Jump Game family.
- **One line memory trick:** track the farthest reach; fail if the current index ever exceeds it.

---

# Practice in the code editor

## Problem

You are given an integer array nums. You are initially positioned at the array's first index, and each element in the array represents your maximum jump length at that position.

Return true if you can reach the last index, or false otherwise.

Notes:
- From index i you may jump to any index from i + 1 up to i + nums[i]; you do not have to use the full length.
- A value of 0 means you cannot move forward from that index.
- With a single element you are already at the last index, so the answer is true.

Input format: the first line contains an integer n, the length of nums. The second line contains n space separated integers, the elements of nums.

Output format: print true if the last index is reachable, otherwise print false.

## Examples

**Example 1**

```
Input:  nums = [2,3,1,1,4]
Output: true
```

Jump 1 step from index 0 to 1, then 3 steps to the last index.
**Example 2**

```
Input:  nums = [3,2,1,0,4]
Output: false
```

You will always arrive at index 3 no matter what. Its maximum jump length is 0, which makes it impossible to reach the last index.

## Constraints

- `1 <= nums.length <= 10^4`
- `0 <= nums[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Track a single "farthest reachable index" value, starting at 0.

</details>

<details><summary>Hint 2</summary>

If the current index ever exceeds this value, the end is unreachable.

</details>

<details><summary>Hint 3</summary>

Otherwise, extend the reach using the current index's jump length.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print "true" or "false".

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print "true" or "false".
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "true" or "false".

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
true
```

