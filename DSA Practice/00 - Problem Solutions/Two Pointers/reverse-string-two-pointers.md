# Reverse String

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: two-pointers · Category: Two Pointers

> Brute force to optimized: a separate reversed array versus two pointers swapping in place.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reverse-string-two-pointers  
Code editor: https://algorithmxlr8.io/solve-dsa/reverse-string-two-pointers

## 1. Problem Statement

Given an array of characters **s**, reverse it in place, using only O(1) extra space.

![](../images/reverse-string-two-pointers/1784887228049-866151987.png)

*Two pointers swap characters from both ends, converging toward the middle*

| Aspect | Detail |
|---|---|
| Input | s, an array of characters |
| Output | s reversed in place |
| Goal | Reverse using only O(1) extra space, no auxiliary array |
| Constraints | 1 <= s.length <= 100000, s[i] is a printable ASCII character |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Must reverse in place with O(1) extra space | No auxiliary array; swap directly within the same array |
| Every element needs to move to its mirrored position | Two pointers starting at both ends, converging toward the middle |
| Only n divided by 2 swaps are actually needed | Stop once the pointers meet or cross, avoiding redundant double-swaps |

---

## 3. Understand the Problem

Given an array of characters **s**, reverse it in place, using only O(1) extra space.

> **Analogy: Flipping a Row of Cards End for End**
> 
> Like flipping a row of face up cards so the whole sequence reads backward, done directly by swapping matching pairs from opposite ends of the row toward the middle, with no second row needed.

![](../images/reverse-string-two-pointers/1784729346882-748674053.png)

*Reverse the array of characters directly in place, no extra array needed*

---

## 4. Understand with Examples

### Example: s = ["h", "e", "l", "l", "o"]

| Step | Result | Why |
|---|---|---|
| Reversing the order of every character | "o", "l", "l", "e", "h" | Each character's new position is exactly mirrored from its original position around the array's center |
| Answer | ["o", "l", "l", "e", "h"] | Every character has swapped places with its mirror-image partner |

### Example: s = ["H", "a", "n", "n", "a", "h"]

| Step | Result | Why |
|---|---|---|
| Reversing the order of every character | "h", "a", "n", "n", "a", "H" | Every character moves to its mirrored position; "Hannah" happens to read the same forwards and backwards except for capitalization |
| Answer | ["h", "a", "n", "n", "a", "H"] | The fully reversed character sequence |

### Edge case: s with a single character

A single character array is trivially its own reverse, **unchanged**.

---

## 5. How Should We Think?

Before building any new array, notice that reversing is really just a set of position swaps: the character at position i and the character at the mirrored position from the end simply need to trade places, for every i up to the halfway point.

> 💡 **Building the Intuition**
> 
> Observation 1: Reversing an array is equivalent to swapping the first element with the last, the second with the second-to-last, and so on, meeting in the middle, since that is literally what "reversed order" means.  
>   
> Observation 2: Since every swap only ever touches two positions that are already inside the original array, no second array is ever needed to hold intermediate results, the swap can happen directly in place.  
>   
> Observation 3: A pointer starting at index 0 and another starting at the last index, both moving one step toward each other after every swap, visits exactly the n divided by 2 pairs that need swapping, and no more, stopping the moment they meet or cross.  
>   
> Observation 4: Continuing past the point where the two pointers meet would simply undo the swaps just made, or swap the middle element with itself uselessly, so the loop must stop strictly before that happens.  
>   
> Whenever a transformation is really a set of mirrored position swaps around a center, use two pointers starting at both ends and converging inward, swapping once per step, rather than building any new structure.

This is the most fundamental instance of the two-pointer-converging-from-both-ends pattern, and recognizing it here makes the same structure easy to spot in related problems like palindrome checks and array rotations.

---

## 6. Brute Force Solution

Build a brand new array by reading the characters from the end backward, then copy that new array back over the original.

### Step by step algorithm

- Build a new array by reading s from the last character to the first.
- Copy the new array back over the original s.

**python**

```python
def reverse_string(s):
    reversed_chars = s[::-1]                                  # builds a completely separate reversed array
    for i in range(len(s)):
        s[i] = reversed_chars[i]


if __name__ == "__main__":
    s = ["h", "e", "l", "l", "o"]
    reverse_string(s)
    print(s)
```

**java**

