# Permutations

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: backtracking, array, recursion · Category: Recursion And Backtracking

> Brute force to optimized: swap-based in-place permutation generation versus explicit used-array backtracking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/permutations  
Code editor: https://algorithmxlr8.io/solve-dsa/permutations

## 1. Problem Statement

**Problem Summary:** Given an array nums of distinct integers, return all possible permutations (orderings) of the array, in any order.

![](../images/permutations/1785415747709-469555493.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an array of distinct integers |
| Output | Every possible ordering of nums, as a list of arrays |
| Goal | Generate all n-factorial permutations without duplicates |
| Constraints | 1 <= nums.length <= 6, all integers distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Every possible ordering of a set of distinct elements" | Backtracking with a "used" tracker, building one permutation at a time |
| Small n (up to 6), n-factorial results expected | Direct recursive generation, no need for anything beyond straightforward backtracking |

---

## 3. Understand the Problem

A permutation uses every element of nums exactly once, in some order. The task is to generate every such ordering. Since all elements are distinct, there is no risk of generating identical permutations through different choice paths.

> **Analogy: Arranging People for a Photo**
> 
> Picture arranging a small group of people in a single-file line for a photo. Every distinct order they could stand in is a valid arrangement, and this problem asks for a list of every possible line-up.

![](../images/permutations/1785415749463-999167038.png)

*Each recursive level picks the next unused element, building up a full permutation*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3]

Result: [1,2,3] [1,3,2] [2,1,3] [2,3,1] [3,1,2] [3,2,1], all 6 orderings of the 3 elements (3-factorial = 6).

---

## 5. How Should We Think?

Before considering anything else, notice that generating permutations is a textbook backtracking task: build a partial ordering by repeatedly picking an unused element, and once every element has been placed, record the completed ordering.

> 💡 **Building the Intuition**
> 
> Observation 1: A permutation places every element exactly once, so the recursive state needs to track WHICH elements have already been used.  
>   
> Observation 2: At each recursive step, try every currently unused element as the next one to place, mark it used, recurse, then unmark it (undo) before trying the next option, this is the essential "backtrack" step.  
>   
> Observation 3: The base case is when the current partial ordering reaches the full length of nums, at which point it is a complete permutation and should be recorded.  
>   
> Observation 4: Because all elements are distinct, there is no need for extra duplicate-avoidance logic here (that concern arises only in Permutations II, with duplicate values).

This leads to backtracking with a boolean "used" array: at each step, try every unused index, mark it used, append its value, recurse, then undo (unmark and remove) before trying the next unused index.

---

## 6. Brute Force Solution

A conceptual brute force would generate all length-n sequences from the elements and filter for those using each element exactly once, but this is wasteful; a cleaner "brute-force-flavored" approach swaps elements in place to generate permutations without a separate used-tracker.

### Step by step algorithm

- Fix the first position; for each choice of element to place there (via swapping), recursively permute the remaining suffix.
- When the fixed prefix covers the whole array, record it as a completed permutation.
- Swap back after recursing, to restore the array for the next iteration at this level.

**python**

```python
def permute_swap(nums):
    result = []
    n = len(nums)

    def backtrack(start):
        if start == n:
            result.append(nums[:])                     # completed permutation
            return
        for i in range(start, n):
            nums[start], nums[i] = nums[i], nums[start]  # swap into place
            backtrack(start + 1)
            nums[start], nums[i] = nums[i], nums[start]  # swap back

    backtrack(0)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> permuteSwap(int[] nums) {
        List<List<Integer>> result = new ArrayList<>();
        backtrack(nums, 0, result);
        return result;
    }
    static void backtrack(int[] nums, int start, List<List<Integer>> result) {
        if (start == nums.length) {
            List<Integer> perm = new ArrayList<>();
            for (int x : nums) perm.add(x);
            result.add(perm);                              // completed permutation
            return;
        }
        for (int i = start; i < nums.length; i++) {
            swap(nums, start, i);                           // swap into place
            backtrack(nums, start + 1, result);
            swap(nums, start, i);                           // swap back
        }
    }
    static void swap(int[] a, int i, int j) { int t = a[i]; a[i] = a[j]; a[j] = t; }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(vector<int>& nums, int start, vector<vector<int>>& result) {
    if (start == (int)nums.size()) {
        result.push_back(nums);                             // completed permutation
        return;
    }
    for (int i = start; i < (int)nums.size(); i++) {
        swap(nums[start], nums[i]);                          // swap into place
        backtrack(nums, start + 1, result);
        swap(nums[start], nums[i]);                          // swap back
    }
}

vector<vector<int>> permuteSwap(vector<int>& nums) {
    vector<vector<int>> result;
    backtrack(nums, 0, result);
    return result;
}
```

