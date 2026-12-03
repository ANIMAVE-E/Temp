# Combinations

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: backtracking, recursion · Category: Recursion And Backtracking

> Brute force to optimized: scanning all 2^n subsets for the ones of size k versus backtracking that only builds valid combinations.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/combinations  
Code editor: https://algorithmxlr8.io/solve-dsa/combinations

## 1. Problem Statement

**Problem Summary:** List every way to choose k different numbers from 1 to n, where the order inside a choice does not matter. There are C(n, k) such combinations.

| Aspect | Detail |
|---|---|
| Input | Two integers n (up to 20) and k (1 <= k <= n) |
| Output | All combinations of k numbers from [1, n] |
| Key Insight | Pick numbers in increasing order, so each set is built exactly once, and backtrack after each choice |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Return all possible combinations" | Generate every answer: backtracking |
| Order inside a combination does not matter | Only pick numbers larger than the last one picked |
| Small n (at most 20) | An exponential number of answers is expected and fine |

---

## 3. Understand the Problem

We must output every set of k distinct numbers taken from 1, 2, ..., n. Because [1,2] and [2,1] are the same set, the easiest way to avoid duplicates is to always write a combination in increasing order. Then building a combination becomes a sequence of decisions: choose the first number, then choose a larger second number, and so on until k numbers are chosen. Exploring all these decisions with recursion, and undoing each choice when we come back, visits every combination exactly once.

> **Analogy: Picking a Team**
> 
> A coach must pick k players from n players numbered 1 to n. To never list the same team twice, the coach writes names in jersey number order: after writing player 3, only players 4 and above can come next. Once a team is complete, the coach erases the last name and tries the next player in that spot.

---

## 4. Understand with Examples

### Example: n = 4, k = 2

Start with 1 and pair it with 2, 3 and 4. Then start with 2 and pair it with 3 and 4. Then start with 3 and pair it with 4. Starting with 4 leaves nothing larger, so we stop. That gives the 6 combinations [1,2], [1,3], [1,4], [2,3], [2,4], [3,4].

### Example: n = 1, k = 1

The only number is 1, so the only combination is [1].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Writing every combination in increasing order gives each set a single canonical form, so there are no duplicates to filter out.  
>   
> Observation 2: After choosing x, the next number must come from x + 1 to n, which is the same problem on a smaller range.  
>   
> Observation 3: If we still need need numbers, the next choice can be at most n - need + 1, otherwise not enough numbers remain to finish the combination.  
>   
> Observation 4: The output itself has C(n, k) lists of length k, so no algorithm can be faster than O(k * C(n, k)).

These observations describe a backtracking search: choose, recurse on the larger range, then undo the choice.

---

## 6. Brute Force Solution

Every combination is a subset of {1, ..., n}. Enumerate all 2^n subsets with a bitmask from 0 to 2^n - 1, and keep only the masks that have exactly k bits set. Bit i set means the number i + 1 is in the subset.

**python**

```python
def combine(n, k):
    result = []
    for mask in range(1 << n):
        if bin(mask).count("1") == k:
            result.append([i + 1 for i in range(n) if mask >> i & 1])
    return result
```

**java**

```java
import java.util.*;

class Solution {
    public List<List<Integer>> combine(int n, int k) {
        List<List<Integer>> result = new ArrayList<>();
        for (int mask = 0; mask < (1 << n); mask++) {
            if (Integer.bitCount(mask) != k) continue;
            List<Integer> combo = new ArrayList<>();
            for (int i = 0; i < n; i++) {
                if ((mask >> i & 1) == 1) combo.add(i + 1);
            }
            result.add(combo);
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<vector<int>> combine(int n, int k) {
        vector<vector<int>> result;
        for (int mask = 0; mask < (1 << n); mask++) {
            if (__builtin_popcount(mask) != k) continue;
            vector<int> combo;
            for (int i = 0; i < n; i++) {
                if (mask >> i & 1) combo.push_back(i + 1);
            }
            result.push_back(combo);
        }
        return result;
    }
};
```

### Why the code is written this way

