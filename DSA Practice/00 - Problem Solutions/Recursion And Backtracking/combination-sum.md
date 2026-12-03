# Combination Sum

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Recursion, Backtracking, Array · Category: Recursion And Backtracking

> Find every unique combination of candidates (with unlimited reuse) that sums to a target value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/combination-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/combination-sum

## 1. Problem Statement

**Problem Summary:** Given an array of distinct positive integers `candidates` and a target integer `target`, return every unique combination of numbers from `candidates` that sums exactly to `target`. The same number may be chosen an unlimited number of times. Combinations are considered different only if the chosen multiset of numbers differs; order within a combination does not matter.

![](../images/combination-sum/1785271337333-837610497.png)

*From candidates and a target down to every valid combination*

| Field | Detail |
|---|---|
| Problem Summary | Find all unique combinations of candidates (each reusable any number of times) that sum to target. |
| Input | An array candidates of distinct positive integers, and a positive integer target. |
| Output | A list of combinations (each a list of integers) that sum to target, with no duplicate combinations. |
| Constraints | 1 <= candidates.length <= 30, 2 <= candidates[i] <= 40, all candidates distinct, 1 <= target <= 40. |
| Requirements | A number can be reused unlimited times within one combination, but the SAME multiset must never appear twice in the output; the order of numbers inside a combination and the order of combinations themselves are not required to match any specific order beyond what the generating algorithm naturally produces. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Backtracking over choices, with unlimited reuse of each candidate (unbounded knapsack style combination search). |
| Difficulty | Medium |
| Tags | Recursion, Backtracking, Array |
| Interview Focus | Recognizing when reuse is allowed the recursive call must NOT advance past the current index, and using sorting to prune entire branches early instead of just checking after the fact. |

---

## 3. Understand the Problem

> **Analogy: An Unlimited Coin Jar**
> 
> Picture a jar holding coins of denominations 2, 3, 6, and 7, with an unlimited supply of each. You want every distinct way to pick coins (in any quantity, repeats allowed) so they add up to exactly 7. You could pick 2+2+3, or just a single 7 coin. You never pick the same MULTISET of coins twice, but you are free to reuse any single denomination as many times as you like within one attempt.

![](../images/combination-sum/1785271339451-39529334.png)

*Picking reusable coins until the running total hits the target exactly*

The key twist that separates this from a plain subset-sum problem is reuse: once you decide to use the value 2, you are still allowed to use another 2 right after it. This means the search space is not "include or exclude each element once" but "how many times, if any, should each element be used."

---

## 4. Understand with Examples

### Example 1

**Input:** candidates = [2, 3, 6, 7], target = 7  
**Output:** [[2, 2, 3], [7]]

| Step | Path So Far | Remaining Target | Decision | Why |
|---|---|---|---|---|
| 1 | [] | 7 | Try 2 (index 0) | Start exploring from the smallest candidate first, since the list is sorted ascending. |
| 2 | [2] | 5 | Try 2 again (index 0) | Reuse is allowed, so the next pick can still start from index 0. |
| 3 | [2, 2] | 3 | Try 2 again (index 0) | Still within budget (2 <= 3), keep extending the same branch. |
| 4 | [2, 2, 2] | 1 | candidate 2 > remaining 1, stop this branch | Sorted order guarantees every later candidate is also too big, so the whole branch can be abandoned at once. |
| 5 | [2, 2] | 3 | Try 3 (index 1) | Backtrack one level, move to the next candidate at the same position. |
| 6 | [2, 2, 3] | 0 | Remaining hit exactly 0, record combination | A remaining value of 0 means the numbers chosen so far sum exactly to target. |
| 7 | [2] | 5 | Try 3 (index 1) | Backtrack further, continue exploring sibling branches. |
| 8 | [] | 7 | Try 3 (index 1) | After index-0 branch is exhausted, move to the next starting candidate. |
| 9 | [] | 7 | Try 6 then 7 (indices 2, 3) | Candidate 6 alone leaves 1 (too small to match anything); candidate 7 alone leaves exactly 0. |
| 10 | [7] | 0 | Remaining hit exactly 0, record combination | A single 7 also sums exactly to target, giving the second valid combination. |

