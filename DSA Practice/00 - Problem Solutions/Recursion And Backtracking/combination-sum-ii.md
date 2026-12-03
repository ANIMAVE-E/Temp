# Combination Sum II

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: backtracking, arrays · Category: Recursion And Backtracking

> Checking every subset with a filtering set versus a sorted backtracking search with duplicate skipping and early stopping.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/combination-sum-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/combination-sum-ii

## 1. Problem Statement

**Problem Summary:** Given a collection of candidate numbers, which may contain duplicates, and a target number, return every unique combination of candidates where the chosen numbers add up to the target. Each number in the array may be used at most once in a single combination.

![](../images/combination-sum-ii/1786174421851-857747093.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | candidates, an array of positive integers that may contain duplicates, and target, a positive integer. |
| Output | A list of unique combinations, each one a set of numbers from candidates that sums exactly to target. |
| Constraint | Each individual number in candidates can be used at most once per combination, even though the same value might appear more than once in the array. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Backtracking with duplicate skipping and early pruning, sorting the array first to both detect duplicates and stop early once the remaining target cannot be reached. |
| Difficulty | Intermediate |
| Tags | Backtracking, Arrays |
| Interview Focus | Combining two ideas together, skipping a repeated value at the same decision depth, and always moving forward through the array so no number is reused within one combination. |

---

## 3. Understand the Problem

This is very similar to the classic Combination Sum problem, with two extra rules, duplicate values in the input must not create duplicate combinations in the output, and each individual number can only be used once, not repeated within a combination.

> **Imagine a purse containing several coins, where a few of them have exactly the same value. Picking either of two identical coins to make change results in the exact same combination of coin values, so it should only be counted once, even though physically there were two different coins available to choose from.**
> 
> Analogy: Picking Coins From A Purse With Some Identical Coins

![](../images/combination-sum-ii/1786174422602-446318495.png)

*Two identical values can lead to the same combination being found twice*

---

## 4. Understand with Examples

### Example: candidates equal to 10, 1, 2, 7, 6, 1, 5, target equal to 8

| Step | Result |
|---|---|
| Valid combinations found | 1, 7 then 1, 2, 5 then 2, 6 then 1, 1, 6 |
| Answer | these 4 unique combinations |

### Example: candidates equal to 2, 5, 2, 1, 2, target equal to 5

| Step | Result |
|---|---|
| Valid combinations found | 1, 2, 2 then 5 |
| Answer | these 2 unique combinations |

### Edge case: no combination sums exactly to the target

If no subset of candidates can add up to exactly target, the answer is simply an empty list.

---

## 5. How Should We Think?

The search itself is a standard subset style backtracking search, always moving forward through a sorted array. The two extra rules, no reuse of the same array position and no duplicate combinations, both have simple, well known fixes.

> 💡 **How Should We Think?**
> 
> Observation 1: Sorting the array first groups identical values together, which is what makes it possible to detect and skip duplicate choices easily.  
>   
> Observation 2: Always moving the search forward to a later index, never back to an earlier one, guarantees that each array position is used at most once within a single combination, satisfying the no reuse rule automatically.  
>   
> Observation 3: At any single decision point, choosing between two identical, not yet used candidates leads to the exact same combinations from that point onward, so only the first such candidate at that depth should be tried, exactly the same duplicate skipping idea used in Permutations II.  
>   
> Observation 4: Since all candidates are positive, once the running sum exceeds target, or once a sorted candidate value alone already exceeds the remaining target needed, that entire branch can be abandoned immediately, since it and everything after it in the sorted order can only make the sum larger.

![](../images/combination-sum-ii/1786174423299-684315089.png)

*Sort first, skip repeated values at the same decision point, and always move forward through the array*

Combining forward only movement, duplicate skipping, and early stopping is what turns a plain subset search into an efficient search for this specific problem.

---

## 6. Brute Force Solution

Check every possible subset of candidates directly, keeping the ones that sum exactly to target, and use a set to remove any duplicate combinations.

### Step by step algorithm

- Generate every possible subset of candidates using backtracking, moving forward through the array so each position is used at most once.
- Whenever a subset's sum equals target, add it to a set of results.
- Convert the set back into the final list, which automatically has no duplicate combinations.

![](../images/combination-sum-ii/1786174424002-791512739.png)

*Brute force, check every subset directly and filter duplicates afterward*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(vector<int>& candidates, int start, int target,
               vector<int>& current, set<vector<int>>& results) {
    if (target == 0) {
        results.insert(current);           // set automatically discards exact duplicates
        return;
    }
    for (int i = start; i < (int)candidates.size(); i++) {
        if (candidates[i] > target) continue;
        current.push_back(candidates[i]);
        backtrack(candidates, i + 1, target - candidates[i], current, results);   // move forward, no reuse
        current.pop_back();
    }
}

vector<vector<int>> combinationSum2(vector<int>& candidates, int target) {
    set<vector<int>> results;
    vector<int> current;
    backtrack(candidates, 0, target, current, results);
    return vector<vector<int>>(results.begin(), results.end());
}
```

**java**

```java
import java.util.*;

public class Main {
    void backtrack(int[] candidates, int start, int target, List<Integer> current, Set<List<Integer>> results) {
        if (target == 0) {
            results.add(new ArrayList<>(current));   // set automatically discards exact duplicates
            return;
        }
        for (int i = start; i < candidates.length; i++) {
            if (candidates[i] > target) continue;
            current.add(candidates[i]);
            backtrack(candidates, i + 1, target - candidates[i], current, results);   // move forward, no reuse
            current.remove(current.size() - 1);
        }
    }

    List<List<Integer>> combinationSum2(int[] candidates, int target) {
        Set<List<Integer>> results = new LinkedHashSet<>();
        backtrack(candidates, 0, target, new ArrayList<>(), results);
        return new ArrayList<>(results);
    }
}
```

**python**

```python
def combination_sum2(candidates, target):
    results = set()
    current = []

    def backtrack(start, remaining):
        if remaining == 0:
            results.add(tuple(current))     # set automatically discards exact duplicates
            return
        for i in range(start, len(candidates)):
            if candidates[i] > remaining:
                continue
            current.append(candidates[i])
            backtrack(i + 1, remaining - candidates[i])   # move forward, no reuse
            current.pop()

    backtrack(0, target)
    return [list(combo) for combo in results]
```

### Why the code is written this way

- Moving forward using start and i plus one ensures the same array position is never reused within a single combination.
- Using a set at the end reliably removes any duplicate combinations that were produced along the way, even without sorting the input first.

---

## 7. Analyze the Brute Force

This correctly finds every combination that sums to target, since every possible forward moving subset is checked, and the set removes any duplicates among them.

> **Note**
> 
> **Time:** O of 2 to the power n, exploring every subset in the worst case.  
> **Space:** O of 2 to the power n, for the set holding every distinct valid combination before duplicates are known.

**Limitation:** without sorting first, there is no way to stop early once the remaining target cannot possibly be reached, and a lot of effort is spent building combinations that turn out to be exact duplicates of ones already found.

---

## 8. Optimize the Solution

> 💡 **Why Sorting Enables Both Duplicate Skipping And Early Stopping**
> 
> Why checking every subset blindly is wasteful: without sorting, there is no easy way to detect that two branches will lead to the same combination, and no easy way to know early that a branch has already gone over the target.  
>   
> What changes: sort candidates first. This groups identical values together, so duplicate branches can be skipped directly, and it also means that once a value is too large for the remaining target, every later value in the sorted order is too large as well, allowing the search to stop that branch immediately.

Sort candidates first. During backtracking, at each position, skip a candidate if it is equal to the previous candidate tried at this exact same depth. Also, since the array is sorted, stop trying further candidates at this depth entirely once the current candidate already exceeds the remaining target, since every candidate after it is at least as large.

---

## 9. Optimized Solution

Sorting first turns two separate improvements, duplicate skipping and early stopping, into simple checks that both rely on neighbouring values being comparable.

### Dry run for candidates equal to 1, 1, 2 after sorting, target equal to 3

| Depth | Choice Considered | Outcome |
|---|---|---|
| First position | first 1, remaining target becomes 2 | tried, continues building |
| First position | second 1, identical to previous at this depth | skipped, would repeat the first branch |
| Second position, after first 1 | 2, remaining target becomes 0 | valid combination found, 1 and 2 |

![](../images/combination-sum-ii/1786174425899-592521303.png)

*Only the first occurrence of a repeated value is tried at each depth of the search*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(vector<int>& candidates, int start, int target,
               vector<int>& current, vector<vector<int>>& results) {
    if (target == 0) {
        results.push_back(current);
        return;
    }
    for (int i = start; i < (int)candidates.size(); i++) {
        if (candidates[i] > target) break;                      // sorted, everything after is too large too
        if (i > start && candidates[i] == candidates[i - 1]) continue;   // skip a repeated sibling at this depth
        current.push_back(candidates[i]);
        backtrack(candidates, i + 1, target - candidates[i], current, results);   // move forward, no reuse
        current.pop_back();
    }
}

vector<vector<int>> combinationSum2(vector<int>& candidates, int target) {
    sort(candidates.begin(), candidates.end());     // group identical values, enable early stopping
    vector<vector<int>> results;
    vector<int> current;
    backtrack(candidates, 0, target, current, results);
    return results;
}
```

**java**

```java
import java.util.*;

public class Main {
    void backtrack(int[] candidates, int start, int target, List<Integer> current, List<List<Integer>> results) {
        if (target == 0) {
            results.add(new ArrayList<>(current));
            return;
        }
        for (int i = start; i < candidates.length; i++) {
            if (candidates[i] > target) break;                          // sorted, everything after is too large too
            if (i > start && candidates[i] == candidates[i - 1]) continue;   // skip a repeated sibling at this depth
            current.add(candidates[i]);
            backtrack(candidates, i + 1, target - candidates[i], current, results);   // move forward, no reuse
            current.remove(current.size() - 1);
        }
    }

    List<List<Integer>> combinationSum2(int[] candidates, int target) {
        Arrays.sort(candidates);           // group identical values, enable early stopping
        List<List<Integer>> results = new ArrayList<>();
        backtrack(candidates, 0, target, new ArrayList<>(), results);
        return results;
    }
}
```

**python**

```python
def combination_sum2(candidates, target):
    candidates.sort()               # group identical values, enable early stopping
    results = []
    current = []

    def backtrack(start, remaining):
        if remaining == 0:
            results.append(current[:])
            return
        for i in range(start, len(candidates)):
            if candidates[i] > remaining:
                break                    # sorted, everything after is too large too
            if i > start and candidates[i] == candidates[i - 1]:
                continue                 # skip a repeated sibling at this depth
            current.append(candidates[i])
            backtrack(i + 1, remaining - candidates[i])   # move forward, no reuse
            current.pop()

    backtrack(0, target)
    return results
```

### Why This Works

Moving the search forward with i plus one guarantees no array position is ever reused within the same combination. Skipping a candidate identical to the one just tried at the same depth prevents the same combination from being discovered more than once, since both choices would lead to identical remaining searches. Breaking early once a sorted candidate exceeds the remaining target is safe precisely because every candidate after it, being at least as large, could also never fit.

> **Note**
> 
> **Time:** O of 2 to the power n in the worst case, though sorting first noticeably reduces wasted exploration through early stopping and duplicate skipping.  
> **Space:** O of n, for the recursion depth, not counting space needed for the output.

---

## 10. Complexity Comparison

![](../images/combination-sum-ii/1786174426616-427814387.png)

*Skipping duplicates and stopping early once the target is exceeded avoids wasted exploration*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every subset, filter with a set | O of 2 to the power n | O of 2 to the power n | Correct but explores far more branches than necessary. |
| Sort, skip duplicates, stop early | O of 2 to the power n worst case, much faster in practice | O of n | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem combines two backtracking techniques together, no reuse through forward only movement, and no duplicates through sibling skipping after sorting, both of which appear individually in several related problems.

### Common Mistakes

- Forgetting to sort the array first, which breaks both the duplicate skipping check and the early stopping optimization.
- Using i greater than 0 instead of i greater than start for the duplicate check, which would incorrectly block a value from being reused across different depths of the recursion.
- Passing i instead of i plus one to the recursive call, which would incorrectly allow the same array position to be reused within one combination.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No combination reaches the target | The answer is an empty list. |
| All candidates identical to the target itself | Each occurrence forms its own single element combination, but duplicate skipping keeps this from appearing more than once. |
| Target smaller than every candidate | No combination is possible, the answer is an empty list. |

### Interview Tips

Clearly separate the two techniques being combined, no reuse of a position through forward movement, and no duplicate combinations through sibling skipping, since interviewers often want to see both explained distinctly rather than blurred together.

> **Note**
> 
> If the interviewer asks **"why use i greater than start instead of i greater than 0"**, think: the very first choice at any given depth should always be allowed, the skip should only block a later identical choice at that same depth, not the first one.

### Interview Follow-up Questions

- How does this differ from Combination Sum, where numbers can be reused freely?
- How would you solve this if negative numbers were also allowed in candidates?
- Can you adapt this same technique to solve Subsets II?

### Pattern Connections

- Combination Sum, the simpler version allowing unlimited reuse of each number, using i instead of i plus one in the recursive call.
- Permutations II and Subsets II, which reuse the exact same sort first, then skip identical siblings technique for handling duplicates.

> **Note**
> 
> Brute force: O of 2 to the power n time and space. Optimized: same worst case, far less wasted exploration through sorting, duplicate skipping, and early stopping.

---

## 12. Final Summary

- **Pattern:** backtracking with forward only movement, duplicate skipping, and early stopping, all enabled by sorting first.
- **Core Idea:** move forward through a sorted array to avoid reusing a position, skip identical siblings at the same depth to avoid duplicate combinations, and stop early once a value exceeds the remaining target.
- **Time:** O of 2 to the power n worst case for both, with the optimized version exploring far fewer branches in practice.
- **Space:** O of 2 to the power n for the brute force set based approach, O of n for the optimized backtracking approach, not counting output space.
- **Most Important Observation:** sorting first is what makes both duplicate detection and early stopping possible at the same time.
- **Interview Difficulty:** medium, correctly combining the forward movement rule with the duplicate skipping rule is the main challenge.
- **One line memory trick:** sort, move forward only, skip a repeated sibling at the same depth, stop early once too large.

---

# Practice in the code editor

## Problem

Given a collection of candidate numbers (candidates) and a target number (target), find all unique combinations in candidates where the candidate numbers sum to target.

Each number in candidates may only be used once in the combination. If a value appears several times in candidates, each copy can be used once, so a value may appear in a combination as many times as it appears in candidates.

Note: the solution set must not contain duplicate combinations. Two combinations are the same if they contain the same values with the same counts, no matter which copies were picked.

LeetCode accepts the combinations in any order. This judge checks one fixed order: every combination is printed with its values in ascending order, and the combinations are sorted in lexicographic order.

Input format: the first line contains n. The second line contains the n candidates separated by spaces. The third line contains target.

Output format: print each combination on its own line with its values in ascending order separated by spaces. Print the lines in lexicographic order, and print nothing if no combination exists.

## Examples

**Example 1**

```
Input:  candidates = [10,1,2,7,6,1,5], target = 8
Output: [[1,1,6],[1,2,5],[1,7],[2,6]]
```

The two 1s can be used together, giving 1 + 1 + 6 = 8. The other combinations are 1 + 2 + 5, 1 + 7 and 2 + 6. The combination 1 + 7 is listed once even though there are two 1s to choose from.
**Example 2**

```
Input:  candidates = [2,5,2,1,2], target = 5
Output: [[1,2,2],[5]]
```

1 + 2 + 2 = 5 uses two of the three 2s, and 5 alone is also a combination. No other set of values sums to 5.
**Example 3**

```
Input:  candidates = [1,1,1], target = 2
Output: [[1,1]]
```

Any two of the three 1s make 2, but they form the same combination, so it is printed once.

## Constraints

- `1 <= candidates.length <= 100`
- `1 <= candidates[i] <= 50`
- `1 <= target <= 30`

## Hints

<details><summary>Hint 1</summary>

Sort the candidates first.

</details>

<details><summary>Hint 2</summary>

Backtrack: at each depth, skip a value equal to the previous one at the same depth.

</details>

<details><summary>Hint 3</summary>

Stop early once a candidate exceeds the remaining target.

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
7
10 1 2 7 6 1 5
8
```

Expected output:

```
1 1 6
1 2 5
1 7
2 6
```