### Why the code is written this way

- Swapping elements in place avoids needing an explicit used-tracker, but mutates the input array during recursion (restored via the swap-back step).
- This produces the same set of n-factorial permutations, just via a different bookkeeping mechanism.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n! times n), n-factorial permutations, each costing O(n) to copy.  
> **Space:** O(n) recursion depth (excluding output).

**Limitation:** this in-place-swap approach is already efficient and commonly used; the alternative "used array" backtracking approach below is presented as the more explicit, commonly taught version, equally efficient but arguably clearer to reason about.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Both the swap-based and the used-array-based backtracking approaches achieve the same O(n! times n) time complexity, since generating all n-factorial permutations of n distinct elements is inherently this expensive, there is no way to do less work while still producing every permutation.  
>   
> The "optimization" here is really about clarity and correctness: using an explicit boolean used array makes the "which elements are still available" state easy to reason about and easy to extend (for example, to handle duplicates in Permutations II by additionally checking value equality against previously tried siblings).  
>   
> The core technique remains: build a partial permutation, choose from remaining unused elements, recurse, then undo the choice before trying the next one.

Maintain a used boolean array. At each recursive call, try every index not yet used, mark it used, append its value to the current path, recurse, then remove it and mark it unused again before the next iteration.

---

## 9. Optimized Solution

### Dry run for nums = [1, 2, 3] (partial trace)

| Path so far | Next choices tried |
|---|---|
| [] | try 1, try 2, try 3 |
| [1] | try 2, try 3 (1 is used) |
| [1,2] | try 3 (only option left) -> [1,2,3] recorded |
| [1,3] | try 2 (only option left) -> [1,3,2] recorded |

![](../images/permutations/1785415752350-144974198.png)

*A used array tracks which elements remain available at each recursive level*

**python**

```python
def permute(nums):
    result = []
    used = [False] * len(nums)
    path = []

    def backtrack():
        if len(path) == len(nums):
            result.append(path[:])                    # completed permutation
            return
        for i in range(len(nums)):
            if used[i]:
                continue
            used[i] = True
            path.append(nums[i])
            backtrack()
            path.pop()                                  # undo
            used[i] = False                             # undo

    backtrack()
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> permute(int[] nums) {
        List<List<Integer>> result = new ArrayList<>();
        boolean[] used = new boolean[nums.length];
        backtrack(nums, used, new ArrayList<>(), result);
        return result;
    }
    static void backtrack(int[] nums, boolean[] used, List<Integer> path, List<List<Integer>> result) {
        if (path.size() == nums.length) {
            result.add(new ArrayList<>(path));            // completed permutation
            return;
        }
        for (int i = 0; i < nums.length; i++) {
            if (used[i]) continue;
            used[i] = true;
            path.add(nums[i]);
            backtrack(nums, used, path, result);
            path.remove(path.size() - 1);                  // undo
            used[i] = false;                                // undo
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(vector<int>& nums, vector<bool>& used, vector<int>& path, vector<vector<int>>& result) {
    if (path.size() == nums.size()) {
        result.push_back(path);                             // completed permutation
        return;
    }
    for (int i = 0; i < (int)nums.size(); i++) {
        if (used[i]) continue;
        used[i] = true;
        path.push_back(nums[i]);
        backtrack(nums, used, path, result);
        path.pop_back();                                     // undo
        used[i] = false;                                     // undo
    }
}

vector<vector<int>> permute(vector<int>& nums) {
    vector<vector<int>> result;
    vector<bool> used(nums.size(), false);
    vector<int> path;
    backtrack(nums, used, path, result);
    return result;
}
```

### Why This Works

At every recursive level, the used array correctly reflects exactly which elements are still available to place next. Trying each unused element in turn, recursing, and then undoing the choice (removing from the path and marking unused again) ensures every ordering is explored exactly once, and no permutation is missed or duplicated, since elements are distinct.

