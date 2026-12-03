# Remove Invalid Parentheses

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: backtracking, bfs, string · Category: Recursion And Backtracking

> Brute force to optimized: full subset enumeration versus BFS level by level, where depth directly represents the number of parens removed.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-invalid-parentheses  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-invalid-parentheses

## 1. Problem Statement

**Problem Summary:** Given a string s containing lowercase letters and parentheses, remove the MINIMUM number of invalid parentheses so that the resulting string is valid (every open paren has a matching close paren, in the correct order). Return all possible results achieving this minimum, with no duplicates, in any order.

![](../images/remove-invalid-parentheses/1785416163117-31693872.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | s, a string of lowercase letters, "(", and ")" |
| Output | Every distinct valid string reachable by removing the fewest possible parentheses |
| Goal | Find the minimum removal count, then enumerate all results achieving it |
| Constraints | 1 <= s.length <= 25 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum removals to make something valid, then ALL ways achieving that minimum" | BFS level by level (each level = one more removal), returning the first level with any valid result |
| A validity check (balanced parentheses) applied repeatedly | A simple linear-scan counter check, reused at every level |

---

## 3. Understand the Problem

The string may have unmatched parentheses (extra closes without a matching open, or extra opens never closed). Removing the fewest possible parentheses characters should produce a valid string, and every distinct way of achieving that minimum removal count should be returned.

> **Analogy: Correcting the Fewest Typos in a Balanced Expression**
> 
> Picture proofreading a formula with occasional extra or misplaced parentheses. You want to make the fewest possible deletions to fix it, and you want every distinct minimal-deletion fix, not just one.

![](../images/remove-invalid-parentheses/1785416165179-240482089.png)

*BFS explores removing 0, then 1, then 2, ... parens, stopping at the first level with any valid result*

---

## 4. Understand with Examples

### Example: s = "()())()"

Result: ["(())()", "()()()"], both reachable by removing exactly one parenthesis.

---

## 5. How Should We Think?

Before trying to cleverly compute which specific parens to remove, notice this is naturally a "minimum number of removals, then all ways" problem, which BFS handles cleanly: explore removing 0 characters, then 1, then 2, and so on, stopping at the very first level where at least one resulting string is valid (guaranteeing minimality) and collecting every valid string at that level.

> 💡 **Building the Intuition**
> 
> Observation 1: BFS naturally processes states level by level, where level k represents "strings reachable by removing exactly k parenthesis characters (in some way) from the original."  
>   
> Observation 2: The FIRST level containing any valid string is guaranteed to represent the MINIMUM number of removals needed, since BFS explores states in increasing order of removal count.  
>   
> Observation 3: At each level, generate the next level by taking every string from the current level and, for every parenthesis character in it, producing a new string with that one character removed (skipping already-seen strings to avoid duplicate work).  
>   
> Observation 4: Once a level contains at least one valid string, filter that ENTIRE level for validity and return all of them, since any string still being explored at a later level would require MORE removals than necessary.

This leads to BFS over strings, where each step removes one parenthesis character in every possible way, stopping and returning all valid strings the moment any appear at a given level.

---

## 6. Brute Force Solution

Consider every subset of positions to remove (focusing on parenthesis characters), check which result in valid strings, and keep those with the fewest removed characters.

### Step by step algorithm

- Enumerate every subset of the string's characters to keep (equivalently, every subset of parens to remove).
- For each subset, check if the resulting string (keeping only the chosen characters) is valid.
- Track the maximum length seen among valid results, then collect only the valid results of that maximum length (fewest removals).

**python**

```python
def remove_invalid_parentheses_brute(s):
    n = len(s)
    best = []
    best_len = -1
    for mask in range(1 << n):                          # every subset of characters to keep
        kept = ''.join(s[i] for i in range(n) if mask & (1 << i))
        if is_valid(kept):
            if len(kept) > best_len:
                best_len = len(kept)
                best = [kept]
            elif len(kept) == best_len and kept not in best:
                best.append(kept)
    return best

def is_valid(string):
    count = 0
    for c in string:
        if c == '(':
            count += 1
        elif c == ')':
            count -= 1
            if count < 0:
                return False
    return count == 0
```

**java**

```java
// Conceptually: enumerate every subset of characters to keep (2^n subsets),
// validate each, and keep only the valid results with the maximum length
// (i.e., fewest characters removed). Correct, but exponential and
// impractical beyond very small strings.
```

### Why the code is written this way

- Enumerating every subset (2^n) directly checks all possible removal combinations, guaranteed correct but wasteful.
- No structure is reused between different subset checks, and non-paren characters are needlessly included in the subset enumeration.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n times n), enumerating all subsets and validating each.  
> **Space:** O(2^n times n) for storing all valid results before filtering to the best length.

