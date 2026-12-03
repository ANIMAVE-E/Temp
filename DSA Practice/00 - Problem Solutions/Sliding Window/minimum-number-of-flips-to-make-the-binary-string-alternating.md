# Minimum Number of Flips to Make the Binary String Alternating

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: recomputing mismatch counts per rotation versus a fixed-size sliding window over a doubled string, tracking two mismatch counts in parallel.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-number-of-flips-to-make-the-binary-string-alternating  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-number-of-flips-to-make-the-binary-string-alternating

## 1. Problem Statement

Given a binary string **s**, in one operation you may remove the first character of s and append it to the end (a rotation). You may perform this operation any number of times. Return the minimum number of character flips (changing a 0 to 1 or vice versa) needed so that, after some number of rotations, the string becomes alternating (no two adjacent characters are the same).

![](../images/minimum-number-of-flips-to-make-the-binary-string-alternating/1785009283408-424130147.png)

*Double the string to simulate every rotation, then slide a fixed-size window comparing against both alternating patterns*

| Aspect | Detail |
|---|---|
| Input | A binary string s |
| Output | The minimum number of flips needed, over every possible rotation of s, to make it alternating |
| Goal | Find this without literally rotating the string n times and re-scanning each rotation from scratch |
| Constraints | 1 <= s.length <= 10^5; s[i] is '0' or '1' |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Any ROTATION of s is allowed, not just s itself | Double the string (s + s); every rotation of s appears as some fixed-size window of length n inside the doubled string |
| Only 2 possible target "alternating" patterns exist ("0101..." and "1010...") | Track mismatch counts against BOTH patterns simultaneously as the window slides |
| The window has a FIXED size (n), sliding across a longer string | A fixed-size sliding window, updating mismatch counts in O(1) per shift rather than recomputing from scratch |

---

## 3. Understand the Problem

Given a binary string s, allowing any number of rotations (moving characters from the front to the back), find the fewest flips needed to make some rotation of s alternating.

> **Analogy: Testing Every Cut of a Circular Rope Against Two Rulers**
> 
> Like having a circular rope of binary beads and wanting to cut it at some point to lay it out straight so it alternates perfectly. Doubling the rope's pattern and sliding a ruler of the rope's original length across it simulates every possible cut point, and checking each cut against both possible alternating rulers ("starts with 0" and "starts with 1") finds the cheapest fix.

![](../images/minimum-number-of-flips-to-make-the-binary-string-alternating/1785009285425-294892839.png)

*Sliding a fixed-size window over the doubled string simulates cutting the rope at every possible rotation point*

---

## 4. Understand with Examples

### Example: s = "111000"

| Step | Result | Why |
|---|---|---|
| Trying every rotation and both alternating targets, the best found needs 2 flips | Minimum flips: 2 | Rotating to "110001" and flipping 2 characters, or a similar rotation, achieves an alternating string with only 2 changes |
| Answer | 2 | No rotation and flip combination can do better than 2 flips |

### Example: s = "010"

| Step | Result | Why |
|---|---|---|
| s itself is already "010", which alternates perfectly | Minimum flips: 0 | No rotation or flip is needed at all |
| Answer | 0 | s is already alternating in its original form |

### Edge case: s has length 1

A single character is trivially alternating on its own (there are no adjacent pairs to compare), so the answer is always 0 regardless of the character's value.

---

## 5. How Should We Think?

Before literally rotating the string n times and re-checking each rotation from scratch, notice that doubling the string turns every rotation into a fixed-size window.