> **Time and Space Complexity**
> 
> **Time:** O(n! times n), matching the inherent size of the output.  
> **Space:** O(n) for the used array and path, excluding the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Swap-based backtracking | O(n! times n) | O(n) recursion depth | Correct and efficient; mutates the input array during recursion. |
| Used-array backtracking | O(n! times n) | O(n) recursion depth | The commonly taught, clearest version; easy to extend to handle duplicates. |

---

## 11. Key Takeaways

Permutations is a foundational backtracking problem, generating every possible ordering of a set of distinct elements using a straightforward "choose, recurse, undo" template with a used-tracker.

### Common Mistakes

- Forgetting to make a copy of the current path when adding it to the result, leading to all recorded permutations referencing the same, later-mutated array.
- Forgetting to undo (unmark used, remove from path) after recursing, corrupting subsequent branches.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| nums has a single element | Returns a single permutation, that one element. |
| nums is already in a particular order | All n-factorial orderings are still generated, regardless of the input order. |

### Interview Tips

Explicitly stating "backtracking with a used-tracker, since every element must appear exactly once per permutation" up front demonstrates clear pattern recognition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"generate every ordering of a set"**, think: backtracking with a used array, base case at full length.

### Interview Follow-up Questions

- How would you modify this to handle duplicate values without producing duplicate permutations (Permutations II)?
- How would you generate the k-th permutation directly without generating all of them?

### Pattern Connections

- Permutations II, adding duplicate-avoidance logic to this same template.
- Subsets, Combination Sum, and other classic backtracking problems sharing the "choose, recurse, undo" structure.

> **Complexity Summary**
> 
> Both the swap-based and used-array-based approaches run in O(n! times n) time and O(n) extra space (excluding output), since generating every permutation of n distinct elements is inherently this expensive.

---

## 12. Final Summary

- **Pattern:** backtracking with a used-tracker, one unused element chosen per recursive step.
- **Core Idea:** build a partial permutation by picking unused elements; once its length equals n, record it; then undo the last choice and try the next.
- **Time:** O(n! times n) for both the swap-based and used-array-based approaches.
- **Space:** O(n) recursion depth and auxiliary state, excluding the output.
- **Most Important Observation:** "every ordering of distinct elements" is the defining signal for backtracking with a used-tracker.
- **Interview Difficulty:** a foundational, frequently asked backtracking problem.
- **One line memory trick:** pick an unused element, recurse, then put it back and try the next.

---

# Practice in the code editor

## Problem

Given an array nums of distinct integers, return all the possible permutations.

A permutation is an ordering of all the elements of nums, each used exactly once. An array of n distinct integers has exactly n! permutations.

Order of the answer: on LeetCode the permutations may be returned in any order, but this judge expects one fixed order, the one produced by standard backtracking. Build the permutation position by position; at each position try the unused elements in the order they appear in nums, and finish all permutations that start with one choice before trying the next. Equivalently, the permutations are sorted by the indices (in nums) of the elements they use, from the first position to the last. When nums is in ascending order this is plain lexicographic order.

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated distinct integers, the elements of nums.

Output format: Print each permutation on its own line, its values separated by single spaces, in the order described above.

## Examples

**Example 1**

```
Input:  nums = [1,2,3]
Output: [[1,2,3],[1,3,2],[2,1,3],[2,3,1],[3,1,2],[3,2,1]]
```

All 3! = 6 orderings are listed. Those starting with 1 come first (1 2 3, then 1 3 2), then those starting with 2, then those starting with 3.
**Example 2**

```
Input:  nums = [0,1]
Output: [[0,1],[1,0]]
```

Two elements have 2 orderings; the one starting with nums[0] = 0 comes first.

## Constraints

- `1 <= nums.length <= 6`
- `-10 <= nums[i] <= 10`
- `All the integers of nums are unique`

## Hints

<details><summary>Hint 1</summary>

Maintain a boolean used array tracking which elements are already placed.

</details>

<details><summary>Hint 2</summary>

At each step, try every unused element, recurse, then undo (unmark and remove).

</details>

<details><summary>Hint 3</summary>

Base case: the current path length equals nums.length.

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
    // Print each permutation on its own line, space-separated.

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
        // Print each permutation on its own line, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print each permutation on its own line, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print each permutation on its own line, space-separated.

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
1 2 3
1 3 2
2 1 3
2 3 1
3 1 2
3 2 1
```

