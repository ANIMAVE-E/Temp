# Camelcase Matching

Difficulty: **Beginner** · Level 3 · 8 min read · Tags: trie, two pointers, string · Category: Tries

> Brute force to optimized: branching over insertion choices versus a single greedy two-pointer pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/camelcase-matching  
Code editor: https://algorithmxlr8.io/solve-dsa/camelcase-matching

## 1. Problem Statement

**Problem Summary:** Given an array of query strings and a pattern string, a query matches the pattern if a sequence of lowercase letters can be inserted (possibly none) at any positions in pattern to make it equal to the query. Return a boolean array indicating which queries match.

![](../images/camelcase-matching/1785429180549-399461765.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | queries array, pattern string |
| Output | Boolean array, true where inserting only lowercase letters into pattern can produce the query |
| Key Insight | Every uppercase letter in the query MUST appear in pattern, in the same relative order; lowercase letters can be freely inserted anywhere |
| Constraints | Up to 100 queries and pattern length up to 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Insert lowercase letters to transform pattern into query" | A two-pointer greedy walk: consume query characters one at a time, only requiring the pattern pointer to advance on a match |
| "Uppercase letters are special (camelCase boundaries)" | Any uppercase letter in the query that fails to match the current pattern character immediately disqualifies the query |

---

## 3. Understand the Problem

Walking through the query character by character with a separate pointer into pattern: whenever the query character equals the current pattern character, advance both pointers (consuming a "kept" letter). Otherwise, if the query character is lowercase, it is simply an inserted letter, skip it (advance only the query pointer). But if the query character is UPPERCASE and does not match, the query cannot possibly be formed this way, since uppercase letters can never be "inserted", only kept from pattern.

> **Analogy: Checking If a Word Could Have Been Abbreviated**
> 
> Picture checking if a full compound word could have been abbreviated down to a shorter capitalized code by only ever dropping lowercase letters. Any uppercase letter in the full word must appear, in order, within the abbreviation; any lowercase letter can be freely dropped without consequence.

![](../images/camelcase-matching/1785429182428-366702304.png)

*Lowercase query letters can be freely skipped; uppercase query letters must match the next pattern character*

---

## 4. Understand with Examples

### Example: queries = ["FooBar", "FooBarTest", "FootBall", "FrameBuffer", "ForceFeedBack"], pattern = "FB"

Result: [true,false,true,true,false]. "FooBar" matches (F, then oo skipped, B, then ar skipped, fully consuming pattern "FB"). "FooBarTest" fails since after consuming "FB" fully, the remaining uppercase "T" in "Test" has no more pattern characters to match. "FrameBuffer" matches similarly to "FooBar".

---

## 5. How Should We Think?

Before trying every possible way to insert lowercase letters into pattern (an exponential search), notice that since insertions can ONLY be lowercase letters, a single greedy left-to-right walk suffices: there is never a choice to make, since an uppercase query letter has exactly one valid interpretation (it must match the current pattern character) and a lowercase one has exactly one valid interpretation too (it is always safe to treat as inserted, UNLESS greedily matching it against pattern would be needed, which the greedy match-when-equal rule naturally handles).

> 💡 **Building the Intuition**
> 
> Observation 1: The only characters that can be freely inserted into pattern to form the query are LOWERCASE letters; pattern's own characters (which may include uppercase or lowercase) must all appear in the query, in order.  
>   
> Observation 2: Walking the query left to right with a pattern pointer, whenever the current query character equals the current pattern character, it is safe (and necessary, to keep pace) to advance the pattern pointer too.  
>   
> Observation 3: If the query character does not match the current pattern character, it can only be a valid insertion if it is lowercase; if it is uppercase, the query is impossible to form.  
>   
> Observation 4: The query matches overall if and only if, after processing every query character this way, the pattern pointer has advanced all the way to the end of pattern (every pattern character was successfully matched).

This leads to a single-pass two-pointer greedy walk per query: advance the pattern pointer on a match, reject immediately on an unmatched uppercase letter, and check the pattern pointer reached the end.

---

## 6. Brute Force Solution

Conceptually, try every possible subsequence-based way of inserting lowercase letters into pattern and check if any produces the exact query string.

**python**

```python
def is_match_brute(query, pattern):
    # Conceptually: try every way of choosing positions in query that
    # correspond to pattern's characters (a subsequence match), then verify
    # every OTHER character in query is lowercase. This still needs a pass
    # deciding which characters correspond to pattern, effectively the same
    # greedy walk, just framed as an exhaustive subsequence search.
    def backtrack(qi, pi):
        if pi == len(pattern):
            return all(c.islower() for c in query[qi:])
        if qi == len(query):
            return False
        if query[qi] == pattern[pi]:
            if backtrack(qi + 1, pi + 1):                       # try consuming this as a pattern match
                return True
        if query[qi].islower():
            return backtrack(qi + 1, pi)                          # try skipping this as an insertion
        return False
    return backtrack(0, 0)
```

**java**

```java
// Conceptually: exhaustively try, for each query character, whether it
// corresponds to the current pattern character or is a freely inserted
// lowercase letter, branching at each decision point. Correct, but this
// branching is unnecessary since the choice is always forced (greedy).
```

### Why the code is written this way

- Branching at every character to try both interpretations implements the definition directly.
- This branching is unnecessary: matching greedily whenever possible is always at least as good as skipping, since pattern must be matched in order and skipping a matchable character can only delay progress.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2 raised to the query length) worst case for the branching backtrack.  
> **Space:** O(query length) recursion depth.

