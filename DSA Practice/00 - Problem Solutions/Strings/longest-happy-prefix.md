# Longest Happy Prefix

Difficulty: **Advanced** · Level 2 · 8 min read · Tags: strings · Category: Strings

> Brute force to optimized: comparing every candidate length directly versus the KMP prefix-suffix array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-happy-prefix  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-happy-prefix

## 1. Problem Statement

**Problem Summary:** Given a string s, a "happy prefix" is a non empty proper prefix that is also a proper suffix of the same string (proper meaning it cannot be the entire string itself). Return the longest such happy prefix, or an empty string if none exists.

![](../images/longest-happy-prefix/1784802016008-649630627.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the longest non empty proper prefix of s that is also a proper suffix of s. |
| Input | s, a string of lowercase English letters. |
| Output | A single string, the longest happy prefix, or an empty string if none exists. |
| Constraints | 1 <= s.length <= 100000, s consists of lowercase English letters. |
| Requirements | The matching prefix and suffix must each be strictly shorter than the whole string; the entire string never counts as its own happy prefix. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | The Knuth-Morris-Pratt prefix-suffix (LPS) array, whose final value directly answers the question. |
| Difficulty | Advanced |
| Tags | Strings |
| Interview Focus | Recognizing that this problem is asking directly for the value the KMP preprocessing step already computes, with no additional search needed once the array is built. |

---

## 3. Understand the Problem

Given a string **s**, a "happy prefix" is a non empty proper prefix that is also a proper suffix of the same string (proper meaning it cannot be the entire string itself). Return the longest such happy prefix, or an empty string if none exists.

> **Analogy: A Word That Starts and Ends the Same Way**
> 
> Like noticing that a long word both starts and ends with the exact same shorter chunk of letters, the way "level" both starts and ends with the letter "l".

![](../images/longest-happy-prefix/1784708873086-436437238.png)

*Find the longest chunk that is both a genuine prefix and a genuine suffix of the string*

---

## 4. Understand with Examples

### Example: s = "level"

| Step | Result | Why |
|---|---|---|
| Prefixes: l, le, lev, leve. Suffixes: l, el, vel, evel | only "l" appears in both lists | no longer prefix matches its same length suffix |
| Answer | "l" | the single character l is the longest common prefix and suffix |

### Example: s = "ababab"

| Step | Result | Why |
|---|---|---|
| The prefix "abab" and the suffix "abab" (the last 4 characters) match exactly | the longest such match | the repeating ab pattern lets a 4 character chunk align at both ends |
| Answer | "abab" | no longer prefix and suffix pair (of length 5) can match, since that would require matching the entire string against itself shifted by one |

### Edge case: s = "leetcodeleet"

The prefix "leet" and the last 4 characters "leet" match exactly, and no longer prefix and suffix pair matches, giving **"leet"**.

---

## 5. How Should We Think?

It helps to ask whether this problem is really asking for something new, or for something already computed as a side effect of a technique seen before.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force tries every candidate length from longest to shortest, directly comparing a prefix against a same length suffix, recomputing the comparison completely from scratch at every single length.  
>   
> Observation 2: Repeated Substring Pattern already introduced building the "longest proper prefix that is also a suffix" array, the KMP preprocessing step, in a single linear pass, capturing exactly this self overlap information for every position at once.  
>   
> Observation 3: The value stored at the very last position of that array is, by its own definition, exactly the length of the longest proper prefix of the whole string that is also a proper suffix of the whole string, which is precisely what a happy prefix is.  
>   
> Observation 4: This means no separate search is needed at all once the array is built, the answer is simply read directly off its last entry, confirmed by tracing s equal to "ababab" through the array (0, 0, 1, 2, 3, 4) to the correct answer, "abab", using the exact same construction already seen in Repeated Substring Pattern.

Recognizing that a happy prefix is exactly the value the KMP prefix-suffix array already stores at its last position is what turns this problem into a direct lookup instead of a fresh search.

---

## 6. Brute Force Solution

Starting from the longest possible proper prefix length and working downward, directly compare each candidate prefix against the same length suffix, and return the first length that produces a match.

### Step by step algorithm

- For every candidate length from n minus 1 down to 1, extract the prefix and the suffix of that length.
- Compare them directly for equality.
- Return the first (and therefore longest) length that matches.

**python**

```python
def longest_prefix(s):
    n = len(s)
    for length in range(n - 1, 0, -1):                       # try the longest possible length first
        if s[:length] == s[n - length:]:
            return s[:length]                                     # direct comparison of prefix and suffix
    return ""


if __name__ == "__main__":
    s = "ababab"
    print(longest_prefix(s))
```

**java**

```java
public class Main {
    String longestPrefix(String s) {
        int n = s.length();
        for (int length = n - 1; length > 0; length--) {          // try the longest possible length first
            if (s.substring(0, length).equals(s.substring(n - length))) {
                return s.substring(0, length);                          // direct comparison of prefix and suffix
            }
        }
        return "";
    }

    public static void main(String[] args) {
        String s = "ababab";
        Main solution = new Main();
        System.out.println(solution.longestPrefix(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string longestPrefix(string s) {
    int n = (int)s.size();
    for (int length = n - 1; length > 0; length--) {           // try the longest possible length first
        if (s.substr(0, length) == s.substr(n - length)) {
            return s.substr(0, length);                              // direct comparison of prefix and suffix
        }
    }
    return "";
}

int main() {
    string s = "ababab";
    cout << longestPrefix(s) << endl;
    return 0;
}
```

### Why the code is written this way

- Candidate lengths are tried from longest to shortest, so the very first match found is guaranteed to be the longest possible one.
- The upper bound n minus 1 enforces that the match must be a proper prefix and suffix, never the entire string itself.
- Each candidate length triggers a fresh, independent substring comparison, with no information carried over from previously tried lengths.

---

## 7. Analyze the Brute Force

Trying every candidate length from longest to shortest and directly comparing correctly finds the longest happy prefix, if one exists.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), comparing up to n characters for each of up to n candidate lengths.  
> **Space:** O(n), for the substrings being compared.

