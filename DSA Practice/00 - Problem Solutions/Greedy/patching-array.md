# Patching Array

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: greedy, array · Category: Greedy

> Brute force to optimized: recomputing all subset sums after each patch versus tracking a single "miss" boundary and greedily patching with exactly that value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/patching-array  
Code editor: https://algorithmxlr8.io/solve-dsa/patching-array

## 1. Problem Statement

**Problem Summary:** Given a sorted integer array nums and an integer n, add/patch elements to nums so that any number in the range [1, n] can be formed as the sum of some subset of the (possibly patched) array. Return the MINIMUM number of patches required.

![](../images/patching-array/1785426813250-61137690.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums (sorted array), n (target range upper bound) |
| Output | The minimum number of elements to add so every value in [1,n] is achievable |
| Goal | Determine this via a single greedy pass, tracking the smallest currently unreachable sum |
| Constraints | 1 <= nums.length <= 1000, 1 <= n <= 2^31 - 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Every value up to some range must be a subset sum, minimize additions" | Track "miss," the smallest value NOT yet reachable; if the next number is too large, patch with exactly "miss" itself |
| A greedy, provably optimal patching strategy | Always patch with the LARGEST possible value that keeps the reachable range contiguous, which is exactly "miss" |

---

## 3. Understand the Problem

If every value from 1 up to some value "miss - 1" is currently achievable as a subset sum, then adding a new number x (or letting an existing array number contribute) extends the achievable range: if x is at most "miss," the achievable range extends contiguously to "miss + x - 1"; if x is greater than "miss," a gap exists at "miss" itself, requiring a patch there.

> **Analogy: Filling In Missing Denominations to Make Any Amount of Change**
> 
> Picture having a set of coin denominations and wanting to guarantee you can make exact change for ANY amount up to some target, adding the fewest extra denominations possible. If your current coins let you make every amount up to some value, and the next coin you have is too large to bridge that gap, you must invent a new coin of EXACTLY that missing value to continue the unbroken coverage.

![](../images/patching-array/1785426815183-948536808.png)

*Track "miss," the smallest unreachable sum; patch with exactly "miss" whenever the next number is too large*

---

## 4. Understand with Examples

### Example: nums = [1, 3], n = 6

Result: 1. With [1,3], achievable sums are 1,3,4. Patching with 2 gives 1,2,3,4,5,6, covering [1,6] with just 1 patch.

---

## 5. How Should We Think?

Before trying different patch values and rechecking full coverage each time, notice that tracking a single value, "miss" (the smallest sum not yet achievable), lets the greedy strategy be determined directly: if the next available number is small enough to extend coverage, use it for free; otherwise, patch with exactly "miss" itself, which optimally doubles the achievable range.

> 💡 **Building the Intuition**
> 
> Observation 1: If every value from 1 to miss-1 is currently achievable, and the next number available (either from nums or a patch) is at most miss, then every value up to (miss + that number - 1) becomes achievable, since the new number can be combined with any existing achievable sum.  
>   
> Observation 2: If the next available number from nums exceeds miss, there is no way to reach miss itself using existing numbers, so a patch must be added; the BEST possible patch value is exactly miss itself (using anything smaller would waste potential coverage, and anything larger would leave miss still unreachable).  
>   
> Observation 3: Patching with exactly miss doubles the achievable range (extending coverage to 2*miss - 1), which is the best possible single patch.  
>   
> Observation 4: Repeating this process, either consuming the next array number (if small enough) or adding a patch (doubling miss), continues until miss exceeds n, at which point the count of patches used is the minimum needed.

This leads to a single pass: track miss (starting at 1); if the next array number is at most miss, consume it and extend miss; otherwise, patch with miss itself (doubling it) and increment the patch count. Continue until miss exceeds n.

---

## 6. Brute Force Solution

Try patching with various values one at a time, recomputing the full set of achievable subset sums after each patch, until every value in [1,n] is covered.

### Step by step algorithm

- Compute the current set of achievable subset sums from nums (and any patches added so far).
- Find the smallest value in [1,n] not yet achievable.
- Add a patch (trying, for instance, that missing value) and recompute achievable sums; repeat until everything in [1,n] is covered.

**python**

```python
def min_patches_brute(nums, n):
    current = list(nums)
    patches = 0
    while True:
        achievable = {0}
        for x in current:                             # recompute ALL achievable sums from scratch
            achievable |= {s + x for s in achievable}
        missing = next((v for v in range(1, n + 1) if v not in achievable), None)
        if missing is None:
            return patches
        current.append(missing)
        patches += 1
```

**java**

```java
// Conceptually: recompute the full set of achievable subset sums from
// scratch after each patch, checking for the smallest missing value in
// [1,n], and patching with it. Correct, but recomputing all subset sums
// (exponential in the number of elements) after every single patch is
// extremely expensive.
```

### Why the code is written this way

- Recomputing achievable subset sums directly and repeatedly checking for gaps correctly identifies where patches are needed.
- Computing all subset sums costs exponential time in the number of elements, repeated after every patch, making this extremely slow.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential (recomputing all subset sums repeatedly).  
> **Space:** exponential, for storing all achievable sums.

**Limitation:** tracking only the single value "miss" (rather than the full set of achievable sums) captures everything needed for the greedy decision, achieving O(n + log(max value)) instead of exponential recomputation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why tracking the full achievable set is unnecessary: only the BOUNDARY of contiguous coverage (the smallest unreachable value, "miss") ever matters for deciding the next action, not the full set of individually achievable sums.  
>   
> The greedy patch choice: whenever a patch is needed (the next array number exceeds miss), the OPTIMAL patch value is exactly miss itself, since it exactly extends coverage to 2*miss-1 without wasting any potential range.  
>   
> Consuming array numbers for free: whenever the next array number is small enough (at most miss), it can be used to extend coverage without needing a patch at all.  
>   
> The core idea: track just "miss," greedily consuming array numbers when possible, patching with exactly "miss" (doubling it) otherwise, until miss exceeds n.

Track miss=1, a pointer into nums, and a patch counter. While miss <= n: if the next nums value is <= miss, consume it (extend miss by that value); otherwise, patch with miss itself (double miss, increment patch count).

---

## 9. Optimized Solution

### Dry run for nums = [1, 3], n = 6

| miss | Next nums value | Action | miss after |
|---|---|---|---|
| 1 | 1 (<=1) | consume, no patch | 2 |
| 2 | 3 (>2) | patch with 2 | 4 (patches=1) |
| 4 | 3 (<=4) | consume, no patch | 7 |
| 7 | - | miss(7) > n(6), stop | - |

Total patches used: 1.

![](../images/patching-array/1785426818298-415298289.png)

*Track only "miss," consuming array numbers or patching with exactly "miss" as needed*

**python**

```python
def min_patches(nums, n):
    miss = 1                                            # smallest sum not yet achievable
    added = 0
    i = 0
    while miss <= n:
        if i < len(nums) and nums[i] <= miss:
            miss += nums[i]                                # consume this number for free
            i += 1
        else:
            miss += miss                                     # patch with exactly 'miss'
            added += 1
    return added
```

**java**

```java
public class Main {
    static int minPatches(int[] nums, int n) {
        long miss = 1;                                       // smallest sum not yet achievable
        int added = 0, i = 0;
        while (miss <= n) {
            if (i < nums.length && nums[i] <= miss) {
                miss += nums[i];                               // consume this number for free
                i++;
            } else {
                miss += miss;                                    // patch with exactly 'miss'
                added++;
            }
        }
        return added;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minPatches(vector<int>& nums, int n) {
    long long miss = 1;                                       // smallest sum not yet achievable
    int added = 0, i = 0;
    while (miss <= n) {
        if (i < (int)nums.size() && nums[i] <= miss) {
            miss += nums[i];                                    // consume this number for free
            i++;
        } else {
            miss += miss;                                         // patch with exactly 'miss'
            added++;
        }
    }
    return added;
}
```

### Why This Works

The invariant "every value from 1 to miss-1 is achievable" is maintained throughout: consuming an array number <= miss extends this contiguous coverage to miss + that number - 1 (since it can be added to any already-achievable sum), and patching with exactly miss (the smallest currently unreachable value) is provably the best possible single patch, extending coverage to exactly 2*miss - 1, the maximum possible extension without leaving any gap. Repeating this until miss exceeds n guarantees every value in [1,n] becomes achievable, using the minimum number of patches.

> **Time and Space Complexity**
> 
> **Time:** O(m + log(n)), m being nums.length, since miss at least doubles with each patch.  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recompute all subset sums after each patch | exponential | exponential | Correct, but utterly infeasible beyond tiny inputs. |
| Track "miss," greedy consume/patch | O(m + log n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Patching Array is an elegant example of tracking just the BOUNDARY of achievable coverage ("miss"), rather than the full set of achievable values, letting an O(m + log n) greedy algorithm replace an exponential brute force entirely.

### Common Mistakes

- Patching with a value other than exactly "miss" (e.g., something smaller), which would waste potential coverage extension.
- Forgetting to still consume array numbers whenever they qualify (<=miss), unnecessarily adding extra patches instead of using free array elements.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| nums is empty | Patches are added repeatedly (doubling miss each time) until miss exceeds n. |
| nums already covers [1,n] with no gaps | Returns 0, no patches needed. |

### Interview Tips

Explicitly proving why patching with exactly "miss" is optimal (any smaller value cannot reach miss itself; any larger value leaves a gap at miss) is the rigorous greedy argument that should be stated clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"cover every value up to n with minimum additions to a set"**, think: track the smallest currently unreachable value, and patch with exactly that value when needed.

### Interview Follow-up Questions

- How would you also report WHICH values were used as patches, not just the count?
- How would this change if patches had varying costs instead of all counting equally?

### Pattern Connections

- Any "extend achievable/reachable coverage optimally" greedy problem, tracking just the frontier of achievability.
- Jump Game and its variants, sharing the conceptual theme of tracking a single frontier value rather than full state.

> **Complexity Summary**
> 
> Recomputing all subset sums after each patch costs exponential time; tracking "miss" and greedily consuming/patching costs O(m + log n) time and O(1) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** track only the boundary of achievable coverage ("miss"), greedily extending it via free array numbers or optimal patches.
- **Core Idea:** if the next array number is at most miss, consume it for free; otherwise, patch with exactly miss (doubling it) and count the patch.
- **Time:** exponential for recomputing all subset sums, O(m + log n) for the optimized greedy approach.
- **Space:** exponential versus O(1) extra.
- **Most Important Observation:** patching with exactly "miss" is provably the optimal single patch, extending coverage the furthest possible without any gap.
- **Interview Difficulty:** a clever, non-obvious greedy problem rewarding recognition of the "miss" invariant.
- **One line memory trick:** track "miss"; consume array numbers that fit, else patch with exactly "miss".

---

# Practice in the code editor

## Problem

Given a sorted integer array nums and an integer n, add/patch elements to the array such that any number in the range [1, n] inclusive can be formed by the sum of some elements in the array.

Return the minimum number of patches required.

A number is formed by choosing some elements of the patched array, each element used at most once, and adding them. A patch adds one new positive integer of your choice to the array, and it may repeat a value that is already present. The original elements of nums are always kept. If every number in [1, n] can already be formed, the answer is 0.

Input format: The first line contains two integers m and n, where m is the length of nums. The second line contains m space-separated integers, the elements of nums in ascending order.

Output format: Print a single integer, the minimum number of patches required.

## Examples

**Example 1**

```
Input:  nums = [1,3], n = 6
Output: 1
```

Combinations of nums are [1], [3], [1,3], which form possible sums of: 1, 3, 4. Now if we add/patch 2 to nums, the combinations are: [1], [2], [3], [1,3], [2,3], [1,2,3]. Possible sums are 1, 2, 3, 4, 5, 6, which now covers the range [1, 6]. So we only need 1 patch.
**Example 2**

```
Input:  nums = [1,5,10], n = 20
Output: 2
```

The two patches can be [2, 4]. With [1,2,4,5,10] every number from 1 to 20 can be formed, while one patch is not enough.

## Constraints

- `1 <= nums.length <= 1000`
- `1 <= nums[i] <= 10^4`
- `nums is sorted in ascending order`
- `1 <= n <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Track "miss," the smallest sum not yet achievable, starting at 1.

</details>

<details><summary>Hint 2</summary>

If the next array number is at most miss, consume it for free (extend miss).

</details>

<details><summary>Hint 3</summary>

Otherwise, patch with exactly miss (doubling it) and count the patch.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int m;
    long long n;
    cin >> m >> n;
    vector<int> nums(m);
    for (int i = 0; i < m; i++) cin >> nums[i];

    // Write your solution here.
    // Print the minimum number of patches.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int m = sc.nextInt();
        long n = sc.nextLong();
        int[] nums = new int[m];
        for (int i = 0; i < m; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum number of patches.
    }
}

```

**python**

```python
def main():
    m, n = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum number of patches.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [m, n] = data[0].split(' ').map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum number of patches.

```

## Sample test cases

**Test 1**

Input:

```
2 6
1 3
```

Expected output:

```
1
```

