# Shortest Palindrome

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: strings · Category: Strings

> Brute force to optimized: checking every candidate prefix directly versus a KMP prefix-suffix array on a combined string.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shortest-palindrome  
Code editor: https://algorithmxlr8.io/solve-dsa/shortest-palindrome

## 1. Problem Statement

**Problem Summary:** Given a string s, find the shortest possible palindrome that can be formed by adding characters only in front of s (the original s must remain untouched at the end).

![](../images/shortest-palindrome/1784802947099-777979360.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the shortest palindrome formed by adding characters only in front of s. |
| Input | s, a string of lowercase English letters, possibly empty. |
| Output | A single string, the shortest palindrome ending exactly in the unchanged original s. |
| Constraints | 0 <= s.length <= 35000. |
| Requirements | Characters may only be added at the very front; s itself must appear unchanged as the tail end of the result. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | The KMP prefix-suffix array, computed on s concatenated with a separator and the reverse of s, to find the longest palindromic prefix directly. |
| Difficulty | Advanced |
| Tags | Strings |
| Interview Focus | Recognizing that a prefix of s is a palindrome exactly when it is also a suffix of reverse(s), which lets the familiar LPS array answer a question about a different, related string. |

---

## 3. Understand the Problem

Given a string **s**, find the shortest possible palindrome that can be formed by adding characters only in front of s (the original s must remain untouched at the end).

> **Analogy: Mirroring Just Enough of the Ending Onto the Front**
> 
> Like looking at a word that almost mirrors itself and figuring out the fewest extra letters that need to be added at the very front so the whole thing reads identically forward and backward.

![](../images/shortest-palindrome/1784709275587-197994280.png)

*Add the fewest possible characters, only at the front, to make the whole string a palindrome*

---

## 4. Understand with Examples

### Example: s = "aacecaaa"

| Step | Result | Why |
|---|---|---|
| The prefix "aacecaa" is already a palindrome | only the final "a" is left over | this 7 character prefix mirrors perfectly around its middle "e" |
| Prepend the reverse of the leftover part ("a") | "a" + "aacecaaa" | reversing a single character leaves it unchanged |
| Answer | "aaacecaaa" | the shortest possible palindrome ending in the untouched original s |

### Example: s = "abcd"

| Step | Result | Why |
|---|---|---|
| No prefix of "abcd" longer than a single letter is a palindrome | only "a" itself qualifies | every longer prefix fails to mirror itself |
| The leftover part is "bcd", reverse it and prepend | "dcb" + "abcd" | the leftover must be mirrored onto the front to complete the palindrome |
| Answer | "dcbabcd" | the shortest possible palindrome ending in the untouched original s |

### Edge case: s is already a palindrome, like "aba"

Since s is already a palindrome, nothing needs to be added at all, so the answer is simply **"aba"**, unchanged.

---

## 5. How Should We Think?

It helps to ask exactly which prefix of s matters, and whether a familiar tool can identify it without checking every length separately.

> 💡 **How Should We Think?**
> 
> Observation 1: The shortest palindrome is achieved by finding the longest prefix of s that is already a palindrome, then mirroring only the leftover suffix onto the front, since that leftover is exactly what still needs to be balanced.  
>   
> Observation 2: The brute force checks every candidate prefix length independently, recomputing the palindrome comparison completely from scratch each time.  
>   
> Observation 3: Longest Happy Prefix already showed the KMP prefix-suffix array's final value directly measures how much a string overlaps with itself in a single linear pass, but that technique compares a string against itself, not against a different, related string.  
>   
> Observation 4: A prefix of s is a palindrome exactly when it equals its own reverse, which is the same as saying that prefix of s is also a suffix of reverse(s); building a combined string, s plus a separator plus reverse(s), and running the same LPS construction on it makes its final value directly measure the longest palindromic prefix of s, confirmed by tracing s equal to "aacecaaa" through to the correct combined LPS value, 7, and the correct final answer, "aaacecaaa".

Recognizing that a palindromic prefix of s is exactly a prefix of s that is also a suffix of reverse(s) is what lets the familiar KMP prefix-suffix array answer this problem directly, once run on the right combined string.

---

## 6. Brute Force Solution

Find the longest prefix of s that is itself a palindrome by directly checking candidate prefixes from longest to shortest, then prepend the reverse of whatever is left over after that prefix.

### Step by step algorithm

- Starting from the full length of s and working downward, check whether the prefix of that length is a palindrome.
- Take the first (longest) length that passes the check.
- Reverse everything after that prefix and prepend it to the original string.

**python**

```python
def shortest_palindrome(s):
    n = len(s)
    for length in range(n, 0, -1):
        prefix = s[:length]
        if prefix == prefix[::-1]:                                # direct palindrome check for this candidate
            suffix_to_add = s[length:][::-1]
            return suffix_to_add + s
    return s[::-1] + s if s else s


if __name__ == "__main__":
    s = "aacecaaa"
    print(shortest_palindrome(s))
```

**java**

```java
public class Main {
    String shortestPalindrome(String s) {
        int n = s.length();
        for (int length = n; length > 0; length--) {
            String prefix = s.substring(0, length);
            if (isPalindrome(prefix)) {                                   // direct palindrome check for this candidate
                String suffixToAdd = new StringBuilder(s.substring(length)).reverse().toString();
                return suffixToAdd + s;
            }
        }
        return s.isEmpty() ? s : new StringBuilder(s).reverse().toString() + s;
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
        String s = "aacecaaa";
        Main solution = new Main();
        System.out.println(solution.shortestPalindrome(s));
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

string shortestPalindrome(string s) {
    int n = (int)s.size();
    for (int length = n; length > 0; length--) {
        string prefix = s.substr(0, length);
        if (isPalindrome(prefix)) {                                     // direct palindrome check for this candidate
            string suffixToAdd = s.substr(length);
            reverse(suffixToAdd.begin(), suffixToAdd.end());
            return suffixToAdd + s;
        }
    }
    if (s.empty()) return s;
    string reversed = s;
    reverse(reversed.begin(), reversed.end());
    return reversed + s;
}

int main() {
    string s = "aacecaaa";
    cout << shortestPalindrome(s) << endl;
    return 0;
}
```

### Why the code is written this way

- Candidate lengths are tried from longest to shortest, so the very first palindrome found is guaranteed to be the longest possible one.
- Whatever remains after the longest palindromic prefix is exactly the part that still needs to be mirrored to complete the palindrome.
- Reversing that leftover and placing it at the very front, ahead of the unchanged original s, produces a valid palindrome using the fewest possible added characters.

---

## 7. Analyze the Brute Force

Checking prefixes from longest to shortest correctly finds the longest palindromic prefix, and prepending the reversed leftover produces the shortest valid answer.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), checking up to n candidate prefixes, each costing up to O(n) to verify.  
> **Space:** O(n), for the substrings being built and compared.