**Limitation:** this explores every possible number of removals, even far more than necessary; BFS naturally stops at the FIRST (minimum) removal count with any valid result, avoiding wasted exploration of larger removal counts.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why full subset enumeration is wasteful: it explores every possible removal count, including many far larger than the true minimum, and only filters afterward.  
>   
> The BFS insight: since BFS explores states in strictly increasing order of "number of parens removed so far," the FIRST level where any string is valid is automatically the minimum removal count, no explicit length comparison needed.  
>   
> Generating the next level efficiently: only parenthesis characters need to be considered for removal (letters can never cause invalidity), and a seen-set avoids reprocessing the same intermediate string multiple times.  
>   
> The core idea: BFS level by level, removing one paren at a time, stopping at the first level with any valid result and returning all valid strings from exactly that level.

BFS starting from s itself. At each level, check if any string is valid; if so, return all valid strings from that level. Otherwise, generate the next level by removing each parenthesis character (one at a time, in every position) from every string in the current level, skipping duplicates via a seen set.

---

## 9. Optimized Solution

### Dry run for s = "()())()"

| Level | Strings (sample) | Any valid? |
|---|---|---|
| 0 | "()())()" | No (one unmatched ")") |
| 1 | remove each paren once: "(())()", "()()()", "()()(", "()()()"(dup), etc. | Yes: "(())()" and "()()()" are both valid |

![](../images/remove-invalid-parentheses/1785416168375-683260470.png)

*BFS stops at the first level containing any valid string, returning all of them (guaranteeing minimum removals)*

**python**

```python
def is_valid(string):
    count = 0
    for c in string:
        if c == '(':
            count += 1
        elif c == ')':
            count -= 1
            if count < 0:
                return False
    return count == 0

def remove_invalid_parentheses(s):
    level = [s]
    seen = {s}
    while True:
        valid = [x for x in level if is_valid(x)]
        if valid:
            return valid                                    # first level with any valid string
        next_level = []
        for string in level:
            for i in range(len(string)):
                if string[i] not in '()':
                    continue
                candidate = string[:i] + string[i+1:]           # remove one paren
                if candidate not in seen:
                    seen.add(candidate)
                    next_level.append(candidate)
        level = next_level
        if not level:
            return ['']
```

**java**

```java
import java.util.*;

public class Main {
    static boolean isValid(String s) {
        int count = 0;
        for (char c : s.toCharArray()) {
            if (c == '(') count++;
            else if (c == ')') { count--; if (count < 0) return false; }
        }
        return count == 0;
    }

    static List<String> removeInvalidParentheses(String s) {
        List<String> level = new ArrayList<>();
        level.add(s);
        Set<String> seen = new HashSet<>();
        seen.add(s);
        while (true) {
            List<String> valid = new ArrayList<>();
            for (String x : level) if (isValid(x)) valid.add(x);
            if (!valid.isEmpty()) return valid;                 // first level with any valid string
            List<String> next = new ArrayList<>();
            for (String str : level) {
                for (int i = 0; i < str.length(); i++) {
                    if (str.charAt(i) != '(' && str.charAt(i) != ')') continue;
                    String cand = str.substring(0, i) + str.substring(i + 1);  // remove one paren
                    if (seen.add(cand)) next.add(cand);
                }
            }
            level = next;
            if (level.isEmpty()) return Collections.singletonList("");
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValid(const string& s) {
    int count = 0;
    for (char c : s) {
        if (c == '(') count++;
        else if (c == ')') { count--; if (count < 0) return false; }
    }
    return count == 0;
}

vector<string> removeInvalidParentheses(string s) {
    vector<string> level = {s};
    unordered_set<string> seen = {s};
    while (true) {
        vector<string> valid;
        for (auto& x : level) if (isValid(x)) valid.push_back(x);
        if (!valid.empty()) return valid;                        // first level with any valid string
        vector<string> next;
        for (auto& str : level) {
            for (int i = 0; i < (int)str.size(); i++) {
                if (str[i] != '(' && str[i] != ')') continue;
                string cand = str.substr(0, i) + str.substr(i + 1);  // remove one paren
                if (seen.insert(cand).second) next.push_back(cand);
            }
        }
        level = next;
        if (level.empty()) return {""};
    }
}
```

### Why This Works

BFS explores strings in strictly increasing order of how many parens have been removed to reach them. This guarantees that the first level containing ANY valid string represents the true minimum removal count, since every string still being explored at deeper levels required strictly more removals. Collecting every valid string at exactly that level, and only that level, produces every distinct minimal-removal result with no unnecessary exploration of larger removal counts.

> **Time and Space Complexity**
> 
> **Time:** O(2^n times n) in the worst case (each level can branch, though the seen-set prunes duplicates), but in practice stops much earlier since real invalid strings usually need few removals.  
> **Space:** O(2^n times n) worst case for the seen set and level lists.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Full subset enumeration | O(2^n times n) | O(2^n times n) | Correct, but always explores every removal count, even unnecessary ones. |
| BFS level by level (stop at first valid level) | O(2^n times n) worst case, but stops early in practice | O(2^n times n) worst case | The expected, standard solution; naturally minimal. |

