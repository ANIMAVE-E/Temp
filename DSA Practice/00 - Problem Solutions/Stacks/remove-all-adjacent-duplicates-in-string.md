# Remove All Adjacent Duplicates In String

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: repeatedly rescanning and removing versus a single stack pass that automatically resolves cascading cancellations.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-all-adjacent-duplicates-in-string  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-all-adjacent-duplicates-in-string

## 1. Problem Statement

You are given a string s consisting of lowercase English letters. A "duplicate removal" consists of choosing two ADJACENT and EQUAL letters and removing them. Repeat this process on s until no more duplicate removals can be made. Return the final resulting string, which is guaranteed to be unique.

![](../images/remove-all-adjacent-duplicates-in-string/1785023005200-437916340.png)

*A stack directly simulates this: pushing each character, but popping (cancelling) instead when it matches the current top*

| Aspect | Detail |
|---|---|
| Input | A string s of lowercase English letters |
| Output | The final string after repeatedly cancelling all adjacent equal-letter pairs |
| Goal | Achieve the full cascading removal in a SINGLE linear pass, rather than repeatedly rescanning |
| Constraints | 1 <= s.length <= 10^5; s consists only of lowercase English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Removing adjacent pairs can create NEW adjacent pairs (cascading removals) | A stack naturally handles cascading: whatever survives just below a cancelled pair automatically becomes newly adjacent to whatever comes next |
| "Repeat until no more removals are possible" | Rather than repeating a scan-and-remove loop, a SINGLE pass with a stack achieves the same fully-cascaded result directly |

---

## 3. Understand the Problem

Whenever two IDENTICAL letters sit directly next to each other, they cancel out entirely; this can then bring together two OTHER letters that were previously separated by the cancelled pair, potentially triggering further cancellations, and so on, until no adjacent pair remains equal.

> **Analogy: A Row of Dominoes That Cancel in Matching Pairs**
> 
> Imagine a row of colored dominoes, where any two ADJACENT dominoes of the exact same color instantly vanish together, closing the gap between whatever was on either side of them. If that closing brings two dominoes of the same color together, THEY also vanish, and this cascading effect continues until no two adjacent dominoes share a color anymore.

![](../images/remove-all-adjacent-duplicates-in-string/1785023006862-329852847.png)

*Each new character either cancels the stack's current top (if matching) or gets pushed on top (if not), automatically handling any cascade*

---

## 4. Understand with Examples

### Example: s = "abbaca"

| Step | Result | Why |
|---|---|---|
| "bb" (adjacent, equal) cancels | "aaca" | The two middle letters vanish, bringing the two "a"s together |
| The newly adjacent "aa" cancels | "ca" | A cascading removal, triggered by the first cancellation |
| No more adjacent equal pairs remain | "ca" | The process stops |
| Answer | "ca" | The fully cascaded result |

### Example: s = "azxxzy"

| Step | Result | Why |
|---|---|---|
| "xx" cancels | "azzy" | Brings the two "z"s together |
| The newly adjacent "zz" cancels | "ay" | A cascading removal |
| Answer | "ay" | No further adjacent equal pairs remain |

---

## 5. How Should We Think?

Before repeatedly scanning the string from scratch after each removal (slow, and awkward to reason about cascades), notice that a stack naturally handles cascading cancellations in a SINGLE linear pass, since whatever survives just below a cancelled pair automatically becomes the new "current top" to compare against.

> 💡 **Building the Intuition**
> 
> Observation 1: Walking through the string left to right, maintaining a stack of "surviving so far" characters, each new character either matches the stack's current top (triggering a cancellation) or does not (surviving, for now, pushed onto the stack).  
>   
> Observation 2: The moment a cancellation happens (popping the matching top), the NEW top of the stack is now directly adjacent to whatever character comes NEXT in the string, exactly capturing the "closing the gap" effect of a cascade.  
>   
> Observation 3: This means cascading cancellations are handled AUTOMATICALLY, without any special extra logic: a single linear pass with this push-or-pop rule is enough.  
>   
> Observation 4: The final stack (read from bottom to top) is exactly the fully cascaded result string.

