# Removing Stars From a String

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: strings, stack, simulation · Category: Stacks

> Brute force to optimized: deleting stars one by one from the string versus one pass with a stack of surviving letters.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/removing-stars-from-a-string  
Code editor: https://algorithmxlr8.io/solve-dsa/removing-stars-from-a-string

## 1. Problem Statement

**Problem Summary:** Every star in s deletes itself and the closest letter to its left that has not been deleted yet. Return the string that remains after all stars are processed.

| Aspect | Detail |
|---|---|
| Input | A string s of lowercase letters and stars |
| Output | The remaining string, possibly empty |
| Key Insight | A star always removes the most recent surviving letter, which is the top of a stack |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Remove the closest character to its left" | Stack: the latest item is removed first |
| Characters cancel each other in order | Last in, first out processing |
| Length up to 10^5 | Rebuilding the string for every star is too slow |

---

## 3. Understand the Problem

Read s from left to right and keep the letters that are still alive. A letter joins the end of that list. A star does not join; it deletes the last letter in the list, because that letter is the closest surviving non-star character to the star's left. The guarantee says there is always such a letter. When the scan ends, the list of survivors, in order, is the answer.

> **Analogy: The Backspace Key**
> 
> Typing "leet**cod*e" where every star is the backspace key gives exactly the answer. Each backspace erases the last character still on the screen, and what you see at the end is "lecoe". A text box behaves like a stack: you add at the end and erase from the end.

---

## 4. Understand with Examples

### Example: s = "leet**cod*e"

After "leet" the stack is l, e, e, t. Two stars pop t and e, leaving l, e. Then c, o, d are pushed, one star pops d, and e is pushed. The stack l, e, c, o, e gives "lecoe".

### Example: s = "erase*****"

Five letters are pushed and five stars pop all of them, so the answer is the empty string.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A star never removes a letter to its right, and never removes a letter that is already gone.  
>   
> Observation 2: Among the surviving letters to the left of a star, the closest one is the one added most recently.  
>   
> Observation 3: So letters are removed in last in, first out order, which is exactly a stack.

So we do not need to search for the letter to delete; it is always at the end of the survivors we have built so far.

---

## 6. Brute Force Solution

Simulate the operation literally. Find the first star in the string. Everything before it is a letter, so the character right before it is the closest non-star character. Cut both out of the string and repeat until no star is left.

**python**

```python
def remove_stars(s):
    while "*" in s:
        i = s.index("*")
        s = s[:i - 1] + s[i + 1:]
    return s
```

**java**

```java
class Solution {
    public String removeStars(String s) {
        int i = s.indexOf('*');
        while (i != -1) {
            s = s.substring(0, i - 1) + s.substring(i + 1);
            i = s.indexOf('*');
        }
        return s;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    string removeStars(string s) {
        size_t i = s.find('*');
        while (i != string::npos) {
            s.erase(i - 1, 2);
            i = s.find('*');
        }
        return s;
    }
};
```

### Why the code is written this way

- Taking the leftmost star first means every character before it is a letter, so the letter to delete sits at index i - 1.
- The problem says the final string is unique, so the order in which we process stars does not change the answer.
- Each removal rebuilds or shifts the rest of the string, which is where the time goes.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2), because there can be about n / 2 stars and each removal searches and copies O(n) characters.  
> **Space:** O(n) for the rebuilt strings.

**Limitation:** with 10^5 characters and up to 5 * 10^4 stars, copying the string after every star means billions of character moves.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force keeps the whole string and cuts pieces out of the middle. But the cut always happens at the end of the letters we have already read, so we never need the part after the star. Build the answer as we scan: append each letter to a buffer, and on a star remove the last character of the buffer. A list in Python, a StringBuilder in Java or a std::string in C++ all support adding and removing at the end in O(1), so the buffer works as a stack and also directly holds the answer.

One left to right pass with a stack of surviving letters; the stack itself is the final string.

---

## 9. Optimized Solution

### Dry run for s = "leet**cod*e"

| Character | Action | Stack after step |
|---|---|---|
| l | push | l |
| e | push | le |
| e | push | lee |
| t | push | leet |
| * | pop t | lee |
| * | pop e | le |
| c | push | lec |
| o | push | leco |
| d | push | lecod |
| * | pop d | leco |
| e | push | lecoe |

**python**

```python
def remove_stars(s):
    stack = []
    for ch in s:
        if ch == "*":
            stack.pop()
        else:
            stack.append(ch)
    return "".join(stack)
```

