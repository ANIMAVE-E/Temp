# Number of Good Ways to Split a String

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: strings, hash table, prefix sums · Category: Hash Tables

> Brute force to optimized: counting distinct letters of both halves for every split versus moving the split point once while updating counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-good-ways-to-split-a-string  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-good-ways-to-split-a-string

## 1. Problem Statement

**Problem Summary:** Split s into a non-empty left part and a non-empty right part. Count the split positions where both parts contain the same number of distinct letters.

| Aspect | Detail |
|---|---|
| Input | A string s of lowercase letters |
| Output | The number of good splits |
| Key Insight | Moving the split right moves one character between the parts, so distinct counts update in O(1) |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every split position of a string | Prefix and suffix information |
| Number of distinct letters | Frequency array or hash map |
| Length up to 10^5 | O(n) or O(26n), not O(n^2) |

---

## 3. Understand the Problem

There are n - 1 places to cut the string. For a cut after index i, the left part is s[0..i] and the right part is s[i+1..n-1]. The cut is good when both parts have the same number of distinct letters. We need to evaluate all n - 1 cuts quickly. The left distinct count can only grow as the cut moves right, and the right distinct count can only shrink.

> **Analogy: Moving Books Between Shelves**
> 
> All books start on the right shelf, grouped by colour. You move books one at a time to the left shelf. A colour appears on the left shelf the first time you move a book of it, and disappears from the right shelf when you move its last book. After each move you just compare how many colours each shelf has.

---

## 4. Understand with Examples

### Example: s = "aacaba"

The right part starts with a:4, c:1, b:1, so 3 distinct. Moving a, a keeps left 1 and right 3. Moving c makes left 2 and right 2 (good). Moving a keeps left 2 and right 2 (good). Moving b makes left 3 and right 1. Answer 2.

### Example: s = "abcd"

Distinct counts per cut are (1,3), (2,2), (3,1). Only the middle cut is good. Answer 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: When a character moves from right to left, the left distinct count goes up by one only if the character was not on the left before.  
>   
> Observation 2: The right distinct count goes down by one only if that was the last copy of the character on the right.  
>   
> Observation 3: So a frequency count for the right and a seen set for the left are all the state we need.

So start with the full frequency count on the right, move characters one by one to the left, update both distinct counts in O(1) and compare them after each move.

---

## 6. Brute Force Solution

Try every cut position i from 1 to n - 1. Build the set of letters of s[0..i-1] and the set of letters of s[i..n-1], and count the cut if the two sets have the same size.

**python**

```python
def num_splits(s):
    good = 0
    for i in range(1, len(s)):
        if len(set(s[:i])) == len(set(s[i:])):
            good += 1
    return good
```

**java**

```java
import java.util.*;

class Solution {
    public int numSplits(String s) {
        int good = 0;
        for (int i = 1; i < s.length(); i++) {
            Set<Character> left = new HashSet<>();
            Set<Character> right = new HashSet<>();
            for (int j = 0; j < i; j++) left.add(s.charAt(j));
            for (int j = i; j < s.length(); j++) right.add(s.charAt(j));
            if (left.size() == right.size()) good++;
        }
        return good;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int numSplits(string s) {
        int good = 0;
        for (int i = 1; i < (int) s.size(); i++) {
            set<char> left(s.begin(), s.begin() + i);
            set<char> right(s.begin() + i, s.end());
            if (left.size() == right.size()) good++;
        }
        return good;
    }
};
```

### Why the code is written this way

- Cuts run from 1 to n - 1 so both parts are non-empty.
- A set keeps one copy of each letter, so its size is the distinct count.
- Each cut is checked independently, so it is clearly correct.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2), each of the n - 1 cuts scans the whole string.  
> **Space:** O(1) extra beyond the sets, which hold at most 26 letters (plus O(n) for slices in Python).

**Limitation:** with n = 10^5 that is about 10^10 character visits.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds both sets from scratch for every cut, although neighbouring cuts differ by one character. Precompute the frequency of every letter in the whole string as the right part, with its distinct count. Then walk i from 0 to n - 2 and move s[i] to the left: if it was not seen on the left, the left distinct count goes up; decrease its right frequency, and if it reaches 0 the right distinct count goes down. After each move compare the two counts. An equivalent version stores prefix distinct counts and suffix distinct counts in two arrays and compares them per cut.

One pass that moves the cut right, updating a right frequency table and a left seen table, and compares distinct counts.

---

## 9. Optimized Solution

### Dry run for s = "aacaba" (right starts as a:4, b:1, c:1, distinct 3)

| i | Char moved left | Left distinct | Right counts after | Right distinct | Good? | good |
|---|---|---|---|---|---|---|
| 0 | a | 1 | a:3 b:1 c:1 | 3 | no | 0 |
| 1 | a | 1 | a:2 b:1 c:1 | 3 | no | 0 |
| 2 | c | 2 | a:2 b:1 | 2 | yes | 1 |
| 3 | a | 2 | a:1 b:1 | 2 | yes | 2 |
| 4 | b | 3 | a:1 | 1 | no | 2 |

**python**

```python
def num_splits(s):
    right = [0] * 26
    right_distinct = 0
    for ch in s:
        c = ord(ch) - ord("a")
        if right[c] == 0:
            right_distinct += 1
        right[c] += 1
    seen = [False] * 26
    left_distinct = 0
    good = 0
    for ch in s[:-1]:
        c = ord(ch) - ord("a")
        if not seen[c]:
            seen[c] = True
            left_distinct += 1
        right[c] -= 1
        if right[c] == 0:
            right_distinct -= 1
        if left_distinct == right_distinct:
            good += 1
    return good
```

