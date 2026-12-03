# Subsets

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: backtracking, arrays · Category: Recursion And Backtracking

> Bitmask counting versus backtracking that records a valid subset at every point in the recursion.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/subsets  
Code editor: https://algorithmxlr8.io/solve-dsa/subsets

## 1. Problem Statement

**Problem Summary:** Given an array nums of unique integers, return all possible subsets, also called the power set. The solution must not contain duplicate subsets, and the subsets can be returned in any order.

![](../images/subsets/1786177427283-430897030.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums, an array of unique integers. |
| Output | A list of every possible subset of nums, including the empty subset and the full array itself. |
| Constraint | Since every value in nums is unique, no two different subsets can end up looking identical. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Backtracking, deciding to include or exclude each number, recording a valid subset at every point in the recursion, not only at the leaves. |
| Difficulty | Beginner |
| Tags | Backtracking, Arrays |
| Interview Focus | Recognising that every single point in the decision process, not just fully decided leaves, represents one complete, valid subset worth recording. |

---

## 3. Understand the Problem

This problem asks for every possible way to choose a subset of the array, where each of the n elements can independently either be included or excluded, giving exactly 2 to the power n total subsets.

> **Imagine a fixed list of pizza toppings, where each topping is independently either added or left off. Listing every possible pizza, from completely plain to fully loaded with every topping, means considering every combination of include or exclude decisions across the whole list of toppings.**
> 
> Analogy: Listing Every Possible Combination Of Toppings On A Pizza

![](../images/subsets/1786177428000-737716871.png)

*Every one of the four possible combinations of including or excluding each value is a valid subset*

---

## 4. Understand with Examples

### Example: nums equal to 1, 2, 3

| Step | Result |
|---|---|
| Every combination of including or excluding each of the three numbers | 8 subsets total |
| Answer | empty set, 1, 2, 3, 1 2, 1 3, 2 3, and 1 2 3 |

### Example: nums equal to 0

| Step | Result |
|---|---|
| Only two subsets possible, empty and containing 0 | 2 subsets |

### Edge case: an empty input array

The only possible subset of an empty array is the empty set itself, so the answer contains exactly one subset, the empty one.

---

## 5. How Should We Think?

Every number independently contributes a binary choice, included or excluded, and systematically exploring both choices for every number naturally generates every subset.

> 💡 **How Should We Think?**
> 
> Observation 1: A subset can be built up by walking through the array once, making an include or exclude decision for each number in turn.  
>   
> Observation 2: Unlike some backtracking problems where only complete paths at the very end are valid answers, here every single point along the decision process, at every number considered, already represents one complete, valid subset.  
>   
> Observation 3: Recording the current subset immediately upon entering the recursive call for each number, before deciding what to do with that number, naturally captures every subset exactly once, in a consistent order.  
>   
> Observation 4: Trying to include the current number, recursing, then removing it again to try excluding it and recursing again, covers every combination of choices across the whole array.

![](../images/subsets/1786177428650-386330568.png)

*Backtracking tries both choices for every number, recording a subset at each complete decision path*

Recording the current subset at every step of the recursion, not only at the very end, is what naturally captures every one of the exponentially many subsets.

---

## 6. Brute Force Solution

Note that for this exact problem, the natural backtracking approach already is the standard, efficient solution, since the total number of subsets is itself exponential, matching the recursion's cost exactly. An alternative equally valid approach uses binary counting directly, treated here as a second natural technique rather than a strictly slower brute force.

### Step by step algorithm

- Count from 0 up to 2 to the power n minus 1, where n is the length of nums.
- For each count value, look at its binary representation, where each bit position corresponds to one element of nums.
- Include an element in the current subset if its corresponding bit is set to 1.

![](../images/subsets/1786177429399-119501800.png)

*Iterative bitmask approach, using binary representation to decide inclusion directly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> subsets(vector<int>& nums) {
    int n = (int)nums.size();
    vector<vector<int>> result;
    for (int mask = 0; mask < (1 << n); mask++) {
        vector<int> subset;
        for (int i = 0; i < n; i++) {
            if (mask & (1 << i)) subset.push_back(nums[i]);   // bit i decides inclusion of nums[i]
        }
        result.push_back(subset);
    }
    return result;
}
```

**java**

```java
import java.util.*;

public class Main {
    List<List<Integer>> subsets(int[] nums) {
        int n = nums.length;
        List<List<Integer>> result = new ArrayList<>();
        for (int mask = 0; mask < (1 << n); mask++) {
            List<Integer> subset = new ArrayList<>();
            for (int i = 0; i < n; i++) {
                if ((mask & (1 << i)) != 0) subset.add(nums[i]);   // bit i decides inclusion of nums[i]
            }
            result.add(subset);
        }
        return result;
    }
}
```

**python**

```python
def subsets(nums):
    n = len(nums)
    result = []
    for mask in range(1 << n):
        subset = [nums[i] for i in range(n) if mask & (1 << i)]   # bit i decides inclusion of nums[i]
        result.append(subset)
    return result
```

### Why the code is written this way

- Every possible binary number from 0 to 2 to the power n minus 1 naturally represents one unique combination of include and exclude decisions.
- Reading each bit position directly decides whether the corresponding array element belongs to that specific subset.

---

## 7. Analyze the Brute Force

This generates every subset exactly once, since every possible bit pattern corresponds to exactly one unique combination of choices.

> **Note**
> 
> **Time:** O of n times 2 to the power n, building each of the 2 to the power n subsets, each taking up to O(n) time.  
> **Space:** O of n times 2 to the power n, for storing every subset.

**Limitation:** this is already essentially optimal for this specific problem, since the output itself has exponential size, there is fundamentally no way to produce every subset in less than exponential time.

---

## 8. Optimize the Solution

> 💡 **Why Backtracking Is An Equally Valid, More Extensible Style**
> 
> What there actually is to compare here: since the required output already has exponential size, no approach can be asymptotically faster than exponential time. The real choice is between the bitmask approach and backtracking, both equally efficient, differing mainly in style and readability.  
>   
> What changes: use backtracking instead, recording the current subset immediately upon entering each recursive call, then trying to include and exclude the next number in turn, which some find a more natural and extensible way to express the same generation.

Start a recursive function with an empty current subset and an index of 0. At the very start of each call, record a copy of the current subset as one valid answer. Then, for the current index, try adding the number at this position to the subset and recursing forward, then removing it again and recursing forward without it, covering both choices for this number.

---

## 9. Optimized Solution

Every subset is captured exactly once, precisely at the moment the recursion enters a call representing that particular combination of choices.

### Dry run for nums equal to 1, 2

| Recursive Call | Subset Recorded |
|---|---|
| start, index 0 | empty set |
| include 1, index 1 | 1 |
| include 1 then 2, index 2 | 1, 2 |
| include 1, exclude 2, index 2 | already recorded 1 above, this call records nothing new since it is the same subset content |

![](../images/subsets/1786177430166-799647414.png)

*Every point in the recursion, not just the leaves, represents one valid, complete subset*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(vector<int>& nums, int index, vector<int>& current, vector<vector<int>>& result) {
    result.push_back(current);          // every point in the recursion is a valid subset
    for (int i = index; i < (int)nums.size(); i++) {
        current.push_back(nums[i]);
        backtrack(nums, i + 1, current, result);
        current.pop_back();
    }
}

vector<vector<int>> subsets(vector<int>& nums) {
    vector<vector<int>> result;
    vector<int> current;
    backtrack(nums, 0, current, result);
    return result;
}
```

**java**

```java
import java.util.*;

public class Main {
    void backtrack(int[] nums, int index, List<Integer> current, List<List<Integer>> result) {
        result.add(new ArrayList<>(current));   // every point in the recursion is a valid subset
        for (int i = index; i < nums.length; i++) {
            current.add(nums[i]);
            backtrack(nums, i + 1, current, result);
            current.remove(current.size() - 1);
        }
    }

    List<List<Integer>> subsets(int[] nums) {
        List<List<Integer>> result = new ArrayList<>();
        backtrack(nums, 0, new ArrayList<>(), result);
        return result;
    }
}
```

**python**

```python
def backtrack(nums, index, current, result):
    result.append(current[:])          # every point in the recursion is a valid subset
    for i in range(index, len(nums)):
        current.append(nums[i])
        backtrack(nums, i + 1, current, result)
        current.pop()


def subsets(nums):
    result = []
    backtrack(nums, 0, [], result)
    return result
```

### Why This Works

Recording the current subset the instant a recursive call begins, before any further decisions are made, guarantees that every distinct combination of choices produces exactly one recorded subset, since each recursive call corresponds to a unique path of inclusion decisions made so far. Starting the inner loop from the current index onward, rather than from the beginning, ensures every subset is only generated once, in a consistent increasing order, avoiding duplicate subsets with the same elements in a different order.

> **Note**
> 
> **Time:** O of n times 2 to the power n, matching the exponential size of the output itself.  
> **Space:** O(n), for the recursion depth and the current subset, not counting the space needed for the full output.

---

## 10. Complexity Comparison

![](../images/subsets/1786177431132-955579180.png)

*Both standard approaches are already efficient, since the total output itself has exponential size*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Bitmask over binary counting | O of n times 2 to the power n | O of n times 2 to the power n | Simple, iterative, and equally efficient. |
| Backtracking, recording at every call | O of n times 2 to the power n | O(n) excluding output | This is the more commonly expected solution, natural to extend. |

---

## 11. Key Takeaways

This problem is the foundational template for backtracking based subset generation, extended in many other problems that add constraints like sums, duplicates, or specific sizes.

### Common Mistakes

- Only recording subsets at the very end of the recursion, missing that every intermediate call already represents a valid, complete subset.
- Starting the inner loop from 0 instead of the current index, which would generate the same subset multiple times in different orders.
- Forgetting to remove the last added element after recursing, which would corrupt the current subset for later sibling branches.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty input array | The answer contains exactly one subset, the empty set. |
| Single element array | The answer contains exactly two subsets, empty and the single element. |
| Larger arrays | The total number of subsets grows exponentially, exactly 2 to the power n. |

### Interview Tips

Point out clearly that the total answer size is inherently exponential, so no solution can beat exponential time here, the real discussion is about clean generation style rather than asymptotic improvement.

> **Note**
> 
> If the interviewer asks **"how would you generate only subsets of a specific size"**, think: add a length check before recording a subset, or stop recursing further once the current subset reaches the desired size, adapting the same backtracking structure with an extra condition.

### Interview Follow-up Questions

- How would you generate subsets if the input array could contain duplicate values?
- How would you generate only subsets of a specific fixed size?
- Can you generate subsets iteratively, building up the result list by doubling it at each step?

### Pattern Connections

- Subsets II, the duplicate handling variant of this exact same backtracking structure.
- Combination Sum and Permutations, which reuse this same core include or exclude backtracking idea with additional constraints.

> **Note**
> 
> Both approaches: O of n times 2 to the power n time, matching the exponential output size.

---

## 12. Final Summary

- **Pattern:** backtracking, recording the current subset at every point in the recursion, not only at the leaves.
- **Core Idea:** every combination of including or excluding each number corresponds to exactly one subset, captured the moment that specific recursive call begins.
- **Time:** O of n times 2 to the power n for both the bitmask and backtracking approaches, matching the exponential output size.
- **Space:** O of n times 2 to the power n including output for both, O(n) extra space for backtracking excluding output.
- **Most Important Observation:** the output size is inherently exponential, so this problem is a lesson in clean generation, not further optimization.
- **Interview Difficulty:** easy to medium, a foundational backtracking template reused throughout many other problems.
- **One line memory trick:** record a subset the moment you enter a recursive call, then try including and excluding each remaining number.

---

# Practice in the code editor

## Problem

Given an integer array nums of unique elements, return all possible subsets (the power set).

The solution set must not contain duplicate subsets. A set of n distinct elements has exactly 2^n subsets, including the empty subset and nums itself.

On LeetCode the subsets may be returned in any order. On this site the order is fixed so the output can be checked exactly. Go through every bitmask from 0 to 2^n - 1 in increasing order. For a mask, bit i (the bit with value 2^i) decides whether nums[i] is included. Print the chosen elements in their original order from nums. Mask 0 is the empty subset, and it is printed as the literal text (empty) instead of a blank line.

Input format: The first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print 2^n lines, one subset per line in bitmask order. Each line holds the elements of the subset separated by single spaces, or the text (empty) for the empty subset.

## Examples

**Example 1**

```
Input:  nums = [1,2,3]
Output: (empty)
1
2
1 2
3
1 3
2 3
1 2 3
```

Mask 0 is the empty subset, mask 1 picks 1, mask 2 picks 2, mask 3 picks 1 and 2, mask 4 picks 3, mask 5 picks 1 and 3, mask 6 picks 2 and 3, and mask 7 picks all three. In LeetCode notation this is [[],[1],[2],[1,2],[3],[1,3],[2,3],[1,2,3]].
**Example 2**

```
Input:  nums = [0]
Output: (empty)
0
```

With one element there are two subsets: the empty subset (mask 0) and [0] (mask 1).

## Constraints

- `1 <= nums.length <= 10`
- `-10 <= nums[i] <= 10`
- `All the numbers of nums are unique`

## Hints

<details><summary>Hint 1</summary>

Every element is either included in a given subset or it isn't, a binary choice repeated independently for each of the n elements.

</details>

<details><summary>Hint 2</summary>

This means there are exactly 2^n possible subsets, which lines up neatly with the 2^n possible values of an n-bit number: use each bit position to represent whether the corresponding element is included.

</details>

<details><summary>Hint 3</summary>

Loop a mask from 0 to 2^n - 1, and for each mask, check every bit position; if that bit is set, include the corresponding element in the current subset.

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
    // Print every subset of nums, one per line, iterating bitmasks from 0 to
    // 2^n - 1 (bit i of the mask means nums[i] is included). Print the
    // literal text "(empty)" for the empty subset instead of a blank line.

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
        // Print every subset of nums, one per line, iterating bitmasks from 0 to
        // 2^n - 1 (bit i of the mask means nums[i] is included). Print the
        // literal text "(empty)" for the empty subset instead of a blank line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print every subset of nums, one per line, iterating bitmasks from 0 to
    # 2^n - 1 (bit i of the mask means nums[i] is included). Print the
    # literal text "(empty)" for the empty subset instead of a blank line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print every subset of nums, one per line, iterating bitmasks from 0 to
// 2^n - 1 (bit i of the mask means nums[i] is included). Print the
// literal text "(empty)" for the empty subset instead of a blank line.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 3
```

Expected output:

```
(empty)
1
2
1 2
3
1 3
2 3
1 2 3
```
**Test 2**

Input:

```
1
0
```

Expected output:

```
(empty)
0
```

