# Repeated Substring Pattern

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: strings · Category: Strings

> Brute force to optimized: checking every divisor length versus the KMP prefix-suffix array versus the double concatenation trick.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/repeated-substring-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/repeated-substring-pattern

## 1. Problem Statement

**Problem Summary:** Given a string s, determine whether it can be constructed by taking some substring of it and repeating that substring multiple times, one after another, with nothing left over.

![](../images/repeated-substring-pattern/1784800753321-538881750.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return true if s can be built by repeating some shorter substring of itself an integer number of times. |
| Input | s, a string of lowercase English letters. |
| Output | A single boolean, true if a genuine repeating unit exists. |
| Constraints | 1 <= s.length <= 10000, s consists of lowercase English letters. |
| Requirements | The repeating unit must be strictly shorter than s itself and must repeat at least twice with nothing left over. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | The Knuth-Morris-Pratt prefix-suffix array, further reduced to the elegant double concatenation trick. |
| Difficulty | Beginner |
| Tags | Strings |
| Interview Focus | Recognizing that a repeating string is exactly a string that reappears inside a shifted copy of itself, which a trimmed self concatenation captures directly. |

---

## 3. Understand the Problem

Given a string **s**, determine whether it can be constructed by taking some substring of it and repeating that substring multiple times, one after another, with nothing left over.

> **Analogy: Wallpaper Made From One Repeating Tile**
> 
> Like looking at a strip of wallpaper and asking whether the whole strip is just one small tile pattern printed over and over, with no partial tile or leftover section anywhere.

![](../images/repeated-substring-pattern/1784708116650-94870347.png)

*Check whether the whole string is just one smaller piece, repeated end to end*

---

## 4. Understand with Examples

### Example: s = "abab"

| Step | Result | Why |
|---|---|---|
| "ab" repeated exactly twice reconstructs "abab" | a valid repeating unit exists | the unit "ab" is strictly shorter than s and repeats with nothing left over |
| Answer | true | a genuine repeating unit was found |

### Example: s = "aba"

| Step | Result | Why |
|---|---|---|
| No substring shorter than the whole string, repeated evenly, reconstructs "aba" | no valid repeating unit exists | the only divisor length of 3 shorter than the string itself is 1, and "a" repeated 3 times gives "aaa", not "aba" |
| Answer | false | no repeating unit reconstructs the original string |

### Edge case: s = "abcabcabcabc"

The substring "abc" repeated exactly 4 times reconstructs the whole string exactly, so the answer is **true**.

---

## 5. How Should We Think?

It helps to ask what a genuine repeating structure actually implies about how the string relates to a shifted copy of itself.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force tries every divisor length of n as a candidate unit and rebuilds a full string to compare, treating every candidate length as a completely independent guess with no shared structure.  
>   
> Observation 2: Find the Index of the First Occurrence already showed that comparing strings can be sped up by summarizing structure instead of comparing characters directly; here the useful structure is how much a prefix of the string already overlaps with a suffix of itself, exactly the "longest proper prefix that is also a suffix" array from the Knuth-Morris-Pratt algorithm.  
>   
> Observation 3: If s truly has a repeating unit, that self overlap value at the very last position reveals the unit's length directly: n minus that value, and checking whether that length evenly divides n confirms it, without ever trying every divisor separately.  
>   
> Observation 4: An even simpler reformulation exists: a string with a genuine repeating unit is exactly a string that reappears, shifted, inside itself, so concatenating s with itself and trimming exactly one character off each end turns the question into "does s still appear inside this trimmed double string", reusing the exact substring search idea already introduced in Find the Index of the First Occurrence, confirmed by tracing s equal to "abab" through to true.

Recognizing that a repeating string is one that reappears inside a shifted copy of itself is what replaces trying every divisor length separately with a single, elegant substring search.

---

## 6. Brute Force Solution

Try every possible length that evenly divides the total length of the string as a candidate repeating unit, and check directly whether repeating that candidate the right number of times reconstructs the original string exactly.

### Step by step algorithm

- For every candidate length L that evenly divides the length of s, take the first L characters as a candidate unit.
- Repeat that candidate unit length of s divided by L times, and compare the result directly against s.
- If any candidate length produces an exact match, return true.

**python**

```python
def repeated_substring_pattern(s):
    n = len(s)
    for length in range(1, n // 2 + 1):
        if n % length != 0:
            continue                                              # only lengths that evenly divide n can work
        candidate = s[:length]
        repeated = candidate * (n // length)
        if repeated == s:
            return True
    return False


if __name__ == "__main__":
    s = "abcabcabcabc"
    print(repeated_substring_pattern(s))
```

**java**

```java
public class Main {
    boolean repeatedSubstringPattern(String s) {
        int n = s.length();
        for (int length = 1; length <= n / 2; length++) {
            if (n % length != 0) continue;                              // only lengths that evenly divide n can work
            String candidate = s.substring(0, length);
            StringBuilder repeated = new StringBuilder();
            for (int i = 0; i < n / length; i++) repeated.append(candidate);
            if (repeated.toString().equals(s)) return true;
        }
        return false;
    }

    public static void main(String[] args) {
        String s = "abcabcabcabc";
        Main solution = new Main();
        System.out.println(solution.repeatedSubstringPattern(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool repeatedSubstringPattern(string s) {
    int n = (int)s.size();
    for (int length = 1; length <= n / 2; length++) {
        if (n % length != 0) continue;                                // only lengths that evenly divide n can work
        string candidate = s.substr(0, length);
        string repeated;
        for (int i = 0; i < n / length; i++) repeated += candidate;
        if (repeated == s) return true;
    }
    return false;
}

int main() {
    string s = "abcabcabcabc";
    cout << (repeatedSubstringPattern(s) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- Only lengths up to half of n are tried, since a genuine repeating unit must appear at least twice, so it can never be longer than half the string.
- Lengths that do not evenly divide n are skipped immediately, since a repeating unit must fit a whole number of times with nothing left over.
- Each surviving candidate length is fully rebuilt and compared directly against s, guaranteeing correctness at the cost of rebuilding a full length string for every candidate.

---

## 7. Analyze the Brute Force

Every possible divisor length is tried directly, so a true repeating unit, if one exists, is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, rebuilding and comparing a full length string for every divisor of n.  
> **Space:** O(n), for the repeated candidate string built at each step.

**Limitation:** each candidate length is checked completely independently, throwing away any structural information about the string itself that could rule out most candidate lengths immediately.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it treats every divisor length as an isolated guess, rebuilding and comparing a whole new string each time instead of learning anything from the string's own structure.  
>   
> What the prefix-suffix array fixes directly: computing, once, how much every prefix of s overlaps with a suffix ending at the same position captures the string's self similarity in a single linear pass.  
>   
> What that array reveals at the very last position: if a genuine repeating unit exists, its length is exactly n minus this final overlap value, checkable with one divisibility test instead of trying every divisor.  
>   
> The core idea: build the prefix-suffix array once, then read off the repeating unit's length directly from its last entry.

Compute the string's own "longest proper prefix that is also a suffix" array, the same preprocessing step used in the Knuth-Morris-Pratt string matching algorithm. If the string truly has a repeating unit, then the length of the string minus the value of this array at the very last position must evenly divide the string's length, and that difference is exactly the repeating unit's length.

---

## 9. Optimized Solution

Build the prefix-suffix array once, then check whether n minus its final value evenly divides n.

### Dry run for s = "abcabcabcabc" (length 12)

| Step | Result |
|---|---|
| Longest proper prefix that is also a suffix, at the last position | 9 (the prefix "abcabcabc" matches the suffix "abcabcabc") |
| Candidate repeating length: 12 minus 9 | 3 |
| Does 3 evenly divide 12 | yes |
| Answer | true, with repeating unit "abc" |

![](../images/repeated-substring-pattern/1784708118287-555316179.png)

*Optimized: the prefix-suffix array directly reveals the repeating unit's length*

**python**

```python
def repeated_substring_pattern(s):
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
    candidate_length = n - lps[n - 1]
    return candidate_length != n and n % candidate_length == 0


if __name__ == "__main__":
    s = "abcabcabcabc"
    print(repeated_substring_pattern(s))
```

**java**

```java
public class Main {
    boolean repeatedSubstringPattern(String s) {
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
        int candidateLength = n - lps[n - 1];
        return candidateLength != n && n % candidateLength == 0;
    }

    public static void main(String[] args) {
        String s = "abcabcabcabc";
        Main solution = new Main();
        System.out.println(solution.repeatedSubstringPattern(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool repeatedSubstringPattern(string s) {
    int n = (int)s.size();
    vector<int> lps(n, 0);                                       // longest proper prefix which is also a suffix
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
    int candidateLength = n - lps[n - 1];
    return candidateLength != n && n % candidateLength == 0;
}

int main() {
    string s = "abcabcabcabc";
    cout << (repeatedSubstringPattern(s) ? "true" : "false") << endl;
    return 0;
}
```

### Why This Works

This works because when a string truly consists of a repeating unit, its longest prefix that is also a suffix must exactly line up one full copy short of the whole string, meaning the amount left uncovered at the end, n minus that overlap value, is precisely one copy of the repeating unit, and that length only produces a genuine repeat when it evenly divides the total length n.

| Case | What Happens | Result |
|---|---|---|
| The candidate length equals n itself (no meaningful self overlap exists) | The check explicitly rejects this case | The whole string is never mistaken for its own valid repeating unit |
| The candidate length is strictly less than n and evenly divides it | The candidate is confirmed as a genuine repeating unit | The string is correctly identified as built from repetition |

> **Time and Space Complexity**
> 
> **Time:** O(n), building the prefix-suffix array in a single linear pass.  
> **Space:** O(n), for the prefix-suffix array.

---

## 10. Further Optimization: The Double Concatenation Trick

An even simpler and more elegant check exists: concatenate the string with itself, then remove its very first and very last character. If the original string truly has a repeating unit, the original string must appear somewhere inside that trimmed concatenation. This works because the trimming removes exactly the two positions that would otherwise trivially match the string against itself, leaving a genuine match only possible if a real repeating structure exists. This needs no manually built array at all, just a string concatenation and a single substring search.

### Dry run for s = "abab"

| Step | Result |
|---|---|
| Concatenate s with itself | "abababab" |
| Remove the first and last character | "bababa" |
| Search for "abab" inside "bababa" | found starting at index 1 |
| Answer | true |

![](../images/repeated-substring-pattern/1784708119815-336111158.png)

*Further optimization: search for the original string inside a trimmed self concatenation*

**python**

```python
def repeated_substring_pattern(s):
    doubled = (s + s)[1:-1]                                  # concatenate with itself, trim first and last char
    return s in doubled                                        # a genuine repeat exists if s still appears inside


if __name__ == "__main__":
    s = "abab"
    print(repeated_substring_pattern(s))
```

**java**

```java
public class Main {
    boolean repeatedSubstringPattern(String s) {
        String doubled = (s + s).substring(1, 2 * s.length() - 1);  // concatenate with itself, trim first and last char
        return doubled.contains(s);                                    // a genuine repeat exists if s still appears inside
    }

    public static void main(String[] args) {
        String s = "abab";
        Main solution = new Main();
        System.out.println(solution.repeatedSubstringPattern(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool repeatedSubstringPattern(string s) {
    string doubled = (s + s).substr(1, 2 * s.size() - 2);         // concatenate with itself, trim first and last char
    return doubled.find(s) != string::npos;                          // a genuine repeat exists if s still appears inside
}

int main() {
    string s = "abab";
    cout << (repeatedSubstringPattern(s) ? "true" : "false") << endl;
    return 0;
}
```

### Code walkthrough

- Concatenating s with itself creates every possible cyclic shift of s side by side, one right after another.
- Trimming exactly the first and last character removes the two positions where s would trivially match itself at its own natural starting point, without removing any genuine shifted occurrence.
- Searching for s inside that trimmed string succeeds only when some non trivial shift of s equals s itself, which is mathematically exactly the condition for a genuine repeating unit to exist.

> **Time and Space Complexity**
> 
> **Time:** O(n), assuming an efficient linear time substring search is used underneath.  
> **Space:** O(n), for the doubled and trimmed string.

---

## 11. Complexity Comparison

| Solution | Time | Space | Implementation Complexity | Interview Recommendation |
|---|---|---|---|---|
| Brute force (every divisor length) | O(n squared) | O(n) | Simple to write, but slow | Correct, but does not scale to long strings. |
| Optimized (prefix-suffix array) | O(n) | O(n) | Requires correctly building the KMP array | Fast, but more involved to implement correctly. |
| Further optimized (double concatenation) | O(n) | O(n) | Very simple, just a concatenation and a search | The cleanest answer, easiest to get right under pressure. |

---

## 12. Key Takeaways

Both the prefix-suffix array approach and the double concatenation trick reach the same O(n) time complexity, but the concatenation trick is simpler to implement correctly under interview pressure, since it relies only on a well understood string search rather than a manually built array.

### Common Mistakes

- Only checking divisor lengths up to n divided by 2 without also handling the case where no divisor produces a match at all, meaning the whole string itself is the only "repeating unit" (which never counts as a valid answer, since a true repeat needs at least 2 copies).
- Forgetting to trim exactly one character off each end in the double concatenation trick, which would let the original string trivially match itself even when no real repeat exists.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single character string | Can never be built from a strictly shorter repeating unit and always returns false. |
| A string where the only matching length is the full string itself | Correctly returns false since that is not a genuine repetition. |

### Interview Tips

Offer the double concatenation trick as the cleaner solution to present under time pressure, but be ready to explain the prefix-suffix array approach too, since it reveals a deeper structural reason why the trick actually works.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do better than checking every divisor"**, think: the KMP prefix-suffix array, or the simpler double concatenation trick.  
> If the interviewer says **"why does trimming the concatenation work"**, think: trimming removes exactly the trivial self match at the string's own natural position, leaving only genuine shifted matches possible.  
> If the interviewer says **"what is the actual repeating unit, not just whether one exists"**, think: the prefix-suffix array approach directly reveals the unit's length, n minus the array's last value.

### Interview Follow-up Questions

- Why does trimming exactly one character off each end of the doubled string prevent a trivial false positive?
- How does the prefix-suffix array's last value relate to the actual length of the repeating unit?
- How would you find the shortest repeating unit itself, not just whether one exists?
- How would this approach change if the string could contain more than 26 distinct characters?
- How would you count the exact number of times the repeating unit repeats?

### Pattern Connections

- Find the Index of the First Occurrence in a String, whose substring search is reused directly by the double concatenation trick here.
- Longest Happy Prefix, which uses the same KMP prefix-suffix array introduced here, but reads a different piece of information out of it.
- Any problem asking about a string's self similarity, periodicity, or repetition, where a prefix-suffix array or a self concatenation trick is usually the key structural insight.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n) space. Optimized (prefix-suffix array): O(n) time, O(n) space. Further optimized (double concatenation): O(n) time, O(n) space, with simpler implementation.

---

## 13. Final Summary

- **Pattern:** the Knuth-Morris-Pratt prefix-suffix array, further reduced to the elegant double concatenation trick.
- **Core Idea:** a string built from a repeating unit is exactly a string that reappears, shifted, inside a copy of itself, whether revealed through the prefix-suffix array's final value or through a direct search inside a trimmed self concatenation.
- **Time:** O(n squared) for the brute force, O(n) for both optimized versions.
- **Space:** O(n) for all three approaches.
- **Most Important Observation:** genuine repetition and self overlap under a shift are the same underlying property, viewed through two different but equally valid lenses.
- **Interview Difficulty:** the double concatenation trick is short to write but easy to forget the trimming step for; the prefix-suffix array is more work but reveals the actual repeating unit's length.
- **One line memory trick:** trim one character off each end of s doubled, and check if s still hides inside.

---

# Practice in the code editor

## Problem

Given a string s, check if it can be constructed by taking a substring of it and appending multiple copies of the substring together.

In other words, return true if there is a string t, shorter than s, such that s equals t written k times in a row for some k >= 2. The length of t must divide the length of s, and t is necessarily the prefix of s of that length. A string of length 1 can never be built this way, because the copy would have to be the whole string itself.

For example "abab" is "ab" twice and "abcabcabcabc" is "abc" four times (or "abcabc" twice), while "aba" cannot be split into equal repeating blocks.

Input format: a single line containing s.

Output format: print true if s can be built by repeating one of its substrings at least twice, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "abab"
Output: true
```

It is the substring "ab" written twice.
**Example 2**

```
Input:  s = "aba"
Output: false
```

The only lengths that divide 3 are 1 and 3. "a" repeated 3 times is "aaa", not "aba", and using the whole string is not allowed.
**Example 3**

```
Input:  s = "abcabcabcabc"
Output: true
```

It is the substring "abc" written four times, or the substring "abcabc" written twice.

## Constraints

- `1 <= s.length <= 10^4`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

If s truly is made of a repeated block, that block's length must evenly divide the length of s.

</details>

<details><summary>Hint 2</summary>

There's a neat trick: concatenate s with itself, then strip off just the first and last character of that doubled string. s is repeated-substring exactly when the original s still appears somewhere inside what's left.

</details>

<details><summary>Hint 3</summary>

This works because removing the outer characters breaks any 'trivial' match at the very start or very end, leaving only a genuine internal repetition to be found, if one exists.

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
    // Print "true" if s can be built by repeating some substring of it two
    // or more times, otherwise print "false".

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
        // Print "true" if s can be built by repeating some substring of it two
        // or more times, otherwise print "false".
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print "true" if s can be built by repeating some substring of it two
    # or more times, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print "true" if s can be built by repeating some substring of it two
// or more times, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
abab
```

Expected output:

```
true
```
**Test 2**

Input:

```
aba
```

Expected output:

```
false
```
**Test 3**

Input:

```
abcabcabcabc
```

Expected output:

```
true
```