```java
import java.util.*;

public class Main {
    void reverseString(char[] s) {
        char[] reversed = new char[s.length];                          // builds a completely separate reversed array
        for (int i = 0; i < s.length; i++) {
            reversed[i] = s[s.length - 1 - i];
        }
        for (int i = 0; i < s.length; i++) {
            s[i] = reversed[i];
        }
    }

    public static void main(String[] args) {
        char[] s = {'h', 'e', 'l', 'l', 'o'};
        Main solution = new Main();
        solution.reverseString(s);
        System.out.println(Arrays.toString(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void reverseString(vector<char>& s) {
    vector<char> reversed(s.size());                                  // builds a completely separate reversed array
    for (int i = 0; i < (int)s.size(); i++) {
        reversed[i] = s[s.size() - 1 - i];
    }
    for (int i = 0; i < (int)s.size(); i++) {
        s[i] = reversed[i];
    }
}

int main() {
    vector<char> s = {'h', 'e', 'l', 'l', 'o'};
    reverseString(s);
    for (char c : s) cout << c;
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The reversed sequence is constructed entirely separately, reading the original from back to front, before touching the original array at all.
- The copy-back loop only runs after the entire reversed array has been built, since copying while still reading from the original in reverse could otherwise read from a position already overwritten.
- Both loops run the full length of s, since every single position, not just half, needs to be visited when building and then copying an entirely separate array.

---

## 7. Analyze the Brute Force

Reading the characters backward into a new array and copying it back correctly reverses the array.

> **Time and Space Complexity**
> 
> **Time:** O(n), for building and copying the reversed array.  
> **Space:** O(n), for the separate reversed array, which the problem explicitly wants to avoid.

**Limitation:** reversing does not actually require a second array at all. Swapping characters directly from opposite ends, moving inward, produces the exact same result without any extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force builds an entire second array just to hold values that are already sitting somewhere in the original, at the exact mirrored position. Since a swap only ever needs the two positions directly involved, there is no need to ever hold the full reversed sequence anywhere at once, each pair can be exchanged directly and independently of every other pair. Recognizing that reversal decomposes into exactly n divided by 2 independent pairwise swaps, not one continuous rebuild, replaces the extra array with two simple index pointers that walk toward each other, swapping as they go and needing nothing beyond a single temporary variable per swap.

Use two pointers, one starting at the front and one at the back. Repeatedly swap the characters at the two pointers, then move the front pointer forward and the back pointer backward, stopping once they meet or cross in the middle.

---

## 9. Optimized Solution

Two pointers converging from both ends, swapping as they go.

### Dry run for s = ["h", "e", "l", "l", "o"]

| Left pointer | Right pointer | Array after swap | Why |
|---|---|---|---|
| 0 (h) | 4 (o) | ["o", "e", "l", "l", "h"] | Swapping the first and last characters correctly places each in the other's mirrored position |
| 1 (e) | 3 (l) | ["o", "l", "l", "e", "h"] | The next pair inward is swapped the same way, continuing to build the reversed order from both ends |
| 2 (meets itself) | 2 | stop, pointers have met | With an odd length array, the single middle character never needs to move, so the loop correctly stops here without swapping it with itself |

![](../images/reverse-string-two-pointers/1784729349391-158498379.png)

*Optimized: two pointers swap characters from both ends, converging toward the middle*

**python**

```python
def reverse_string(s):
    left, right = 0, len(s) - 1
    while left < right:
        s[left], s[right] = s[right], s[left]                    # swap the two ends
        left += 1
        right -= 1


if __name__ == "__main__":
    s = ["h", "e", "l", "l", "o"]
    reverse_string(s)
    print(s)
```

**java**

```java
import java.util.*;

public class Main {
    void reverseString(char[] s) {
        int left = 0, right = s.length - 1;
        while (left < right) {
            char temp = s[left];
            s[left] = s[right];                                            // swap the two ends
            s[right] = temp;
            left++;
            right--;
        }
    }

