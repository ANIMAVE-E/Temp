# Isomorphic Strings

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: hash table, strings · Category: Hash Tables

> Brute force to optimized: comparing every pair of positions versus keeping two character maps in one pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/isomorphic-strings  
Code editor: https://algorithmxlr8.io/solve-dsa/isomorphic-strings

## 1. Problem Statement

**Problem Summary:** Decide whether there is a one to one character mapping that turns s into t, applied consistently to every occurrence.

| Aspect | Detail |
|---|---|
| Input | Two strings s and t of the same length |
| Output | true if s and t are isomorphic, otherwise false |
| Key Insight | The mapping must be consistent in both directions: s to t and t to s |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Replace characters consistently" | A hash map from character to character |
| "No two characters may map to the same character" | A second map for the reverse direction (a bijection) |
| Order must be preserved | Compare position by position |

---

## 3. Understand the Problem

Walk both strings together. At position i, character s[i] must map to t[i]. If s[i] was mapped before, it must be to the same t[i]. And t[i] must not already be the image of a different character of s. If both rules hold at every position, the mapping is a valid one to one replacement.

> **Analogy: A Secret Code**
> 
> In a substitution cipher every plain letter has exactly one code letter, and no two plain letters share a code letter, or the message could not be decoded. Two strings are isomorphic exactly when one is a valid cipher of the other.

---

## 4. Understand with Examples

### Example: s = "egg", t = "add"

e to a, g to d, g to d again: consistent both ways, so true.

### Example: s = "badc", t = "baba"

b to b, a to a, d to b. But b in t is already the image of b in s, so d cannot map to it. The answer is false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A one way map catches "one s character mapping to two t characters".  
>   
> Observation 2: It does not catch "two s characters mapping to the same t character", which needs the reverse map.  
>   
> Observation 3: Two strings are isomorphic exactly when s[i] == s[j] is equivalent to t[i] == t[j] for every pair i, j.

The last observation gives a direct brute force, and the two maps give a linear solution.

---

## 6. Brute Force Solution

Check the definition directly: for every pair of positions i < j, the characters of s are equal at i and j exactly when the characters of t are equal at i and j.

**python**

```python
def is_isomorphic(s, t):
    n = len(s)
    for i in range(n):
        for j in range(i + 1, n):
            if (s[i] == s[j]) != (t[i] == t[j]):
                return False
    return True
```

**java**

```java
class Solution {
    public boolean isIsomorphic(String s, String t) {
        int n = s.length();
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if ((s.charAt(i) == s.charAt(j)) != (t.charAt(i) == t.charAt(j))) return false;
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool isIsomorphic(string s, string t) {
        int n = s.size();
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if ((s[i] == s[j]) != (t[i] == t[j])) return false;
            }
        }
        return true;
    }
};
```

### Why the code is written this way

- If s has equal characters at i and j, a consistent mapping forces t to be equal there too.
- If s has different characters there, a one to one mapping forces t to differ there too.
- Checking every pair verifies both rules at once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2), too slow for n = 5 * 10^4.  
> **Space:** O(1).

**Limitation:** it compares every pair of positions. Remembering what each character already maps to answers the same question in one pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Keep two maps: sToT and tToS. At each position, if s[i] already maps to something other than t[i], fail. If t[i] is already mapped from something other than s[i], fail. Otherwise record both directions. Because characters are ASCII, two arrays of size 256 work as the maps.

Two maps enforce a one to one mapping in a single pass.

---

## 9. Optimized Solution

### Dry run for s = "paper", t = "title"

| i | s[i] -> t[i] | sToT | tToS | OK? |
|---|---|---|---|---|
| 0 | p -> t | p:t | t:p | yes |
| 1 | a -> i | p:t, a:i | t:p, i:a | yes |
| 2 | p -> t | same | same | yes, matches |
| 3 | e -> l | + e:l | + l:e | yes |
| 4 | r -> e | + r:e | + e:r | yes |

**python**

```python
def is_isomorphic(s, t):
    s_to_t, t_to_s = {}, {}
    for a, b in zip(s, t):
        if s_to_t.get(a, b) != b or t_to_s.get(b, a) != a:
            return False
        s_to_t[a] = b
        t_to_s[b] = a
    return True
```

**java**

