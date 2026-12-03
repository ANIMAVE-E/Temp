# Maximum Number of Vowels in a Substring of Given Length

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: sliding-window, string · Category: Sliding Window

> Brute force to optimized: recounting vowels from scratch for every window versus a fixed-size sliding window that adjusts a running count by one character at a time.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-number-of-vowels-in-a-substring-of-given-length  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-number-of-vowels-in-a-substring-of-given-length

## 1. Problem Statement

**Problem Summary:** Given a string s and an integer k, find and return the maximum number of vowel letters in any substring of s having length exactly k. Vowel letters are a, e, i, o, and u.

![](../images/maximum-number-of-vowels-in-a-substring-of-given-length/1785400290891-564651339.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | s, k |
| Output | The maximum vowel count among all length-k substrings of s |
| Goal | Avoid recounting vowels from scratch for every window |
| Constraints | 1 <= s.length <= 100000; 1 <= k <= s.length; s consists of lowercase English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The window length is FIXED at exactly k | A fixed-size sliding window |
| Every window shares almost all of its characters with its neighbor | Update a running vowel count incrementally instead of recounting the whole window |

---

## 3. Understand the Problem

Given s and k, check every contiguous substring of exactly k characters, and return the highest count of vowels found in any of them.

> **Analogy: Scanning a Sentence Through a Fixed-Width Window**
> 
> Picture sliding a small fixed-width window across a sentence, one letter at a time, and tracking the most vowels ever visible through that window at once.

---

## 4. Understand with Examples

### Example: s = "abciiidef", k = 3

The window "iii" contains 3 vowels, the maximum possible for any length-3 window here.

### Example: s = "leetcode", k = 3

The best window, such as "eet" or "ode", contains 2 vowels.

### Edge case: k equals the length of s

There is only one possible window, the entire string, so its vowel count is the answer directly.

---

## 5. How Should We Think?

Before recomputing every window's vowel count from scratch, notice that neighboring windows of a fixed size overlap almost entirely.

> 💡 **Building the Intuition**
> 
> Observation 1: A window of length k moving forward by one position loses exactly its leftmost character and gains exactly one new rightmost character.  
>   
> Observation 2: The new window's vowel count can therefore be derived from the previous window's count with one addition and one subtraction, not a full recount.  
>   
> Observation 3: Count the first window's vowels directly, once, then slide forward, adjusting the count by whether the entering and leaving characters are vowels.  
>   
> Observation 4: Track the maximum count seen across every window position.

This leads directly to a fixed-size sliding window that maintains a running vowel count instead of rescanning each window.

---

## 6. Brute Force Solution

For every possible starting index, count the vowels in that length-k substring directly, and track the best count found.

### Step by step algorithm

- For every starting index i from 0 to s.length minus k, examine the substring from i to i plus k minus 1.
- Count how many of those k characters are vowels.
- Track the maximum count seen across every starting index.

![](../images/maximum-number-of-vowels-in-a-substring-of-given-length/1785400292681-9059762.png)

*Brute force flow: recount vowels from scratch for every window*

**python**

```python
def max_vowels(s, k):
    vowels = set('aeiou')
    best = 0
    for i in range(len(s) - k + 1):
        count = sum(1 for c in s[i:i + k] if c in vowels)   # recount every single window
        best = max(best, count)
    return best
```

**java**

```java
public class Main {
    static boolean isVowel(char c) {
        return "aeiou".indexOf(c) != -1;
    }

    static int maxVowels(String s, int k) {
        int best = 0;
        for (int i = 0; i + k <= s.length(); i++) {
            int count = 0;
            for (int j = i; j < i + k; j++) if (isVowel(s.charAt(j))) count++;  // recount every single window
            best = Math.max(best, count);
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isVowel(char c) { return string("aeiou").find(c) != string::npos; }

int maxVowels(string s, int k) {
    int best = 0;
    for (int i = 0; i + k <= (int)s.size(); i++) {
        int count = 0;
        for (int j = i; j < i + k; j++) if (isVowel(s[j])) count++;   // recount every single window
        best = max(best, count);
    }
    return best;
}
```

### Why the code is written this way

- Every window's vowel count is computed independently, with no memory of the previous window.
- The inner loop re-examines all k characters for every one of the roughly n minus k plus 1 starting positions.

---

## 7. Analyze the Brute Force

### Dry run for s = "abciiidef", k = 3

| Window | Vowel count |
|---|---|
| "abc" | 1 |
| "bci" | 1 |
| "cii" | 2 |
| "iii" | 3 |
| "iid" | 2 |

> **Time and Space Complexity**
> 
> **Time:** O(n times k), recounting k characters for each of roughly n windows.  
> **Space:** O(1).

**Limitation:** almost all of that recounting work is repeated needlessly, since neighboring windows share all but one character.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why recounting every window is wasteful: each new window differs from the previous one by exactly one character leaving and one entering.  
>   
> What is the actual update needed: add 1 to the running count if the entering character is a vowel, subtract 1 if the leaving character was a vowel.  
>   
> The core idea: count the first window once directly, then slide the window one step at a time, updating the count in O(1) per step instead of recounting.

Count the vowels in the first k characters directly. Then, for each position the window slides forward, add 1 if the newly entering character is a vowel, and subtract 1 if the character just leaving the window was a vowel, tracking the best count seen.

---

## 9. Optimized Solution

### Dry run for s = "abciiidef", k = 3

| Step | Entering | Leaving | Running count |
|---|---|---|---|
| Initial window "abc" | - | - | 1 |
| Slide to "bci" | 'i' (vowel, +1) | 'a' (vowel, -1) | 1 |
| Slide to "cii" | 'i' (vowel, +1) | 'b' (not vowel) | 2 |
| Slide to "iii" | 'i' (vowel, +1) | 'c' (not vowel) | 3 |

![](../images/maximum-number-of-vowels-in-a-substring-of-given-length/1785400294171-426916838.png)

*Optimized flow: add the entering character, drop the leaving one, track the best*

**python**

```python
def max_vowels(s, k):
    vowels = set('aeiou')
    count = sum(1 for c in s[:k] if c in vowels)      # first window, counted once
    best = count
    for i in range(k, len(s)):
        if s[i] in vowels:
            count += 1                                  # entering character
        if s[i - k] in vowels:
            count -= 1                                  # leaving character
        best = max(best, count)
    return best
```

**java**

```java
public class Main {
    static boolean isVowel(char c) {
        return "aeiou".indexOf(c) != -1;
    }

    static int maxVowels(String s, int k) {
        int count = 0;
        for (int i = 0; i < k; i++) if (isVowel(s.charAt(i))) count++;  // first window, counted once
        int best = count;
        for (int i = k; i < s.length(); i++) {
            if (isVowel(s.charAt(i))) count++;              // entering character
            if (isVowel(s.charAt(i - k))) count--;          // leaving character
            best = Math.max(best, count);
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isVowel(char c) { return string("aeiou").find(c) != string::npos; }

int maxVowels(string s, int k) {
    int count = 0;
    for (int i = 0; i < k; i++) if (isVowel(s[i])) count++;   // first window, counted once
    int best = count;
    for (int i = k; i < (int)s.size(); i++) {
        if (isVowel(s[i])) count++;                    // entering character
        if (isVowel(s[i - k])) count--;                 // leaving character
        best = max(best, count);
    }
    return best;
}
```

### Why This Works

Since each new window differs from the previous one by exactly one leaving and one entering character, adjusting the running count by those two characters alone always produces the exact vowel count for the new window, without ever re-examining the characters that stayed in the window.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass across the string.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recount every window) | O(n times k) | O(1) | Correct, but wastes work re-examining shared characters. |
| Optimized (fixed-size sliding window) | O(n) | O(1) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

