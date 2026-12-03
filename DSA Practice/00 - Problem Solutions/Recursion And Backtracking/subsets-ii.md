# Subsets II

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: backtracking, array, sorting · Category: Recursion And Backtracking

> Brute force to optimized: bitmask generation with post-hoc deduplication versus sort-first backtracking with a sibling-skip rule.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/subsets-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/subsets-ii

## 1. Problem Statement

**Problem Summary:** Given an integer array nums that may contain duplicates, return all possible unique subsets (the power set), with no duplicate subset appearing more than once in the result. Subsets may be returned in any order.

![](../images/subsets-ii/1785415846252-530433837.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an array of integers that may include duplicate values |
| Output | All unique subsets, each appearing exactly once |
| Goal | Generate every subset while systematically avoiding duplicate subsets |
| Constraints | 1 <= nums.length <= 10, duplicate values allowed |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "All subsets" plus "array may contain duplicates" plus "no duplicate subsets in the result" | Backtracking with sorting first, then skipping repeated values at the same recursion depth |
| A close variant of the classic Subsets problem, but with duplicates | The "sort, then skip equal siblings" duplicate-avoidance technique common across backtracking problems |

---

## 3. Understand the Problem

Without duplicate values, every subset built by backtracking would already be unique. With duplicates present, however, choosing "the first 2" versus "the second 2" (when two equal values sit at different positions) can otherwise produce the identical subset twice; the challenge is avoiding this without an explicit deduplication step at the end.

> **Analogy: Choosing Snacks with Two Identical Cookies**
> 
> Picture a snack tray with one apple and two identical cookies. Choosing "the first cookie" versus "the second cookie" (but not the apple) results in the exact same selection: one cookie. This problem asks for every distinct kind of selection, not every distinct sequence of picks.

![](../images/subsets-ii/1785415848130-493413249.png)

*Sorting first groups equal values together, so duplicates can be skipped as siblings at the same recursion depth*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 2]

Result: [] [1] [1,2] [1,2,2] [2] [2,2]. Note there is only one [2] and one [2,2], not duplicated despite two 2's in the input.

---

## 5. How Should We Think?

Before generating subsets and deduplicating afterward, notice that sorting the array first groups equal values adjacently, which lets the recursion directly skip re-choosing an equal value as a SIBLING choice at the same level, preventing duplicate subsets from ever being generated in the first place.

> 💡 **Building the Intuition**
> 
> Observation 1: Every recursive call in a standard subset-backtracking template already represents a valid subset (the path built so far), so the difficulty is purely about avoiding generating the SAME subset multiple times through different choice sequences.  
>   
> Observation 2: If nums is sorted first, equal values become adjacent, so whenever a choice at some recursive level considers index i, and nums[i] equals nums[i-1] where i-1 was ALSO a valid choice at this same level (i.e., i is not the very first option tried at this depth), skipping it avoids re-deriving an identical subset that a different, earlier equal element already produced.  
>   
> Observation 3: This "skip if it equals the previous option at the same recursion depth" check must only compare against SIBLING choices (same start position sweep), not against ancestors deeper or shallower in the recursion.  
>   
> Observation 4: Because subsets are recorded at EVERY recursive call (not just at a base case), the check must be applied inside the loop over candidate next elements, before recursing.

This leads to: sort nums first, then backtrack normally (choosing to include each candidate element from the current start position onward), but skip any candidate that equals the immediately preceding candidate already tried at the same recursion depth.

---

## 6. Brute Force Solution

Generate every subset as if all elements were distinct (using bitmasking or standard subset backtracking), then deduplicate the results using a set keyed by the sorted subset content.

### Step by step algorithm

- Generate all 2^n subsets using any standard subset-enumeration technique (bitmask or backtracking), treating positions as distinct even if values repeat.
- For each generated subset, sort it and convert it to a string or tuple key.
- Add it to the result only if that key has not been seen before.

**python**

```python
def subsets_with_dup_brute(nums):
    n = len(nums)
    seen = set()
    result = []
    for mask in range(1 << n):
        subset = [nums[i] for i in range(n) if mask & (1 << i)]
        key = tuple(sorted(subset))
        if key not in seen:                          # deduplicate after generating
            seen.add(key)
            result.append(subset)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> subsetsWithDupBrute(int[] nums) {
        int n = nums.length;
        Set<String> seen = new HashSet<>();
        List<List<Integer>> result = new ArrayList<>();
        for (int mask = 0; mask < (1 << n); mask++) {
            List<Integer> subset = new ArrayList<>();
            for (int i = 0; i < n; i++) if ((mask & (1 << i)) != 0) subset.add(nums[i]);
            List<Integer> sortedSubset = new ArrayList<>(subset);
            Collections.sort(sortedSubset);
            String key = sortedSubset.toString();
            if (seen.add(key)) result.add(subset);      // deduplicate after generating
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> subsetsWithDupBrute(vector<int>& nums) {
    int n = nums.size();
    set<vector<int>> seen;
    vector<vector<int>> result;
    for (int mask = 0; mask < (1 << n); mask++) {
        vector<int> subset;
        for (int i = 0; i < n; i++) if (mask & (1 << i)) subset.push_back(nums[i]);
        vector<int> key = subset;
        sort(key.begin(), key.end());
        if (seen.find(key) == seen.end()) {           // deduplicate after generating
            seen.insert(key);
            result.push_back(subset);
        }
    }
    return result;
}
```