**Limitation:** a single greedy two-pointer pass removes the branching entirely, since the correct choice at each character is always determined.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Walk query with a pointer i and track a separate pattern pointer starting at 0. For each character in query: if the pattern pointer is not past the end AND the query character equals pattern at the pattern pointer, advance the pattern pointer (a kept, matched character). Otherwise, if the query character is uppercase, the query cannot match, return false immediately. Otherwise (lowercase, unmatched), simply continue (it is a valid insertion). After the full walk, the query matches if and only if the pattern pointer reached the end of pattern.

Greedily match query characters against pattern in one linear pass; uppercase mismatches immediately disqualify the query.

---

## 9. Optimized Solution

### Dry run for query = "FooBar", pattern = "FB"

| Query char | Pattern pointer before | Action |
|---|---|---|
| F | 0 (F) | Matches, advance pattern pointer to 1 |
| o | 1 (B) | Lowercase, does not match B, skip (insertion) |
| o | 1 (B) | Same, skip |
| B | 1 (B) | Matches, advance pattern pointer to 2 (end) |
| a, r | 2 (end) | Both lowercase, skip; pattern pointer already at end, MATCH |

**python**

```python
def is_match(query, pattern):
    i = 0                                                       # pattern pointer
    for c in query:
        if i < len(pattern) and pattern[i] == c:
            i += 1                                                # matched, advance pattern pointer
        elif c.isupper():
            return False                                            # uppercase must match, cannot be inserted
    return i == len(pattern)                                     # pattern fully consumed?

def camel_match(queries, pattern):
    return [is_match(q, pattern) for q in queries]
```

**java**

```java
public class Main {
    static boolean isMatch(String query, String pattern) {
        int i = 0;                                                    // pattern pointer
        for (char c : query.toCharArray()) {
            if (i < pattern.length() && pattern.charAt(i) == c) {
                i++;                                                     // matched, advance pattern pointer
            } else if (Character.isUpperCase(c)) {
                return false;                                              // uppercase must match, cannot be inserted
            }
        }
        return i == pattern.length();                                 // pattern fully consumed?
    }

    static boolean[] camelMatch(String[] queries, String pattern) {
        boolean[] res = new boolean[queries.length];
        for (int k = 0; k < queries.length; k++) res[k] = isMatch(queries[k], pattern);
        return res;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isMatch(const string& query, const string& pattern) {
    int i = 0;                                                     // pattern pointer
    for (char c : query) {
        if (i < (int)pattern.size() && pattern[i] == c) {
            i++;                                                       // matched, advance pattern pointer
        } else if (isupper(c)) {
            return false;                                                // uppercase must match, cannot be inserted
        }
    }
    return i == (int)pattern.size();                                // pattern fully consumed?
}

vector<bool> camelMatch(vector<string>& queries, string pattern) {
    vector<bool> res;
    for (auto& q : queries) res.push_back(isMatch(q, pattern));
    return res;
}
```

### Why This Works