**java**

```java
class Solution {
    public int numSplits(String s) {
        int[] right = new int[26];
        int rightDistinct = 0;
        for (char ch : s.toCharArray()) {
            if (right[ch - 'a']++ == 0) rightDistinct++;
        }
        boolean[] seen = new boolean[26];
        int leftDistinct = 0, good = 0;
        for (int i = 0; i < s.length() - 1; i++) {
            int c = s.charAt(i) - 'a';
            if (!seen[c]) {
                seen[c] = true;
                leftDistinct++;
            }
            if (--right[c] == 0) rightDistinct--;
            if (leftDistinct == rightDistinct) good++;
        }
        return good;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int numSplits(string s) {
        int right[26] = {0};
        int rightDistinct = 0;
        for (char ch : s) {
            if (right[ch - 'a']++ == 0) rightDistinct++;
        }
        bool seen[26] = {false};
        int leftDistinct = 0, good = 0;
        for (int i = 0; i + 1 < (int) s.size(); i++) {
            int c = s[i] - 'a';
            if (!seen[c]) {
                seen[c] = true;
                leftDistinct++;
            }
            if (--right[c] == 0) rightDistinct--;
            if (leftDistinct == rightDistinct) good++;
        }
        return good;
    }
};
```

### Why This Works

Before step i the left part is s[0..i-1] and the right part is s[i..n-1], and the variables hold their exact distinct counts. Moving s[i] adds a new letter to the left exactly when it was not seen before, and removes a letter from the right exactly when its right frequency drops to 0, so the counts stay exact. Stopping at n - 2 keeps the right part non-empty, so we check every valid cut once.

> **Time and Space Complexity**
> 
> **Time:** O(n), two passes over the string.  
> **Space:** O(1), two arrays of 26 entries.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Rebuild both sets for every cut | O(n^2) | O(1) | Simple but too slow for 10^5. |
| Prefix and suffix distinct arrays | O(n) | O(n) | Clear and linear. |
| Move the cut with running counts | O(n) | O(1) | Recommended: one array of 26 counts. |

---

## 11. Key Takeaways

When you must evaluate every split of a sequence, do not recompute each side from scratch. Move the split one step at a time and update the two sides incrementally, or precompute prefix and suffix summaries.

### Common Mistakes

- Including the cut after the last character, which leaves the right part empty.
- Decreasing the right distinct count on every move instead of only when a letter's count reaches 0.
- Counting total letters instead of distinct letters.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Length 1 | No cut is possible, answer 0. |
| All the same letter, "aaaaa" | Every cut gives 1 and 1, so n - 1 good cuts. |
| Two different letters, "ab" | The only cut gives 1 and 1, answer 1. |

### Interview Tips

Mention that the alphabet has only 26 letters, so the state is two small arrays. That makes the space O(1) and keeps the code free of hash maps.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer asks **"what if you need the cuts where the distinct counts differ by at most k"**, think: the same incremental counts work; only the final comparison changes.

### Interview Follow-up Questions

- How would you return the indices of all good splits?
- What if the string could contain any Unicode characters?
- How would you count splits into three parts with equal distinct counts?

### Pattern Connections

- Maximum Score After Splitting a String (evaluate every split with running counts).
- Partition Labels (first and last occurrence of letters).
- Count Unique Characters of All Substrings of a Given String.

> **Complexity Summary**
> 
> Rebuilding the sets for every cut is O(n^2); moving the cut with running counts is O(n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** incremental prefix and suffix counting.
- **Right:** frequency table, distinct count drops when a count hits 0.
- **Left:** seen table, distinct count rises on a new letter.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

You are given a string s.

A split is called good if you can split s into two non-empty strings sleft and sright where their concatenation is equal to s (i.e., sleft + sright = s) and the number of distinct letters in sleft and sright is the same.

Return the number of good splits you can make in s.

A string of length n can be split in n - 1 ways, one for every position between two neighbouring characters.

Input format: one line containing the string s.

Output format: a single integer, the number of good splits.

## Examples

**Example 1**

```
Input:  s = "aacaba"
Output: 2
```

There are 5 ways to split "aacaba" and 2 of them are good.
("a", "acaba") Left string and right string contains 1 and 3 different letters respectively.
("aa", "caba") Left string and right string contains 1 and 3 different letters respectively.
("aac", "aba") Left string and right string contains 2 and 2 different letters respectively (good split).
("aaca", "ba") Left string and right string contains 2 and 2 different letters respectively (good split).
("aacab", "a") Left string and right string contains 3 and 1 different letters respectively.
**Example 2**

```
Input:  s = "abcd"
Output: 1
```

Split the string as follows ("ab", "cd").

## Constraints

- `1 <= s.length <= 10^5`
- `s consists of only lowercase English letters.`

## Hints

<details><summary>Hint 1</summary>

Recounting distinct letters for every split is O(n) per split. Can you update the counts as the split point moves?

</details>

<details><summary>Hint 2</summary>

Start with all letters on the right. Moving the split one step right moves one character from the right part to the left part.

</details>

<details><summary>Hint 3</summary>

Keep a count per letter for the right part and a seen set for the left part; the distinct counts change by at most one each step.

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
aacaba
```

Expected output:

```
2
```
**Test 2**

Input:

```
abcd
```

Expected output:

```
1
```