**Example 2:** candidates = [2, 3, 5], target = 8 gives [[2, 2, 2, 2], [2, 3, 3], [3, 5]]. Every combination is reachable by the same reuse-and-backtrack process, just with a different set of coin denominations.

---

## 5. How Should We Think?

Before writing any code, it helps to reason through the shape of the problem out loud, the way an interviewer wants to see.

> 💡 **How Should We Think?**
> 
> Observation 1: Since numbers can repeat, this is not a simple "include or exclude" decision per element like a classic subset problem, it is "how many times does each element get used, if at all." Observation 2: A recursive/backtracking exploration naturally models this, if a call is allowed to pick the SAME index again on its next recursive step, reuse falls out for free. Observation 3: To avoid ever generating the same combination twice in a different order, each recursive call must only consider candidates at the CURRENT index or later, never earlier ones, that way [2, 3] is only ever built as 2-then-3, never as 3-then-2. Observation 4: Every path that overshoots the target is useless and can be abandoned early, if the candidates are sorted, the moment one candidate is too large, every candidate after it is too large as well, so the entire remaining loop can be skipped, not just the current pick. Punchline: sort the candidates once, then backtrack index-by-index-or-later, staying on the same index to allow reuse, and stop scanning a level the instant a candidate exceeds what is left to reach the target.

This reasoning naturally splits into a brute-force version (backtrack without the sorting-based early exit) and an optimized version (sort first, then prune entire branches early) -- both explored below.

---

## 6. Brute Force Solution

The most direct approach is to backtrack over every candidate at every position, staying on the same index whenever a number is picked (to allow reuse) and moving to the next index whenever a number is skipped. A combination is recorded whenever the remaining target hits exactly 0, and a branch is abandoned once the remaining target goes negative.

**python**