### Why the code is written this way

- Bitmasking enumerates all 2^n position-based subsets, then a set filters out those that are content-duplicates of an earlier one.
- This wastes work generating subsets that will just be thrown away, and requires sorting/hashing every single subset.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n times n log n), generating 2^n subsets and sorting/hashing each.  
> **Space:** O(2^n times n) for the seen set and result.

**Limitation:** generating duplicate subsets and then discarding them is unnecessary; sorting nums first and skipping equal sibling choices during backtracking avoids ever generating a duplicate subset in the first place.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why post-hoc deduplication is wasteful: many of the 2^n bitmask-generated subsets are exact duplicates of each other whenever nums has repeated values, and discovering this only after generating and sorting each one wastes significant work.  
>   
> The key structural fix: sort nums first, so equal values become adjacent. Then, within the loop that tries each candidate next element at a given recursion depth, skip a candidate if it equals the immediately previous candidate ALREADY TRIED at that same depth (not just anywhere in the array).  
>   
> Why this specific skip rule is correct: it does not forbid using duplicate values altogether (subsets like [2,2] must still be generated); it only forbids using an equal value as an ALTERNATIVE first-choice at the same recursion level, since that alternative would just re-derive a subset already covered by the first equal value's branch.  
>   
> The core idea: sort first, then backtrack with the sibling-skip rule, generating each unique subset exactly once directly.

Sort nums. Backtrack from a starting index: record the current path as a subset immediately, then for each candidate index from start onward, skip it if it repeats the immediately previous candidate at this same depth, otherwise include it, recurse, and undo.

---

## 9. Optimized Solution

### Dry run for nums = [1, 2, 2] (sorted, unchanged here)

| Path | Next candidates tried at this depth |
|---|---|
| [] | i=0 (value 1), i=1 (value 2) |
| [1] | i=1 (value 2), i=2 (value 2, but equals previous SIBLING at i=1, so SKIPPED) |
| [2] (from i=1) | i=2 (value 2, not a sibling skip since it is the recursive child, not a sibling) |
| [2] (from i=2) | This branch is never reached, since i=2 was skipped as a sibling of i=1 at the top level |

![](../images/subsets-ii/1785415852114-373695221.png)

*Sort first, then skip a candidate that repeats the previous SIBLING candidate at the same recursion depth*

**python**

```python
def subsets_with_dup(nums):
    nums.sort()
    result = []
    path = []

    def backtrack(start):
        result.append(path[:])                            # every call is a valid subset
        for i in range(start, len(nums)):
            if i > start and nums[i] == nums[i - 1]:        # skip duplicate sibling
                continue
            path.append(nums[i])
            backtrack(i + 1)
            path.pop()                                       # undo

    backtrack(0)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> subsetsWithDup(int[] nums) {
        Arrays.sort(nums);
        List<List<Integer>> result = new ArrayList<>();
        backtrack(nums, 0, new ArrayList<>(), result);
        return result;
    }
    static void backtrack(int[] nums, int start, List<Integer> path, List<List<Integer>> result) {
        result.add(new ArrayList<>(path));                     // every call is a valid subset
        for (int i = start; i < nums.length; i++) {
            if (i > start && nums[i] == nums[i - 1]) continue;   // skip duplicate sibling
            path.add(nums[i]);
            backtrack(nums, i + 1, path, result);
            path.remove(path.size() - 1);                        // undo
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(vector<int>& nums, int start, vector<int>& path, vector<vector<int>>& result) {
    result.push_back(path);                                     // every call is a valid subset
    for (int i = start; i < (int)nums.size(); i++) {
        if (i > start && nums[i] == nums[i - 1]) continue;        // skip duplicate sibling
        path.push_back(nums[i]);
        backtrack(nums, i + 1, path, result);
        path.pop_back();                                          // undo
    }
}

vector<vector<int>> subsetsWithDup(vector<int>& nums) {
    sort(nums.begin(), nums.end());
    vector<vector<int>> result;
    vector<int> path;
    backtrack(nums, 0, path, result);
    return result;
}
```

### Why This Works

Sorting first ensures every group of equal values is contiguous. Within the loop over candidate next elements at a given recursion depth, skipping a candidate whenever it equals the immediately preceding SIBLING candidate (not an ancestor) means only the FIRST occurrence of any repeated value is ever chosen as a "fresh" branch at that depth; later equal occurrences are only ever included as part of the branch already started by the first one. This guarantees every unique subset is generated exactly once, directly, with no post-processing needed.