> 💡 **Building the Intuition**
> 
> Observation 1: Rotating s by k positions is exactly the substring of (s + s) starting at index k and running for n characters, so doubling s and sliding a window of length n across it covers every possible rotation.  
>   
> Observation 2: An alternating binary string of a given length is always one of exactly 2 possibilities: starting with '0' (0,1,0,1,...) or starting with '1' (1,0,1,0,...). Every candidate window must be compared against both.  
>   
> Observation 3: For a fixed target pattern, the number of flips needed for a window is exactly its mismatch count against that pattern; this mismatch count can be maintained incrementally as the window slides, adding the entering position's mismatch status and removing the leaving position's.  
>   
> Observation 4: Track two running mismatch counts (one per target pattern) simultaneously as the window slides across the doubled string, and record the overall minimum across both counts and every window position.  
>   
> Recognizing that doubling the string converts "try every rotation" into a fixed-size sliding window, and that only 2 target patterns ever need checking, turns an apparently expensive rotation search into a single linear pass.

This is the fixed-size sliding window pattern, tracking two running mismatch counts in parallel (one per possible alternating target), updated incrementally as the window slides across the doubled string.

---

## 6. Brute Force Solution

For every possible rotation starting point, slice out the window from the doubled string and count mismatches against both target patterns directly.

### Step by step algorithm

- Double s to simulate every rotation as a substring.
- For every possible starting index (representing one rotation), slice out the length-n window and count its mismatches against both alternating target patterns from scratch.

**python**

```python
def min_flips(s):
    n = len(s)
    best = n
    doubled = s + s
    for start in range(n):                                                  # try every possible rotation as a starting point
        window = doubled[start:start + n]
        mismatch1 = sum(1 for i, c in enumerate(window) if c != ('0' if i % 2 == 0 else '1'))
        mismatch2 = sum(1 for i, c in enumerate(window) if c != ('1' if i % 2 == 0 else '0'))
        best = min(best, mismatch1, mismatch2)
    return best


if __name__ == "__main__":
    print(min_flips("1110"))
```

**java**

```java
import java.util.*;

public class Main {
    int minFlips(String s) {
        int n = s.length();
        int best = n;
        String doubled = s + s;
        for (int start = 0; start < n; start++) {                                 // try every possible rotation as a starting point
            String window = doubled.substring(start, start + n);
            int mismatch1 = 0, mismatch2 = 0;
            for (int i = 0; i < n; i++) {
                char expected1 = (i % 2 == 0) ? '0' : '1';
                char expected2 = (i % 2 == 0) ? '1' : '0';
                if (window.charAt(i) != expected1) mismatch1++;
                if (window.charAt(i) != expected2) mismatch2++;
            }
            best = Math.min(best, Math.min(mismatch1, mismatch2));
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minFlips("1110"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minFlips(string s) {
    int n = (int)s.size();
    int best = n;
    string doubled = s + s;
    for (int start = 0; start < n; start++) {                                   // try every possible rotation as a starting point
        string window = doubled.substr(start, n);
        int mismatch1 = 0, mismatch2 = 0;
        for (int i = 0; i < n; i++) {
            char expected1 = (i % 2 == 0) ? '0' : '1';
            char expected2 = (i % 2 == 0) ? '1' : '0';
            if (window[i] != expected1) mismatch1++;
            if (window[i] != expected2) mismatch2++;
        }
        best = min(best, min(mismatch1, mismatch2));
    }
    return best;
}

int main() {
    cout << minFlips("1110") << endl;
    return 0;
}
```

### Why the code is written this way

- The doubled string is built once upfront, letting every rotation be expressed as a simple substring slice.
- Both mismatch counts are recomputed directly for every rotation, since this version does not yet share work between overlapping windows.
- best tracks the minimum across every rotation and both target patterns simultaneously.

---

## 7. Analyze the Brute Force

Every possible rotation is checked directly against both target patterns, so the correct minimum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each of the n rotations recomputes its mismatch counts over a window of length n.  
> **Space:** O(n) for the doubled string.

**Limitation:** recomputing both mismatch counts from scratch for every rotation ignores that shifting the window by one position only changes a single entering and a single leaving character, which can be tracked incrementally instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force recomputes both mismatch counts from scratch for every rotation. Instead, maintain two running mismatch counts (against each of the two target patterns) as a single window slides across the doubled string. Adding the entering character updates both counts by checking it against both patterns' expected value at that position; once the window exceeds size n, removing the leaving character's contribution similarly updates both counts. Track the minimum of both counts across every valid window position.