**java**

```java
class Solution {
    public String removeStars(String s) {
        StringBuilder sb = new StringBuilder();
        for (char ch : s.toCharArray()) {
            if (ch == '*') sb.deleteCharAt(sb.length() - 1);
            else sb.append(ch);
        }
        return sb.toString();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    string removeStars(string s) {
        string result;
        for (char ch : s) {
            if (ch == '*') result.pop_back();
            else result.push_back(ch);
        }
        return result;
    }
};
```

### Why This Works

When we reach a star, the stack holds exactly the letters to its left that have not been removed, in their original order. The closest one to the star is the last one pushed, which is the top of the stack, so popping it performs the operation exactly. Letters after the star are not affected because they have not been read yet. At the end the stack holds the survivors in order, which is the unique final string.

> **Time and Space Complexity**
> 
> **Time:** O(n), each character is pushed or popped once.  
> **Space:** O(n) for the stack, which is also the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Remove stars one by one from the string | O(n^2) | O(n) | Good for explaining the rule, too slow for 10^5. |
| Stack of surviving letters | O(n) | O(n) | Recommended: short and linear. |
| Two pointers writing into a char array | O(n) | O(1) extra | Nice follow up: the write index acts as the stack top. |

---

## 11. Key Takeaways

Whenever an element cancels "the nearest earlier element still present", think stack. The same idea solves backspace strings, adjacent duplicate removal and many bracket problems.

### Common Mistakes

- Searching for the nearest letter to the left on every star instead of keeping a stack.
- Deleting the character before the star in the original string even when it is another star.
- Using repeated string concatenation or deletion from the middle, which turns the solution quadratic.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No stars, "abc" | The string is returned unchanged. |
| Everything removed, "erase*****" | Empty string. |
| Stars right after each letter, "z*y*x*w" | "w". |

### Interview Tips

Point out that the stack is also the answer, so a StringBuilder or a std::string can play both roles. Then mention the in place version with a write pointer to show you can save memory.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"do it in O(1) extra space"**, think: write survivors into the same character array with a write index; a letter writes at the index and moves it forward, a star moves the index back by one.

### Interview Follow-up Questions

- How would you solve it in place with a write pointer?
- What if a star removed the closest letter to its right instead?
- How does this compare with Backspace String Compare, where you must compare two such strings in O(1) space?

### Pattern Connections

- Backspace String Compare (backspace as a stack pop).
- Remove All Adjacent Duplicates In String (cancel with the stack top).
- Make The String Great (adjacent pairs cancel).

> **Complexity Summary**
> 
> Deleting stars from the string one at a time is O(n^2); a single pass with a stack of survivors is O(n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** stack simulation.
- **Letter:** push it.
- **Star:** pop the top.
- **Time:** O(n); **Space:** O(n).

---

# Practice in the code editor

## Problem

You are given a string s, which contains stars *.

In one operation, you can:
- Choose a star in s.
- Remove the closest non-star character to its left, as well as remove the star itself.

Return the string after all stars have been removed.

Note:
- The input will be generated such that the operation is always possible.
- It can be shown that the resulting string will always be unique.

Input format: one line containing the string s.

Output format: print the string that remains after all stars have been removed. If nothing remains, print an empty line.

## Examples

**Example 1**

```
Input:  s = "leet**cod*e"
Output: "lecoe"
```

Performing the removals from left to right: the closest character to the 1st star is 't' in "leet**cod*e", so s becomes "lee*cod*e". The closest character to the 2nd star is 'e' in "lee*cod*e", so s becomes "lecod*e". The closest character to the 3rd star is 'd' in "lecod*e", so s becomes "lecoe". There are no more stars, so we return "lecoe".
**Example 2**

```
Input:  s = "erase*****"
Output: ""
```

The entire string is removed, so we return an empty string.

## Constraints

- `1 <= s.length <= 10^5`
- `s consists of lowercase English letters and stars *.`
- `The operation above can be performed on s.`

## Hints

<details><summary>Hint 1</summary>

The character a star removes is always the most recent letter that is still alive.

</details>

<details><summary>Hint 2</summary>

"Most recent one still alive" is exactly what the top of a stack holds.

</details>

<details><summary>Hint 3</summary>

Push every letter, pop once for every star, and the stack from bottom to top is the answer.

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
leet**cod*e
```

Expected output:

```
lecoe
```
**Test 2**

Input:

```
erase*****
```

Expected output:

```

```

