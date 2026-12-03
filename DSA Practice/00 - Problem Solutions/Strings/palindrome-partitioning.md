# Palindrome Partitioning

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: strings, recursion-and-backtracking, dynamic-programming · Category: Strings

> Brute force to optimized: rechecking every substring versus a precomputed palindrome table with instant lookups.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/palindrome-partitioning  
Code editor: https://algorithmxlr8.io/solve-dsa/palindrome-partitioning

## 1. Problem Statement

**Problem Summary:** Given a string s, partition it into groups of substrings such that every substring in the partition is itself a palindrome. Return every possible such partitioning.

![](../images/palindrome-partitioning/1784802798748-821520666.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return every way to cut s into consecutive pieces where each piece is a palindrome. |
| Input | s, a string of length n consisting of lowercase English letters. |
| Output | A list of partitions, each partition a list of palindromic substrings that together reconstruct s, in any order. |
| Constraints | 1 <= s.length <= 16. |
| Requirements | Every single piece in a partition must itself read the same forward and backward; the pieces together must reconstruct s exactly, in order. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Backtracking to enumerate every valid cut sequence, sped up by a precomputed palindrome table for instant substring checks. |
| Difficulty | Intermediate |
| Tags | Strings, Recursion and Backtracking, Dynamic Programming |
| Interview Focus | Recognizing that since the number of valid partitions is itself exponential, the real optimization target is removing redundant palindrome rechecks, not the enumeration itself. |

---

## 3. Understand the Problem

Given a string **s**, partition it into groups of substrings such that every substring in the partition is itself a palindrome. Return every possible such partitioning.

> **Analogy: Cutting a Ribbon Into Only Symmetric Pieces**
> 
> Like cutting a printed ribbon into pieces where every single piece, once cut, must read the same forward and backward, and listing out every possible way to make such cuts.

![](../images/palindrome-partitioning/1784709272380-714541455.png)

*Every piece produced by the cuts must itself be a palindrome*

---

## 4. Understand with Examples

### Example: s = "aab"

| Partitioning | Every piece checked | Why |
|---|---|---|
| ["a", "a", "b"] | each single character is trivially a palindrome | a single character always reads the same forward and backward |
| ["aa", "b"] | "aa" reads the same both ways, "b" is trivially a palindrome | both pieces satisfy the palindrome requirement |

### Example: s = "a"

| Partitioning | Every piece checked | Why |
|---|---|---|
| ["a"] | the only possible partitioning, trivially valid | a single character string has no other way to be cut |

### Edge case: s with no repeated letters at all, like "abc"

Since no substring longer than 1 character can possibly be a palindrome here, the only valid partitioning is every character on its own, **[["a", "b", "c"]]**.

---

## 5. How Should We Think?

It helps to ask exactly what work gets repeated across the many different branches of the recursive search, rather than assuming the enumeration itself is the bottleneck.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force backtracks through every possible way to cut the string, but re-verifies whether each candidate piece is a palindrome from scratch with a fresh character by character check, every single time that exact substring is considered.  
>   
> Observation 2: The same substring boundaries recur constantly across many different branches of the search tree, so this identical palindrome check gets repeated over and over for no benefit.  
>   
> Observation 3: Since the number of valid partitions can itself be exponential, backtracking is fundamentally unavoidable here, unlike Wildcard Matching or Interleaving String, which only ever needed a single yes or no answer; the real, meaningful optimization is removing the redundant palindrome rechecking, not the enumeration itself.  
>   
> Observation 4: A substring is a palindrome exactly when its two endpoints match and the strictly smaller inner substring is also a palindrome, so this can be computed bottom up, from shorter substrings to longer ones, filling a full table once; confirmed by tracing s equal to "aab", where "aa" is correctly marked a palindrome from matching endpoints while "ab" and "aab" are correctly marked false, after which the exact same backtracking search now runs every check as an instant table lookup.

Recognizing that the exponential enumeration itself cannot be avoided, but the redundant palindrome rechecking absolutely can, is what turns a doubly expensive search into one backed by instant O(1) lookups.

---

## 6. Brute Force Solution

Recursively try every possible cut point from the current position, and at each candidate cut, check directly whether the substring up to that point is a palindrome before recursing on the remainder.

### Step by step algorithm

- Starting from the current position, try every possible end point for the next piece.
- Check whether that candidate piece is a palindrome by directly comparing it to its reverse.
- If it is, recurse on the remainder of the string, and if that recursion succeeds, record the completed partition.

**python**

```python
def partition(s):
    result = []
    path = []

    def is_palindrome(sub):
        return sub == sub[::-1]

    def backtrack(start):
        if start == len(s):
            result.append(path[:])
            return
        for end in range(start + 1, len(s) + 1):
            candidate = s[start:end]
            if is_palindrome(candidate):                             # rechecked from scratch every single time
                path.append(candidate)
                backtrack(end)
                path.pop()

    backtrack(0)
    return result


if __name__ == "__main__":
    s = "aab"
    print(partition(s))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<String>> partition(String s) {
        List<List<String>> result = new ArrayList<>();
        backtrack(s, 0, new ArrayList<>(), result);
        return result;
    }

    void backtrack(String s, int start, List<String> path, List<List<String>> result) {
        if (start == s.length()) {
            result.add(new ArrayList<>(path));
            return;
        }
        for (int end = start + 1; end <= s.length(); end++) {
            String candidate = s.substring(start, end);
            if (isPalindrome(candidate)) {                                  // rechecked from scratch every single time
                path.add(candidate);
                backtrack(s, end, path, result);
                path.remove(path.size() - 1);
            }
        }
    }

    boolean isPalindrome(String s) {
        int left = 0, right = s.length() - 1;
        while (left < right) {
            if (s.charAt(left) != s.charAt(right)) return false;
            left++; right--;
        }
        return true;
    }

    public static void main(String[] args) {
        String s = "aab";
        Main solution = new Main();
        System.out.println(solution.partition(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPalindrome(const string& s) {
    int left = 0, right = (int)s.size() - 1;
    while (left < right) {
        if (s[left] != s[right]) return false;
        left++; right--;
    }
    return true;
}

void backtrack(const string& s, int start, vector<string>& path, vector<vector<string>>& result) {
    if (start == (int)s.size()) {
        result.push_back(path);
        return;
    }
    for (int end = start + 1; end <= (int)s.size(); end++) {
        string candidate = s.substr(start, end - start);
        if (isPalindrome(candidate)) {                                    // rechecked from scratch every single time
            path.push_back(candidate);
            backtrack(s, end, path, result);
            path.pop_back();
        }
    }
}

vector<vector<string>> partition(string s) {
    vector<vector<string>> result;
    vector<string> path;
    backtrack(s, 0, path, result);
    return result;
}

int main() {
    string s = "aab";
    vector<vector<string>> result = partition(s);
    for (auto& group : result) {
        cout << "[";
        for (auto& piece : group) cout << piece << " ";
        cout << "] ";
    }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Every possible end point for the next piece is tried in turn, so no valid way of cutting the current position is missed.
- The current path is built up and then popped after each recursive call returns, correctly restoring it before trying the next candidate end point.
- Reaching the end of the string is exactly when the current path represents one complete, fully verified partition, worth recording.

---

## 7. Analyze the Brute Force

Every possible cut sequence is explored, and only valid all palindrome partitions are recorded, so every correct answer is found.

> **Time and Space Complexity**
> 
> **Time:** O(n times 2 to the power n) in the worst case, since there can be exponentially many valid partitions, and checking each candidate substring for being a palindrome costs up to O(n).  
> **Space:** O(n), for the recursion stack and the current path being built.

**Limitation:** the exact same substring can get palindrome checked over and over again across many different branches of the recursion, since the same start and end positions recur constantly as different partitions are explored.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: every candidate substring is re-verified as a palindrome from scratch, even though the exact same substring boundaries are checked repeatedly across many different recursive branches.  
>   
> What the exponential output means for this problem: unlike a yes or no question, enumerating every valid partition cannot be avoided, so the real target for optimization is the redundant per-check work, not the branching itself.  
>   
> What a precomputed table fixes directly: a substring is a palindrome exactly when its endpoints match and its strictly smaller inner substring is also a palindrome, letting every substring's status be computed once, bottom up, from shorter to longer.  
>   
> The core idea: build the full palindrome table once before backtracking begins, then let every check during the search become an instant O(1) lookup instead of a fresh character by character scan.

Precompute a table once, up front, where isPalin[i][j] records whether the substring from i to j is a palindrome, filled using the fact that s[i..j] is a palindrome exactly when s[i] equals s[j] and the inner substring s[i+1..j-1] is also a palindrome. With this table ready, the backtracking search can check any candidate substring in O(1) instead of re-scanning it character by character every time.

---

## 9. Optimized Solution

Precompute every substring's palindrome status once, then backtrack using instant lookups.

### Dry run building the palindrome table for s = "aab"

| Substring | Is palindrome |
|---|---|
| "a" (index 0), "a" (index 1), "b" (index 2) | true, every single character is trivially one |
| "aa" (indices 0 to 1) | true, both characters match |
| "ab" (indices 1 to 2) | false, characters differ |
| "aab" (indices 0 to 2) | false, first and last characters differ |

![](../images/palindrome-partitioning/1784709273971-887597688.png)

*Optimized: precompute every substring's palindrome status once, then backtrack with instant lookups*

**python**

```python
def partition(s):
    n = len(s)
    is_palin = [[False] * n for _ in range(n)]
    for i in range(n):
        is_palin[i][i] = True
    for length in range(2, n + 1):
        for i in range(n - length + 1):
            j = i + length - 1
            if s[i] == s[j] and (length == 2 or is_palin[i + 1][j - 1]):
                is_palin[i][j] = True                                     # built from a smaller already known result

    result = []
    path = []

    def backtrack(start):
        if start == n:
            result.append(path[:])
            return
        for end in range(start, n):
            if is_palin[start][end]:                                       # instant lookup, no rescanning
                path.append(s[start:end + 1])
                backtrack(end + 1)
                path.pop()

    backtrack(0)
    return result


if __name__ == "__main__":
    s = "aab"
    print(partition(s))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<String>> partition(String s) {
        int n = s.length();
        boolean[][] isPalin = new boolean[n][n];
        for (int i = 0; i < n; i++) isPalin[i][i] = true;
        for (int length = 2; length <= n; length++) {
            for (int i = 0; i + length - 1 < n; i++) {
                int j = i + length - 1;
                if (s.charAt(i) == s.charAt(j) && (length == 2 || isPalin[i + 1][j - 1])) {
                    isPalin[i][j] = true;                                        // built from a smaller known result
                }
            }
        }
        List<List<String>> result = new ArrayList<>();
        backtrack(s, 0, isPalin, new ArrayList<>(), result);
        return result;
    }

    void backtrack(String s, int start, boolean[][] isPalin, List<String> path, List<List<String>> result) {
        if (start == s.length()) {
            result.add(new ArrayList<>(path));
            return;
        }
        for (int end = start; end < s.length(); end++) {
            if (isPalin[start][end]) {                                             // instant lookup, no rescanning
                path.add(s.substring(start, end + 1));
                backtrack(s, end + 1, isPalin, path, result);
                path.remove(path.size() - 1);
            }
        }
    }

    public static void main(String[] args) {
        String s = "aab";
        Main solution = new Main();
        System.out.println(solution.partition(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void backtrack(const string& s, int start, vector<vector<bool>>& isPalin,
                vector<string>& path, vector<vector<string>>& result) {
    if (start == (int)s.size()) {
        result.push_back(path);
        return;
    }
    for (int end = start; end < (int)s.size(); end++) {
        if (isPalin[start][end]) {                                               // instant lookup, no rescanning
            path.push_back(s.substr(start, end - start + 1));
            backtrack(s, end + 1, isPalin, path, result);
            path.pop_back();
        }
    }
}

vector<vector<string>> partition(string s) {
    int n = (int)s.size();
    vector<vector<bool>> isPalin(n, vector<bool>(n, false));
    for (int i = 0; i < n; i++) isPalin[i][i] = true;
    for (int length = 2; length <= n; length++) {
        for (int i = 0; i + length - 1 < n; i++) {
            int j = i + length - 1;
            if (s[i] == s[j] && (length == 2 || isPalin[i + 1][j - 1])) {
                isPalin[i][j] = true;                                              // built from a smaller known result
            }
        }
    }
    vector<vector<string>> result;
    vector<string> path;
    backtrack(s, 0, isPalin, path, result);
    return result;
}

int main() {
    string s = "aab";
    vector<vector<string>> result = partition(s);
    for (auto& group : result) {
        cout << "[";
        for (auto& piece : group) cout << piece << " ";
        cout << "] ";
    }
    cout << endl;
    return 0;
}
```

### Why This Works

This works because every substring's palindrome status depends only on strictly smaller, already computed substrings (its own endpoints and the inner substring one shorter on each side), so filling the table from the shortest substrings up to the full string guarantees every cell is correct by the time it is needed, and the backtracking search afterward never has to rescan a single character to check a candidate piece.

| Case | What Happens | Result |
|---|---|---|
| A substring's two endpoints match and its inner substring is already known to be a palindrome | The table marks this substring true | Longer palindromes are correctly built up from smaller verified ones |
| A substring's two endpoints do not match | The table marks this substring false immediately, with no need to check the inside at all | Non palindromic substrings are ruled out in constant time per entry |

> **Time and Space Complexity**
> 
> **Time:** O(n squared) to precompute the table, plus O(n times 2 to the power n) for the backtracking itself, which is inherent to the number of valid partitions that may need to be output.  
> **Space:** O(n squared) for the table, plus O(n) for the recursion stack.

---

## 10. Complexity Comparison

| Solution | Time | Space | Palindrome Checks | Interview Recommendation |
|---|---|---|---|---|
| Brute force (recheck every candidate) | O(n times 2 to the power n) | O(n) | Recomputed from scratch on every single occurrence | Correct, but repeats identical checks constantly. |
| Optimized (precomputed table) | O(n squared) plus O(n times 2 to the power n) | O(n squared) plus O(n) | Computed once, then looked up in O(1) every time | The expected answer, removing all redundant rechecking. |

---

## 11. Key Takeaways

Since the number of valid partitions can itself be exponential, backtracking is fundamentally unavoidable to enumerate all of them, so the real, meaningful optimization here is removing the redundant palindrome recomputation, not trying to beat the exponential enumeration itself.

### Common Mistakes

- Rechecking whether a substring is a palindrome from scratch inside the backtracking loop instead of precomputing it once, which multiplies an already expensive search by an extra factor of the string length.
- Forgetting to remove the most recently added piece from the current path before trying the next candidate end point, which corrupts every subsequent partition recorded.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A string of all the same character | Produces the maximum possible number of valid partitions, since every substring of it is a palindrome. |
| A single character string | Has exactly one valid partitioning, itself. |

### Interview Tips

Bring up the precomputed palindrome table proactively as soon as the brute force backtracking solution is working, since it is the expected natural follow up optimization for this exact problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid rechecking the same substring"**, think: precompute a full palindrome table once, then backtrack using instant lookups.  
> If the interviewer says **"can you avoid the exponential time entirely"**, think: no, since the number of valid partitions can itself be exponential, the output size alone forces that lower bound.  
> If the interviewer says **"what if you only needed the minimum number of cuts"**, think: that becomes Palindrome Partitioning II, solvable with a pure DP over minimum cuts instead of enumerating every partition.

### Interview Follow-up Questions

- Why can a substring's palindrome status always be computed from strictly smaller substrings?
- Why is the exponential time complexity here considered unavoidable, unlike in Wildcard Matching or Interleaving String?
- How would you adapt this approach to find only the minimum number of cuts needed, without enumerating every partition?
- How would you count the total number of valid partitions without generating each one explicitly?
- How would this approach change if pieces needed to be palindromes of at least a certain minimum length?

### Pattern Connections

- Longest Palindromic Substring, whose palindrome checking logic is the same underlying property, verified here for every possible substring instead of searched for the single longest one.
- Wildcard Matching and Interleaving String, whose 2D tables also eliminate redundant recomputation, though those problems only needed a single yes or no answer rather than a full enumeration.
- Any backtracking problem where the same candidate check recurs across many branches, where precomputing those checks once into a lookup table is a standard way to speed up the search without changing what it explores.

> **Complexity Summary**
> 
> Brute force: O(n times 2 to the power n) time, O(n) space. Optimized: O(n squared) time for precomputation plus O(n times 2 to the power n) for backtracking (inherent to the output size), O(n squared) space for the table.

---

## 12. Final Summary

- **Pattern:** backtracking to enumerate every valid cut sequence, sped up by a precomputed palindrome table for instant substring checks.
- **Core Idea:** a substring is a palindrome exactly when its endpoints match and its smaller inner substring is also one, so precomputing every substring's status once turns every check during backtracking into an instant lookup.
- **Time:** O(n times 2 to the power n) for the brute force, O(n squared) plus the same O(n times 2 to the power n) for the optimized approach.
- **Space:** O(n) for the brute force, O(n squared) plus O(n) for the optimized approach.
- **Most Important Observation:** when a problem's output size is itself exponential, the goal is not to beat that output size, but to eliminate wasted work performed while producing it.
- **Interview Difficulty:** the backtracking structure is standard; recognizing that the precomputed table, not a smarter search, is the real optimization is the key insight.
- **One line memory trick:** precompute every substring's palindrome status once, then let backtracking just look it up.

---

# Practice in the code editor

## Problem

Given a string s, partition s such that every substring of the partition is a palindrome. Return all possible palindrome partitioning of s.

A partitioning cuts s into one or more non-empty contiguous pieces that, read in order, spell s exactly. A palindrome is a string that reads the same forward and backward. Every single character is a palindrome, so splitting s into single characters is always one valid partitioning. Two partitionings are different when they cut s at different places.

Order of the answer: list the partitionings in the order produced by a depth-first backtracking search that starts at the beginning of s and, at every step, tries the shortest palindromic next piece first and longer ones after it. Equivalently, compare two partitionings by the length of their first piece (shorter first); if those are equal, by the length of their second piece, and so on.

Input format: A single line containing the string s.

Output format: Print each palindrome partitioning on its own line, with its pieces in order separated by single spaces, using the order described above.

## Examples

**Example 1**

```
Input:  s = "aab"
Output: [["a","a","b"],["aa","b"]]
```

Starting with the piece "a" gives a, a, b. Starting with "aa" gives aa, b. "aab" is not a palindrome, so there is no third partitioning. The partitioning with the shorter first piece comes first.
**Example 2**

```
Input:  s = "a"
Output: [["a"]]
```

A single character is a palindrome, so the only partitioning is the string itself.
**Example 3**

```
Input:  s = "aba"
Output: [["a","b","a"],["aba"]]
```

"ab" is not a palindrome, so after the first piece "a" the only option is a, b, a. The whole string "aba" is a palindrome, which gives the one-piece partitioning, listed last because its first piece is the longest.

## Constraints

- `1 <= s.length <= 16`
- `s contains only lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

This is a backtracking problem: try every possible length for the first piece, and if it's a palindrome, recurse on what remains.

</details>

<details><summary>Hint 2</summary>

At each recursive step, try every possible next cut point, from the shortest possible next substring to the longest, checking whether that substring is a palindrome before recursing further.

</details>

<details><summary>Hint 3</summary>

Precomputing which substrings of s are palindromes (in a lookup table built once) avoids re-checking the same substring for being a palindrome across many different recursive branches.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

    // Write your solution here.
    // Print every palindrome partitioning of s, one partitioning per line,
    // its substrings space-separated, in the order found by trying the
    // shortest first substring first at each step.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();

        // Write your solution here.
        // Print every palindrome partitioning of s, one partitioning per line,
        // its substrings space-separated, in the order found by trying the
        // shortest first substring first at each step.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print every palindrome partitioning of s, one partitioning per line,
    # its substrings space-separated, in the order found by trying the
    # shortest first substring first at each step.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print every palindrome partitioning of s, one partitioning per line,
// its substrings space-separated, in the order found by trying the
// shortest first substring first at each step.

```

## Sample test cases

**Test 1**

Input:

```
aab
```

Expected output:

```
a a b
aa b
```
**Test 2**

Input:

```
a
```

Expected output:

```
a
```