**Limitation:** each candidate length is checked completely independently, recomputing the comparison from scratch, when the same underlying structural information (how much of the string matches itself at different offsets) can be computed once, incrementally.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: comparing each candidate prefix and suffix pair independently throws away the fact that shorter matches are closely related to longer ones through the string's own internal structure.  
>   
> What the prefix-suffix array fixes directly: building it once captures, at every position, how much of the prefix ending there overlaps with a suffix ending there, in a single linear pass.  
>   
> Why the last position specifically answers this problem: by definition, the array's value at the final index is exactly the longest proper prefix of the entire string that is also a proper suffix of the entire string.  
>   
> The core idea: build the array once, then read the answer directly from its last entry, with no further comparison needed.

Build the KMP "longest proper prefix which is also a suffix" array for the string in a single linear pass. This is exactly the same preprocessing step used by the KMP string matching algorithm. The value of this array at the very last position directly gives the length of the longest happy prefix, with no further searching needed.

---

## 9. Optimized Solution

Build the prefix-suffix array once, and read the answer directly from its last value.

### Dry run for s = "ababab"

| Index | Character | Prefix-suffix value at this index |
|---|---|---|
| 0 | a | 0 |
| 1 | b | 0 |
| 2 | a | 1 |
| 3 | b | 2 |
| 4 | a | 3 |
| 5 | b | 4 (the answer length) |

![](../images/longest-happy-prefix/1784708874615-309297650.png)

*Optimized: the prefix-suffix array's final value directly gives the answer's length*

**python**