    public static void main(String[] args) {
        char[] s = {'h', 'e', 'l', 'l', 'o'};
        Main solution = new Main();
        solution.reverseString(s);
        System.out.println(Arrays.toString(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void reverseString(vector<char>& s) {
    int left = 0, right = (int)s.size() - 1;
    while (left < right) {
        swap(s[left], s[right]);                                          // swap the two ends
        left++;
        right--;
    }
}

int main() {
    vector<char> s = {'h', 'e', 'l', 'l', 'o'};
    reverseString(s);
    for (char c : s) cout << c;
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), each pointer moves inward at most n over 2 times.  
> **Space:** O(1) extra, no additional array is used.

### Why This Works

Swapping the position i with its mirrored position from the end, for every i up to but not including the midpoint, covers every pair that reversal requires exactly once, with no pair repeated and none skipped, since the left pointer and right pointer are always exact mirror images of each other around the array's center by construction. Stopping once left is no longer strictly less than right guarantees the loop halts exactly when every pair has been swapped, whether the array has even length, pointers cross without landing on the same index, or odd length, pointers meet exactly at the single unmoved middle element.

| Array length parity | What happens at the middle |
|---|---|
| Even | The two pointers cross without ever pointing at the same index; every character is swapped with its partner |
| Odd | The two pointers meet at the single middle index, which correctly never needs to be swapped with itself |

### Code walkthrough

- left and right start at index 0 and length minus 1, the two true ends of the array, before any swaps have occurred.
- The loop condition, left strictly less than right, is what prevents the middle element of an odd-length array from being uselessly swapped with itself, and prevents an even-length array's two pointers from swapping the same pair twice.
- The swap itself exchanges the two end characters using a temporary variable, or a language's built-in tuple-swap syntax, affecting only those two positions and nothing else.
- left is incremented and right is decremented together, once per iteration, guaranteeing the two pointers always advance symmetrically toward the center.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (separate reversed array) | O(n) | O(n) | Builds an entire second array before copying it back, more space than the problem allows |
| Optimized (two pointers, in-place swap) | O(n) | O(1) extra | Exactly n divided by 2 swaps, using only a couple of index variables and one temporary value per swap |

---

## 11. Key Takeaways

This is the most fundamental application of the "two pointers converging from both ends" pattern, the same technique used to check palindromes, reverse ranges within a larger structure, and rotate arrays.

### Common mistakes

- Using a loop condition that allows the pointers to be equal instead of strictly less than, which for an even length array would swap the middle two characters back to their original positions on a redundant extra iteration, or for an odd length array would attempt to swap the middle character with itself unnecessarily.
- Building an unnecessary temporary array when swapping in place is both simpler and meets the O(1) space requirement directly.
- Forgetting to advance both pointers together after a swap, which would either skip a needed swap or repeat one, breaking the mirrored correspondence between left and right.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single character array | left and right start equal, so the loop condition is immediately false and the array correctly stays unchanged |
| An even length array | The two pointers meet exactly between the two middle characters, both getting swapped correctly with no leftover unswapped middle element |

### Interview tips

- Mention this exact two pointer swap pattern as the foundation for a whole family of related problems, so the interviewer sees the broader pattern recognition, not just a solution to this one problem.

> **If The Interviewer Says This, Think This**
> 
> "Reverse a sequence in place, O(1) space" points toward two pointers starting at both ends, swapping and converging toward the middle, stopping once they meet or cross.

### Interview Follow-up Questions

- How would you reverse only a subrange of the array, not the whole thing? The exact same two-pointer technique applies, just initializing left and right to the subrange's start and end indices instead of the full array's.
- How does this relate to checking whether a string is a palindrome? A palindrome check uses the identical two-pointer converging structure, just comparing characters for equality instead of swapping them.
- What if the array were a singly linked list instead of an array? Two pointers from both ends no longer work directly, since a singly linked list cannot be traversed backward in O(1); reversing a linked list instead requires re-pointing each node's next reference while walking forward only once.

### Pattern Connections

- The foundational example of the "two pointers converging from both ends" pattern, directly reused, with a comparison instead of a swap, in Valid Palindrome.
- Same in-place swap technique used inside Rotate Array's three-reversal trick, applied there to sub-ranges instead of the whole array.
- Same "stop once pointers meet or cross" loop-termination discipline needed in every converging two-pointer problem, regardless of what happens at each step.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Two pointers converging from both ends, swapping in place
- **Core Idea:** Reversal decomposes into exactly n divided by 2 independent mirrored-position swaps, each handled directly without any auxiliary array
- **Time:** O(n)
- **Space:** O(1) extra
- **Most Important Observation:** Any transformation that pairs up mirrored positions around a center can be done with two converging pointers instead of building a new structure
- **Interview Difficulty:** Easy
- **One-line memory trick:** Swap the ends, walk inward, stop when they meet

---

# Practice in the code editor

## Problem

Write a function that reverses a string. On LeetCode the input string is given as an array of characters s, and you must reverse it by modifying the input array in-place with O(1) extra memory.

Use the two pointer technique: place a pointer left at index 0 and a pointer right at the last index. While left < right, swap s[left] and s[right], then move left one step forward and right one step back. When the pointers meet or cross, every character has been moved to its mirrored position and the string is reversed. This takes O(n) time and needs no second array.

The whole input line is the string s, including any spaces. Letter case is not changed, so "Hannah" becomes "hannaH". A single character stays as it is.

Input format: a single line containing the string s.

Output format: print the reversed string on one line.

## Examples

**Example 1**

```
Input:  s = "hello"
Output: olleh
```

Swap h and o, then e and l; the middle l stays. The result is "olleh".
**Example 2**

```
Input:  s = "Hannah"
Output: hannaH
```

Swap H and h, then a and a, then n and n. Case is kept, so the result is "hannaH".
**Example 3**

```
Input:  s = "a"
Output: a
```

left and right start at the same index, so nothing is swapped.

## Constraints

- `1 <= s.length <= 10^5`
- `s[i] is a printable ASCII character`

## Hints

<details><summary>Hint 1</summary>

Place one pointer at the very start and another at the very end of the string.

</details>

<details><summary>Hint 2</summary>

Swap the characters at the two pointers, then move the left pointer forward and the right pointer backward.

</details>

<details><summary>Hint 3</summary>

Stop once the two pointers meet or cross, since every pair has then been swapped exactly once.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    getline(cin, s);

    // Write your solution here.
    // Print s reversed, using two pointers converging from both ends,
    // swapping characters in place.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.nextLine();

        // Write your solution here.
        // Print s reversed, using two pointers converging from both ends,
        // swapping characters in place.
    }
}

```

**python**

```python
def main():
    s = input()

    # Write your solution here.
    # Print s reversed, using two pointers converging from both ends,
    # swapping characters in place.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').replace(/\n$/, '');

// Write your solution here.
// Print s reversed, using two pointers converging from both ends,
// swapping characters in place.

```

## Sample test cases

**Test 1**

Input:

```
hello
```

Expected output:

```
olleh
```
**Test 2**

Input:

```
Hannah
```

Expected output:

```
hannaH
```

