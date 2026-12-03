# Split Array Largest Sum

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: binary-search, array, greedy · Category: Binary Search

> Brute force to optimized: trying every split combination versus binary search on the max-sum, using a greedy piece-count as the feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/split-array-largest-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/split-array-largest-sum

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and an integer k, split nums into k non-empty CONTIGUOUS subarrays, minimizing the largest sum among these k subarrays. Return that minimized largest sum.

![](../images/split-array-largest-sum/1785419976149-448057483.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums (array to split), k (number of contiguous pieces) |
| Output | The minimum possible value of the largest piece sum |
| Goal | Find this minimum efficiently, exploiting the monotonic relationship between a candidate max-sum and pieces needed |
| Constraints | 1 <= k <= nums.length <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimize the maximum piece, splitting into exactly k contiguous pieces" | Binary search on the answer (the candidate max-sum), since a larger allowed max-sum always needs fewer or equal pieces |
| A greedy feasibility check (how many pieces needed at a candidate cap) that is easy to compute | Binary search the cap, using the greedy piece-count as the feasibility check |

---

## 3. Understand the Problem

As the allowed maximum piece sum (a candidate cap) increases, the number of contiguous pieces needed to keep every piece under that cap can only decrease or stay the same. This monotonic relationship between the cap and pieces needed is exactly what "binary search on the answer" exploits.

> **Analogy: Splitting a Long Rope into the Fewest Pieces Under a Weight Limit**
> 
> Picture a rope with varying thickness along its length, needing to be cut into pieces so no single piece exceeds a weight limit, using as few cuts as possible. A higher weight limit always needs fewer or equal cuts; binary searching over the candidate weight limit finds the smallest limit that still allows splitting into exactly k pieces.

![](../images/split-array-largest-sum/1785419979189-228945833.png)

*A larger candidate max-sum always needs fewer or equal pieces, enabling binary search*

---

## 4. Understand with Examples

### Example: nums = [7, 2, 5, 10, 8], k = 2

Result: 18. Splitting as [7,2,5] (sum 14) and [10,8] (sum 18) gives largest sum 18, the minimum achievable.

---

## 5. How Should We Think?

Before trying every possible way to split nums into k contiguous pieces, notice that the number of pieces needed to keep every piece's sum under a candidate cap is a monotonically non-increasing function of that cap, letting binary search directly find the minimum feasible cap.

> 💡 **Building the Intuition**
> 
> Observation 1: For a fixed candidate cap, a GREEDY left-to-right scan (accumulate a running sum, starting a new piece whenever adding the next element would exceed the cap) computes the minimum number of pieces needed to respect that cap.  
>   
> Observation 2: The minimum possible cap is max(nums) (since no single element can be split across pieces), and the maximum useful cap is sum(nums) (everything in one piece).  
>   
> Observation 3: As the candidate cap increases within this range, the greedy piece count can only decrease or stay the same, a monotonic relationship.  
>   
> Observation 4: Binary searching over this range, using the greedy piece-count (compared to k) as the feasibility check, converges on the minimum cap for which exactly k or fewer pieces suffice.

This leads to binary searching over candidate max-sums in [max(nums), sum(nums)], computing the greedy piece count at each candidate, and narrowing toward the minimum cap where pieces needed <= k.

---

## 6. Brute Force Solution

Try every way to split nums into exactly k contiguous pieces (via recursion choosing split points), tracking the minimum possible largest piece sum across all valid splits.

### Step by step algorithm

- Recursively try every position to place the next split point, given a remaining number of pieces to form.
- For each complete split into exactly k pieces, compute the largest piece sum.
- Track and return the minimum such largest sum across all valid splits.

**python**

```python
def split_array_brute(nums, k):
    n = len(nums)
    prefix = [0] * (n + 1)
    for i in range(n):
        prefix[i + 1] = prefix[i] + nums[i]

    def helper(start, pieces_left):
        if pieces_left == 1:
            return prefix[n] - prefix[start]              # remaining sum is the last piece
        best = float('inf')
        for end in range(start + 1, n - pieces_left + 2):    # try every split point
            piece_sum = prefix[end] - prefix[start]
            best = min(best, max(piece_sum, helper(end, pieces_left - 1)))
        return best

    return helper(0, k)
```

**java**

```java
// Conceptually: recursively try every position for the next split point,
// given a remaining piece count, tracking the minimum achievable largest
// piece sum across all complete k-way splits. Correct, but explores an
// exponential number of split combinations.
```

### Why the code is written this way

- Trying every possible split point combination directly implements the definition, guaranteed correct.
- This explores an exponential number of ways to place k-1 split points among n-1 possible positions, far too slow beyond small inputs.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential in the worst case, roughly O(n choose k-1) split combinations explored.  
> **Space:** O(n) recursion depth plus O(n) for prefix sums.

**Limitation:** since the number of pieces needed for a given cap is monotonic, binary search on the candidate cap, using a greedy piece-count check, achieves O(n log(sum(nums))) instead of exploring every split combination.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why exploring every split combination is unnecessary: the actual GOAL is just to find the minimum feasible cap, and a greedy piece-count check at a fixed cap can be computed directly in O(n), without trying every split position.  
>   
> The binary search reformulation: binary search over candidate caps in [max(nums), sum(nums)]; for each candidate, greedily determine the number of pieces needed (start a new piece whenever adding the next element would exceed the cap).  
>   
> Why the greedy check is valid: for a FIXED cap, greedily packing as much as possible into each piece before starting a new one always uses the minimum possible number of pieces for that cap (delaying a split as long as possible never increases, and can only decrease, the total pieces needed).  
>   
> The core idea: binary search directly on the answer (the cap), using an O(n) greedy piece-count as the monotonic feasibility check.

Binary search cap in [max(nums), sum(nums)]. At each step, greedily count pieces needed to keep every piece's sum <= cap; if pieces needed <= k, the cap is feasible (search for a possibly smaller cap); otherwise search for a larger cap.

---

## 9. Optimized Solution

### Dry run for nums = [7, 2, 5, 10, 8], k = 2

| lo | hi | cap (mid) | Greedy pieces needed | Action |
|---|---|---|---|---|
| 10 | 32 | 21 | [7,2,5,10](24>21 so before 10)... recompute: pieces=2, 2<=2 | hi = 21 (feasible, search smaller) |
| 10 | 21 | 15 | pieces=3, 3>2 | lo = 16 (infeasible, need larger cap) |
| 16 | 21 | 18 | pieces=2, 2<=2 | hi = 18 |
| ... | ... | ... | ... | converges to 18 |

![](../images/split-array-largest-sum/1785419983743-894105732.png)

*Binary search the cap, using a greedy piece-count as the feasibility check*

**python**

```python
def split_array(nums, k):
    def pieces_needed(cap):
        count, current = 1, 0
        for num in nums:
            if current + num > cap:                 # would exceed the cap, start a new piece
                count += 1
                current = 0
            current += num
        return count

    lo, hi = max(nums), sum(nums)
    while lo < hi:
        mid = lo + (hi - lo) // 2
        if pieces_needed(mid) <= k:
            hi = mid                                  # feasible, search for a smaller cap
        else:
            lo = mid + 1                               # infeasible, need a larger cap
    return lo
```

**java**

```java
public class Main {
    static int piecesNeeded(int[] nums, int cap) {
        int count = 1, current = 0;
        for (int num : nums) {
            if (current + num > cap) { count++; current = 0; }   // would exceed, start new piece
            current += num;
        }
        return count;
    }

    static int splitArray(int[] nums, int k) {
        int lo = 0, hi = 0;
        for (int num : nums) { lo = Math.max(lo, num); hi += num; }
        while (lo < hi) {
            int mid = lo + (hi - lo) / 2;
            if (piecesNeeded(nums, mid) <= k) hi = mid;             // feasible, search smaller
            else lo = mid + 1;                                         // infeasible, need larger
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int piecesNeeded(vector<int>& nums, long long cap) {
    int count = 1;
    long long current = 0;
    for (int num : nums) {
        if (current + num > cap) { count++; current = 0; }        // would exceed, start new piece
        current += num;
    }
    return count;
}

int splitArray(vector<int>& nums, int k) {
    long long lo = *max_element(nums.begin(), nums.end());
    long long hi = accumulate(nums.begin(), nums.end(), 0LL);
    while (lo < hi) {
        long long mid = lo + (hi - lo) / 2;
        if (piecesNeeded(nums, mid) <= k) hi = mid;                   // feasible, search smaller
        else lo = mid + 1;                                               // infeasible, need larger
    }
    return (int) lo;
}
```

### Why This Works

The greedy piece-count function is provably optimal for a fixed cap: packing as many elements as possible into the current piece before starting a new one never uses more pieces than any other valid strategy respecting that cap. Since this piece count is monotonically non-increasing in the cap, the binary search invariant holds: feasible caps (pieces needed <= k) allow searching for a possibly smaller cap, while infeasible caps require searching larger, converging exactly on the minimum achievable largest piece sum.

> **Time and Space Complexity**
> 
> **Time:** O(n times log(sum(nums))).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every split combination | Exponential | O(n) recursion depth | Correct, but infeasible beyond small inputs. |
| Binary search on the cap, greedy feasibility check | O(n times log(sum(nums))) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Split Array Largest Sum is a hallmark "binary search on the answer" problem, using a greedy feasibility check to replace an exponential search over split combinations.

### Common Mistakes

- Forgetting that the initial lo must be max(nums), not 0 or 1, since no single element can be split.
- Using a non-greedy or incorrect piece-count computation, which would break the monotonicity binary search relies on.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals nums.length | Forces every element into its own piece; the answer is simply max(nums). |
| k = 1 | Forces everything into one piece; the answer is sum(nums). |

### Interview Tips

Explicitly connecting this to Koko Eating Bananas and Capacity to Ship Packages ("binary search on the answer, greedy feasibility check") demonstrates recognition of this widely reused technique family.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimize the maximum piece when splitting into exactly k contiguous groups"**, think: binary search on the max-sum, using a greedy piece-count as the feasibility check.

### Interview Follow-up Questions

- How would you also reconstruct the actual optimal split, not just its largest sum?
- How would you solve this using dynamic programming instead, and how would the complexities compare?

### Pattern Connections

- Capacity to Ship Packages Within D Days, Koko Eating Bananas, and Divide Chocolate, all near-identical applications of this same binary-search-plus-greedy-feasibility technique.
- Any "minimize the maximum (or maximize the minimum) when partitioning into k groups" problem.

> **Complexity Summary**
> 
> The exponential split-combination search is infeasible beyond small inputs; binary search with a greedy feasibility check runs in O(n times log(sum(nums))) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search on the answer (the max piece sum), using a greedy piece-count as the monotonic feasibility check.
- **Core Idea:** binary search cap in [max(nums), sum(nums)]; greedily count pieces needed to respect the cap; narrow toward the minimum feasible cap.
- **Time:** exponential for trying every split, O(n times log(sum(nums))) for the optimized binary search.
- **Space:** O(n) recursion depth versus O(1).
- **Most Important Observation:** the greedy piece count is monotonic in the candidate cap, enabling binary search directly on the answer.
- **Interview Difficulty:** a well-known, frequently reused "binary search on the answer" template problem.
- **One line memory trick:** binary search the cap; greedily count pieces as the feasibility check.

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, split nums into k non-empty subarrays such that the largest sum of any subarray is minimized.

Return the minimized largest sum of the split.

A subarray is a contiguous part of the array. Every element must belong to exactly one of the k subarrays and the subarrays keep the original order of the elements, so a split is fully described by choosing k - 1 cut positions between neighbouring elements. For each possible split, look at the subarray with the largest sum; the answer is the smallest such value over all ways to split.

Input format: The first line contains two integers n and k, where n is the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the minimized largest subarray sum.

## Examples

**Example 1**

```
Input:  nums = [7,2,5,10,8], k = 2
Output: 18
```

There are four ways to split nums into two subarrays. The best is [7,2,5] and [10,8], whose sums are 14 and 18, so the largest sum is 18. Every other split has a larger maximum, for example [7,2,5,10] and [8] gives 24.
**Example 2**

```
Input:  nums = [1,2,3,4,5], k = 2
Output: 9
```

The best split is [1,2,3] and [4,5] with sums 6 and 9, so the largest sum is 9. The split [1,2,3,4] and [5] would give 10.

## Constraints

- `1 <= nums.length <= 1000`
- `0 <= nums[i] <= 10^6`
- `1 <= k <= min(50, nums.length)`

## Hints

<details><summary>Hint 1</summary>

Binary search the cap in [max(nums), sum(nums)].

</details>

<details><summary>Hint 2</summary>

At a candidate cap, greedily count pieces needed (start a new piece whenever adding would exceed the cap).

</details>

<details><summary>Hint 3</summary>

If pieces needed <= k, the cap is feasible; search for a possibly smaller cap.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the minimum largest sum.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum largest sum.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum largest sum.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum largest sum.

```

## Sample test cases

**Test 1**

Input:

```
5 2
7 2 5 10 8
```

Expected output:

```
18
```