- Each subset of n numbers corresponds to exactly one bitmask, so no combination is missed or repeated.
- The bit count filter keeps only subsets of size k.
- Reading bits from low to high writes each combination in increasing order.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n * n). Every mask is counted, and the matching ones are decoded in O(n).  
> **Space:** O(1) besides the output.

**Limitation:** it touches all 2^n subsets even when only C(n, k) of them are wanted. For n = 20 and k = 1 it scans over a million masks to produce 20 answers. We want to build only the subsets of size k.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Instead of generating everything and filtering, generate only valid combinations. Keep a list path. A function backtrack(start) tries every candidate x from start upward: add x to path, call backtrack(x + 1) to fill the remaining spots with larger numbers, then remove x. When path has k numbers, copy it into the answer. One more improvement prunes dead branches: if need = k - len(path) numbers are still missing, x can go up to n - need + 1 at most, because after x we need need - 1 more numbers from x + 1 to n. With this bound every call leads to at least one complete combination, so no work is wasted.

Backtracking with the n - need + 1 bound builds each combination directly, with no failed branches.

---

## 9. Optimized Solution

### Dry run for n = 4, k = 2

| Step | path before the choice | Candidates x (x <= n - need + 1) | Recorded |
|---|---|---|---|
| 1 | [] | 1, 2, 3 (4 is pruned: no larger number would be left) | pick 1 first |
| 2 | [1] | 2, 3, 4 | [1,2], [1,3], [1,4] |
| 3 | [] | next candidate is 2 | pick 2 |
| 4 | [2] | 3, 4 | [2,3], [2,4] |
| 5 | [] | next candidate is 3 | pick 3 |
| 6 | [3] | 4 | [3,4] |

**python**

```python
def combine(n, k):
    result, path = [], []

    def backtrack(start):
        if len(path) == k:
            result.append(path[:])
            return
        need = k - len(path)
        for x in range(start, n - need + 2):
            path.append(x)
            backtrack(x + 1)
            path.pop()

    backtrack(1)
    return result
```

**java**

```java
import java.util.*;

class Solution {
    public List<List<Integer>> combine(int n, int k) {
        List<List<Integer>> result = new ArrayList<>();
        backtrack(1, n, k, new ArrayList<>(), result);
        return result;
    }

    private void backtrack(int start, int n, int k, List<Integer> path, List<List<Integer>> result) {
        if (path.size() == k) {
            result.add(new ArrayList<>(path));
            return;
        }
        int need = k - path.size();
        for (int x = start; x <= n - need + 1; x++) {
            path.add(x);
            backtrack(x + 1, n, k, path, result);
            path.remove(path.size() - 1);
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<vector<int>> combine(int n, int k) {
        vector<vector<int>> result;
        vector<int> path;
        backtrack(1, n, k, path, result);
        return result;
    }

private:
    void backtrack(int start, int n, int k, vector<int>& path, vector<vector<int>>& result) {
        if ((int)path.size() == k) {
            result.push_back(path);
            return;
        }
        int need = k - (int)path.size();
        for (int x = start; x <= n - need + 1; x++) {
            path.push_back(x);
            backtrack(x + 1, n, k, path, result);
            path.pop_back();
        }
    }
};
```

### Why This Works

Every combination written in increasing order is a unique sequence of choices: its first number is chosen at depth 0, its second at depth 1 from the larger numbers, and so on. The recursion tries every such sequence exactly once, so every combination is produced once. The bound x <= n - need + 1 only removes choices that cannot be completed, so nothing valid is lost, and each recursive call reaches at least one full combination.

> **Time and Space Complexity**
> 
> **Time:** O(k * C(n, k)). There are C(n, k) leaves and copying each one costs O(k); thanks to pruning the inner nodes do not add more than that.  
> **Space:** O(k) for the recursion stack and path, besides the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Bitmask over all subsets | O(2^n * n) | O(1) extra | Simple, but wastes work when C(n, k) is much smaller than 2^n. |
| Backtracking without pruning | O(k * C(n, k)) plus dead branches | O(k) | Correct, explores branches that cannot finish. |
| Backtracking with pruning | O(k * C(n, k)) | O(k) | Recommended. |