Since only lowercase letters may be freely inserted, matching greedily whenever the current query character equals the current pattern character is always correct: there is never a benefit to skipping a matchable character, since pattern's remaining characters must still all be matched later in the same order regardless. Any uppercase character that fails to match immediately proves the query is impossible, since it cannot have been inserted.

> **Time and Space Complexity**
> 
> **Time:** O(total characters across all queries).  
> **Space:** O(1) extra per query beyond the output array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Branching backtrack over insertion choices | O(2^query length) worst case | O(query length) | Correct, but exponential and unnecessary. |
| Greedy two-pointer walk | O(total characters) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Camelcase Matching is a clean greedy two-pointer problem once the key rule is spotted: uppercase letters are non-negotiable, lowercase letters are always safely skippable when unmatched.

### Common Mistakes

- Treating this as requiring backtracking or dynamic programming when a single greedy pass is fully sufficient and provably correct.
- Forgetting to check that the pattern pointer reached the very END of pattern, not just that no mismatch occurred.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Query equals pattern exactly | Matches trivially. |
| Query is missing an uppercase letter present in pattern | Never matches, the pattern pointer cannot reach the end. |

### Interview Tips

Explicitly stating "uppercase must match, lowercase can always be skipped, so there is never an actual choice to make" justifies why a greedy single pass (no backtracking) is provably correct.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"insert lowercase letters to transform one string into another"**, think: a greedy two-pointer walk where only uppercase mismatches are fatal.

### Interview Follow-up Questions

- How would this change if BOTH uppercase and lowercase letters could be freely inserted (a simple subsequence check)?

### Pattern Connections

- Is Subsequence, a closely related two-pointer greedy matching problem.

> **Complexity Summary**
> 
> The branching backtrack approach costs O(2^query length) worst case; the greedy two-pointer approach costs O(total characters), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** greedy two-pointer matching with a special rule for uppercase characters.
- **Core Idea:** uppercase query letters must match pattern exactly and in order; lowercase letters can always be treated as free insertions when unmatched.
- **Time:** O(2^query length) worst case for the brute force, O(total characters) for the greedy approach.
- **Space:** O(query length) recursion depth for the brute force, O(1) extra for the greedy approach.
- **Most Important Observation:** there is never an actual branching decision, the greedy match-when-possible rule is always correct.
- **Interview Difficulty:** a clean, quick greedy two-pointer problem.
- **One line memory trick:** uppercase must match, lowercase always slides through.

---

# Practice in the code editor

## Problem

Given an array of strings queries and a string pattern, return a boolean array answer where answer[i] is true if queries[i] matches pattern, and false otherwise.

A query word queries[i] matches pattern if you can insert lowercase English letters into the pattern so that it equals the query. You may insert each character at any position and you may not insert any characters.

In other words, the pattern must appear in the query as a subsequence (same letters in the same order, with the same case), and every letter of the query that is not used by the pattern must be lowercase. An extra uppercase letter in the query that the pattern does not account for makes it fail. Inserting no characters at all is allowed, so a query equal to the pattern matches.

Input format: the first line contains an integer n, the number of queries. Each of the next n lines contains one query. The last line contains the pattern.

Output format: print n lines; line i is true if queries[i] matches the pattern, otherwise false.

## Examples

**Example 1**

```
Input:  queries = ["FooBar","FooBarTest","FootBall","FrameBuffer","ForceFeedBack"], pattern = "FB"
Output: [true,false,true,true,false]
```

"FooBar" can be generated like this "F" + "oo" + "B" + "ar". "FootBall" can be generated like this "F" + "oot" + "B" + "all". "FrameBuffer" can be generated like this "F" + "rame" + "B" + "uffer". "FooBarTest" has an extra uppercase T and "ForceFeedBack" has an extra uppercase F, which cannot be inserted, so they do not match.

## Constraints

- `1 <= pattern.length, queries.length <= 100`
- `1 <= queries[i].length <= 100`
- `queries[i] and pattern consist of English letters`

## Hints

<details><summary>Hint 1</summary>

Walk query with a separate pattern pointer.

</details>

<details><summary>Hint 2</summary>

On a match, advance the pattern pointer.

</details>

<details><summary>Hint 3</summary>

On an unmatched UPPERCASE query character, fail immediately; lowercase can be skipped.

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
5
FooBar
FooBarTest
FootBall
FrameBuffer
ForceFeedBack
FB
```

Expected output:

```
true
false
true
true
false
```