```python
def combination_sum(candidates, target):
    result = []
    current = []

    def backtrack(start, remaining):
        if remaining == 0:
            result.append(list(current))
            return
        if remaining < 0:
            return
        for i in range(start, len(candidates)):
            current.append(candidates[i])
            backtrack(i, remaining - candidates[i])
            current.pop()

    backtrack(0, target)
    return result


if __name__ == "__main__":
    print(combination_sum([2, 3, 6, 7], 7))
    print(combination_sum([2, 3, 5], 8))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<Integer>> result = new ArrayList<>();
    List<Integer> current = new ArrayList<>();

    public List<List<Integer>> combinationSum(int[] candidates, int target) {
        backtrack(candidates, 0, target);
        return result;
    }

    private void backtrack(int[] candidates, int start, int remaining) {
        if (remaining == 0) {
            result.add(new ArrayList<>(current));
            return;
        }
        if (remaining < 0) {
            return;
        }
        for (int i = start; i < candidates.length; i++) {
            current.add(candidates[i]);
            backtrack(candidates, i, remaining - candidates[i]);
            current.remove(current.size() - 1);
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.combinationSum(new int[]{2, 3, 6, 7}, 7));
        Main solution2 = new Main();
        System.out.println(solution2.combinationSum(new int[]{2, 3, 5}, 8));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> result;
vector<int> current;

void backtrack(vector<int>& candidates, int start, int remaining) {
    if (remaining == 0) {
        result.push_back(current);
        return;
    }
    if (remaining < 0) {
        return;
    }
    for (int i = start; i < (int)candidates.size(); i++) {
        current.push_back(candidates[i]);
        backtrack(candidates, i, remaining - candidates[i]);
        current.pop_back();
    }
}

vector<vector<int>> combinationSum(vector<int>& candidates, int target) {
    result.clear();
    current.clear();
    backtrack(candidates, 0, target);
    return result;
}

int main() {
    vector<int> candidates1 = {2, 3, 6, 7};
    vector<vector<int>> result1 = combinationSum(candidates1, 7);
    for (auto& combo : result1) {
        cout << "[";
        for (int i = 0; i < (int)combo.size(); i++) {
            cout << combo[i];
            if (i + 1 < (int)combo.size()) cout << ", ";
        }
        cout << "] ";
    }
    cout << endl;

    vector<int> candidates2 = {2, 3, 5};
    vector<vector<int>> result2 = combinationSum(candidates2, 8);
    for (auto& combo : result2) {
        cout << "[";
        for (int i = 0; i < (int)combo.size(); i++) {
            cout << combo[i];
            if (i + 1 < (int)combo.size()) cout << ", ";
        }
        cout << "] ";
    }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The recursive call passes the SAME start index (not start + 1) after picking a candidate, which is exactly what allows that candidate to be reused in the very next step.
- The base case checks remaining === 0 (record) BEFORE checking remaining < 0 (abandon), since a path can only ever be in one of these two states once it stops being strictly positive.
- The shared current list is appended to right before the recursive call and popped right after it returns, so every sibling branch sees a clean list with no leftover values from an earlier attempt.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> Time Complexity: roughly O(2^target) in the worst case (the exact bound depends on candidate values and count, but grows exponentially with the target since every candidate can be picked repeatedly at every depth). Space Complexity: O(target / minCandidate) for the recursion depth, plus O(number of combinations) to store the results.

This works correctly, but every recursive call scans candidates starting from position 0 upward without ever short-circuiting early, even when it is already obvious (because the list happens to be unsorted, or simply because no check was added) that no candidate from a certain point onward could possibly fit. On instances with many candidates larger than the remaining target, this wastes real work checking candidates that were always going to fail the remaining < 0 base case one level deeper.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why does the brute force waste work? Because it only discovers a candidate does not fit AFTER recursing one level deeper and hitting the remaining  remaining.

This single change, replacing an eventual deep recursive rejection with an immediate loop break, prunes away entire subtrees of guaranteed-failing recursive calls before they are ever started.

---

## 9. Optimized Solution

Sort the candidates once at the start. During backtracking, the moment the current candidate is larger than what remains, break out of the loop immediately, since every later candidate (sorted ascending) is at least as large and would also fail.

| Step | Path So Far | Remaining Target | Decision | Why |
|---|---|---|---|---|
| 1 | [] | 7 | candidates sorted to [2, 3, 6, 7] | Sorting once up front is what makes the later break-on-overshoot logic valid. |
| 2 | [2, 2] | 3 | Try 2 (index 0) | candidates[0] = 2 <= 3, still fits, keep exploring this index. |
| 3 | [2, 2, 2] | 1 | candidates[0] = 2 > 1, break entire loop | Since the list is sorted, indices 1, 2, 3 (values 3, 6, 7) are all guaranteed too large too, no need to check them individually. |
| 4 | [2, 2] | 3 | Try 3 (index 1), remaining becomes 0 | Records [2, 2, 3] exactly as in the brute force, just reached with fewer wasted calls. |
| 5 | [] | 7 | Try 6 (index 2) | candidates[2] = 6 <= 7, fits, recurse with remaining 1. |
| 6 | [6] | 1 | candidates[2] = 6 > 1, break entire loop | index 3 (value 7) would also be too large, skipped as a whole rather than individually checked. |
| 7 | [] | 7 | Try 7 (index 3), remaining becomes 0 | Records [7], the second and final valid combination, matching the brute force result exactly. |

![](../images/combination-sum/1785271337333-837610497.png)

*Same input/output shape, now reached by pruning entire branches early*

**python**

```python
def combination_sum(candidates, target):
    result = []
    current = []
    candidates.sort()

    def backtrack(start, remaining):
        if remaining == 0:
            result.append(list(current))
            return
        for i in range(start, len(candidates)):
            if candidates[i] > remaining:
                break
            current.append(candidates[i])
            backtrack(i, remaining - candidates[i])
            current.pop()

    backtrack(0, target)
    return result