```python
def longest_prefix(s):
    n = len(s)
    lps = [0] * n                                            # longest proper prefix which is also a suffix
    length = 0
    i = 1
    while i < n:
        if s[i] == s[length]:
            length += 1
            lps[i] = length
            i += 1
        elif length > 0:
            length = lps[length - 1]
        else:
            lps[i] = 0
            i += 1
    return s[:lps[n - 1]]


if __name__ == "__main__":
    s = "ababab"
    print(longest_prefix(s))
```

**java**

```java
public class Main {
    String longestPrefix(String s) {
        int n = s.length();
        int[] lps = new int[n];                                    // longest proper prefix which is also a suffix
        int length = 0, i = 1;
        while (i < n) {
            if (s.charAt(i) == s.charAt(length)) {
                length++;
                lps[i] = length;
                i++;
            } else if (length > 0) {
                length = lps[length - 1];
            } else {
                lps[i] = 0;
                i++;
            }
        }
        return s.substring(0, lps[n - 1]);
    }

    public static void main(String[] args) {
        String s = "ababab";
        Main solution = new Main();
        System.out.println(solution.longestPrefix(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string longestPrefix(string s) {
    int n = (int)s.size();
    vector<int> lps(n, 0);                                        // longest proper prefix which is also a suffix
    int length = 0, i = 1;
    while (i < n) {
        if (s[i] == s[length]) {
            length++;
            lps[i] = length;
            i++;
        } else if (length > 0) {
            length = lps[length - 1];
        } else {
            lps[i] = 0;
            i++;
        }
    }
    return s.substr(0, lps[n - 1]);
}

int main() {
    string s = "ababab";
    cout << longestPrefix(s) << endl;
    return 0;
}
```

### Why This Works

This works because the prefix-suffix array is built precisely to track, at every position, the length of the longest prefix of the string that matches a suffix ending at that position, so at the very final position, which spans the entire string, that tracked value is by construction exactly the longest proper prefix that is also a proper suffix of the whole string.

| Case | What Happens | Result |
|---|---|---|
| The string has genuine repeating or overlapping structure | The array builds up a substantial value by its final position | The final value directly gives the length of a real, non trivial happy prefix |
| The string has no such overlapping structure at all | The array's final value stays at 0 | The correct answer is an empty string, since no happy prefix exists |

> **Time and Space Complexity**
> 
> **Time:** O(n), building the prefix-suffix array in a single linear pass.  
> **Space:** O(n), for the prefix-suffix array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Reuses Prior Work | Interview Recommendation |
|---|---|---|---|---|
| Brute force (compare every candidate length) | O(n squared) | O(n) | No, every length compared independently | Correct, but ignores the string's own reusable internal structure. |
| Optimized (KMP prefix-suffix array) | O(n) | O(n) | Yes, one array captures every position's overlap at once | The expected answer, a direct application of a known preprocessing step. |

---

## 11. Key Takeaways

This problem is essentially asking directly for the value that the KMP preprocessing step computes anyway, making it an excellent way to build genuine intuition for what the prefix-suffix array actually represents before applying it to full pattern matching problems.

### Common Mistakes

- Forgetting that the match must be a proper prefix and proper suffix, meaning the entire string itself never counts as its own happy prefix.
- Off by one errors when reading the final answer length out of the array, especially around whether to use the value at index n minus 1 versus n.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A string with no repeating structure at all, like "abcd" | Returns an empty string since no proper prefix matches any proper suffix. |
| A single character string | Trivially has no proper prefix or suffix to compare, so the answer is empty. |

### Interview Tips

Point out explicitly that this problem is the KMP failure function applied directly, since recognizing that connection is exactly what separates a memorized trick from genuine algorithmic understanding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"have you seen this array before"**, think: yes, it is exactly the KMP prefix-suffix array from Repeated Substring Pattern, just read differently.  
> If the interviewer says **"can you avoid comparing every candidate length"**, think: build the prefix-suffix array once and read the answer from its last value.  
> If the interviewer says **"what does the prefix-suffix array actually represent"**, think: at every position, the length of the longest prefix of the string that also matches a suffix ending there.

### Interview Follow-up Questions

