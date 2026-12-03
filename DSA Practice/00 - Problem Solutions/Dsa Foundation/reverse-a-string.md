# Reverse a String

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: strings, two-pointers · Category: Dsa Foundation

> Brute force to optimized: building a reversed copy in a new array versus swapping in place with two pointers.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reverse-a-string  
Code editor: https://algorithmxlr8.io/solve-dsa/reverse-a-string

## 1. Problem Statement

**Problem Summary:** Given an array of characters s, reverse it so the elements end up in the opposite order, and do this in place, modifying the original array directly rather than returning a new one.

![](../images/reverse-a-string/1784793816036-116766523.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given a character array s, reverse the order of its elements in place, so the first element ends up last and the last ends up first. |
| Input | An array of characters, s. |
| Output | Nothing is returned, s itself is modified so its elements appear in reverse order. |
| Constraints | 1 <= s.length <= 100000, s contains printable ASCII characters. |
| Requirements | This problem explicitly requires an in place modification, using only O(1) extra memory, returning a new array is not an acceptable solution. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Two pointers converging from both ends of a sequence, swapping in place instead of building a reversed copy. |
| Difficulty | Beginner |
| Tags | Strings, Two Pointers |
| Interview Focus | Recognizing that an explicit in place requirement is a strong signal for the two pointer swap pattern, the same converging structure already used for symmetry checks like Valid Palindrome, just swapping instead of comparing. |

---

## 3. Understand the Problem

Given an array of characters **s**, reverse it so the elements end up in the opposite order, and do this **in place**, modifying the original array directly rather than returning a new one.

> **Analogy: Flipping a Line of People**
> 
> Picture a line of people standing shoulder to shoulder, and imagine the person at the very front swapping places with the person at the very back, then the second person swapping with the second to last, and so on, working inward. By the time the two ends of the line meet in the middle, the whole line has been flipped, without ever needing a second line to stand in.

![](../images/reverse-a-string/1784647755465-819809811.png)

*Reverse the array in place, without creating a second array*

---

## 4. Understand with Examples

### Example: s = ["h","e","l","l","o"]

| Before | After |
|---|---|
| ["h","e","l","l","o"] | ["o","l","l","e","h"] |

### Example: s = ["H","a","n","n","a","h"]

| Before | After |
|---|---|
| ["H","a","n","n","a","h"] | ["h","a","n","n","a","H"] |

### Edge case: a single character

An array with just one character is already its own reverse, nothing needs to change.

---

## 5. How Should We Think?

This problem sits right next to Valid Palindrome in the sheet for a reason, it is worth checking exactly how much of that earlier two pointer idea carries over directly.

> 💡 **How Should We Think?**
> 
> Observation 1: Reversing an array in place and checking whether an array is a palindrome both rely on the exact same structural idea, work inward from both ends of the sequence at once.  
>   
> Observation 2: The explicit in place requirement is a strong signal on its own, whenever a problem insists on no extra array, converging pointers from both ends is usually how that gets achieved.  
>   
> Observation 3: This problem is actually simpler than Valid Palindrome, there is no filtering or skipping needed here, every position matters and every position gets touched exactly once.  
>   
> Observation 4: Instead of comparing the two ends like Valid Palindrome did, this problem swaps them, exchanging the values at the two positions directly, then moving both pointers one step inward.

Recognizing this as the same converging two pointer structure as the symmetry check solved just before it, just swapping instead of comparing, is what makes the optimal solution obvious rather than something to search for from scratch.

---

## 6. Brute Force Solution

Create a brand new array, walk through the original array from its last position back to its first, filling the new array in that order, then copy the new array's values back over the original.

### Step by step algorithm

- Create a new array of the same length.
- For every position i, copy the character from position n minus 1 minus i in the original into position i of the new array.
- Copy every value from the new array back into the original array.

![](../images/reverse-a-string/1784647757346-438269972.png)

*Brute force flow: build a reversed copy in a new array, then copy it back*

**python**

```python
def reverse_string(s):
    n = len(s)
    reversed_s = [None] * n                     # a brand new array to hold the reversed order
    for i in range(n):
        reversed_s[i] = s[n - 1 - i]               # walk the original array back to front
    for i in range(n):
        s[i] = reversed_s[i]                       # copy the reversed values back into the original


if __name__ == "__main__":
    s = ["h", "e", "l", "l", "o"]
    reverse_string(s)
    print("".join(s))
```

**java**

```java
import java.util.*;

public class Main {
    void reverseString(char[] s) {
        int n = s.length;
        char[] reversed = new char[n];                // a brand new array to hold the reversed order
        for (int i = 0; i < n; i++) {
            reversed[i] = s[n - 1 - i];                   // walk the original array back to front
        }
        for (int i = 0; i < n; i++) {
            s[i] = reversed[i];                           // copy the reversed values back into the original
        }
    }

    public static void main(String[] args) {
        char[] s = {'h', 'e', 'l', 'l', 'o'};
        Main solution = new Main();
        solution.reverseString(s);
        System.out.println(new String(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void reverseString(vector<char>& s) {
    int n = s.size();
    vector<char> reversed(n);                       // a brand new array to hold the reversed order
    for (int i = 0; i < n; i++) {
        reversed[i] = s[n - 1 - i];                     // walk the original array back to front
    }
    for (int i = 0; i < n; i++) {
        s[i] = reversed[i];                             // copy the reversed values back into the original
    }
}

int main() {
    vector<char> s = {'h', 'e', 'l', 'l', 'o'};
    reverseString(s);
    for (char c : s) {
        cout << c;
    }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The reversed array is built as a completely separate structure first, so that the original array is never read from and written to at the same time during that first pass.
- A second, explicit pass copies every value back into the original array, since the problem requires the original array itself to end up reversed, not just a new array elsewhere.
- Both passes are simple, single direction loops, one filling the new array back to front, and one copying it forward, with no conditional logic needed since every position always participates.

---

## 7. Analyze the Brute Force

This is correct, since every position in the new array is filled directly from the mirrored position in the original.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to fill the new array, and another pass to copy it back.  
> **Space:** O(n), for the entire extra array.

**Limitation:** the problem only asks for the array to be reversed in place, so building a whole second array of the same size is unnecessary. Two values that need to swap positions can simply be exchanged directly, without any extra storage beyond the two positions involved.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why building a reversed copy works but is wasteful: it stores every value a second time, in a whole new array, purely to move each one to its mirrored position.  
>   
> What actually needs to happen to each pair of positions: the values at position i and position n minus 1 minus i simply need to trade places with each other.  
>   
> Can that trade happen without any extra storage beyond the two positions themselves: yes, a direct swap exchanges two values using only a small, constant amount of temporary space, not an entire second array.  
>   
> Can this be applied to every pair at once, working inward: yes, starting one pointer at each end and moving both inward after every swap touches every pair exactly once.  
>   
> The core idea: two pointers, one at each end, swap their values directly and move inward until they meet, using no extra array at all.

Use two pointers, one starting at the first position and one at the last. Swap the characters at those two positions directly, then move both pointers one step inward. Repeat until the pointers meet or cross, at which point the entire array has been reversed.

---

## 9. Optimized Solution

Two pointers start at opposite ends of the array, swap their values directly, then move one step inward, repeating until they meet.

### Dry run for s = ["h","e","l","l","o"]

| Step | Left position | Right position | Array after the swap | Why |
|---|---|---|---|---|
| 1 | 0 ('h') | 4 ('o') | ["o","e","l","l","h"] | The two outermost values trade places directly, no extra array involved. |
| 2 | 1 ('e') | 3 ('l') | ["o","l","l","e","h"] | The next pair inward trades places the same way. |
| 3 | 2 | 2 | Pointers meet, stop | With an odd length array, the single middle element never needs to move. |

![](../images/reverse-a-string/1784647758971-114747493.png)

*Optimized flow: swap the two ends directly and move both pointers inward*

**python**

```python
def reverse_string(s):
    left, right = 0, len(s) - 1
    while left < right:
        s[left], s[right] = s[right], s[left]       # swap the two characters directly in place
        left += 1                                    # move the left pointer inward
        right -= 1                                    # move the right pointer inward


if __name__ == "__main__":
    s = ["h", "e", "l", "l", "o"]
    reverse_string(s)
    print("".join(s))
```

**java**

```java
import java.util.*;

public class Main {
    void reverseString(char[] s) {
        int left = 0, right = s.length - 1;
        while (left < right) {
            char temp = s[left];
            s[left] = s[right];                            // swap the two characters directly in place
            s[right] = temp;
            left++;                                          // move the left pointer inward
            right--;                                          // move the right pointer inward
        }
    }

    public static void main(String[] args) {
        char[] s = {'h', 'e', 'l', 'l', 'o'};
        Main solution = new Main();
        solution.reverseString(s);
        System.out.println(new String(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void reverseString(vector<char>& s) {
    int left = 0, right = s.size() - 1;
    while (left < right) {
        swap(s[left], s[right]);                         // swap the two characters directly in place
        left++;                                            // move the left pointer inward
        right--;                                            // move the right pointer inward
    }
}

int main() {
    vector<char> s = {'h', 'e', 'l', 'l', 'o'};
    reverseString(s);
    for (char c : s) {
        cout << c;
    }
    cout << endl;
    return 0;
}
```

### Why This Works

This works because reversing an array is exactly a collection of independent pairwise swaps, the value that belongs at position i is exactly the value that started at position n minus 1 minus i, and vice versa. Swapping those two positions directly places both values exactly where they need to end up, and doing this for every pair from the outside in, until the two pointers meet or cross, touches every position exactly once with no position ever revisited.

| Case | What Happens | Result |
|---|---|---|
| The two pointers point to two distinct positions | Their values are swapped directly, then both pointers move one step inward | Both positions end up holding exactly the value the reversed array requires |
| The two pointers meet at the same position, an odd length array | The loop condition left less than right becomes false and stops | The single middle element is correctly left untouched, since it never needs to move |
| The two pointers cross without landing on the same position, an even length array | The loop condition becomes false and stops | Every pair has already been swapped exactly once, so the array is fully reversed |

> **Time and Space Complexity**
> 
> **Time:** O(n), each pair of positions is swapped exactly once.  
> **Space:** O(1) extra space, this is the real floor for this problem, since every position must still be touched at least once, but no extra array is ever needed.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (build a reversed copy, then copy it back) | O(n) | O(n), for the entire extra array | Not applicable, the array is fully reversed with no partial ordering to preserve | Correct, but directly violates the stated in place requirement. |
| Optimized (two pointers, swap in place) | O(n) | O(1) extra, no second array is ever built | Not applicable, the array is fully reversed with no partial ordering to preserve | The intended answer, meets the in place requirement with the same time complexity. |

---

## 11. Key Takeaways

Reversing a sequence in place is one of the clearest examples of the two pointer pattern, working inward from both ends at once avoids the extra memory of a second copy entirely, turning an O(n) space solution into an O(1) space one while keeping the same O(n) time.

### Common Mistakes

- Continuing to swap after the two pointers have already met or crossed, which would undo the reversal for the middle elements.
- Returning a new array instead of modifying the given one in place, when the problem specifically asks for an in place reversal.
- Off by one errors in the starting position of the right pointer, it should start at the last valid index, not the length itself.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty array or a single character array | Both are already their own reverse, nothing needs to change. |
| An array with an odd number of elements | The single middle element never needs to move. |

### Interview Tips

Recognizing that an in place requirement is a strong hint toward the two pointer pattern, rather than building any auxiliary structure, is one of the fastest ways to spot the intended optimal solution for this style of problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this in place"**, think: two pointers starting at each end, swapping directly and moving inward.  
> If the interviewer says **"how is this related to Valid Palindrome"**, think: the same converging two pointer structure, swapping instead of comparing.  
> If the interviewer says **"what about the middle element"**, think: the loop condition naturally stops before the pointers cross, leaving a lone middle element untouched.

### Interview Follow-up Questions

- Why does an explicit in place requirement so often point directly at the two pointer pattern?
- How would you reverse only a specific window or substring within a larger array, rather than the whole thing?
- Can you reverse the array using recursion instead of an explicit loop, and what would that cost in extra space?
- How would this approach change if the array were a singly linked list instead of a plain array?
- How would you reverse the words in a sentence while keeping the letters within each word in their original order?

### Pattern Connections

- Valid Palindrome, which uses this exact same converging two pointer structure to compare instead of swap.
- Any in place array transformation, where a strong hint toward two pointers is the explicit requirement to avoid extra memory.
- Rotate Array and similar problems, which often use multiple reversal passes, each built from this same swap-in-place technique, to achieve an in place rotation.
- Reverse Linked List, which reuses the same "flip from both directions" intuition but with pointer rewiring instead of array index swaps.

> **Complexity Summary**
> 
> The brute force approach runs in O(n) time and O(n) extra space, needing a full second array. The two pointer approach also runs in O(n) time but only O(1) extra space, the real floor for this problem, since every position must be visited at least once to reverse it.

---

## 12. Final Summary

- **Pattern:** two pointers converging from both ends of a sequence, swapping in place instead of building a reversed copy.
- **Core Idea:** the value that belongs at position i is exactly the value that started at position n minus 1 minus i, so swapping those two positions directly, working inward from both ends, reverses the whole array with no extra storage.
- **Time:** O(n) for both the brute force and the optimized version.
- **Space:** O(n) for the brute force, to hold the entire reversed copy; O(1) extra for the optimized two pointer version.
- **Most Important Observation:** an explicit in place requirement is one of the strongest possible hints toward the two pointer swap pattern.
- **Interview Difficulty:** easy to write the brute force version; immediately reaching for two pointers because of the in place requirement is what shows real understanding.
- **One line memory trick:** two pointers, swap directly, move inward until they meet.

---

# Practice in the code editor

## Problem

Write a function that reverses a string. On LeetCode the input string is given as an array of characters s, and you must reverse it by modifying the input array in-place with O(1) extra memory.

Here the string is read as one whole line. Every character of the line is part of s, including spaces and punctuation, and the reversal is done character by character: the first character becomes the last, the second becomes the second to last, and so on. Letter case is not changed, so "Hannah" becomes "hannaH", not a palindrome. A string with one character stays the same.

The in-place way is to keep one pointer at the start and one at the end, swap the two characters, and move both pointers toward the middle until they meet.

Input format: a single line containing the string s.

Output format: print the reversed string on one line.

## Examples

**Example 1**

```
Input:  s = "hello"
Output: olleh
```

Reading "hello" from the last character to the first gives o, l, l, e, h, which is "olleh".
**Example 2**

```
Input:  s = "Hannah"
Output: hannaH
```

The capital H moves from the front to the back and the lowercase h moves to the front. Case is kept, so the result is "hannaH".
**Example 3**

```
Input:  s = "Programming"
Output: gnimmargorP
```

Swapping characters from both ends toward the middle turns "Programming" into "gnimmargorP".

## Constraints

- `1 <= s.length <= 10^5`
- `s[i] is a printable ASCII character`

## Hints

<details><summary>Hint 1</summary>

You could build a brand new string by reading the original from the last character to the first.

</details>

<details><summary>Hint 2</summary>

Alternatively, use two pointers starting at both ends of the string, swapping characters and moving inward until they meet.

</details>

<details><summary>Hint 3</summary>

Watch out for the empty string, which should simply produce empty output.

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
    // Print s reversed.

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
        // Print s reversed.
    }
}

```

**python**

```python
def main():
    s = input()

    # Write your solution here.
    # Print s reversed.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').replace(/\n$/, '');

// Write your solution here.
// Print s reversed.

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
**Test 3**

Input:

```
a
```

Expected output:

```
a
```

