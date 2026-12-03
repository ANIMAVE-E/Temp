# Palindromic Substrings

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: strings, two-pointers · Category: Strings

> Checking every substring directly versus expanding outward from every possible palindrome centre.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/palindromic-substrings  
Code editor: https://algorithmxlr8.io/solve-dsa/palindromic-substrings

## 1. Problem Statement

**Problem Summary:** Given a string s, return the number of substrings of s that are palindromes. A substring that appears more than once at different positions is counted separately each time it appears.

![](../images/palindromic-substrings/1786173460784-630626744.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | s, a string of lowercase letters. |
| Output | An integer, the total count of palindromic substrings, counting each position separately. |
| Constraint | A single character is always a palindrome by itself, so the answer is never less than the length of s. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Expand around centre, growing outward from every possible middle point of a palindrome. |
| Difficulty | Intermediate |
| Tags | Strings, Two Pointers |
| Interview Focus | Recognising that every palindrome has a centre, and that there are exactly two kinds of centres to check, one character centres and between character centres. |

---

## 3. Understand the Problem

A palindrome reads the same forward and backward. This problem asks for every substring with that property, not just the longest one, so overlapping and repeated palindromes must all be counted.

> **Imagine dropping a stone at every single position along the string, including the gaps between letters. Each drop creates ripples, that is a growing palindrome, moving outward in both directions at once. Counting how far each ripple grows before breaking gives the count of palindromes centred there.**
> 
> Analogy: Ripples From Every Drop In A Pond

![](../images/palindromic-substrings/1786173461500-515813783.png)

*Even a short string can contain many overlapping palindromic substrings*

---

## 4. Understand with Examples

### Example: s equal to abc

| Step | Result |
|---|---|
| Palindromic substrings | a, b, c |
| Answer | 3 |

### Example: s equal to aaa

| Step | Result |
|---|---|
| Palindromic substrings | a, a, a, aa, aa, aaa |
| Answer | 6 |

### Edge case: s has length one

A single character string has exactly one palindromic substring, itself, so the answer is always 1.

---

## 5. How Should We Think?

The key idea is to stop thinking in terms of substrings and start thinking in terms of centres.

> 💡 **How Should We Think?**
> 
> Observation 1: Every palindrome has a centre. For an odd length palindrome, the centre is a single character. For an even length palindrome, the centre sits between two characters.  
>   
> Observation 2: In a string of length n, there are exactly n possible single character centres and n minus one possible between character centres, giving 2n minus one centres in total.  
>   
> Observation 3: For each centre, expanding outward one step at a time and checking if the two new outer characters match tells us exactly how far that palindrome can grow.  
>   
> Observation 4: Once the two outer characters stop matching, that palindrome cannot grow any further, so we can move on to the next centre.

![](../images/palindromic-substrings/1786173462216-843817114.png)

*Expand around centre, grow while both sides keep matching*

Thinking in terms of centres turns a search over all possible substrings into a search over a much smaller, fixed number of starting points.

---

## 6. Brute Force Solution

Check every possible substring of s directly, and count it if it happens to be a palindrome.

### Step by step algorithm

- For every start index, and every end index at or after it, take that substring.
- Check whether the substring reads the same forward and backward.
- If it does, increase the count by one.

![](../images/palindromic-substrings/1786173462967-761739805.png)

*Brute force, check every possible substring directly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPalindrome(const string& s, int left, int right) {
    while (left < right) {
        if (s[left] != s[right]) return false;
        left++;
        right--;
    }
    return true;
}

int countSubstrings(string s) {
    int n = (int)s.size();
    int count = 0;
    for (int start = 0; start < n; start++) {
        for (int end = start; end < n; end++) {
            if (isPalindrome(s, start, end)) {
                count++;
            }
        }
    }
    return count;
}

int main() {
    cout << countSubstrings("aaa") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    boolean isPalindrome(String s, int left, int right) {
        while (left < right) {
            if (s.charAt(left) != s.charAt(right)) return false;
            left++;
            right--;
        }
        return true;
    }

    int countSubstrings(String s) {
        int n = s.length();
        int count = 0;
        for (int start = 0; start < n; start++) {
            for (int end = start; end < n; end++) {
                if (isPalindrome(s, start, end)) {
                    count++;
                }
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.countSubstrings("aaa"));
    }
}
```

**python**

```python
def is_palindrome(s, left, right):
    while left < right:
        if s[left] != s[right]:
            return False
        left += 1
        right -= 1
    return True


def count_substrings(s):
    n = len(s)
    count = 0
    for start in range(n):
        for end in range(start, n):
            if is_palindrome(s, start, end):
                count += 1
    return count


if __name__ == "__main__":
    print(count_substrings("aaa"))
```

### Why the code is written this way

- Every start and end pair is tried once, which guarantees every substring is checked exactly one time.
- The palindrome check itself is a simple two pointer comparison from both ends moving inward.
- Nothing is remembered between different substring checks, which is exactly what makes this approach slow.

---

## 7. Analyze the Brute Force

This checks every substring directly, so it always finds the correct total count.

> **Note**
> 
> **Time:** O(n cubed) in the worst case, O(n squared) substrings, each taking up to O(n) time to check.  
> **Space:** O(1) extra space beyond the input, not counting the substrings themselves.

**Limitation:** the same characters get compared again and again across different substrings, since nearby substrings often overlap heavily, especially in strings with many repeated characters.

---

## 8. Optimize the Solution

> 💡 **Why Growing From Centres Is Faster**
> 
> Why checking substrings directly repeats work: many substrings share the same middle region, so their palindrome checks overlap heavily.  
>   
> What changes: instead of checking substrings from their two ends inward, grow outward from every possible centre, stopping the moment the two outer characters stop matching.

For every position in the string, treat it as the centre of an odd length palindrome and expand outward. Also treat every gap between two neighbouring characters as the centre of an even length palindrome and expand outward from there too. Every step that successfully expands is one more palindrome found.

---

## 9. Optimized Solution

Each centre, whether a single character or a gap between two characters, is expanded independently until the two outer characters no longer match.

### Dry run for s equal to aaa

| Centre | Type | Palindromes Found |
|---|---|---|
| index 0 | single character | a |
| between index 0 and 1 | gap | aa |
| index 1 | single character | a |
| between index 1 and 2 | gap | aa |
| index 2 | single character | a |

![](../images/palindromic-substrings/1786173463618-144548683.png)

*Every palindrome has a centre, either one character or between two characters*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int expandFromCentre(const string& s, int left, int right) {
    int count = 0;
    while (left >= 0 && right < (int)s.size() && s[left] == s[right]) {
        count++;
        left--;
        right++;
    }
    return count;
}

int countSubstrings(string s) {
    int total = 0;
    for (int centre = 0; centre < (int)s.size(); centre++) {
        total += expandFromCentre(s, centre, centre);         // odd length centres
        total += expandFromCentre(s, centre, centre + 1);     // even length centres
    }
    return total;
}

int main() {
    cout << countSubstrings("aaa") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int expandFromCentre(String s, int left, int right) {
        int count = 0;
        while (left >= 0 && right < s.length() && s.charAt(left) == s.charAt(right)) {
            count++;
            left--;
            right++;
        }
        return count;
    }

    int countSubstrings(String s) {
        int total = 0;
        for (int centre = 0; centre < s.length(); centre++) {
            total += expandFromCentre(s, centre, centre);          // odd length centres
            total += expandFromCentre(s, centre, centre + 1);      // even length centres
        }
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.countSubstrings("aaa"));
    }
}
```

**python**

```python
def expand_from_centre(s, left, right):
    count = 0
    while left >= 0 and right < len(s) and s[left] == s[right]:
        count += 1
        left -= 1
        right += 1
    return count


def count_substrings(s):
    total = 0
    for centre in range(len(s)):
        total += expand_from_centre(s, centre, centre)          # odd length centres
        total += expand_from_centre(s, centre, centre + 1)      # even length centres
    return total


if __name__ == "__main__":
    print(count_substrings("aaa"))
```

### Why This Works

Every palindrome, no matter its length, has exactly one centre, either a single character for an odd length palindrome or a gap between two characters for an even length one. Checking all 2n minus one such centres and expanding outward from each one is enough to find every palindromic substring in the whole string, without ever re-examining the same expansion twice.

> **Note**
> 
> **Time:** O(n squared) in the worst case, since each of the 2n minus one centres can expand up to O(n) steps.  
> **Space:** O(1) extra space, only a few counters and pointers are used.

---

## 10. Complexity Comparison

![](../images/palindromic-substrings/1786173464267-550897171.png)

*Expand around centre avoids rechecking overlapping substrings from scratch*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every substring | O(n cubed) | O(1) | Correct but too slow for larger strings, avoid as a final answer. |
| Expand around centre | O(n squared) | O(1) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem introduces the expand around centre technique, one of the most reused ideas across palindrome related interview questions.

### Common Mistakes

- Only checking odd length centres and forgetting even length palindromes, which are centred between two characters.
- Recomputing the palindrome check from scratch for every substring instead of expanding outward once per centre.
- Confusing the count of distinct palindromic strings with the count of palindromic substrings at different positions, which this problem asks for.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty string | Answer is 0, there are no characters to form a palindrome from. |
| All characters the same, such as aaaa | Many overlapping palindromes, the count grows quickly. |
| No repeated characters, such as abc | Only single character palindromes exist, the answer equals the string length. |

### Interview Tips

Mention the two kinds of centres early, since interviewers often specifically want to hear that even length palindromes are not forgotten. Also mention that this same centre expansion idea solves the closely related Longest Palindromic Substring problem.

> **Note**
> 
> If the interviewer asks **"can this be done in O(n) time"**, think: yes, using Manacher's algorithm, though it is rarely expected in a normal interview and is considered an advanced technique.

### Interview Follow-up Questions

- How would you find the single longest palindromic substring instead of counting all of them?
- How does Manacher's algorithm improve this to O(n) time?
- How would you count palindromic subsequences instead of substrings?

### Pattern Connections

- Longest Palindromic Substring, which uses the exact same expand around centre idea, just tracking the best length seen instead of a running count.
- Valid Palindrome and other two pointer string problems, which reuse the same left and right inward or outward moving comparison.

> **Note**
> 
> Brute force: O(n cubed) time, O(1) space. Optimized: O(n squared) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** expand around centre, trying both single character and between character centres.
- **Core Idea:** every palindrome has exactly one centre, so checking all possible centres and growing outward finds every palindromic substring without repeated work.
- **Time:** O(n cubed) for the brute force, O(n squared) for the optimized version.
- **Space:** O(1) extra space for both solutions.
- **Most Important Observation:** there are exactly 2n minus one possible centres in a string of length n, covering both odd and even length palindromes.
- **Interview Difficulty:** medium, remembering both kinds of centres is the main detail that trips people up.
- **One line memory trick:** try every centre, single character and between character, expand while both sides keep matching.

---

# Practice in the code editor

## Problem

Given a string s, return the number of palindromic substrings in it.

A string is a palindrome when it reads the same backward as forward.

A substring is a contiguous sequence of characters within the string.

Substrings are counted by position: two substrings that start or end at different indices are counted separately, even if they consist of the same characters. Every single character is a palindromic substring, so the answer is always at least the length of s.

Input format: A single line containing the string s.

Output format: Print a single integer, the number of palindromic substrings of s.

## Examples

**Example 1**

```
Input:  s = "abc"
Output: 3
```

Three palindromic strings: "a", "b", "c".
**Example 2**

```
Input:  s = "aaa"
Output: 6
```

Six palindromic strings: "a", "a", "a", "aa", "aa", "aaa".
**Example 3**

```
Input:  s = "abba"
Output: 6
```

The four single letters, plus "bb" and "abba".

## Constraints

- `1 <= s.length <= 1000`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Every palindrome has a centre: a character or a gap between two characters.

</details>

<details><summary>Hint 2</summary>

Expand outwards from each of the 2n - 1 centres while both ends match.

</details>

<details><summary>Hint 3</summary>

Count one palindrome for every successful expansion step.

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
abc
```

Expected output:

```
3
```