---

## 11. Key Takeaways

To generate combinations without duplicates, fix a canonical order (increasing numbers) and only move forward with a start index. The same choose, recurse, undo template solves Subsets, Combination Sum and many other generation problems.

### Common Mistakes

- Starting the loop at 1 instead of start, which produces [2,1] after [1,2] and repeats every set.
- Appending path itself instead of a copy, so every stored answer is later emptied by the backtracking.
- Forgetting to pop after the recursive call, so path keeps growing.
- Getting the pruning bound off by one and losing the last combination, such as [3,4] for n = 4, k = 2.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k == n | Exactly one combination: [1, 2, ..., n]. |
| k == 1 | n combinations, one for each number. |
| n = 1, k = 1 | [[1]]. |
| n = 20, k = 10 | 184756 combinations, the largest output allowed by the constraints. |

### Interview Tips

Say early that order inside a combination does not matter, and that you will avoid duplicates by only choosing larger numbers. Then mention the pruning bound; it shows you think about wasted work in a search.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now let each number be used any number of times and hit a target sum"**, think: Combination Sum, the same backtracking but recursing with start = x instead of x + 1 and stopping when the sum passes the target.

### Interview Follow-up Questions

- How would you generate the combinations iteratively, without recursion?
- How would you return only the combinations whose sum equals a target (Combination Sum III)?
- How would you find the next combination in lexicographic order directly from the current one?

### Pattern Connections

- Subsets (all sizes instead of a fixed size k).
- Combination Sum and Combination Sum III (same start index idea with a sum condition).
- Permutations (order matters, so a used array replaces the start index).

> **Complexity Summary**
> 
> The bitmask scan is O(2^n * n); pruned backtracking is O(k * C(n, k)), proportional to the size of the output, with O(k) extra space.

---

## 12. Final Summary

- **Pattern:** backtracking with a start index.
- **Rule:** only pick numbers larger than the last one.
- **Prune:** x <= n - (k - len(path)) + 1.
- **Time:** O(k * C(n, k)); **Space:** O(k) extra.

---

# Practice in the code editor

## Problem

Given two integers n and k, return all possible combinations of k numbers chosen from the range [1, n].

You may return the answer in any order.

A combination is a set of numbers, so the order inside it does not matter: [1,2] and [2,1] are the same combination and must appear only once.

On LeetCode the combinations can be returned in any order. On this website the answer must be unique, so print every combination on its own line with its numbers in increasing order separated by single spaces, and print the lines in lexicographic order: compare two combinations by their first number, then by their second number, and so on. Numbers are compared as integers, so 1 2 comes before 1 10.

Input format: one line with n and k.

Output format: one combination per line (C(n, k) lines in total), each with its k numbers in increasing order, lines in lexicographic order as described above.

## Examples

**Example 1**

```
Input:  n = 4, k = 2
Output: [[1,2],[1,3],[1,4],[2,3],[2,4],[3,4]]
```

There are 4 choose 2 = 6 total combinations. Note that combinations are unordered, i.e., [1,2] and [2,1] are considered to be the same combination.
**Example 2**

```
Input:  n = 1, k = 1
Output: [[1]]
```

There is 1 choose 1 = 1 total combination.

## Constraints

- `1 <= n <= 20`
- `1 <= k <= n`

## Hints

<details><summary>Hint 1</summary>

Build each combination one number at a time, always choosing a number larger than the previous one, so every set is produced exactly once.

</details>

<details><summary>Hint 2</summary>

When the current list holds k numbers, record a copy of it, then remove the last number and try the next candidate (backtracking).

</details>

<details><summary>Hint 3</summary>

Stop early when too few numbers are left: with need numbers still missing, the next number can be at most n - need + 1.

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
4 2
```

Expected output:

```
1 2
1 3
1 4
2 3
2 4
3 4
```
**Test 2**

Input:

```
1 1
```

Expected output:

```
1
```