if __name__ == "__main__":
    print(combination_sum([2, 3, 6, 7], 7))
    print(combination_sum([2, 3, 5], 8))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<Integer>> result = new ArrayList<>();
    List<Integer> current = new ArrayList<>();

    public List<List<Integer>> combinationSum(int[] candidates, int target) {
        Arrays.sort(candidates);
        backtrack(candidates, 0, target);
        return result;
    }

    private void backtrack(int[] candidates, int start, int remaining) {
        if (remaining == 0) {
            result.add(new ArrayList<>(current));
            return;
        }
        for (int i = start; i < candidates.length; i++) {
            if (candidates[i] > remaining) {
                break;
            }
            current.add(candidates[i]);
            backtrack(candidates, i, remaining - candidates[i]);
            current.remove(current.size() - 1);
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.combinationSum(new int[]{2, 3, 6, 7}, 7));
        Main solution2 = new Main();
        System.out.println(solution2.combinationSum(new int[]{2, 3, 5}, 8));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> result;
vector<int> current;

void backtrack(vector<int>& candidates, int start, int remaining) {
    if (remaining == 0) {
        result.push_back(current);
        return;
    }
    for (int i = start; i < (int)candidates.size(); i++) {
        if (candidates[i] > remaining) {
            break;
        }
        current.push_back(candidates[i]);
        backtrack(candidates, i, remaining - candidates[i]);
        current.pop_back();
    }
}

vector<vector<int>> combinationSum(vector<int>& candidates, int target) {
    result.clear();
    current.clear();
    sort(candidates.begin(), candidates.end());
    backtrack(candidates, 0, target);
    return result;
}

int main() {
    vector<int> candidates1 = {2, 3, 6, 7};
    vector<vector<int>> result1 = combinationSum(candidates1, 7);
    for (auto& combo : result1) {
        cout << "[";
        for (int i = 0; i < (int)combo.size(); i++) {
            cout << combo[i];
            if (i + 1 < (int)combo.size()) cout << ", ";
        }
        cout << "] ";
    }
    cout << endl;

    vector<int> candidates2 = {2, 3, 5};
    vector<vector<int>> result2 = combinationSum(candidates2, 8);
    for (auto& combo : result2) {
        cout << "[";
        for (int i = 0; i < (int)combo.size(); i++) {
            cout << combo[i];
            if (i + 1 < (int)combo.size()) cout << ", ";
        }
        cout << "] ";
    }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> Time Complexity: still exponential in the worst case, but with a much smaller constant factor in practice since entire branches are pruned the instant a candidate overshoots, instead of being explored one wasted level deeper. Space Complexity: O(target / minCandidate) recursion depth, same as the brute force, plus O(number of combinations) for the results, plus O(n log n) for the one-time sort.

### Why This Works

Sorting does not change which combinations are valid, it only changes the ORDER candidates are visited in, and that order is exactly what makes an early break safe.

| Candidate vs Remaining | What It Means | What The Code Does |
|---|---|---|
| candidate <= remaining | This candidate can still be part of a valid combination. | Pick it, recurse with the same index, then undo the pick. |
| candidate > remaining (sorted list) | This candidate, and every candidate after it, is too large. | Break out of the loop entirely instead of continuing to the next index. |

### Code walkthrough

- Sorting happens exactly once, outside the recursive helper, so its O(n log n) cost is never repeated across recursive calls.
- The loop condition changed from a deep "remaining  remaining" check performed BEFORE recursing at all, which is what turns a wasted function call into a simple break.
- Everything else (same-index reuse, append-recurse-pop pattern) stays identical to the brute force, since the correctness logic did not change, only how early a hopeless branch is abandoned.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute Force | O(2^target) worst case | O(target / minCandidate) | Depends on candidate array order | Fine to mention first, but always follow up with the sorting-based prune. |
| Optimized (sort + prune) | O(2^target) worst case, much smaller constant | O(target / minCandidate) + O(n log n) sort | Deterministic once candidates are sorted | This is the expected interview solution. |

---

## 11. Key Takeaways

Combination Sum is a foundational backtracking-with-reuse problem. The two ideas to walk away with: staying on the same index enables unlimited reuse, and sorting first turns a deep rejection into a shallow, whole-branch skip.

### Common Mistakes

- Advancing the recursive call to start + 1 after picking a candidate, which silently disables reuse and produces wrong (incomplete) results.
- Forgetting to pop the just-tried candidate off the shared path after the recursive call returns, which corrupts every sibling branch explored afterward.
- Using break instead of continue on an unsorted candidates array, which would incorrectly skip candidates that might still have fit, since sortedness is what makes break safe in the first place.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No combination sums to target | Return an empty list, not null or an error. |
| A single candidate exactly equals target | That candidate alone forms a valid one-element combination. |
| target is smaller than every candidate | No combination is possible; the very first loop iteration already breaks immediately. |

**Interview Tip:** If asked to also forbid reuse (each candidate usable at most once), the fix is a one-line change: recurse with start + 1 instead of start, turning this into the closely related Combination Sum II pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says "numbers can be used more than once", think: recurse with the SAME index. If they say "avoid duplicate combinations in the output", think: always advance the starting index forward, never backward, so a set of values is only ever discovered in one order.

### Interview Follow-up Questions

- How would the solution change if each candidate could only be used once?
- How would you count just the NUMBER of valid combinations, without listing them, and would that let you use dynamic programming instead?
- What if the candidates array could contain duplicate values, how would you avoid duplicate combinations in the output?
- How does the time complexity change as target grows versus as the candidates array grows?

### Pattern Connections

- Generate Parentheses: same backtrack-with-a-shared-mutable-buffer shape, different branching rule.
- Subsets and Permutations: same family of index-driven backtracking, but without the "stay on the same index" reuse rule.
- 3Sum and Search a 2D Matrix II: same "sort first, then use monotonic order to skip whole ranges early" pruning idea.

> **Complexity Summary**
> 
> Brute Force: O(2^target) time, O(target/minCandidate) space. Optimized: same exponential worst case but far fewer wasted calls in practice, thanks to sorting + early break.

---

## 12. Final Summary

- **Pattern:** Backtracking with unlimited reuse of each choice.
- **Core Idea:** Recurse while staying on the same index to allow reuse, advance the index to avoid duplicate combinations.
- **Time:** O(2^target) worst case, reduced constant factor after sorting + pruning.
- **Space:** O(target / minCandidate) recursion depth plus the output itself.
- **Most Important Observation:** Sorting turns "this candidate does not fit" into "no candidate from here on fits", replacing many individual rejections with one loop break.
- **Interview Difficulty:** Medium, a standard backtracking template every candidate should be fluent in.
- **One-line memory trick:** "Same index to reuse, sort to prune."

---

# Practice in the code editor

## Problem

Given an array of distinct integers candidates and a target integer target, return a list of all unique combinations of candidates where the chosen numbers sum to target.

The same number may be chosen from candidates an unlimited number of times. Two combinations are unique if the frequency of at least one of the chosen numbers is different.

The test cases are generated such that the number of unique combinations that sum up to target is less than 150 combinations for the given input.

LeetCode accepts the combinations in any order. This judge checks one fixed order: sort candidates in ascending order and run the standard backtracking that tries candidates from the smallest, stays on the same index to allow reuse, and moves forward only. This prints each combination with its values in non decreasing order, and the combinations come out in lexicographic order.

Input format: the first line contains n. The second line contains the n candidates separated by spaces. The third line contains target.

Output format: print each combination on its own line, with its values in non decreasing order separated by spaces, in the order described above. If no combination exists, print nothing.

## Examples

**Example 1**

```
Input:  candidates = [2,3,6,7], target = 7
Output: [[2,2,3],[7]]
```

2 and 3 are candidates, and 2 + 2 + 3 = 7. Note that 2 can be used multiple times. 7 is a candidate, and 7 = 7. These are the only two combinations, and 2 2 3 is printed before 7.
**Example 2**

```
Input:  candidates = [2,3,5], target = 8
Output: [[2,2,2,2],[2,3,3],[3,5]]
```

The combinations are 2 + 2 + 2 + 2, 2 + 3 + 3 and 3 + 5. They are printed in the order the backtracking finds them, which is lexicographic order.

## Constraints

- `1 <= candidates.length <= 30`
- `2 <= candidates[i] <= 40`
- `All elements of candidates are distinct.`
- `1 <= target <= 40`

## Hints

<details><summary>Hint 1</summary>

Sort the candidates first, so that once one candidate is too large, every candidate after it is guaranteed too large as well.

</details>

<details><summary>Hint 2</summary>

After picking a candidate, recurse with the SAME starting index (not the next one), since a candidate can be reused any number of times.

</details>

<details><summary>Hint 3</summary>

Break out of the loop entirely (not just skip) the moment a candidate exceeds what remains, since sorted order guarantees nothing later could fit either.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> candidates(n);
    for (int i = 0; i < n; i++) cin >> candidates[i];
    int target;
    cin >> target;

    // Write your solution here.
    // Sort candidates first. Backtrack from a starting index, staying on
    // the same index after picking a candidate (this is what allows
    // unlimited reuse), and advancing the index otherwise (this is what
    // avoids duplicate combinations). Break out of the loop the moment
    // a candidate exceeds what remains, since every later candidate
    // (sorted ascending) is too large as well. Print each combination on
    // its own line, values space-separated, in the order generated by
    // this exact algorithm.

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
        int[] candidates = new int[n];
        for (int i = 0; i < n; i++) candidates[i] = sc.nextInt();
        int target = sc.nextInt();

        // Write your solution here.
        // Sort candidates first. Backtrack from a starting index, staying on
        // the same index after picking a candidate (this is what allows
        // unlimited reuse), and advancing the index otherwise (this is what
        // avoids duplicate combinations). Break out of the loop the moment
        // a candidate exceeds what remains, since every later candidate
        // (sorted ascending) is too large as well. Print each combination on
        // its own line, values space-separated, in the order generated by
        // this exact algorithm.
    }
}