---

## 11. Key Takeaways

Remove Invalid Parentheses is a strong example of using BFS not for shortest-path-in-a-graph, but for "minimum number of edits, then all ways achieving it," since BFS explores states in order of edit count by construction.

### Common Mistakes

- Continuing to generate deeper levels even after finding valid strings at the current level (unnecessary extra work; the answer is fully determined once any level has a valid string).
- Forgetting the seen-set, causing the same intermediate string to be reprocessed many times.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| s is already valid | Returned immediately at level 0, with zero removals. |
| s becomes empty before any valid string is found | Return [""], as removing everything trivially satisfies validity (this is itself a valid minimal answer in that scenario). |

### Interview Tips

Explicitly explaining "BFS here represents increasing removal count, so the first level with a hit is automatically minimal" clearly justifies why BFS (rather than DFS) is the right tool.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the minimum number of X, then all ways achieving it"**, think: BFS level by level, where level = X count, stop at first hit.

### Interview Follow-up Questions

- How would you solve this with DFS and pruning (using counts of excess "(" and ")") instead of BFS?
- How would you adapt this if letters also needed some validity constraint?

### Pattern Connections

- Valid Parentheses, the underlying validity check reused at every BFS level.
- Any "minimum edits, then all optimal results" problem, solved by BFS over edit states.

> **Complexity Summary**
> 
> Both approaches share the same worst-case exponential bound, but BFS level-by-level naturally stops at the true minimum removal count without needing explicit length bookkeeping, unlike full subset enumeration.

---

## 12. Final Summary

- **Pattern:** BFS over strings, where BFS depth directly represents the number of characters removed.
- **Core Idea:** explore removing 0, then 1, then 2, ... parens; stop and return all valid strings at the first level where any exist.
- **Time:** O(2^n times n) worst case for both approaches, though BFS stops earlier in practice.
- **Space:** O(2^n times n) worst case for both.
- **Most Important Observation:** BFS naturally explores states in increasing "edit count" order, making the first hit automatically minimal.
- **Interview Difficulty:** a strong example of reusing BFS beyond graph shortest-paths, for "minimum edits" problems.
- **One line memory trick:** BFS by removal count; first level with a valid string is the answer.

---

# Practice in the code editor

## Problem

Given a string s that contains parentheses and letters, remove the minimum number of invalid parentheses to make the input string valid.

Return a list of unique strings that are valid with the minimum number of removals.

A string is valid when its parentheses are balanced: reading it from left to right, the number of '(' seen so far is never smaller than the number of ')' seen so far, and the two numbers are equal at the end. Letters do not affect validity and are never removed; only '(' and ')' characters may be deleted.

Every string in the answer must use the same, smallest possible number of deletions, and each distinct string appears only once, even if it can be produced by deleting different positions. If the only valid result is the string with all parentheses deleted, that string is the answer; for s = ")(" it is the empty string.

LeetCode accepts the strings in any order. Here the order is fixed by a breadth first search: start with s alone on level 0. To build the next level, go through the strings of the current level in order and, for each one, delete one parenthesis at a time at positions from left to right, adding each resulting string the first time it is generated and skipping strings that were already seen. Stop at the first level that contains a valid string, and output the valid strings of that level in the order they were generated.

Input format: a single line containing s.

Output format: print every string of the answer on its own line, in the order described above. When the answer is the empty string, the output is a single empty line.

## Examples

**Example 1**

```
Input:  s = "()())()"
Output: ["(())()","()()()"]
```

s has one more ')' than '(' and becomes unbalanced at index 4, so at least one ')' must go. Deleting index 1 gives "(())()", deleting index 3 or 4 gives "()()()" (seen once), and the other single deletions are not valid. So exactly two distinct strings need one removal, printed in the order they were generated.
**Example 2**

```
Input:  s = ")("
Output: 
```

No single deletion makes ")(" valid, so both characters must be deleted. The only result is the empty string, so the output is one empty line.

## Constraints

- `1 <= s.length <= 25`
- `s consists of lowercase English letters and parentheses '(' and ')'`
- `There will be at most 20 parentheses in s`

## Hints

<details><summary>Hint 1</summary>

Use BFS, where level k = strings reachable by removing k parens.

</details>

<details><summary>Hint 2</summary>

Stop at the first level containing any valid string; that is the minimum removal count.

</details>

<details><summary>Hint 3</summary>

Use a seen-set to avoid reprocessing the same intermediate string.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    getline(cin, s);

    // Write your solution here.
    // Print each result on its own line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.nextLine();

        // Write your solution here.
        // Print each result on its own line.
    }
}

```

**python**

```python
def main():
    s = input()

    # Write your solution here.
    # Print each result on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split('\n');
const s = (data[0] || '').replace(/\r$/, '');

// Write your solution here.
// Print each result on its own line.

```

## Sample test cases

**Test 1**

Input:

```
()())()
```

Expected output:

```
(())()
()()()
```