Slide a window across the doubled string. At each position, update mismatch1 and mismatch2 by checking the entering character against both target patterns' expected value there. Once the window reaches size n, also remove the leaving character's contribution to both counts. Track the minimum of mismatch1 and mismatch2 across every fully-formed window.

---

## 9. Optimized Solution

Slide a fixed-size window of length n across the doubled string, maintaining two running mismatch counts in parallel.

### Dry run for s = "1110" (n = 4, doubled = "11101110")

| i | char | Enter effect | Leave effect (i >= n) | mismatch1 | mismatch2 | Window complete? | Min so far |
|---|---|---|---|---|---|---|---|
| 0 | 1 | vs pattern1 ('0'): mismatch. vs pattern2 ('1'): match | - | 1 | 0 | No (filling) | - |
| 1 | 1 | vs pattern1 ('1'): match. vs pattern2 ('0'): mismatch | - | 1 | 1 | No (filling) | - |
| 2 | 1 | vs pattern1 ('0'): mismatch. vs pattern2 ('1'): match | - | 2 | 1 | No (filling) | - |
| 3 | 0 | vs pattern1 ('1'): mismatch. vs pattern2 ('0'): match | - | 3 | 1 | Yes, window [0,3] | 1 |
| 4 | 1 | vs pattern1 ('0'): mismatch (+1). vs pattern2 ('1'): match (+0) | index 0 ('1') was a mismatch vs pattern1 (-1), a match vs pattern2 (-0) | 3 | 1 | Yes, window [1,4] | 1 |

> **Continuing the slide**
> 
> The remaining window positions [2,5], [3,6], [4,7] each also settle at a minimum of 1 (the full trace confirms mismatch1 stays 3 and mismatch2 stays 1 throughout), so the overall answer is 1, matching the expected result.

**python**

```python
def min_flips(s):
    n = len(s)
    doubled = s + s
    mismatch1 = 0                                                            # mismatches against pattern starting '0': 0,1,0,1,...
    mismatch2 = 0                                                            # mismatches against pattern starting '1': 1,0,1,0,...
    best = n
    for i, c in enumerate(doubled):
        expected1 = '0' if i % 2 == 0 else '1'
        expected2 = '1' if i % 2 == 0 else '0'
        if c != expected1:
            mismatch1 += 1
        if c != expected2:
            mismatch2 += 1
        if i >= n:
            leave = i - n
            leave_char = doubled[leave]
            leave_expected1 = '0' if leave % 2 == 0 else '1'
            leave_expected2 = '1' if leave % 2 == 0 else '0'
            if leave_char != leave_expected1:
                mismatch1 -= 1                                               # the character leaving the window is removed from the running mismatch count
            if leave_char != leave_expected2:
                mismatch2 -= 1
        if i >= n - 1:
            best = min(best, mismatch1, mismatch2)
    return best


if __name__ == "__main__":
    print(min_flips("1110"))
```

**java**