**Limitation:** each candidate prefix length is checked completely independently, recomputing the palindrome comparison from scratch, when the same underlying self-matching structure can be computed once using the KMP prefix-suffix technique.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it verifies every candidate prefix length independently, recomputing an entire palindrome check from scratch at each one.  
>   
> What the KMP prefix-suffix array fixes when applied to the right combined string: it captures self overlap information for an entire string in one linear pass, but needs to compare s against reverse(s), not against itself.  
>   
> Why concatenating with a separator works: joining s, a character guaranteed not to appear in s, and reverse(s) lets the standard LPS construction measure exactly how much of s's prefix also appears as a suffix of reverse(s).  
>   
> The core idea: build that combined string once, compute its prefix-suffix array once, and read the longest palindromic prefix length directly from its very last value.

Build a new string by concatenating s, a separator character that never appears in s, and the reverse of s. Then compute the standard KMP "longest proper prefix which is also a suffix" array for this combined string. The value at the very last position of that array gives exactly the length of the longest prefix of s that is also a suffix of the reverse of s, which is precisely the longest palindromic prefix of s.

---

## 9. Optimized Solution

Build the combined string once, compute its prefix-suffix array, and read the answer's length directly from the last value.

### Dry run for s = "aacecaaa"

| Step | Result |
|---|---|
| Combined string | "aacecaaa#aaacecaa" (s + separator + reverse of s) |
| Prefix-suffix value at the last position | 7 |
| Longest palindromic prefix of s | s[0:7] = "aacecaa" |
| Leftover to reverse and prepend | s[7:] = "a", reversed is still "a" |
| Final answer | "a" + "aacecaaa" = "aaacecaaa" |

![](../images/shortest-palindrome/1784709277158-601346050.png)

*Optimized: a combined string with a separator, its prefix-suffix array reveals the longest palindromic prefix*

**python**