This is a direct stack-based simulation: push characters that do not match the current top, pop (cancel) when they do, automatically handling any cascading removals in a single linear pass.

---

## 6. Brute Force Solution

Repeatedly scan the string for the first adjacent equal pair, remove it, and restart the scan from the beginning, continuing until a full scan finds nothing left to remove.

### Step by step algorithm

- Scan the string for the first index where two adjacent characters are equal.
- Remove that pair and restart scanning from the beginning (since the removal may have created a new adjacent pair anywhere), repeating until no pair is found.

**python**

```python
def remove_duplicates(s):
    changed = True
    while changed:                                                          # keep repeating until a full pass finds nothing to remove
        changed = False
        i = 0
        while i < len(s) - 1:
            if s[i] == s[i + 1]:                                            # found an adjacent duplicate pair
                s = s[:i] + s[i + 2:]                                       # remove both characters
                changed = True
                break
            i += 1
    return s


if __name__ == "__main__":
    print(remove_duplicates("abbaca"))
```

**java**

```java
import java.util.*;

public class Main {
    String removeDuplicates(String s) {
        boolean changed = true;
        while (changed) {                                                            // keep repeating until a full pass finds nothing to remove
            changed = false;
            for (int i = 0; i < s.length() - 1; i++) {
                if (s.charAt(i) == s.charAt(i + 1)) {                                     // found an adjacent duplicate pair
                    s = s.substring(0, i) + s.substring(i + 2);                               // remove both characters
                    changed = true;
                    break;
                }
            }
        }
        return s;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.removeDuplicates("abbaca"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string removeDuplicates(string s) {
    bool changed = true;
    while (changed) {                                                                  // keep repeating until a full pass finds nothing to remove
        changed = false;
        for (int i = 0; i + 1 < (int)s.size(); i++) {
            if (s[i] == s[i + 1]) {                                                         // found an adjacent duplicate pair
                s.erase(i, 2);                                                                 // remove both characters
                changed = true;
                break;
            }
        }
    }
    return s;
}

int main() {
    cout << removeDuplicates("abbaca") << endl;
    return 0;
}
```

### Why the code is written this way

- Restarting the scan after each removal correctly handles cascading pairs, since the removal could have created a new adjacent pair anywhere in the string, not just near where the removal happened.
- This directly reflects the problem's definition, but is inefficient, redoing a full scan after every single removal.

---

## 7. Analyze the Brute Force

Eventually removes every cascading pair correctly, since it restarts scanning after each removal, guaranteeing no cascade is ever missed.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, since each removal can require rescanning a large portion of the string.  
> **Space:** O(n), for the string being repeatedly modified.

**Limitation:** repeatedly rescanning is unnecessary; a stack-based single pass achieves the identical fully-cascaded result in O(n) time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans the whole string after every single removal. Instead, use a stack: walk through the string once, and for each character, check if it matches the stack's current top. If so, pop (cancel the pair); if not, push the character onto the stack. Since popping exposes whatever was just below as the new top, cascading cancellations are automatically handled by simply continuing this same single pass.

Walk through the string once with a stack. For each character c: if the stack is non-empty and its top equals c, pop (cancelling the pair); otherwise, push c. After the full pass, join the stack's contents (bottom to top) into the final result string.

---

## 9. Optimized Solution

Use a single stack pass: push non-matching characters, pop (cancel) matching ones, automatically handling any cascade.

### Dry run for s = "abbaca"

| Character | Action | Stack after |
|---|---|---|
| a | Stack empty: push | [a] |
| b | Top is "a", no match: push | [a,b] |
| b | Top is "b", MATCH: pop (cancel) | [a] |
| a | Top is "a", MATCH: pop (cancel) | [] |
| c | Stack empty: push | [c] |
| a | Top is "c", no match: push | [c,a] |

> **Final answer**
> 
> The final stack, read bottom to top, is "ca", matching the expected result.

**python**

