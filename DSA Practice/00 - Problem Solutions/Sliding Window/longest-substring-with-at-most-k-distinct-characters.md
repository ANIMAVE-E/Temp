# Longest Substring with At Most K Distinct Characters

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: strings, sliding-window, hash-table · Category: Sliding Window

> Checking every substring directly versus a sliding window that grows freely and shrinks only when needed.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-substring-with-at-most-k-distinct-characters  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-substring-with-at-most-k-distinct-characters

## 1. Problem Statement

**Problem Summary:** Given a string s and an integer k, return the length of the longest substring of s that contains at most k distinct characters.

![](../images/longest-substring-with-at-most-k-distinct-characters/1786174052575-749232605.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | s, a string, and k, the maximum number of distinct characters allowed in the substring. |
| Output | An integer, the length of the longest valid substring. |
| Constraint | If k is 0, no substring is valid, so the answer is 0. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sliding window with a character frequency map, growing and shrinking a window based on how many distinct characters it currently holds. |
| Difficulty | Intermediate |
| Tags | Strings, Sliding Window, Hash Table |
| Interview Focus | Knowing exactly when to shrink the window, only when the count of distinct characters goes above k, and doing so without restarting the scan from scratch. |

---

## 3. Understand the Problem

This problem asks for the longest window of the string that never uses more than k different characters at once. Growing the window is always safe until the moment a new character pushes the distinct count above k.

> **Imagine walking along a row of fruits, adding each one to a basket that is only allowed to contain up to k different kinds of fruit at a time, though it can hold any number of fruits of those kinds. The moment a new kind of fruit would exceed that limit, fruits are removed from the front of the basket until it is valid again.**
> 
> Analogy: A Basket That Can Hold Only So Many Different Fruits

![](../images/longest-substring-with-at-most-k-distinct-characters/1786174053860-577868868.png)

*The best window here is ece, using only two distinct characters*

---

## 4. Understand with Examples

### Example: s equal to eceba, k equal to 2

| Step | Result |
|---|---|
| Best window found | ece, using only e and c |
| Answer | 3 |

### Example: s equal to aa, k equal to 1

| Step | Result |
|---|---|
| Whole string uses only one distinct character | a |
| Answer | 2 |

### Edge case: k equal to 0

With no distinct characters allowed at all, no non empty substring can ever be valid, so the answer is always 0.

---

## 5. How Should We Think?

Checking every substring works, but a sliding window avoids repeating the counting work for overlapping substrings.

> 💡 **How Should We Think?**
> 
> Observation 1: As the right edge of a window moves forward one character at a time, the window can only ever gain distinct characters or keep the same count, it can never lose one just by growing.  
>   
> Observation 2: The moment the window's distinct character count exceeds k, only the left edge needs to move forward, removing characters until the count is at most k again.  
>   
> Observation 3: A hash map from character to its count within the current window makes it easy to know exactly when a character has been fully removed from the window, which is when its count drops to zero.  
>   
> Observation 4: Because both the left and right edges only ever move forward, and never backward, the whole string is scanned in a single overall pass.

![](../images/longest-substring-with-at-most-k-distinct-characters/1786174055584-767250169.png)

*Sliding window, grow right, shrink left only when there are too many distinct characters*

Letting the window grow freely and shrink only when strictly necessary is what keeps the whole scan efficient.

---

## 6. Brute Force Solution

Check every possible substring of s directly, counting its distinct characters and keeping track of the longest one that stays within the limit.

### Step by step algorithm

- For every start index, and every end index at or after it, take that substring.
- Count how many distinct characters that substring contains.
- If the count is at most k, compare its length against the best length found so far.

![](../images/longest-substring-with-at-most-k-distinct-characters/1786174056795-890405858.png)

*Brute force, check every possible substring directly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int lengthOfLongestSubstringKDistinct(string s, int k) {
    int n = (int)s.size();
    int best = 0;
    for (int start = 0; start < n; start++) {
        unordered_set<char> distinctChars;
        for (int end = start; end < n; end++) {
            distinctChars.insert(s[end]);
            if ((int)distinctChars.size() <= k) {
                best = max(best, end - start + 1);
            } else {
                break;      // adding more characters from here will only add more distinct ones
            }
        }
    }
    return best;
}

int main() {
    cout << lengthOfLongestSubstringKDistinct("eceba", 2) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    int lengthOfLongestSubstringKDistinct(String s, int k) {
        int n = s.length();
        int best = 0;
        for (int start = 0; start < n; start++) {
            Set<Character> distinctChars = new HashSet<>();
            for (int end = start; end < n; end++) {
                distinctChars.add(s.charAt(end));
                if (distinctChars.size() <= k) {
                    best = Math.max(best, end - start + 1);
                } else {
                    break;       // adding more characters from here will only add more distinct ones
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.lengthOfLongestSubstringKDistinct("eceba", 2));
    }
}
```

**python**

```python
def length_of_longest_substring_k_distinct(s, k):
    n = len(s)
    best = 0
    for start in range(n):
        distinct_chars = set()
        for end in range(start, n):
            distinct_chars.add(s[end])
            if len(distinct_chars) <= k:
                best = max(best, end - start + 1)
            else:
                break        # adding more characters from here will only add more distinct ones
    return best


if __name__ == "__main__":
    print(length_of_longest_substring_k_distinct("eceba", 2))
```

### Why the code is written this way

- A fresh set is used for every starting index, since the substrings being considered from different starts share nothing in common in this approach.
- Breaking out of the inner loop the moment the distinct count exceeds k avoids wasted checks, since growing further can never bring the count back down.

---

## 7. Analyze the Brute Force

This checks every substring directly, so the longest valid one it finds is always correct.

> **Note**
> 
> **Time:** O(n squared) in the worst case, since every starting index can scan up to the rest of the string.  
> **Space:** O(k), for the set of distinct characters in the current substring being checked.

**Limitation:** nearby starting positions end up recounting very similar substrings, throwing away almost all of the counting work done for the previous starting position.

---

## 8. Optimize the Solution

> 💡 **Why A Sliding Window Needs Only One Pass**
> 
> Why restarting the count for every starting position is wasteful: moving the window's start forward by one only removes a single character from consideration, so almost everything about the distinct character counts stays the same.  
>   
> What changes: keep a single window with two edges that both only move forward, along with a hash map of character counts inside that window, updating it incrementally instead of recomputing it from scratch.

Move the right edge of the window forward one character at a time, adding that character to a frequency map. Whenever the map has more than k distinct keys, move the left edge forward, decreasing counts and removing a character from the map entirely once its count reaches zero, until the map has k or fewer distinct keys again. After each step, compare the current window length against the best length found so far.

---

## 9. Optimized Solution

Both edges of the window only ever move forward, so the total amount of work stays proportional to the length of the string.

### Dry run for s equal to eceba, k equal to 2

| Right Edge Character | Window | Distinct Count | Action |
|---|---|---|---|
| e | e | 1 | within limit, window length 1 |
| c | ec | 2 | within limit, window length 2 |
| e | ece | 2 | within limit, window length 3 |
| b | eceb | 3 | too many, shrink from the left until valid |
| after shrinking | ceb becomes cb after removing e | 2 | window length 2 |

![](../images/longest-substring-with-at-most-k-distinct-characters/1786174057850-860153077.png)

*The window only shrinks when it briefly has too many distinct characters*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int lengthOfLongestSubstringKDistinct(string s, int k) {
    if (k == 0) return 0;
    unordered_map<char, int> freq;
    int left = 0, best = 0;
    for (int right = 0; right < (int)s.size(); right++) {
        freq[s[right]]++;
        while ((int)freq.size() > k) {
            freq[s[left]]--;
            if (freq[s[left]] == 0) {
                freq.erase(s[left]);           // this character is now fully out of the window
            }
            left++;
        }
        best = max(best, right - left + 1);
    }
    return best;
}

int main() {
    cout << lengthOfLongestSubstringKDistinct("eceba", 2) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    int lengthOfLongestSubstringKDistinct(String s, int k) {
        if (k == 0) return 0;
        Map<Character, Integer> freq = new HashMap<>();
        int left = 0, best = 0;
        for (int right = 0; right < s.length(); right++) {
            char c = s.charAt(right);
            freq.put(c, freq.getOrDefault(c, 0) + 1);
            while (freq.size() > k) {
                char leftChar = s.charAt(left);
                freq.put(leftChar, freq.get(leftChar) - 1);
                if (freq.get(leftChar) == 0) {
                    freq.remove(leftChar);          // this character is now fully out of the window
                }
                left++;
            }
            best = Math.max(best, right - left + 1);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.lengthOfLongestSubstringKDistinct("eceba", 2));
    }
}
```

**python**

```python
def length_of_longest_substring_k_distinct(s, k):
    if k == 0:
        return 0
    freq = {}
    left = 0
    best = 0
    for right in range(len(s)):
        freq[s[right]] = freq.get(s[right], 0) + 1
        while len(freq) > k:
            freq[s[left]] -= 1
            if freq[s[left]] == 0:
                del freq[s[left]]              # this character is now fully out of the window
            left += 1
        best = max(best, right - left + 1)
    return best


if __name__ == "__main__":
    print(length_of_longest_substring_k_distinct("eceba", 2))
```

### Why This Works

Every character enters the window exactly once as the right edge passes it, and leaves the window at most once as the left edge passes it, so the total work across the whole scan stays proportional to the length of the string, no matter how often the window has to shrink.

> **Note**
> 
> **Time:** O(n), since both edges of the window move forward across the string only once in total.  
> **Space:** O(k), for the frequency map, which never holds more than k plus one distinct characters at any moment.

---

## 10. Complexity Comparison

![](../images/longest-substring-with-at-most-k-distinct-characters/1786174058906-963584874.png)

*A sliding window avoids rechecking the same characters again and again*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every substring | O(n squared) | O(k) | Correct but slow for longer strings. |
| Sliding window with frequency map | O(n) | O(k) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a strong template for a whole family of sliding window problems built around a constraint on distinct characters or values within the window.

### Common Mistakes

- Forgetting to remove a character from the frequency map entirely once its count reaches zero, which would make the distinct count stay too high.
- Shrinking the window even when it is already valid, which wastes work and can shrink it more than necessary.
- Not handling k equal to zero as a special case that always results in an answer of zero.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equal to 0 | No substring is ever valid, the answer is 0. |
| k greater than or equal to the number of distinct characters in the whole string | The whole string itself is the answer. |
| A string with all identical characters | The whole string is always valid, regardless of k, as long as k is at least 1. |

### Interview Tips

Explain clearly why the left edge only needs to move forward, never backward, since this is what keeps the sliding window at linear time overall. Mentioning that this exact pattern reappears in Longest Substring Without Repeating Characters, just with k equal to the alphabet size, shows a broader understanding of the technique.

> **Note**
> 
> If the interviewer asks **"how would you solve this with exactly k distinct characters instead of at most k"**, think: compute the answer for at most k characters, subtract the answer for at most k minus 1 characters, since that removes windows that use fewer than k distinct characters.

### Interview Follow-up Questions

- How would you modify this to require exactly k distinct characters instead of at most k?
- How would you return the actual substring, not just its length?
- What changes if the input could be a live stream of characters instead of a fixed string?

### Pattern Connections

- Longest Substring Without Repeating Characters, the special case of this exact problem where k equals the size of the character set.
- Minimum Window Substring and Fruit Into Baskets, which reuse the same grow and shrink sliding window structure with a different validity condition.

> **Note**
> 
> Brute force: O(n squared) time, O(k) space. Optimized: O(n) time, O(k) space.

---

## 12. Final Summary

- **Pattern:** sliding window with a character frequency map, shrinking only when the distinct character constraint is broken.
- **Core Idea:** grow the window freely, and shrink it from the left only when it briefly holds more than k distinct characters.
- **Time:** O(n squared) for the brute force, O(n) for the optimized version.
- **Space:** O(k) for both solutions, for the set or map of distinct characters.
- **Most Important Observation:** both edges of the window only ever move forward, which is what keeps the total work linear.
- **Interview Difficulty:** medium, correctly removing a character from the map once its count hits zero is the detail most likely to be missed.
- **One line memory trick:** grow right freely, shrink left only when there are too many distinct characters.

---

# Practice in the code editor

## Problem

Given a string s and an integer k, return the length of the longest substring of s that contains at most k distinct characters.

A substring is a contiguous non-empty sequence of characters within the string. Characters that repeat inside the substring count only once toward the k distinct characters.

If k is 0, no non-empty substring is allowed and the answer is 0. If k is at least the number of distinct characters in s, the whole string qualifies.

Input format: The first line contains the string s. The second line contains the integer k.

Output format: Print a single integer, the length of the longest substring with at most k distinct characters.

## Examples

**Example 1**

```
Input:  s = "eceba", k = 2
Output: 3
```

The substring is "ece" with length 3. It uses only the characters 'e' and 'c'.
**Example 2**

```
Input:  s = "aa", k = 1
Output: 2
```

The substring is "aa" with length 2.
**Example 3**

```
Input:  s = "abaccc", k = 2
Output: 4
```

The substring "accc" uses only 'a' and 'c' and has length 4. Any longer substring would include 'b' as well, which makes 3 distinct characters.

## Constraints

- `1 <= s.length <= 5 * 10^4`
- `0 <= k <= 50`

## Hints

<details><summary>Hint 1</summary>

Use a sliding window with counts of characters inside it.

</details>

<details><summary>Hint 2</summary>

Grow the right end every step.

</details>

<details><summary>Hint 3</summary>

While the window has more than k distinct characters, shrink it from the left.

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
eceba
2
```

Expected output:

```
3
```