```python
def shortest_palindrome(s):
    if not s:
        return s
    combined = s + '#' + s[::-1]
    n = len(combined)
    lps = [0] * n
    length = 0
    i = 1
    while i < n:
        if combined[i] == combined[length]:
            length += 1
            lps[i] = length
            i += 1
        elif length > 0:
            length = lps[length - 1]
        else:
            lps[i] = 0
            i += 1
    palindromic_prefix_length = lps[n - 1]
    suffix_to_add = s[palindromic_prefix_length:][::-1]
    return suffix_to_add + s


if __name__ == "__main__":
    s = "aacecaaa"
    print(shortest_palindrome(s))
```

**java**

```java
public class Main {
    String shortestPalindrome(String s) {
        if (s.isEmpty()) return s;
        String reversedS = new StringBuilder(s).reverse().toString();
        String combined = s + "#" + reversedS;
        int n = combined.length();
        int[] lps = new int[n];
        int length = 0, i = 1;
        while (i < n) {
            if (combined.charAt(i) == combined.charAt(length)) {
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
        int palindromicPrefixLength = lps[n - 1];
        String suffixToAdd = new StringBuilder(s.substring(palindromicPrefixLength)).reverse().toString();
        return suffixToAdd + s;
    }

    public static void main(String[] args) {
        String s = "aacecaaa";
        Main solution = new Main();
        System.out.println(solution.shortestPalindrome(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string shortestPalindrome(string s) {
    if (s.empty()) return s;
    string reversedS = s;
    reverse(reversedS.begin(), reversedS.end());
    string combined = s + "#" + reversedS;
    int n = (int)combined.size();
    vector<int> lps(n, 0);
    int length = 0, i = 1;
    while (i < n) {
        if (combined[i] == combined[length]) {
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
    int palindromicPrefixLength = lps[n - 1];
    string suffixToAdd = s.substr(palindromicPrefixLength);
    reverse(suffixToAdd.begin(), suffixToAdd.end());
    return suffixToAdd + s;
}

int main() {
    string s = "aacecaaa";
    cout << shortestPalindrome(s) << endl;
    return 0;
}
```

### Why This Works

This works because the prefix-suffix array of the combined string tracks, at its very last position, how much of the entire first part (s) matches as a suffix ending at that position, and since the second part is reverse(s), that matched amount is exactly the length of the longest prefix of s that reads the same as a suffix of reverse(s), which is precisely a palindrome by definition.

| Case | What Happens | Result |
|---|---|---|
| The separator character is included between s and reverse(s) | It guarantees the two halves can never spuriously overlap across their boundary | The measured overlap is always a genuine match entirely within s and its reverse, never an accidental boundary crossing artifact |
| s is already a full palindrome | The prefix-suffix array's last value equals the full length of s | No characters need to be added at all, and the leftover to reverse and prepend is empty |

> **Time and Space Complexity**
> 
> **Time:** O(n), building the combined string and its prefix-suffix array in one linear pass.  
> **Space:** O(n), for the combined string and its prefix-suffix array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Reuses Prior Work | Interview Recommendation |
|---|---|---|---|---|
| Brute force (check every prefix directly) | O(n squared) | O(n) | No, every candidate length verified independently | Correct, but recomputes overlapping palindrome checks repeatedly. |
| Optimized (KMP array on a combined string) | O(n) | O(n) | Yes, one array captures the answer directly | The expected answer, an elegant extension of a familiar technique. |

---

## 11. Key Takeaways

The separator character between s and its reverse is essential: without it, the prefix-suffix array could accidentally detect a spurious match that spans across the boundary between the two halves, so a character guaranteed not to appear in s (or a length marker) is required to keep the two halves cleanly separated.

### Common Mistakes

- Omitting the separator character, which can silently produce an incorrect, overly long palindromic prefix length.
- Confusing which half of the combined string ends up giving the answer, forgetting that only s's own characters (not the reversed copy) form the final result.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A string that is already a palindrome | The longest palindromic prefix is the entire string itself, needing nothing prepended. |
| An empty string | Trivially already its own (empty) palindrome. |

### Interview Tips

Connect this problem explicitly to "Longest Happy Prefix" and general KMP preprocessing, since recognizing that the same prefix-suffix array technique solves both problems demonstrates a much deeper understanding than memorizing this problem in isolation.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every prefix independently"**, think: build s plus a separator plus reverse(s), and read the answer from its prefix-suffix array.  
> If the interviewer says **"why is the separator character necessary"**, think: without it, the array could detect a false match spanning across the boundary between s and its reverse.  
> If the interviewer says **"how does this relate to Longest Happy Prefix"**, think: both problems read a specific answer directly off the same KMP prefix-suffix array construction, just applied to different combined strings.