This is a textbook fixed-size sliding window: once the first window is counted, every later window is derived in O(1) by adjusting for exactly one entering and one leaving character.

### Common Mistakes

- Recomputing the vowel count from scratch for every window instead of adjusting incrementally.
- Forgetting to check the leaving character, the one at index i minus k, not the one at index i minus k minus 1.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals s.length | Only one window exists, the whole string. |
| No vowels anywhere in s | The answer is 0. |

### Interview Tips

Explaining the window as "losing exactly one character and gaining exactly one" is the fastest way to justify why an O(1) per-step update is possible.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid recounting every window"**, think: count the first window once, then adjust by exactly the entering and leaving characters.

### Interview Follow-up Questions

- How would this change if the window size k could vary between queries?
- Can you adapt this technique to track the maximum count of any fixed set of characters, not just vowels?

### Pattern Connections

- Any fixed-size sliding window problem that maintains a running count or sum, adjusting for one entering and one leaving element per step.

> **Complexity Summary**
> 
> The brute force runs in O(n times k) time; the optimized sliding window runs in O(n) time. Both use O(1) space.

---

## 12. Final Summary

- **Pattern:** fixed-size sliding window with an incrementally maintained count.
- **Core Idea:** count the first window once, then adjust the running count by exactly the entering and leaving characters as the window slides.
- **Time:** O(n times k) for the brute force, O(n) for the optimized sliding window.
- **Space:** O(1) for both.
- **Most Important Observation:** neighboring fixed-size windows differ by exactly one character on each side.
- **Interview Difficulty:** straightforward once the fixed-window pattern is recognized.
- **One line memory trick:** count once, then add the new, drop the old.