```python
def remove_duplicates(s):
    stack = []
    for c in s:
        if stack and stack[-1] == c:
            stack.pop()                                                    # this character cancels out with the top of the stack
        else:
            stack.append(c)                                                # no match: this character survives (for now)
    return ''.join(stack)


if __name__ == "__main__":
    print(remove_duplicates("abbaca"))
```

**java**

```java
import java.util.*;

public class Main {
    String removeDuplicates(String s) {
        Deque<Character> stack = new ArrayDeque<>();
        for (char c : s.toCharArray()) {
            if (!stack.isEmpty() && stack.peek() == c) {
                stack.pop();                                                                // this character cancels out with the top of the stack
            } else {
                stack.push(c);                                                                 // no match: this character survives (for now)
            }
        }
        StringBuilder sb = new StringBuilder();
        for (char c : stack) sb.append(c);
        return sb.reverse().toString();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.removeDuplicates("abbaca"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string removeDuplicates(string s) {
    string stack;                                                                          // using the string itself as a stack (push_back/pop_back)
    for (char c : s) {
        if (!stack.empty() && stack.back() == c) {
            stack.pop_back();                                                                // this character cancels out with the top of the stack
        } else {
            stack.push_back(c);                                                                 // no match: this character survives (for now)
        }
    }
    return stack;
}

int main() {
    cout << removeDuplicates("abbaca") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass.  
> **Space:** O(n), for the stack in the worst case.

### Why This Works

When two characters cancel (are popped), the new top of the stack becomes directly "adjacent" (in the surviving result so far) to whatever character comes next in the original string, exactly mirroring what a physical cascade would produce. Since this check happens naturally on every subsequent character processed, cascading cancellations are resolved automatically, with no special-case logic or restarted scans needed.

| Case | What happens |
|---|---|
| The new character matches the stack's top | Pop (cancel the pair), potentially exposing a DIFFERENT top that the NEXT character might also match (a cascade) |
| The new character does not match the top (or the stack is empty) | Push it, becoming the new top for future comparisons |
| End of the string | The stack (bottom to top) is exactly the fully cascaded final result |

### Code walkthrough

- Checking "stack is non-empty AND matches" before popping avoids errors on an empty stack.
- The C++ version uses the string itself as the stack directly (push_back/pop_back/back), since a string already supports these operations efficiently.
- The final result must be read in the correct order (bottom of stack to top), matching the original left-to-right character order of survivors.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (repeatedly rescan and remove) | O(n^2) | O(n) | Correct, but restarts scanning after every single removal |
| Optimized (single stack pass) | O(n) | O(n) | Automatically handles cascading removals in one linear pass |

---

## 11. Key Takeaways

Whenever removing adjacent matching elements can trigger CASCADING further removals, a stack resolves the entire cascade automatically in a single pass, since popping naturally exposes whatever becomes newly adjacent for the next comparison.

### Common mistakes

- Checking for a match without first confirming the stack is non-empty, causing an error when trying to read an empty stack's top.
- Rescanning the string manually instead of trusting that a single stack pass already resolves every cascade correctly.
- Building the result in the wrong order (forgetting the stack must be read bottom-to-top to preserve left-to-right character order).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| The entire string cancels out completely (e.g., "abba") | The final stack is empty, giving an empty result string |
| No adjacent duplicates exist at all | Every character survives, and the result equals the original string |
| A string of all identical characters with even length (e.g., "aaaa") | Fully cancels out to an empty string via repeated cascading cancellations |

### Interview tips

- Explicitly stating "a stack handles cascading cancellations automatically, since popping exposes the new adjacency" demonstrates the key insight clearly, rather than defaulting to a slower repeated-rescan approach.

> **If The Interviewer Says This, Think This**
> 
> "Remove adjacent matching pairs, REPEATEDLY, until none remain (cascading)" points directly toward a stack-based single-pass simulation.

### Interview Follow-up Questions

- How would you extend this to remove adjacent DUPLICATES of exactly k occurrences (not just 2)? Track a count alongside each stack entry, incrementing on a match and popping only when the count reaches k (this is exactly Remove All Adjacent Duplicates in String II, a related follow-up problem).
- Why is the final result guaranteed to be unique, regardless of removal order? Because cancelling ANY adjacent equal pair is a locally confluent operation: the order of cancellations does not affect the final fully-reduced result, a property this problem's guarantee relies on.
- How would you verify your stack-based solution handles cascades correctly? Trace an example specifically designed to require multiple cascading levels, like "abccba", confirming it fully collapses to an empty string.

### Pattern Connections

- The foundational "stack handles cascading cancellation" pattern, directly extended with a count-based variant in the related "k occurrences" follow-up problem, and conceptually similar to Valid Parentheses' matching logic elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(n) space.  
> Optimized (single stack pass): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Stack-based cascading cancellation
- **Core Idea:** Push each character unless it matches the stack's current top, in which case pop (cancel); this automatically resolves any cascading removals in a single pass
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Popping a cancelled pair exposes whatever survives just below it as the new "adjacent" character, automatically propagating any cascade
- **Interview Difficulty:** Easy
- **One-line memory trick:** Match the top: pop (cancel). No match: push. Read the final stack bottom-to-top

---

# Practice in the code editor

## Problem

You are given a string s consisting of lowercase English letters. A duplicate removal consists of choosing two adjacent and equal letters and removing them.

We repeatedly make duplicate removals on s until we no longer can.

Return the final string after all such duplicate removals have been made. It can be proven that the answer is unique.

A removal can create a new adjacent pair: in "abba", removing "bb" leaves "aa", which is then removed as well. The order in which pairs are removed does not change the final string, and a stack that pushes each letter and pops when the top equals the next letter produces it in one pass.

Note: unlike LeetCode, where an empty result is returned as the empty string "", this problem asks you to print (empty) when every letter has been removed, so that the output is never a blank line.

Input format: a single line containing the string s.

Output format: print the final string after all removals. If the final string is empty, print (empty) instead.

## Examples

**Example 1**

```
Input:  s = "abbaca"
Output: "ca"
```

In "abbaca" we could remove "bb" since the letters are adjacent and equal, and this is the only possible move. The result of this move is that the string is "aaca", of which only "aa" is possible, so the final string is "ca".
**Example 2**

```
Input:  s = "azxxzy"
Output: "ay"
```

Removing "xx" gives "azzy". Now "zz" is adjacent and equal, and removing it gives "ay", which has no adjacent equal letters.

## Constraints

- `1 <= s.length <= 10^5`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Use a stack: for each character, if it matches the stack's current top, pop (cancel the pair); otherwise, push it.

</details>

<details><summary>Hint 2</summary>

Popping a cancelled pair automatically exposes whatever survives just below as the new top, handling any cascading removals in the same single pass.

</details>

<details><summary>Hint 3</summary>

The final stack, read bottom to top, is the fully cascaded result string.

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
    // Repeatedly remove pairs of adjacent, equal letters until none
    // remain (a stack that pops on a match, pushes otherwise, handles
    // any cascading removals automatically). Print the final result
    // (or "(empty)" if it fully cancels out).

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
        // Repeatedly remove pairs of adjacent, equal letters until none
        // remain (a stack that pops on a match, pushes otherwise, handles
        // any cascading removals automatically). Print the final result
        // (or "(empty)" if it fully cancels out).
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Repeatedly remove pairs of adjacent, equal letters until none
    # remain (a stack that pops on a match, pushes otherwise, handles
    # any cascading removals automatically). Print the final result
    # (or "(empty)" if it fully cancels out).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];

// Write your solution here.
// Repeatedly remove pairs of adjacent, equal letters until none
// remain (a stack that pops on a match, pushes otherwise, handles
// any cascading removals automatically). Print the final result
// (or "(empty)" if it fully cancels out).

```

## Sample test cases

**Test 1**

Input:

```
abbaca
```

Expected output:

```
ca
```
**Test 2**

Input:

```
azxxzy
```

Expected output:

```
ay
```