### Interview Follow-up Questions

- Why does a prefix of s being a palindrome correspond exactly to it also being a suffix of reverse(s)?
- Why is the separator character necessary, and what could go wrong without one?
- How would you solve this if characters could only be added at the end of s instead of the front?
- How would you find the shortest palindrome achievable by adding characters at both the front and the back?
- How does this problem's technique relate to the one used in Longest Happy Prefix?

### Pattern Connections

- Longest Happy Prefix, whose KMP prefix-suffix array construction is reused here, applied to a combined string instead of the original string alone.
- Repeated Substring Pattern, the first problem in this sheet to introduce the KMP prefix-suffix array, whose construction code is identical across all three of these problems.
- Any problem asking about a relationship between a string and its own reverse, where concatenating the two with a separator and applying a standard string matching technique is a powerful, reusable trick.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n) space. Optimized (KMP prefix-suffix array on a combined string): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** the KMP prefix-suffix array, computed on s concatenated with a separator and the reverse of s, to find the longest palindromic prefix directly.
- **Core Idea:** a palindromic prefix of s is exactly a prefix of s that is also a suffix of reverse(s), so running the familiar LPS construction on s plus a separator plus reverse(s) reads that length directly off the array's last value.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(n) for both approaches.
- **Most Important Observation:** a familiar self overlap technique can be redirected to compare a string against a different, related string, simply by concatenating them thoughtfully with a separator.
- **Interview Difficulty:** the LPS construction itself is standard once known; recognizing to concatenate with reverse(s) and a separator is the specific creative leap this problem demands.
- **One line memory trick:** build s plus separator plus reverse(s), the LPS array's last value is the longest palindromic prefix length.

---

# Practice in the code editor

## Problem

You are given a string s. You can convert s to a palindrome by adding characters in front of it.

Return the shortest palindrome you can find by performing this transformation.

A palindrome is a string that reads the same forward and backward. Characters may only be added at the beginning of s: the original characters keep their order and none of them can be removed or changed. An answer always exists, because putting the reverse of s without its first character in front of s gives a palindrome. The shortest result comes from the longest prefix of s that is already a palindrome: the reverse of the remaining suffix is placed in front of s. If s is already a palindrome it is returned unchanged, and if s is empty the answer is the empty string.

Input format: A single line containing the string s.

Output format: Print the shortest palindrome that can be formed by adding characters in front of s.

## Examples

**Example 1**

```
Input:  s = "aacecaaa"
Output: "aaacecaaa"
```

The longest prefix of s that is a palindrome is "aacecaa". The remaining suffix is "a", so one "a" is added in front, giving "aaacecaaa".
**Example 2**

```
Input:  s = "abcd"
Output: "dcbabcd"
```

The longest palindromic prefix is just "a". The remaining suffix "bcd" is reversed to "dcb" and added in front, giving "dcbabcd".
**Example 3**

```
Input:  s = "aaaa"
Output: "aaaa"
```

s is already a palindrome, so nothing needs to be added.

## Constraints

- `0 <= s.length <= 5 * 10^4`
- `s consists of lowercase English letters only`

## Hints

<details><summary>Hint 1</summary>

The shortest palindrome is obtained by finding the longest prefix of s that is already a palindrome, then prepending the reverse of everything AFTER that prefix.

</details>

<details><summary>Hint 2</summary>

Finding this longest palindromic prefix by brute force checking every prefix is too slow for long strings.

</details>

<details><summary>Hint 3</summary>

Build the string s + a separator character not in s + reverse(s), and compute its KMP failure function (LPS array). The very last value of that array tells you exactly how long the longest palindromic prefix of s is, since it measures the overlap between s and its own reverse.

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
    // Print the shortest palindrome formed by adding characters only in
    // front of s.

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
        // Print the shortest palindrome formed by adding characters only in
        // front of s.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the shortest palindrome formed by adding characters only in
    # front of s.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the shortest palindrome formed by adding characters only in
// front of s.

```

## Sample test cases

**Test 1**

Input:

```
aacecaaa
```

Expected output:

```
aaacecaaa
```
**Test 2**

Input:

```
abcd
```

Expected output:

```
dcbabcd
```