```java
class Solution {
    public boolean isIsomorphic(String s, String t) {
        int[] sToT = new int[256], tToS = new int[256];
        for (int i = 0; i < s.length(); i++) {
            char a = s.charAt(i), b = t.charAt(i);
            if (sToT[a] == 0 && tToS[b] == 0) {
                sToT[a] = b + 1;
                tToS[b] = a + 1;
            } else if (sToT[a] != b + 1 || tToS[b] != a + 1) {
                return false;
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool isIsomorphic(string s, string t) {
        vector<int> sToT(256, -1), tToS(256, -1);
        for (int i = 0; i < (int)s.size(); i++) {
            unsigned char a = s[i], b = t[i];
            if (sToT[a] == -1 && tToS[b] == -1) {
                sToT[a] = b;
                tToS[b] = a;
            } else if (sToT[a] != b || tToS[b] != a) {
                return false;
            }
        }
        return true;
    }
};
```

### Why This Works

sToT guarantees each character of s always maps to the same character of t. tToS guarantees no two characters of s share a target. Together they describe a one to one replacement, and we only return true if every position agrees with it.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1), at most 256 entries in each map.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Compare every pair of positions | O(n^2) | O(1) | Explains the definition, too slow for large input. |
| One map only | O(n) | O(1) | Wrong: misses two characters mapping to one. |
| Two maps | O(n) | O(1) | Recommended. |

---

## 11. Key Takeaways

Whenever a problem asks for a consistent one to one correspondence, keep a map in each direction. One map only proves the relation is a function; two maps prove it is a bijection.

### Common Mistakes

- Using only the s to t map and accepting "ab" and "aa".
- Using 0 as both "no mapping" and the code of a real character.
- Assuming only lowercase letters when the input can be any ASCII character.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single character strings | Always true. |
| s = "ab", t = "aa" | false, two characters map to 'a'. |
| Identical strings | true, each character maps to itself. |

### Interview Tips

Mention the "ab" and "aa" test case explicitly. It proves you thought about why one map is not enough.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"map words instead of characters"**, think: Word Pattern, the same two map idea with strings as keys.

### Interview Follow-up Questions

- How would you solve Word Pattern, where each letter maps to a whole word?
- Can you solve it by comparing the first occurrence index of each character in both strings?
- How would you group many strings into isomorphism classes?

### Pattern Connections

- Word Pattern (letters to words).
- Find and Replace Pattern (check many words against one pattern).
- Group Shifted Strings (grouping by a canonical form).

> **Complexity Summary**
> 
> Comparing all pairs is O(n^2); two maps give O(n) time with O(1) space for ASCII.

---

## 12. Final Summary

- **Pattern:** bijection check with two maps.
- **Rule 1:** s[i] always maps to the same t[i].
- **Rule 2:** no t character is the image of two s characters.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given two strings s and t, determine if they are isomorphic.

Two strings s and t are isomorphic if the characters in s can be replaced to get t.

All occurrences of a character must be replaced with another character while preserving the order of characters. No two characters may map to the same character, but a character may map to itself.

Input format: the first line is s and the second line is t.

Output format: print true or false.

## Examples

**Example 1**

```
Input:  s = "egg", t = "add"
Output: true
```

The strings s and t can be made identical by mapping 'e' to 'a' and 'g' to 'd'.
**Example 2**

```
Input:  s = "foo", t = "bar"
Output: false
```

'o' would need to map to both 'a' and 'r', which is not allowed.
**Example 3**

```
Input:  s = "paper", t = "title"
Output: true
```

Map 'p' to 't', 'a' to 'i', 'e' to 'l' and 'r' to 'e'.

## Constraints

- `1 <= s.length <= 5 * 10^4`
- `t.length == s.length`
- `s and t consist of any valid ascii character.`

## Hints

<details><summary>Hint 1</summary>

Keep a map from characters of s to characters of t.

</details>

<details><summary>Hint 2</summary>

Also keep the reverse map, so two different characters of s cannot map to the same character of t.

</details>

<details><summary>Hint 3</summary>

If either map already has a different partner for a character, return false.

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
egg
add
```

Expected output:

```
true
```
**Test 2**

Input:

```
foo
bar
```

Expected output:

```
false
```
**Test 3**

Input:

```
paper
title
```

Expected output:

```
true
```