- Why does the prefix-suffix array's value at the very last position specifically answer this problem?
- How does this problem relate to Repeated Substring Pattern, which uses the exact same array?
- How would you find every happy prefix length, not just the longest one?
- How would you adapt this approach to find the longest string that is both a prefix of s and a prefix of a different string t?
- Why is comparing every candidate length independently considered wasteful, given that shorter matches are related to longer ones?

### Pattern Connections

- Repeated Substring Pattern, whose KMP prefix-suffix array construction is identical here, just interpreted through a different final read-out.
- Find the Index of the First Occurrence in a String, part of the same broader string matching family this preprocessing technique supports.
- Any problem asking about a string's self overlap, periodicity, or shared prefix and suffix structure, where the KMP prefix-suffix array is usually the single most useful tool to reach for.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n) space. Optimized (KMP prefix-suffix array): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** the Knuth-Morris-Pratt prefix-suffix (LPS) array, whose final value directly answers the question.
- **Core Idea:** the longest happy prefix is, by definition, exactly the value the KMP prefix-suffix array already stores at its very last position, so building that array once is the entire solution.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(n) for both approaches.
- **Most Important Observation:** a problem can sometimes be exactly a known algorithm's preprocessing step, read directly, rather than a new problem requiring new machinery.
- **Interview Difficulty:** trivial once the KMP array is recognized as directly relevant; genuinely hard if approached as a brand new problem without that recognition.
- **One line memory trick:** build the KMP prefix-suffix array, the answer is sitting right there in its last entry.

---

# Practice in the code editor

## Problem

A string is called a happy prefix if it is a non-empty prefix which is also a suffix (excluding itself).

Given a string s, return the longest happy prefix of s. Return an empty string "" if no such prefix exists.

The prefix and the suffix may overlap inside s. For example, in "ababab" the prefix "abab" is also the suffix that starts at index 2. The whole string itself never counts, so a string of length 1 has no happy prefix.

Input format: One line containing the string s.

Output format: Print the longest happy prefix. If there is none, print an empty line.

## Examples

**Example 1**

```
Input:  s = "level"
Output: "l"
```

s contains 4 prefixes excluding itself ("l", "le", "lev", "leve"), and its suffixes are ("l", "el", "vel", "evel"). The largest prefix which is also a suffix is "l".
**Example 2**

```
Input:  s = "ababab"
Output: "abab"
```

"abab" is the largest prefix which is also a suffix. The two occurrences overlap, which is allowed.
**Example 3**

```
Input:  s = "leetcodeleet"
Output: "leet"
```

The string starts and ends with "leet", and no longer prefix is also a suffix.

## Constraints

- `1 <= s.length <= 10^5`
- `s contains only lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

This is exactly the same quantity computed by the KMP failure function (also called the LPS, or longest-proper-prefix-that-is-also-suffix, array) used in pattern matching.

</details>

<details><summary>Hint 2</summary>

Build the LPS array for s itself: for each position, it stores the length of the longest prefix of s that is also a suffix ending at that position.

</details>

<details><summary>Hint 3</summary>

The very last entry of the LPS array, computed for the entire string s, directly gives the length of the longest happy prefix.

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
    // Print the longest happy prefix of s (a non-empty prefix that is also a
    // suffix, excluding the whole string itself), or an empty line if none exists.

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
        // Print the longest happy prefix of s (a non-empty prefix that is also a
        // suffix, excluding the whole string itself), or an empty line if none exists.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the longest happy prefix of s (a non-empty prefix that is also a
    # suffix, excluding the whole string itself), or an empty line if none exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the longest happy prefix of s (a non-empty prefix that is also a
// suffix, excluding the whole string itself), or an empty line if none exists.

```

## Sample test cases

**Test 1**

Input:

```
level
```

Expected output:

```
l
```
**Test 2**

Input:

```
ababab
```

Expected output:

```
abab
```
**Test 3**

Input:

```
leetcodeleet
```

Expected output:

```
leet
```