---

# Practice in the code editor

## Problem

Given a string s and an integer k, return the maximum number of vowel letters in any substring of s with length k.

Vowel letters in English are 'a', 'e', 'i', 'o', and 'u'.

A substring is a contiguous block of characters, so there are s.length - k + 1 substrings of length k. Count the vowels in each of them and return the largest count. If no substring of length k contains a vowel, the answer is 0.

Input format: The first line contains the string s. The second line contains the integer k.

Output format: Print a single integer, the maximum number of vowels.

## Examples

**Example 1**

```
Input:  s = "abciiidef", k = 3
Output: 3
```

The substring "iii" contains 3 vowel letters.
**Example 2**

```
Input:  s = "aeiou", k = 2
Output: 2
```

Any substring of length 2 contains 2 vowels.
**Example 3**

```
Input:  s = "leetcode", k = 3
Output: 2
```

"lee", "eet" and "ode" contain 2 vowels.

## Constraints

- `1 <= s.length <= 10^5`
- `s consists of lowercase English letters`
- `1 <= k <= s.length`

## Hints

<details><summary>Hint 1</summary>

Count vowels in the very first window of size k directly.

</details>

<details><summary>Hint 2</summary>

Slide the window forward one position at a time: increment the count if the entering character is a vowel, and decrement it if the leaving character was a vowel.

</details>

<details><summary>Hint 3</summary>

Track the maximum running count seen across every window position.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    int k;
    cin >> s >> k;

    // Write your solution here.
    // Print the maximum number of vowels (a, e, i, o, u) in any substring of
    // s with length k.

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
        int k = sc.nextInt();

        // Write your solution here.
        // Print the maximum number of vowels (a, e, i, o, u) in any substring of
        // s with length k.
    }
}

```

**python**

```python
def main():
    s = input().strip()
    k = int(input())

    # Write your solution here.
    # Print the maximum number of vowels (a, e, i, o, u) in any substring of
    # s with length k.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const k = parseInt(data[1]);

// Write your solution here.
// Print the maximum number of vowels (a, e, i, o, u) in any substring of
// s with length k.

```

## Sample test cases

**Test 1**

Input:

```
abciiidef
3
```

Expected output:

```
3
```
**Test 2**

Input:

```
aeiou
2
```

Expected output:

```
2
```
**Test 3**

Input:

```
leetcode
3
```

Expected output:

```
2
```

