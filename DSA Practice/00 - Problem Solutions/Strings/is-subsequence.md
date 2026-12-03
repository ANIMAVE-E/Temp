# Is Subsequence

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: strings, two-pointers, binary-search · Category: Strings

> Brute force to optimized: recursive matching versus an iterative two pointer scan versus binary search for many queries.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/is-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/is-subsequence

## 1. Problem Statement

**Problem Summary:** Given two strings s and t, return true if s is a subsequence of t, meaning every character of s appears in t in the same order, though not necessarily right next to each other.

![](../images/is-subsequence/1784799970788-595705759.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return true if every character of s appears in t in order, though not necessarily contiguously. |
| Input | s and t, two strings, with t typically much longer than s. |
| Output | A single boolean, true if s is a subsequence of t. |
| Constraints | 0 <= s.length <= 100000, 0 <= t.length <= 10000000, both strings consist of lowercase English letters. |
| Requirements | Characters of s must appear in t in the same relative order; skipping characters of t is always allowed, going backward is never allowed. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A same direction two pointer scan, further optimized with binary search over precomputed letter positions for repeated queries. |
| Difficulty | Beginner |
| Tags | Strings, Two Pointers, Binary Search |
| Interview Focus | Recognizing this as a forward only, never backward, matching scan, and knowing the standard "many queries against one fixed t" follow up. |

---

## 3. Understand the Problem

Given two strings **s** and **t**, return true if s is a subsequence of t, meaning every character of s appears in t in the same order, though not necessarily right next to each other.

> **Analogy: Spelling a Word by Skipping Letters on a Sign**
> 
> Like spelling out a short word by pointing at letters on a long storefront sign, moving only left to right and allowed to skip over any letters that are not needed, but never allowed to go backward.

![](../images/is-subsequence/1784664936349-305775855.png)

*Every character of the shorter string must appear, in order, somewhere in the longer one*

---

## 4. Understand with Examples

### Example: s = "abc", t = "ahbgdc"

| Step | Result | Why |
|---|---|---|
| a matches at position 0, b matches at position 2, c matches at position 5 | all in increasing order | each match happens strictly after the previous one, satisfying the order requirement |
| Answer | true | every character of s was found in t in the correct order |

### Example: s = "axc", t = "ahbgdc"

| Step | Result | Why |
|---|---|---|
| a matches at position 0, but no x appears anywhere after it in t | the sequence breaks | t simply does not contain the letter x at all |
| Answer | false | a required character is entirely missing from t |

### Edge case: s is an empty string

An empty string requires nothing to be matched at all, so it is trivially a subsequence of any string, including another empty one, giving **true**.

---

## 5. How Should We Think?

It helps to ask whether the recursive structure of the brute force is really doing anything that a simple forward scan could not.

> 💡 **How Should We Think?**
> 
> Observation 1: The recursive brute force correctly matches s against t one character at a time, but recursion adds call stack overhead for logic that only ever moves forward through both strings, never backward and never revisiting a position.  
>   
> Observation 2: This is a same direction two pointer scan, distinct from the two pointers converging from opposite ends seen in Three Sum and Trapping Rain Water. Here, one pointer sweeps through t unconditionally while the other advances through s only when a match happens, so rewriting the recursion as a simple iterative loop changes nothing about the logic.  
>   
> Observation 3: This single query approach is already optimal for checking one pair of strings, but a well known follow up asks whether the same long t needs to be checked against many different short query strings, and rescanning all of t for every single query wastes the fact that t itself never changes between queries.  
>   
> Observation 4: Precomputing, once, a sorted list of positions for every letter in t turns each new query into a sequence of binary searches, jumping directly to the next valid occurrence of each needed letter after the previous match, confirmed by tracing s equal to "abc" against t equal to "ahbgdc" through both the two pointer scan and the binary search index to the identical answer, true.

Recognizing that this scan only ever moves forward is what allows the recursion to become a simple loop, and recognizing that t stays fixed across repeated queries is what justifies precomputing a position index once instead of rescanning t every time.

---

## 6. Brute Force Solution

Recursively try to match the first character of s somewhere in t, then recursively check whether the rest of s is a subsequence of whatever remains of t after that match.

### Step by step algorithm

- If s is empty, it is always a subsequence, return true.
- If t is empty but s is not, return false.
- If the first characters of s and t match, recurse on the rest of both strings.
- Otherwise, recurse on all of s against the rest of t, skipping this character of t.

**python**

```python
def is_subsequence(s, t, i=0, j=0):
    if i == len(s):
        return True                                             # every character of s has already been matched
    if j == len(t):
        return False                                              # ran out of t before matching all of s
    if s[i] == t[j]:
        return is_subsequence(s, t, i + 1, j + 1)                    # matched, advance both
    return is_subsequence(s, t, i, j + 1)                             # no match here, only advance through t


if __name__ == "__main__":
    s = "abc"
    t = "ahbgdc"
    print(is_subsequence(s, t))
```

**java**

```java
public class Main {
    boolean isSubsequence(String s, String t) {
        return isSubsequenceHelper(s, t, 0, 0);
    }

    boolean isSubsequenceHelper(String s, String t, int i, int j) {
        if (i == s.length()) return true;                             // every character of s has already been matched
        if (j == t.length()) return false;                              // ran out of t before matching all of s
        if (s.charAt(i) == t.charAt(j)) {
            return isSubsequenceHelper(s, t, i + 1, j + 1);                 // matched, advance both
        }
        return isSubsequenceHelper(s, t, i, j + 1);                          // no match here, only advance through t
    }

    public static void main(String[] args) {
        String s = "abc";
        String t = "ahbgdc";
        Main solution = new Main();
        System.out.println(solution.isSubsequence(s, t));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isSubsequenceHelper(const string& s, const string& t, int i, int j) {
    if (i == (int)s.size()) return true;                            // every character of s has already been matched
    if (j == (int)t.size()) return false;                             // ran out of t before matching all of s
    if (s[i] == t[j]) {
        return isSubsequenceHelper(s, t, i + 1, j + 1);                    // matched, advance both
    }
    return isSubsequenceHelper(s, t, i, j + 1);                             // no match here, only advance through t
}

bool isSubsequence(string s, string t) {
    return isSubsequenceHelper(s, t, 0, 0);
}

int main() {
    string s = "abc";
    string t = "ahbgdc";
    cout << (isSubsequence(s, t) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- The two base cases, s exhausted or t exhausted, are checked first, since they immediately resolve the answer without any further comparison.
- A matching pair of characters advances both pointers together, since that character of s has now been satisfied and should not be considered again.
- A non matching pair only advances the pointer into t, since s must still wait for its current character to be found somewhere later.

---

## 7. Analyze the Brute Force

Every character of s is matched against t in order without ever going backward, so this correctly determines whether s is a subsequence.

> **Time and Space Complexity**
> 
> **Time:** O(m), where m is the length of t, since each recursive call advances the position in t by one.  
> **Space:** O(m), for the recursion call stack in the worst case, since no character of s ever matches.

**Limitation:** recursion adds call stack overhead and risks a stack overflow on very long strings, when the exact same logic can be expressed as a simple iterative loop instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: the recursion never revisits a position or moves backward, so its call stack overhead is pure cost with no benefit over a plain loop.  
>   
> What an iterative two pointer scan fixes directly: the same forward only logic, expressed as a single loop over t with a second index into s, removes the recursion stack entirely.  
>   
> What if this exact check needs to run many times against the same fixed t: rescanning all of t for every new query string wastes the fact that t's letter positions never change between queries.  
>   
> The core idea: for a single query, a simple two pointer loop is already optimal; for many queries against the same t, precompute a sorted position list per letter once, then binary search within it for each query instead of rescanning t.

Replace the recursion with two simple pointers, one for s and one for t, both starting at the beginning. Walk the pointer through t one step at a time; whenever the characters at both pointers match, advance the s pointer as well. If the s pointer reaches the end of s, every character has been matched in order.

---

## 9. Optimized Solution

A single iterative pass with two pointers, advancing through t always, and through s only on a match.

### Dry run for s = "abc", t = "ahbgdc"

| t pointer | t character | s pointer | s character needed | Action |
|---|---|---|---|---|
| 0 | a | 0 | a | match, advance both pointers |
| 1 | h | 1 | b | no match, advance only t pointer |
| 2 | b | 1 | b | match, advance both pointers |
| 3 | g | 2 | c | no match, advance only t pointer |
| 4 | d | 2 | c | no match, advance only t pointer |
| 5 | c | 2 | c | match, advance both pointers, s pointer now at the end |

![](../images/is-subsequence/1784664937877-421286786.png)

*Optimized: two pointers, advancing through t always, and through s only on a match*

**python**

```python
def is_subsequence(s, t):
    i = 0
    for ch in t:
        if i < len(s) and s[i] == ch:
            i += 1                                                # matched this character of s, move to the next
    return i == len(s)


if __name__ == "__main__":
    s = "abc"
    t = "ahbgdc"
    print(is_subsequence(s, t))
```

**java**

```java
public class Main {
    boolean isSubsequence(String s, String t) {
        int i = 0;
        for (int j = 0; j < t.length() && i < s.length(); j++) {
            if (s.charAt(i) == t.charAt(j)) {
                i++;                                                     // matched this character of s, move to the next
            }
        }
        return i == s.length();
    }

    public static void main(String[] args) {
        String s = "abc";
        String t = "ahbgdc";
        Main solution = new Main();
        System.out.println(solution.isSubsequence(s, t));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isSubsequence(string s, string t) {
    int i = 0;
    for (int j = 0; j < (int)t.size() && i < (int)s.size(); j++) {
        if (s[i] == t[j]) {
            i++;                                                       // matched this character of s, move to the next
        }
    }
    return i == (int)s.size();
}

int main() {
    string s = "abc";
    string t = "ahbgdc";
    cout << (isSubsequence(s, t) ? "true" : "false") << endl;
    return 0;
}
```

### Why This Works

This works because advancing the s pointer only on a match guarantees every character of s is matched to a position in t strictly after the previous match, which is exactly the definition of appearing in order, and reaching the end of s proves every one of its characters was successfully located that way.

| Case | What Happens | Result |
|---|---|---|
| The current character of t matches the character s is currently waiting for | The s pointer advances to look for the next character | One more character of s is confirmed to appear in the correct order |
| The s pointer reaches the end of s before t is fully scanned | The loop can stop early, or simply finish, since the answer is already determined | Every character of s has been matched, so the result is true |

> **Time and Space Complexity**
> 
> **Time:** O(m), a single pass through t.  
> **Space:** O(1), only the two pointers are kept, no recursion stack.

---

## 10. Further Optimization: Binary Search for Many Queries

If this check needs to be repeated for many different short strings against the same long string t, precompute, for every letter of the alphabet, a sorted list of every index in t where that letter appears. Then for each character of a query string s, instead of scanning forward through t, binary search within that letter's index list for the smallest position strictly after the previous match, jumping there directly. This turns each individual query into O(length of s times log of length of t) instead of O(length of t), which is a large win when there are many queries to answer against the same fixed t.

### Dry run for t = "ahbgdc", query s = "abc"

| Character needed | Precomputed positions in t | Binary search for the first position after the last match | New match position |
|---|---|---|---|
| a | [0] | search after position -1 | 0 |
| b | [2] | search after position 0 | 2 |
| c | [5] | search after position 2 | 5 |

![](../images/is-subsequence/1784664939555-376021060.png)

*Further optimization: precomputed positions per letter, binary search for the next valid spot*

**python**

```python
from bisect import bisect_right
from collections import defaultdict

def build_index(t):
    positions = defaultdict(list)
    for idx, ch in enumerate(t):
        positions[ch].append(idx)                                # every index where this letter appears in t
    return positions

def is_subsequence_query(s, positions):
    last_match = -1
    for ch in s:
        candidates = positions.get(ch, [])
        idx = bisect_right(candidates, last_match)                  # first position strictly after the last match
        if idx == len(candidates):
            return False
        last_match = candidates[idx]
    return True


if __name__ == "__main__":
    t = "ahbgdc"
    s = "abc"
    index = build_index(t)
    print(is_subsequence_query(s, index))
```

**java**

```java
import java.util.*;

public class Main {
    Map<Character, List<Integer>> buildIndex(String t) {
        Map<Character, List<Integer>> positions = new HashMap<>();
        for (int idx = 0; idx < t.length(); idx++) {
            positions.computeIfAbsent(t.charAt(idx), k -> new ArrayList<>()).add(idx); // every index for this letter
        }
        return positions;
    }

    boolean isSubsequenceQuery(String s, Map<Character, List<Integer>> positions) {
        int lastMatch = -1;
        for (char ch : s.toCharArray()) {
            List<Integer> candidates = positions.getOrDefault(ch, Collections.emptyList());
            int idx = upperBound(candidates, lastMatch);                    // first position strictly after the last match
            if (idx == candidates.size()) return false;
            lastMatch = candidates.get(idx);
        }
        return true;
    }

    int upperBound(List<Integer> list, int value) {
        int lo = 0, hi = list.size();
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (list.get(mid) <= value) lo = mid + 1; else hi = mid;
        }
        return lo;
    }

    public static void main(String[] args) {
        String t = "ahbgdc";
        String s = "abc";
        Main solution = new Main();
        Map<Character, List<Integer>> index = solution.buildIndex(t);
        System.out.println(solution.isSubsequenceQuery(s, index));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

unordered_map<char, vector<int>> buildIndex(const string& t) {
    unordered_map<char, vector<int>> positions;
    for (int idx = 0; idx < (int)t.size(); idx++) {
        positions[t[idx]].push_back(idx);                                // every index where this letter appears in t
    }
    return positions;
}

bool isSubsequenceQuery(const string& s, unordered_map<char, vector<int>>& positions) {
    int lastMatch = -1;
    for (char ch : s) {
        auto& candidates = positions[ch];
        auto it = upper_bound(candidates.begin(), candidates.end(), lastMatch); // first position after the last match
        if (it == candidates.end()) return false;
        lastMatch = *it;
    }
    return true;
}

int main() {
    string t = "ahbgdc";
    string s = "abc";
    auto index = buildIndex(t);
    cout << (isSubsequenceQuery(s, index) ? "true" : "false") << endl;
    return 0;
}
```

### Code walkthrough

- The index is built once, up front, storing every position where each letter occurs in t, in already sorted order since positions are appended as t is scanned left to right.
- For each character needed by a query, binary search finds the first stored position strictly greater than the previous match, jumping directly there instead of scanning every character in between.
- If no such position exists for a needed letter, the query fails immediately, since that letter cannot be found anywhere after the required point.

> **Time and Space Complexity**
> 
> **Time:** O(m) once to build the index, then O(length of s times log m) per query.  
> **Space:** O(m), for the precomputed position lists.

---

## 11. Complexity Comparison

| Solution | Time | Space | Best For | Interview Recommendation |
|---|---|---|---|---|
| Brute force (recursive matching) | O(m) | O(m) recursion stack | Illustrating the logic only | Correct, but recursion overhead is unnecessary here. |
| Optimized (iterative two pointers) | O(m) | O(1) | A single query | The expected answer for one comparison. |
| Further optimized (binary search index) | O(m) to build, O(length of s times log m) per query | O(m) | Many queries against the same fixed t | The right answer when this check repeats many times. |

---

## 12. Key Takeaways

The two pointer approach is already optimal for answering a single query, but this problem's well known follow up (many short strings checked against one long, fixed string) rewards precomputing structure once up front rather than rescanning the long string from scratch for every query.

### Common Mistakes

- Advancing the s pointer even when the characters do not match, which breaks the order requirement entirely.
- Rebuilding the per letter position index for every single query when many queries share the same t, wasting the whole point of precomputing it once.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An empty s | Always a subsequence. |
| s longer than t | Can never be a subsequence and can be rejected immediately as a quick early exit. |

### Interview Tips

Bring up the many queries follow up proactively, since it is the standard way this exact problem gets extended in interviews, and shows awareness of amortizing repeated work.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"what if you had to check this many times against the same t"**, think: precompute a sorted position list per letter, then binary search per query.  
> If the interviewer says **"can you avoid recursion"**, think: the same forward only logic rewrites directly as an iterative two pointer loop.  
> If the interviewer says **"what if s were longer than t"**, think: an immediate false, s cannot possibly be a subsequence of something shorter than itself.

### Interview Follow-up Questions

- Why can the recursive solution be rewritten as an iterative loop with no change in logic?
- Why does precomputing letter positions in t only help when there are many queries, not just one?
- How would you find the length of the longest common subsequence instead of just checking one specific candidate?
- How would this approach change if t itself could be modified between queries?
- How would you check whether s is a subsequence of t if characters could also be case insensitive?

### Pattern Connections

- Three Sum and Trapping Rain Water, whose two pointers converge from opposite ends, a different shape from the same direction sweep used here.
- Find Minimum in Rotated Sorted Array and Sqrt(x), whose binary search eliminates half a search space per step, the same tool reused here to jump to the next valid letter position.
- Any "one long fixed reference checked against many short queries" problem, where precomputing a lookup structure once is almost always worth the upfront cost.

> **Complexity Summary**
> 
> Brute force (recursive): O(m) time, O(m) recursion stack space. Optimized (two pointers): O(m) time, O(1) space. Further optimized (many queries): O(m) time to build the index once, O(length of s times log m) per query after that.

---

## 13. Final Summary

- **Pattern:** a same direction two pointer scan, further optimized with binary search over precomputed letter positions for repeated queries.
- **Core Idea:** advance through t always, and through s only on a match, and every character of s reaching a match proves the whole string appears in order; for many queries against a fixed t, precompute letter positions once and binary search per query instead.
- **Time:** O(m) for both the brute force and single query optimized versions, O(m) to build plus O(length of s times log m) per query for the further optimized version.
- **Space:** O(m) recursion stack for the brute force, O(1) for the iterative version, O(m) for the precomputed index.
- **Most Important Observation:** a forward only, never backward matching scan needs no recursion at all, and a fixed reference string checked repeatedly is worth indexing once.
- **Interview Difficulty:** the single query solution is straightforward; proactively raising and solving the many queries follow up is what shows real depth.
- **One line memory trick:** sweep t always, advance s only on a match; for many queries, binary search a precomputed position index instead.

---

# Practice in the code editor

## Problem

Given two strings s and t, return true if s is a subsequence of t, or false otherwise.

A subsequence of a string is a new string that is formed from the original string by deleting some (can be none) of the characters without disturbing the relative positions of the remaining characters. (i.e., "ace" is a subsequence of "abcde" while "aec" is not).

Notes:
- The empty string is a subsequence of every string, so the answer is true when s is empty.
- Each character of t can be used for at most one character of s.

Follow-up: suppose there are lots of incoming s, say s1, s2, ..., sk where k >= 10^9, and you want to check one by one to see if t has its subsequence. In this scenario, how would you change your code?

Input format: the first line contains s and the second line contains t. A line is empty when its string is empty.

Output format: print true if s is a subsequence of t, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "abc", t = "ahbgdc"
Output: true
```

a, b and c appear in t in the same relative order, at positions 0, 2 and 5.
**Example 2**

```
Input:  s = "axc", t = "ahbgdc"
Output: false
```

t has no 'x', so s cannot be formed from t.

## Constraints

- `0 <= s.length <= 100`
- `0 <= t.length <= 10^4`
- `s and t consist only of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

You don't need to find every possible way to match s inside t; a single greedy left-to-right scan is enough.

</details>

<details><summary>Hint 2</summary>

Walk through t once, and whenever the current character of t matches the next unmatched character of s, advance your position in s.

</details>

<details><summary>Hint 3</summary>

s is a subsequence of t exactly when you reach the end of s before (or exactly as) you finish scanning t.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s, t;
    cin >> s >> t;

    // Write your solution here.
    // Print "true" if s is a subsequence of t, otherwise print "false".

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
        String t = sc.next();

        // Write your solution here.
        // Print "true" if s is a subsequence of t, otherwise print "false".
    }
}

```

**python**

```python
def main():
    s = input().strip()
    t = input().strip()

    # Write your solution here.
    # Print "true" if s is a subsequence of t, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const t = data[1];

// Write your solution here.
// Print "true" if s is a subsequence of t, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
abc
ahbgdc
```

Expected output:

```
true
```
**Test 2**

Input:

```
axc
ahbgdc
```

Expected output:

```
false
```