> **Time and Space Complexity**
> 
> **Time:** O(2^n times n), each of the (at most 2^n) unique subsets costs O(n) to copy.  
> **Space:** O(n) recursion depth (excluding output).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Bitmask generation + post-hoc dedup | O(2^n times n log n) | O(2^n times n) | Correct, but wasteful, generating and discarding many duplicates. |
| Sort + backtrack with sibling-skip | O(2^n times n) | O(n) recursion depth (excluding output) | The expected, efficient, and commonly taught solution. |

---

## 11. Key Takeaways

Subsets II demonstrates the general "sort first, then skip equal sibling choices at the same recursion depth" technique for avoiding duplicate results in backtracking, applicable whenever the input may contain repeated values.

### Common Mistakes

- Forgetting to sort nums first, which breaks the sibling-skip check (equal values must be adjacent for it to work correctly).
- Comparing against the wrong index, using i > 0 instead of i > start, which would incorrectly forbid using a repeated value within the SAME branch (as a child), not just as a sibling.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All elements identical | Only n+1 unique subsets exist (one for each possible count of the repeated value, from 0 to n). |
| No duplicate values at all | Behaves identically to the standard Subsets problem, 2^n unique subsets. |

### Interview Tips

Explaining precisely why "i > start" (not "i > 0") is the correct condition, since it distinguishes sibling choices at the current depth from valid parent-child repeated selections, shows precise understanding of the technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the input may contain duplicates, avoid duplicate results"**, think: sort first, then skip a candidate equal to the previous SIBLING candidate at the same recursion depth.

### Interview Follow-up Questions

- How would this same technique adapt for Combination Sum II or Permutations II?
- How would you count the number of unique subsets without generating them all, given the counts of each distinct value?

### Pattern Connections

- Combination Sum II and Permutations II, using the identical sort-then-skip-sibling technique for duplicate avoidance.
- Subsets (without duplicates), the base template this problem extends.

> **Complexity Summary**
> 
> The bitmask-plus-dedup approach runs in O(2^n times n log n) time and O(2^n times n) space; the sort-plus-sibling-skip backtracking approach runs in O(2^n times n) time and O(n) extra space (excluding output).

---

## 12. Final Summary

- **Pattern:** sort first, then backtrack with a sibling-skip rule to avoid duplicate subsets.
- **Core Idea:** record every recursive call as a valid subset; when choosing the next element to include, skip any candidate equal to the immediately preceding SIBLING candidate already tried at the same depth.
- **Time:** O(2^n times n log n) for the brute force, O(2^n times n) for the optimized approach.
- **Space:** O(2^n times n) versus O(n) extra (excluding output).
- **Most Important Observation:** sorting groups duplicates together, letting a simple sibling-skip check prevent duplicate subsets directly, with no post-processing needed.
- **Interview Difficulty:** a standard, widely applicable duplicate-avoidance technique in backtracking.
- **One line memory trick:** sort first, then skip a repeated sibling choice at the same recursion depth.

---

# Practice in the code editor

## Problem

Given an integer array nums that may contain duplicates, return all possible subsets (the power set).

The solution set must not contain duplicate subsets. Two subsets are duplicates if they contain the same values with the same multiplicities, no matter which copies of a repeated value were chosen. For example, with nums = [1,2,2], picking the first 2 or the second 2 gives the same subset [2], which must appear only once.

On LeetCode the subsets may be returned in any order. On this site the order is fixed. Sort nums in ascending order, then run a backtracking search: each call first outputs the current subset, then for each index i from the start index to the end, skips i when i is greater than the start index and nums[i] equals nums[i - 1], otherwise adds nums[i], recurses with start index i + 1, and removes it again. The first call starts with the empty subset and start index 0. This prints the subsets as sorted lists in lexicographic order, with every subset printed before the subsets that extend it.

Input format: The first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by spaces.

Output format: Print each subset on its own line in the order described above, with its elements in ascending order separated by single spaces. The empty subset is printed as an empty line, and it is always the first line.

## Examples

**Example 1**

```
Input:  nums = [1,2,2]
Output: [[],[1],[1,2],[1,2,2],[2],[2,2]]
```

After sorting, nums is [1,2,2]. The search prints the empty subset, then [1], [1,2], [1,2,2]. Back at the top level it prints [2] and [2,2]. Starting again from the second 2 would only repeat [2], so it is skipped. The first output line is empty because it is the empty subset.
**Example 2**

```
Input:  nums = [0]
Output: [[],[0]]
```

There are two subsets: the empty subset, printed as an empty line, and [0].

## Constraints

- `1 <= nums.length <= 10`
- `-10 <= nums[i] <= 10`

## Hints

<details><summary>Hint 1</summary>

Sort nums first so equal values become adjacent.

</details>

<details><summary>Hint 2</summary>

Backtrack: every recursive call is itself a valid subset to record.

</details>

<details><summary>Hint 3</summary>

When choosing the next element, skip it if it equals the previous SIBLING candidate already tried at this depth.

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
    // Print each unique subset on its own line, space-separated.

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
        // Print each unique subset on its own line, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print each unique subset on its own line, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print each unique subset on its own line, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2 2
```

Expected output:

```

1
1 2
1 2 2
2
2 2
```

