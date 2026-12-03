# Valid Palindrome II

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: strings, two-pointers · Category: Strings

> Brute force to optimized: trying every single character removal versus resolving only the first mismatch with two pointers.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/valid-palindrome-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/valid-palindrome-ii

## 1. Problem Statement

**Problem Summary:** Given a string s, return true if it can become a palindrome after removing at most one character.

![](../images/valid-palindrome-ii/1784801640153-799333337.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return true if s is already a palindrome, or can become one by removing exactly one character. |
| Input | s, a string of lowercase English letters. |
| Output | A single boolean, true if at most one removal makes s a palindrome. |
| Constraints | 1 <= s.length <= 100000, s consists of lowercase English letters. |
| Requirements | At most one character may be removed, zero removals are also acceptable if s is already a palindrome. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Two pointers converging from both ends, resolving only the very first mismatch by trying to skip either side. |
| Difficulty | Intermediate |
| Tags | Strings, Two Pointers |
| Interview Focus | Recognizing that only the first true mismatch offers a meaningful removal candidate, reducing an O(n) space of possible removals down to exactly two checks. |

---

## 3. Understand the Problem

Given a string **s**, return true if it can become a palindrome after removing at most one character.

> **Analogy: One Free Pass to Fix a Broken Mirror Image**
> 
> Like checking a nearly symmetric pattern that has exactly one flawed spot, and being allowed to remove a single piece to fix the symmetry, if that alone is enough to make it perfectly symmetric.

![](../images/valid-palindrome-ii/1784708738101-37504846.png)

*At the first mismatch, removing either the left or the right character might fix the palindrome*

---

## 4. Understand with Examples

### Example: s = "aba"

| Step | Result | Why |
|---|---|---|
| The string is already a palindrome, with no removal needed at all | still counts as valid | the problem allows at most one removal, zero removals is always acceptable |
| Answer | true | s already reads the same forward and backward |

### Example: s = "abca"

| Step | Result | Why |
|---|---|---|
| A mismatch occurs between b and c | removing either b or c leaves "aca" or "aba", both palindromes | both of the two possible single removals at the mismatch happen to work here |
| Answer | true | at least one valid single removal exists |

### Edge case: s = "abc"

A mismatch occurs between a and c right away, but removing either one still leaves "bc" or "ab", neither of which is a palindrome, so the answer is **false**.

---

## 5. How Should We Think?

It helps to ask exactly which removal positions could ever possibly matter, rather than treating every position as an equally likely candidate.

> 💡 **How Should We Think?**
> 
> Observation 1: Valid Palindrome already established the two pointer, converge from both ends, symmetric comparison for checking a palindrome directly, with no removals involved.  
>   
> Observation 2: Running that exact same scan here, the two pointers keep matching characters correctly until they hit the very first true mismatch, and every character checked before that point on both sides already lines up perfectly.  
>   
> Observation 3: That first mismatch is the only point in the entire string where a single removal could possibly matter, since removing any character elsewhere leaves the mismatch untouched; at that point, only two candidate fixes exist, skip the left character at the mismatch, or skip the right one, and continue the identical palindrome check on whichever side remains.  
>   
> Observation 4: Tracing s equal to "abca" confirms it, the pointers match the outer a's, hit a genuine mismatch between b and c, and skipping the left character (b) while continuing the check on the remaining range confirms a valid palindrome, giving the correct answer, true, without ever trying any of the other possible removal positions.

Recognizing that only the very first mismatch offers a meaningful removal candidate is what collapses an O(n) space of possible single-character removals down to exactly two direct checks.

---

## 6. Brute Force Solution

Try removing each character one at a time, and after every single removal, check directly whether the resulting shorter string is a palindrome.

### Step by step algorithm

- For every index i, build a new string with the character at i removed.
- Check whether that new string is a palindrome.
- If any removal produces a palindrome, return true.

**python**

```python
def valid_palindrome(s):
    def is_palindrome(string):
        return string == string[::-1]

    if is_palindrome(s):
        return True
    for i in range(len(s)):
        candidate = s[:i] + s[i + 1:]                          # remove one character and rebuild the string
        if is_palindrome(candidate):
            return True
    return False


if __name__ == "__main__":
    s = "abca"
    print(valid_palindrome(s))
```

**java**

```java
public class Main {
    boolean validPalindrome(String s) {
        if (isPalindrome(s)) return true;
        for (int i = 0; i < s.length(); i++) {
            String candidate = s.substring(0, i) + s.substring(i + 1);   // remove one character and rebuild
            if (isPalindrome(candidate)) return true;
        }
        return false;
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
        String s = "abca";
        Main solution = new Main();
        System.out.println(solution.validPalindrome(s));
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

bool validPalindrome(string s) {
    if (isPalindrome(s)) return true;
    for (int i = 0; i < (int)s.size(); i++) {
        string candidate = s.substr(0, i) + s.substr(i + 1);          // remove one character and rebuild
        if (isPalindrome(candidate)) return true;
    }
    return false;
}

int main() {
    string s = "abca";
    cout << (validPalindrome(s) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- The string is first checked as is, since zero removals is always an acceptable option under "at most one".
- Every single index is tried as a removal candidate, rebuilding the string fresh each time and checking it completely independently.
- Returning true the moment any removal succeeds avoids checking further positions unnecessarily, but every earlier position must still be tried in the worst case.

---

## 7. Analyze the Brute Force

Every possible single character removal is directly tried, so if any valid removal exists, it is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), rebuilding and checking a new string for every possible removal.  
> **Space:** O(n), for each rebuilt candidate string.

**Limitation:** most removals do not even need to be considered. Only the very first mismatch found by comparing from both ends actually matters, since only removing the left or right character at that exact mismatch could possibly fix things.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it tries every single removal position, even though a removal far away from any real mismatch obviously cannot fix a broken symmetry.  
>   
> What running the two pointer scan first fixes: it locates the one and only position where a removal could ever matter, the first genuine mismatch, in a single O(n) pass.  
>   
> What happens at that mismatch: exactly two candidate fixes exist, skipping the left character or skipping the right one, since one of these two must be the extra character if a valid single removal exists at all.  
>   
> The core idea: scan until the first mismatch, then check both possible skips directly, with no need to consider any other removal position in the string.

Use two pointers starting from both ends of the string, moving inward as long as characters match. The moment a mismatch is found, only two possibilities remain: either the left character at the mismatch is the one extra character, or the right character is. Check whether skipping the left character (and continuing to compare the rest) produces a full palindrome, or whether skipping the right character does. If either check succeeds, one removal is enough.

---

## 9. Optimized Solution

Two pointers converge until the first mismatch, then try skipping either side.

### Dry run for s = "abca"

| Step | Result |
|---|---|
| Compare index 0 (a) and index 3 (a) | match, move both pointers inward |
| Compare index 1 (b) and index 2 (c) | mismatch found |
| Try skipping the left character: check "aca" (removing b) | this is a palindrome |
| Answer | true |

![](../images/valid-palindrome-ii/1784708739871-34488470.png)

*Optimized: at the first mismatch, try skipping either side and check the rest directly*

**python**

```python
def valid_palindrome(s):
    def is_palindrome_range(left, right):
        while left < right:
            if s[left] != s[right]:
                return False
            left += 1
            right -= 1
        return True

    left, right = 0, len(s) - 1
    while left < right:
        if s[left] != s[right]:
            return is_palindrome_range(left + 1, right) or is_palindrome_range(left, right - 1)  # try either skip
        left += 1
        right -= 1
    return True


if __name__ == "__main__":
    s = "abca"
    print(valid_palindrome(s))
```

**java**

```java
public class Main {
    boolean validPalindrome(String s) {
        int left = 0, right = s.length() - 1;
        while (left < right) {
            if (s.charAt(left) != s.charAt(right)) {
                return isPalindromeRange(s, left + 1, right) || isPalindromeRange(s, left, right - 1); // try either skip
            }
            left++; right--;
        }
        return true;
    }

    boolean isPalindromeRange(String s, int left, int right) {
        while (left < right) {
            if (s.charAt(left) != s.charAt(right)) return false;
            left++; right--;
        }
        return true;
    }

    public static void main(String[] args) {
        String s = "abca";
        Main solution = new Main();
        System.out.println(solution.validPalindrome(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPalindromeRange(const string& s, int left, int right) {
    while (left < right) {
        if (s[left] != s[right]) return false;
        left++; right--;
    }
    return true;
}

bool validPalindrome(string s) {
    int left = 0, right = (int)s.size() - 1;
    while (left < right) {
        if (s[left] != s[right]) {
            return isPalindromeRange(s, left + 1, right) || isPalindromeRange(s, left, right - 1);  // try either skip
        }
        left++; right--;
    }
    return true;
}

int main() {
    string s = "abca";
    cout << (validPalindrome(s) ? "true" : "false") << endl;
    return 0;
}
```

### Why This Works

This works because every character pair before the first mismatch already matches symmetrically, so those positions never need to be rechecked; only the region from the mismatch inward, with either the left or right character skipped, needs to be verified, which correctly captures whether the extra character was on the left or the right side of the mismatch.

| Case | What Happens | Result |
|---|---|---|
| No mismatch is ever found while the pointers converge | s is already a palindrome, needing zero removals | The function returns true directly, without needing either skip check |
| A mismatch is found and at least one of the two skip checks succeeds | That skip identifies exactly which single character was the problem | The function correctly returns true, one removal is enough |

> **Time and Space Complexity**
> 
> **Time:** O(n), the initial scan plus at most two additional O(n) palindrome checks after the first mismatch.  
> **Space:** O(1), only a few pointers are kept.

---

## 10. Complexity Comparison

| Solution | Time | Space | Removal Candidates Checked | Interview Recommendation |
|---|---|---|---|---|
| Brute force (try every removal) | O(n squared) | O(n) | Every single index in the string | Correct, but checks far more positions than could ever matter. |
| Optimized (skip at first mismatch) | O(n) | O(1) | Exactly two, at the first mismatch only | The expected answer, the standard two pointer extension of Valid Palindrome. |

---

## 11. Key Takeaways

The key insight is that only the very first mismatch matters. Once it is found, there are only ever two candidate fixes to check, which turns an O(n) space of possible removals into just two direct checks.

### Common Mistakes

- Checking every possible single character removal instead of recognizing that only the first mismatch position offers a meaningful candidate fix.
- Forgetting to check both the "skip left" and "skip right" options, since only checking one of them can miss a valid answer.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A string that is already a palindrome, needing zero removals | The two pointer scan detects this by never hitting a mismatch at all. |
| A string with more than one character that would need removing | Correctly returns false since only a single removal is allowed. |

### Interview Tips

Emphasize that only the FIRST mismatch matters, not every mismatch, since fixing that one mismatch is a necessary condition for the whole string to become a palindrome with just one removal.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every removal"**, think: only the first mismatch matters, then try skipping either side.  
> If the interviewer says **"why only two checks after the mismatch"**, think: the extra character causing the mismatch must be either the current left or the current right character, there is no third option.  
> If the interviewer says **"what if up to two removals were allowed instead of one"**, think: the same idea generalizes, but now up to two mismatches must each be resolved, and the branching grows accordingly.

### Interview Follow-up Questions

- Why is it sufficient to only examine the very first mismatch, rather than every mismatch in the string?
- Why must both the skip-left and skip-right checks be tried, rather than just one of them?
- How would this approach change if up to two characters could be removed instead of just one?
- How would you also return which character should be removed, not just whether a valid removal exists?
- How would you adapt this approach to allow one character to be changed instead of removed?

### Pattern Connections

- Valid Palindrome, whose two pointer, converge from both ends, symmetric check is the exact foundation this problem builds one additional branching decision on top of.
- Longest Palindromic Substring, whose palindrome verification helper is the same kind of inward comparison reused here for checking each candidate skip.
- Any "almost satisfies a property, fix it with one small change" problem, where identifying the single point of violation first, then trying a small fixed number of local fixes, is the standard technique.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** two pointers converging from both ends, resolving only the very first mismatch by trying to skip either side.
- **Core Idea:** only the first true mismatch offers a meaningful removal candidate, so checking whether skipping the left or the right character at that single point produces a palindrome is enough, with no need to consider any other position.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(n) for the brute force, O(1) for the optimized approach.
- **Most Important Observation:** a violation at the very first point of mismatch is the only place a single fix could ever matter, collapsing an entire space of candidates down to exactly two.
- **Interview Difficulty:** the two pointer scan itself is standard; remembering to check both skip directions, not just one, is the detail most likely to be missed.
- **One line memory trick:** at the first mismatch, try skipping the left character, then try skipping the right one.

---

# Practice in the code editor

## Problem

Given a string s, return true if the s can be palindrome after deleting at most one character from it.

A palindrome reads the same forward and backward. Deleting at most one character means you may delete exactly one character at any position, or delete nothing at all if s is already a palindrome.

Input format: a single line containing the string s.

Output format: print true if s can become a palindrome by deleting at most one character, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "aba"
Output: true
```

aba is already a palindrome, so nothing needs to be deleted.
**Example 2**

```
Input:  s = "abca"
Output: true
```

You could delete the character 'c' to get aba, which is a palindrome.
**Example 3**

```
Input:  s = "abc"
Output: false
```

Deleting any single character leaves bc, ac or ab, and none of them is a palindrome.

## Constraints

- `1 <= s.length <= 10^5`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Use two pointers converging from both ends, exactly like a normal palindrome check, as long as the characters keep matching.

</details>

<details><summary>Hint 2</summary>

The moment you find a mismatch, you have exactly one 'free' deletion to use: try skipping the left character, or try skipping the right character, and see if either choice leads to a valid palindrome for the remaining substring.

</details>

<details><summary>Hint 3</summary>

Only one mismatch can ever be forgiven; if a second mismatch appears after using your one skip, that branch fails.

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
    // Print "true" if s can become a palindrome after deleting at most one
    // character, otherwise print "false".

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
        // Print "true" if s can become a palindrome after deleting at most one
        // character, otherwise print "false".
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print "true" if s can become a palindrome after deleting at most one
    # character, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print "true" if s can become a palindrome after deleting at most one
// character, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
aba
```

Expected output:

```
true
```
**Test 2**

Input:

```
abca
```

Expected output:

```
true
```
**Test 3**

Input:

```
abc
```

Expected output:

```
false
```

