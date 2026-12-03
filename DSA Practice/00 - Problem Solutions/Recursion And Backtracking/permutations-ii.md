# Permutations II

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: backtracking, arrays · Category: Recursion And Backtracking

> Generating every permutation and filtering with a set, versus skipping duplicate choices directly during backtracking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/permutations-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/permutations-ii

## 1. Problem Statement

**Problem Summary:** Given an array of integers nums that may contain duplicate values, return all possible unique permutations of it, in any order.

![](../images/permutations-ii/1786174417201-440626602.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums, an array of integers, which may contain repeated values. |
| Output | A list of arrays, each one a unique permutation of nums, with no duplicate permutations included. |
| Constraint | Every permutation returned must use every value from nums exactly once, in some order. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Backtracking with duplicate skipping, sorting the array first so identical values sit together and can be safely skipped at each decision point. |
| Difficulty | Intermediate |
| Tags | Backtracking, Arrays |
| Interview Focus | Knowing exactly how and where to skip a duplicate value during the search, so it removes duplicate results without accidentally removing valid ones. |

---

## 3. Understand the Problem

Generating every permutation of an array with all distinct values is a well known backtracking exercise. The extra difficulty here is that duplicate values in the input can otherwise produce the exact same permutation more than once.

> **Imagine arranging people for a photo where two of them happen to be identical twins wearing the same outfit. Swapping their positions in the lineup produces a photo that looks exactly the same as before, so that swap should not be counted as a new arrangement.**
> 
> Analogy: Distinguishing Identical Twins When Arranging A Photo

![](../images/permutations-ii/1786174417936-541779854.png)

*The two identical values can create duplicate permutations if not handled carefully*

---

## 4. Understand with Examples

### Example: nums equal to 1, 1, 2

| Step | Result |
|---|---|
| All arrangements as if the two 1s were distinct | 1a 1b 2, 1b 1a 2, 1a 2 1b, 1b 2 1a, 2 1a 1b, 2 1b 1a |
| After removing duplicates since both 1s are identical | 1, 1, 2 then 1, 2, 1 then 2, 1, 1 |
| Answer | 3 unique permutations |

### Example: nums equal to 1, 2, 3

| Step | Result |
|---|---|
| All values distinct, no duplicates possible | all 6 permutations are unique |

### Edge case: nums with all identical values, such as 2, 2, 2

Every arrangement looks exactly the same, so there is only a single unique permutation, the array itself.

---

## 5. How Should We Think?

Generating every arrangement and filtering duplicates afterward works, but it wastes effort building permutations that will just be thrown away. Preventing duplicates from ever being built is more efficient.

> 💡 **How Should We Think?**
> 
> Observation 1: Sorting the array first places every group of identical values next to each other, which makes it possible to detect duplicates easily during the search.  
>   
> Observation 2: At any single decision point in the backtracking search, choosing between two identical, unused values always leads to the exact same set of permutations from that point onward.  
>   
> Observation 3: So at each decision point, only the first occurrence of a repeated value should be tried, any later identical value that has not been used yet should be skipped at this same decision point.  
>   
> Observation 4: This skip only applies to identical values that are still unused and sitting right next to each other in the sorted order, it does not prevent that value from being used again later, at other decision points in the recursion.

![](../images/permutations-ii/1786174418552-306661452.png)

*Sort first, then skip repeated values at the same decision point during backtracking*

Skipping duplicate choices the moment they would repeat previous work is what removes the need to filter results after the fact.

---

## 6. Brute Force Solution

Generate every permutation of nums exactly as if all its values were distinct, then use a set to remove any duplicate permutations that were produced along the way.

### Step by step algorithm

- Use standard backtracking to generate every permutation, treating each position in the array as distinct even if its value repeats.
- Add every generated permutation to a set, which automatically discards exact duplicates.
- Convert the set back into the final list of results.

![](../images/permutations-ii/1786174419234-752734425.png)

*Brute force, generate everything first, then remove duplicates afterward*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(vector<int>& nums, vector<bool>& used, vector<int>& current,
               set<vector<int>>& results) {
    if (current.size() == nums.size()) {
        results.insert(current);          // set automatically discards exact duplicates
        return;
    }
    for (int i = 0; i < (int)nums.size(); i++) {
        if (used[i]) continue;
        used[i] = true;
        current.push_back(nums[i]);
        backtrack(nums, used, current, results);
        current.pop_back();
        used[i] = false;
    }
}

vector<vector<int>> permuteUnique(vector<int>& nums) {
    set<vector<int>> results;
    vector<bool> used(nums.size(), false);
    vector<int> current;
    backtrack(nums, used, current, results);
    return vector<vector<int>>(results.begin(), results.end());
}
```

**java**

```java
import java.util.*;

public class Main {
    void backtrack(int[] nums, boolean[] used, List<Integer> current, Set<List<Integer>> results) {
        if (current.size() == nums.length) {
            results.add(new ArrayList<>(current));    // set automatically discards exact duplicates
            return;
        }
        for (int i = 0; i < nums.length; i++) {
            if (used[i]) continue;
            used[i] = true;
            current.add(nums[i]);
            backtrack(nums, used, current, results);
            current.remove(current.size() - 1);
            used[i] = false;
        }
    }

    List<List<Integer>> permuteUnique(int[] nums) {
        Set<List<Integer>> results = new LinkedHashSet<>();
        backtrack(nums, new boolean[nums.length], new ArrayList<>(), results);
        return new ArrayList<>(results);
    }
}
```

**python**

```python
def permute_unique(nums):
    results = set()
    used = [False] * len(nums)
    current = []

    def backtrack():
        if len(current) == len(nums):
            results.add(tuple(current))     # set automatically discards exact duplicates
            return
        for i in range(len(nums)):
            if used[i]:
                continue
            used[i] = True
            current.append(nums[i])
            backtrack()
            current.pop()
            used[i] = False

    backtrack()
    return [list(perm) for perm in results]
```

### Why the code is written this way

- The backtracking itself is completely standard, treating every array position as distinct regardless of its actual value.
- Using a set at the very end is a simple, reliable way to guarantee no duplicate permutation appears twice in the final answer.

---

## 7. Analyze the Brute Force

This always finds every unique permutation, since the set at the end removes any exact duplicates that were generated.

> **Note**
> 
> **Time:** O of n factorial times n, generating every possible arrangement, including duplicates, and comparing them.  
> **Space:** O of n factorial, for the set holding every distinct permutation before duplicates are known.

**Limitation:** a large amount of work is spent generating permutations that turn out to be duplicates and get thrown away, which becomes especially wasteful when the input has many repeated values.

---

## 8. Optimize the Solution

> 💡 **Why Skipping Duplicates During The Search Is Better**
> 
> Why generating duplicates first is wasteful: whenever two identical, unused values are both available at the same decision point, choosing either one leads to the exact same set of permutations from that point onward, so trying both is pure repeated work.  
>   
> What changes: sort the array first, so identical values become neighbours, then during backtracking, at each decision point, skip any value that is the same as the previous one, unless that previous one has already been used earlier in the current permutation being built.

Sort nums first. During backtracking, at each position, loop through the available values, and skip a value if it is equal to the previous value in the sorted array and that previous value has not been used in the current path. This ensures that among several identical, currently unused values, only the first one in sorted order is ever tried at this decision point.

---

## 9. Optimized Solution

The skip condition only blocks a duplicate value from being reused at the exact same decision point, it never blocks a value from being used again later, deeper in the search.

### Dry run for nums equal to 1, 1, 2 after sorting

| Position | Choice Considered | Outcome |
|---|---|---|
| First position | first 1 | tried, continues building |
| First position | second 1, identical and unused, previous 1 also unused | skipped, would repeat the first choice |
| First position | 2 | tried, continues building |

![](../images/permutations-ii/1786174419899-545377138.png)

*At the same decision point, only the first of several identical values is tried*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(vector<int>& nums, vector<bool>& used, vector<int>& current,
               vector<vector<int>>& results) {
    if (current.size() == nums.size()) {
        results.push_back(current);
        return;
    }
    for (int i = 0; i < (int)nums.size(); i++) {
        if (used[i]) continue;
        if (i > 0 && nums[i] == nums[i - 1] && !used[i - 1]) continue;   // skip a repeated, still unused sibling
        used[i] = true;
        current.push_back(nums[i]);
        backtrack(nums, used, current, results);
        current.pop_back();
        used[i] = false;
    }
}

vector<vector<int>> permuteUnique(vector<int>& nums) {
    sort(nums.begin(), nums.end());          // group identical values together first
    vector<vector<int>> results;
    vector<bool> used(nums.size(), false);
    vector<int> current;
    backtrack(nums, used, current, results);
    return results;
}
```

**java**

```java
import java.util.*;

public class Main {
    void backtrack(int[] nums, boolean[] used, List<Integer> current, List<List<Integer>> results) {
        if (current.size() == nums.length) {
            results.add(new ArrayList<>(current));
            return;
        }
        for (int i = 0; i < nums.length; i++) {
            if (used[i]) continue;
            if (i > 0 && nums[i] == nums[i - 1] && !used[i - 1]) continue;   // skip a repeated, still unused sibling
            used[i] = true;
            current.add(nums[i]);
            backtrack(nums, used, current, results);
            current.remove(current.size() - 1);
            used[i] = false;
        }
    }

    List<List<Integer>> permuteUnique(int[] nums) {
        Arrays.sort(nums);                        // group identical values together first
        List<List<Integer>> results = new ArrayList<>();
        backtrack(nums, new boolean[nums.length], new ArrayList<>(), results);
        return results;
    }
}
```

**python**

```python
def permute_unique(nums):
    nums.sort()                        # group identical values together first
    results = []
    used = [False] * len(nums)
    current = []

    def backtrack():
        if len(current) == len(nums):
            results.append(current[:])
            return
        for i in range(len(nums)):
            if used[i]:
                continue
            if i > 0 and nums[i] == nums[i - 1] and not used[i - 1]:
                continue               # skip a repeated, still unused sibling
            used[i] = True
            current.append(nums[i])
            backtrack()
            current.pop()
            used[i] = False

    backtrack()
    return results
```

### Why This Works

Sorting first guarantees that identical values always sit next to each other. The condition checking that the previous identical value is unused specifically targets the situation where two identical values are both being considered fresh at the very same decision point, which is exactly when trying both would produce the same permutation twice. Once one of them has actually been placed earlier in the path, its identical sibling is free to be used normally later on.

> **Note**
> 
> **Time:** O of n factorial times n in the worst case, though in practice noticeably faster than the brute force whenever duplicates are present, since duplicate branches are never explored at all.  
> **Space:** O of n, for the recursion depth and the used array, not counting the space needed for the output itself.

---

## 10. Complexity Comparison

![](../images/permutations-ii/1786174420685-311869981.png)

*Skipping duplicate choices early avoids ever generating the duplicate permutations at all*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate all, filter with a set | O of n factorial times n | O of n factorial | Correct but wastes effort building permutations that get discarded. |
| Skip duplicates during backtracking | O of n factorial times n worst case, faster in practice | O of n | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is the standard template for handling duplicate values inside a backtracking search, a technique that reappears in several other subset and combination problems.

### Common Mistakes

- Forgetting to sort the array first, which is what makes identical values sit next to each other and makes the skip condition work correctly.
- Getting the skip condition backward, checking that the previous identical value is used instead of unused, which would remove valid permutations instead of just duplicates.
- Confusing this duplicate skipping rule with the very similar but not identical rule used in Combination Sum II or Subsets II.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All values identical | Exactly one unique permutation exists, the array itself. |
| All values distinct | Every one of the n factorial arrangements is unique, none are skipped. |
| Single element array | Exactly one permutation exists, that single value. |

### Interview Tips

Explain the skip condition carefully with a small worked example, since it is a subtle detail that is easy to state incorrectly. Mentioning that sorting first is what enables the whole trick shows a clear understanding of why the approach works.

> **Note**
> 
> If the interviewer asks **"why check that the previous identical value is unused, not used"**, think: if the previous identical value is already used, it means this value is being placed later in the same permutation, which is a valid and different arrangement, not a duplicate.

### Interview Follow-up Questions

- How would you generate only the k th permutation directly, without generating all of them?
- How does this duplicate skipping technique change for Combination Sum II or Subsets II?
- Can you generate permutations iteratively instead of recursively?

### Pattern Connections

- Permutations, the simpler version of this same problem without any duplicate values to worry about.
- Subsets II and Combination Sum II, which reuse the exact same sort first, then skip identical siblings technique in a subset or combination context instead of a permutation context.

> **Note**
> 
> Brute force: O of n factorial times n time, O of n factorial space. Optimized: same worst case time, much less wasted work in practice, O of n extra space.

---

## 12. Final Summary

- **Pattern:** backtracking with duplicate skipping, sorting first so identical values can be compared as neighbours.
- **Core Idea:** at each decision point, only the first unused occurrence of a repeated value should be tried, since identical unused values always lead to the same result.
- **Time:** O of n factorial times n worst case for both, though the optimized version avoids building permutations that would just be discarded.
- **Space:** O of n factorial for the brute force set based approach, O of n for the optimized backtracking approach, not counting output space.
- **Most Important Observation:** the skip only blocks a duplicate value from being freshly chosen at the same decision point, it never blocks that value from appearing later in the permutation.
- **Interview Difficulty:** medium, the exact skip condition is the detail most likely to be gotten slightly wrong on a first attempt.
- **One line memory trick:** sort first, then skip a repeated value if its identical twin right before it is still unused.

---

# Practice in the code editor

## Problem

Given a collection of numbers, nums, that might contain duplicates, return all possible unique permutations.

A permutation is an ordering of all the elements of nums, each element used exactly once. Equal values cannot be told apart, so two orderings that give the same sequence of values are the same permutation and must appear only once in the answer.

Order of the answer: on LeetCode the permutations may be returned in any order, but this judge expects them in lexicographic order, comparing the sequences value by value as integers from the first position to the last.

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated integers, the elements of nums.

Output format: Print each unique permutation on its own line, its values separated by single spaces, in lexicographic order.

## Examples

**Example 1**

```
Input:  nums = [1,1,2]
Output: [[1,1,2],[1,2,1],[2,1,1]]
```

The two 1's are identical, so of the 3! = 6 orderings only 3 different sequences remain, printed in lexicographic order.
**Example 2**

```
Input:  nums = [1,2,3]
Output: [[1,2,3],[1,3,2],[2,1,3],[2,3,1],[3,1,2],[3,2,1]]
```

All values are distinct, so all 3! = 6 orderings are unique.
**Example 3**

```
Input:  nums = [2,2,1,1]
Output: [[1,1,2,2],[1,2,1,2],[1,2,2,1],[2,1,1,2],[2,1,2,1],[2,2,1,1]]
```

There are 4! / (2! * 2!) = 6 distinct sequences. They are printed in lexicographic order even though the input is not sorted.

## Constraints

- `1 <= nums.length <= 8`
- `-10 <= nums[i] <= 10`

## Hints

<details><summary>Hint 1</summary>

Sort the numbers so duplicates sit together.

</details>

<details><summary>Hint 2</summary>

Backtrack with a used[] array.

</details>

<details><summary>Hint 3</summary>

Skip a number if it equals the previous one and the previous one is not used in this branch.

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
3
1 1 2
```

Expected output:

```
1 1 2
1 2 1
2 1 1
```