```java
import java.util.*;

public class Main {
    int minFlips(String s) {
        int n = s.length();
        String doubled = s + s;
        int mismatch1 = 0;                                                          // mismatches against pattern starting '0': 0,1,0,1,...
        int mismatch2 = 0;                                                         // mismatches against pattern starting '1': 1,0,1,0,...
        int best = n;
        for (int i = 0; i < doubled.length(); i++) {
            char c = doubled.charAt(i);
            char expected1 = (i % 2 == 0) ? '0' : '1';
            char expected2 = (i % 2 == 0) ? '1' : '0';
            if (c != expected1) mismatch1++;
            if (c != expected2) mismatch2++;
            if (i >= n) {
                int leave = i - n;
                char leaveChar = doubled.charAt(leave);
                char leaveExpected1 = (leave % 2 == 0) ? '0' : '1';
                char leaveExpected2 = (leave % 2 == 0) ? '1' : '0';
                if (leaveChar != leaveExpected1) mismatch1--;                          // the character leaving the window is removed from the running mismatch count
                if (leaveChar != leaveExpected2) mismatch2--;
            }
            if (i >= n - 1) best = Math.min(best, Math.min(mismatch1, mismatch2));
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minFlips("1110"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minFlips(string s) {
    int n = (int)s.size();
    string doubled = s + s;
    int mismatch1 = 0;                                                            // mismatches against pattern starting '0': 0,1,0,1,...
    int mismatch2 = 0;                                                           // mismatches against pattern starting '1': 1,0,1,0,...
    int best = n;
    for (int i = 0; i < (int)doubled.size(); i++) {
        char c = doubled[i];
        char expected1 = (i % 2 == 0) ? '0' : '1';
        char expected2 = (i % 2 == 0) ? '1' : '0';
        if (c != expected1) mismatch1++;
        if (c != expected2) mismatch2++;
        if (i >= n) {
            int leave = i - n;
            char leaveChar = doubled[leave];
            char leaveExpected1 = (leave % 2 == 0) ? '0' : '1';
            char leaveExpected2 = (leave % 2 == 0) ? '1' : '0';
            if (leaveChar != leaveExpected1) mismatch1--;                            // the character leaving the window is removed from the running mismatch count
            if (leaveChar != leaveExpected2) mismatch2--;
        }
        if (i >= n - 1) best = min(best, min(mismatch1, mismatch2));
    }
    return best;
}

int main() {
    cout << minFlips("1110") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass over the doubled string (length 2n) with O(1) work per character.  
> **Space:** O(n) for the doubled string.

### Why This Works

Doubling s guarantees that every possible rotation of s appears as some contiguous length-n window inside the doubled string, so scanning all such windows covers every rotation exactly once. Maintaining both mismatch counts incrementally (adding the entering character's mismatch status, removing the leaving character's once the window is full-sized) avoids ever recomputing a window's mismatch count from scratch.

| Case | What happens |
|---|---|
| i < n (window still filling) | Mismatch counts accumulate, but no comparison to best happens yet |
| i >= n - 1 (window complete) | Compare both running mismatch counts against the current best |
| i >= n (window sliding, not just filling) | The leaving character's contribution is removed from both running counts |

### Code walkthrough

- Both mismatch1 and mismatch2 are updated for every character, since each new character must be checked against both target patterns.
- The leaving-character removal only triggers once i >= n, ensuring the window never shrinks below length n.
- best is updated only once the window is fully formed (i >= n - 1), avoiding comparing an incomplete window.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (recompute mismatches per rotation) | O(n squared) | O(n) | Each rotation independently recomputes both mismatch counts from scratch |
| Optimized (fixed-size sliding window, dual mismatch tracking) | O(n) | O(n) | A single pass maintains both running mismatch counts incrementally |

---

## 11. Key Takeaways

Doubling the string to simulate rotations, combined with tracking mismatches against both possible alternating targets simultaneously, turns an apparently expensive "try every rotation" search into a single linear fixed-size sliding window pass.

### Common mistakes

- Forgetting that there are exactly 2 possible alternating target patterns, and only checking one of them.
- Physically rotating the string n times and re-scanning each rotation, instead of doubling the string once and sliding a fixed-size window across it.
- Recomputing mismatch counts from scratch at every window position instead of maintaining them incrementally.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| s.length = 1 | The answer is always 0, since a single character is trivially alternating |
| s is already alternating | The answer is 0, found when the window aligned with s itself has zero mismatches against one of the two patterns |
| n is odd | Both target patterns remain valid options; the odd length changes nothing about the technique |

### Interview tips

- Explicitly state upfront that doubling the string turns "try every rotation" into "slide a fixed-size window", since this reframing is the key insight that unlocks the linear-time solution.

> **If The Interviewer Says This, Think This**
> 
> "Any rotation is allowed, minimize flips/changes to reach some target property" points toward doubling the string to simulate rotations as a fixed-size sliding window, then tracking mismatch counts against every fixed number of possible targets in parallel.

### Interview Follow-up Questions

- How would you also report which rotation and pattern achieves the minimum? Track the window's starting index and which pattern (1 or 2) achieved the minimum at the moment best is updated.
- What if flips had different costs depending on position or character? The running mismatch counts would need to become running cost sums instead of simple counts, but the same incremental sliding window technique still applies.
- How would this generalize to a k-ary alphabet instead of binary? There would be more than 2 possible "alternating" target patterns to track in parallel (though for k > 2, "alternating" typically needs a more careful definition), scaling the number of tracked running counts accordingly.

### Pattern Connections

- A fixed-size sliding window problem using the "double the array/string to simulate rotation" technique, combined with tracking multiple candidate targets (here, 2 alternating patterns) in parallel rather than just one running sum.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(n) space.  
> Optimized (fixed-size sliding window, dual mismatch tracking): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window over a doubled string, tracking mismatch counts against 2 candidate alternating patterns in parallel
- **Core Idea:** Doubling s turns every rotation into a fixed-size window; only 2 possible alternating targets ever need checking
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Every rotation of s is exactly some length-n window of (s + s), and there are only 2 possible alternating target patterns to compare against
- **Interview Difficulty:** Hard
- **One-line memory trick:** Double the string, slide a fixed window, track mismatches against both "0101..." and "1010..."

---

# Practice in the code editor

## Problem

You are given a binary string s. You are allowed to perform two types of operations on the string in any sequence:
- Type-1: Remove the character at the start of the string s and append it to the end of the string.
- Type-2: Pick any character in s and flip its value, i.e., if its value is '0' it becomes '1' and vice-versa.

Return the minimum number of type-2 operations you need to perform such that s becomes alternating.

The string is called alternating if no two adjacent characters are equal. For example, the strings "010" and "1010" are alternating, while the string "0100" is not.

Type-1 operations are free and can be used any number of times, so in effect you may pick any rotation of s and then count how many characters must be flipped to make that rotation alternating. The answer is the smallest such count.

Input format: a single line containing the string s.

Output format: print a single integer, the minimum number of type-2 operations.

## Examples

**Example 1**

```
Input:  s = "111000"
Output: 2
```

Use the first operation two times to make s = "100011".
Then, use the second operation on the third and sixth elements to make s = "101010".
**Example 2**

```
Input:  s = "010"
Output: 0
```

The string is already alternating.
**Example 3**

```
Input:  s = "1110"
Output: 1
```

Use the second operation on the second element to make s = "1010".

## Constraints

- `1 <= s.length <= 10^5`
- `s[i] is either '0' or '1'`

## Hints

<details><summary>Hint 1</summary>

Doubling s (s + s) lets every possible rotation be read off as a fixed-size window of length n.

</details>

<details><summary>Hint 2</summary>

There are only 2 possible alternating target patterns of a given length: one starting with '0' and one starting with '1'.

</details>

<details><summary>Hint 3</summary>

Slide a fixed-size window across the doubled string, maintaining a running mismatch count against both target patterns in parallel, and track the overall minimum.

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
    // Print the minimum number of flips needed so that some rotation of
    // s becomes alternating.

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
        // Print the minimum number of flips needed so that some rotation of
        // s becomes alternating.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the minimum number of flips needed so that some rotation of
    # s becomes alternating.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];

// Write your solution here.
// Print the minimum number of flips needed so that some rotation of
// s becomes alternating.

```

## Sample test cases

**Test 1**

Input:

```
111000
```

Expected output:

```
2
```
**Test 2**

Input:

```
010
```

Expected output:

```
0
```
**Test 3**

Input:

```
1110
```

Expected output:

```
1
```