```

**python**

```python
def main():
    n = int(input())
    candidates = list(map(int, input().split()))
    target = int(input())

    # Write your solution here.
    # Sort candidates first. Backtrack from a starting index, staying on
    # the same index after picking a candidate (this is what allows
    # unlimited reuse), and advancing the index otherwise (this is what
    # avoids duplicate combinations). Break out of the loop the moment
    # a candidate exceeds what remains, since every later candidate
    # (sorted ascending) is too large as well. Print each combination on
    # its own line, values space-separated, in the order generated by
    # this exact algorithm.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const candidates = data[1].split(' ').map(Number);
const target = parseInt(data[2]);

// Write your solution here.
// Sort candidates first. Backtrack from a starting index, staying on
// the same index after picking a candidate (this is what allows
// unlimited reuse), and advancing the index otherwise (this is what
// avoids duplicate combinations). Break out of the loop the moment
// a candidate exceeds what remains, since every later candidate
// (sorted ascending) is too large as well. Print each combination on
// its own line, values space-separated, in the order generated by
// this exact algorithm.

```

## Sample test cases

**Test 1**

Input:

```
4
2 3 6 7
7
```

Expected output:

```
2 2 3
7
```
**Test 2**

Input:

```
3
2 3 5
8
```

Expected output:

```
2 2 2 2
2 3 3
3 5
```

