# Backspace String Compare

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: a stack-based typing simulation versus an O(1)-space backward walk with a pending-cancellation skip counter.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/backspace-string-compare  
Code editor: https://algorithmxlr8.io/solve-dsa/backspace-string-compare

## 1. Problem Statement

Given two strings s and t, return true if they are equal when both are typed into empty text editors, where the character '#' represents a backspace (deleting the previously typed character, if any).

![](../images/backspace-string-compare/1785022859380-296817630.png)

*A stack directly simulates typing: regular characters push, and "#" pops (deletes) the most recently typed character*

| Aspect | Detail |
|---|---|
| Input | Two strings s and t, each possibly containing "#" backspace characters |
| Output | True if both strings produce the SAME final typed text, false otherwise |
| Goal | Correctly simulate backspacing, ideally without necessarily building the full final strings first |
| Constraints | 1 <= s.length, t.length <= 200; s and t consist only of lowercase letters and '#' |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "#" deletes the MOST RECENTLY typed character | A stack directly models this: regular characters push, "#" pops |
| Comparing two independently-processed sequences | Build (or simulate building) each string's final result separately, then compare |

---

## 3. Understand the Problem

Each string must be "typed out" character by character, where a regular letter appends to the current text, and a "#" deletes the most recently typed character (doing nothing if the text is currently empty); the two final results are then compared for equality.

> **Analogy: Comparing Two People's Typing, Including Their Typos and Corrections**
> 
> Imagine two people each typing out a message, where pressing the backspace key deletes whatever they just typed. Even if their KEYSTROKES look completely different (one might type more, make more typos, and backspace more), what matters is only what actually ends up on the screen at the end. A stack naturally captures "what's currently on the screen," since backspacing simply removes the topmost (most recent) character.

![](../images/backspace-string-compare/1785022861362-517941853.png)

*Regular characters are pushed onto the stack; a "#" pops the most recently pushed character, exactly like a real backspace key*

---

## 4. Understand with Examples

### Example: s = "ab#c", t = "ad#c"

| String | Typing simulation | Final text |
|---|---|---|
| s = "ab#c" | a, b, backspace (removes b), c | "ac" |
| t = "ad#c" | a, d, backspace (removes d), c | "ac" |
| Answer | true | Both strings produce the identical final text "ac" |

### Example: s = "ab##", t = "c#d#"

| String | Typing simulation | Final text |
|---|---|---|
| s = "ab##" | a, b, backspace (removes b), backspace (removes a) | "" |
| t = "c#d#" | c, backspace (removes c), d, backspace (removes d) | "" |
| Answer | true | Both strings end up completely empty |

---

## 5. How Should We Think?

The most direct approach is to simulate typing each string separately (using a stack, since backspacing removes the MOST RECENT character), then simply compare the two final results.

> 💡 **Building the Intuition**
> 
> Observation 1: A regular character always gets appended to whatever is currently typed.  
>   
> Observation 2: A "#" removes the MOST RECENTLY typed character, exactly matching a stack's pop operation, and safely does nothing if nothing has been typed yet.  
>   
> Observation 3: Since each string is processed completely independently, building each one's final result separately (using its own stack) and then comparing them directly answers the question.  
>   
> Observation 4: A further optimization exists (walking BOTH strings from their ends simultaneously, skipping backspaced characters on the fly) that avoids needing O(n) extra space for the built strings, though the straightforward stack-based simulation is already correct and easy to reason about.

This is a direct stack-based simulation: build each string's final "typed" result using a stack (push for regular characters, pop for "#"), then compare the two results.

---

## 6. Brute Force Solution

Simulate typing each string independently using a stack (or equivalently, a list used as a stack), then compare the two final built strings for equality.

### Step by step algorithm

- For each string, walk through its characters: push regular characters, and pop (if possible) on "#".
- Join the final stack contents into a string, and compare both strings' results for equality.

**python**

```python
def build(s):
    result = []
    for c in s:
        if c == '#':
            if result:
                result.pop()                                                # backspace: remove the last typed character, if any
        else:
            result.append(c)
    return ''.join(result)

def backspace_compare(s, t):
    return build(s) == build(t)                                            # simulate both strings fully, then compare the results


if __name__ == "__main__":
    print(backspace_compare("ab#c", "ad#c"))
    print(backspace_compare("a#c", "b"))
```

**java**

```java
import java.util.*;

public class Main {
    String build(String s) {
        StringBuilder result = new StringBuilder();
        for (char c : s.toCharArray()) {
            if (c == '#') {
                if (result.length() > 0) result.deleteCharAt(result.length() - 1);     // backspace: remove the last typed character, if any
            } else {
                result.append(c);
            }
        }
        return result.toString();
    }

    boolean backspaceCompare(String s, String t) {
        return build(s).equals(build(t));                                                // simulate both strings fully, then compare the results
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.backspaceCompare("ab#c", "ad#c"));
        System.out.println(solution.backspaceCompare("a#c", "b"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string build(string s) {
    string result;
    for (char c : s) {
        if (c == '#') {
            if (!result.empty()) result.pop_back();                                     // backspace: remove the last typed character, if any
        } else {
            result.push_back(c);
        }
    }
    return result;
}

bool backspaceCompare(string s, string t) {
    return build(s) == build(t);                                                          // simulate both strings fully, then compare the results
}

int main() {
    cout << boolalpha << backspaceCompare("ab#c", "ad#c") << endl;
    cout << boolalpha << backspaceCompare("a#c", "b") << endl;
    return 0;
}
```

### Why the code is written this way

- A stack directly and correctly models the "type, with backspace" behavior described in the problem.
- Building both final strings completely before comparing them is simple and easy to verify correct, at the cost of O(n) extra space for each built result.

---

## 7. Analyze the Brute Force

Correctly simulates the exact typing behavior described, since a stack precisely captures "the most recently typed character gets removed by backspace."

> **Time and Space Complexity**
> 
> **Time:** O(m + n), where m and n are the lengths of s and t.  
> **Space:** O(m + n), for the two built result strings.

**Limitation:** this is already quite efficient and commonly the accepted approach; a further O(1)-extra-space variant exists (walking both strings backward from their ends, skipping backspaced characters on the fly) for interviewers specifically asking for a constant-space solution.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The stack-based approach already uses only O(n) space, but a fully O(1)-extra-space alternative exists: walk BOTH strings backward from their ends simultaneously. At each string, skip over backspaced characters on the fly (tracking a pending "skip count" for consecutive # symbols), comparing the next surviving character from each string as it is found.

For each string, maintain a pointer starting at its last index. A helper function walks that pointer backward: encountering "#" increases a skip counter and moves back; encountering a regular character while skip > 0 decrements skip and moves back (this character is cancelled); otherwise, a genuinely surviving character has been found (or the pointer went past the start). Compare the two strings' next surviving characters at each step; mismatches or one string running out before the other mean the strings are not equal.

---

## 9. Optimized Solution

Walk both strings backward from their ends simultaneously, skipping over backspaced characters using a running skip counter, comparing surviving characters as they are found.

### Dry run for s = "ab#c", t = "ad#c"

| Step | s pointer | t pointer | Comparison |
|---|---|---|---|
| Start | index 3 ('c') | index 3 ('c') | - |
| Find next valid (s) | index 3 ('c', surviving) | - | - |
| Find next valid (t) | - | index 3 ('c', surviving) | - |
| Compare | 'c' == 'c' | - | Match, continue |
| Next: s pointer at index 2 ('#') triggers skip; walks back past 'b'; lands on 'a' (surviving) | index 0 ('a') | - | - |
| t pointer similarly skips 'd' via its '#'; lands on 'a' (surviving) | - | index 0 ('a') | - |
| Compare | 'a' == 'a' | - | Match, both pointers now exhausted |

> **Final answer**
> 
> Every surviving character matched between the two strings, so the result is true, matching the expected output.

**python**

```python
def get_next_valid_index(s, i):
    skip = 0
    while i >= 0:
        if s[i] == '#':
            skip += 1                                                      # a '#' cancels the character before it
            i -= 1
        elif skip > 0:
            skip -= 1                                                      # this character IS cancelled by a pending '#'
            i -= 1
        else:
            break                                                          # found a genuinely surviving character (or i < 0)
    return i

def backspace_compare(s, t):
    i, j = len(s) - 1, len(t) - 1
    while i >= 0 or j >= 0:
        i = get_next_valid_index(s, i)                                     # walk backward to the next surviving character in s
        j = get_next_valid_index(t, j)                                     # walk backward to the next surviving character in t
        if i >= 0 and j >= 0:
            if s[i] != t[j]:
                return False                                                # the surviving characters at this position differ
        elif i >= 0 or j >= 0:
            return False                                                    # one string has a surviving character, the other doesn't
        i -= 1
        j -= 1
    return True


if __name__ == "__main__":
    print(backspace_compare("ab#c", "ad#c"))
    print(backspace_compare("a#c", "b"))
```

**java**

```java
import java.util.*;

public class Main {
    int getNextValidIndex(String s, int i) {
        int skip = 0;
        while (i >= 0) {
            if (s.charAt(i) == '#') {
                skip++;                                                                 // a '#' cancels the character before it
                i--;
            } else if (skip > 0) {
                skip--;                                                                  // this character IS cancelled by a pending '#'
                i--;
            } else {
                break;                                                                    // found a genuinely surviving character (or i < 0)
            }
        }
        return i;
    }

    boolean backspaceCompare(String s, String t) {
        int i = s.length() - 1, j = t.length() - 1;
        while (i >= 0 || j >= 0) {
            i = getNextValidIndex(s, i);                                                     // walk backward to the next surviving character in s
            j = getNextValidIndex(t, j);                                                      // walk backward to the next surviving character in t
            if (i >= 0 && j >= 0) {
                if (s.charAt(i) != t.charAt(j)) return false;                                    // the surviving characters at this position differ
            } else if (i >= 0 || j >= 0) {
                return false;                                                                     // one string has a surviving character, the other doesn't
            }
            i--;
            j--;
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.backspaceCompare("ab#c", "ad#c"));
        System.out.println(solution.backspaceCompare("a#c", "b"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int getNextValidIndex(const string& s, int i) {
    int skip = 0;
    while (i >= 0) {
        if (s[i] == '#') {
            skip++;                                                                       // a '#' cancels the character before it
            i--;
        } else if (skip > 0) {
            skip--;                                                                          // this character IS cancelled by a pending '#'
            i--;
        } else {
            break;                                                                            // found a genuinely surviving character (or i < 0)
        }
    }
    return i;
}

bool backspaceCompare(string s, string t) {
    int i = (int)s.size() - 1, j = (int)t.size() - 1;
    while (i >= 0 || j >= 0) {
        i = getNextValidIndex(s, i);                                                            // walk backward to the next surviving character in s
        j = getNextValidIndex(t, j);                                                             // walk backward to the next surviving character in t
        if (i >= 0 && j >= 0) {
            if (s[i] != t[j]) return false;                                                         // the surviving characters at this position differ
        } else if (i >= 0 || j >= 0) {
            return false;                                                                              // one string has a surviving character, the other doesn't
        }
        i--;
        j--;
    }
    return true;
}

int main() {
    cout << boolalpha << backspaceCompare("ab#c", "ad#c") << endl;
    cout << boolalpha << backspaceCompare("a#c", "b") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(m + n), each character is visited a bounded number of times.  
> **Space:** O(1) extra, no built strings or stacks needed.

### Why This Works

Walking backward from the end is key: a "#" encountered while walking backward always cancels the NEXT character encountered further backward (its skip count exactly tracks how many upcoming characters are cancelled), correctly reproducing what a forward stack-based simulation would have determined as "surviving," but without needing to build the full result.

| Case | What happens |
|---|---|
| A "#" is encountered while walking backward | The skip counter increases, and the walk continues backward past it |
| A regular character is encountered while skip > 0 | It is cancelled (skip decreases), and the walk continues past it too |
| A regular character is encountered with skip == 0 | It genuinely survives; this is the next character to compare |

### Code walkthrough

- getNextValidIndex encapsulates the entire "skip backspaced characters" logic, callable identically for both s and t.
- The main loop compares one surviving character at a time from each string, stopping early on the first mismatch (or if one string runs out of surviving characters before the other).
- Both pointers are decremented by one at the end of each successful comparison, continuing the backward walk for the NEXT surviving character.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (stack-based build, then compare) | O(m + n) | O(m + n) | Simple, directly models the typing behavior |
| Optimized (backward walk, skip counters) | O(m + n) | O(1) extra | Same time complexity, but avoids building the full result strings |

---

## 11. Key Takeaways

"Backspace" (or similar undo-the-most-recent-action) simulations are naturally modeled by a stack; when O(1) extra space is specifically required, the same logic can be replicated by walking backward and tracking a "pending cancellations" counter instead of an actual stack.

### Common mistakes

- Popping from an empty stack when encountering "#" with nothing typed yet, rather than safely doing nothing.
- In the O(1)-space version, forgetting that a single "#" can cancel MULTIPLE characters if consecutive "#"s appear (tracked correctly via the skip counter, not just a single boolean flag).
- Comparing string LENGTHS after processing instead of their actual final CONTENTS, which would miss cases where two different sequences of typing happen to produce different results.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A string consisting entirely of "#" characters | Produces an empty final result |
| One string ends up empty, the other does not | Correctly identified as not equal |
| Excess "#" characters with nothing left to delete | Safely ignored (backspacing an empty text does nothing) |

### Interview tips

- Starting with the straightforward stack-based simulation (easy to state and verify correct) before introducing the O(1)-space backward-walk optimization mirrors how this problem is typically expected to be solved progressively.

> **If The Interviewer Says This, Think This**
> 
> "Simulate typing with a BACKSPACE character" points directly toward a stack (or, for O(1) space, a backward walk with a skip counter).

### Interview Follow-up Questions

- How would you solve this with O(1) extra space? Walk both strings backward from their ends, tracking a "pending cancellations" counter for consecutive "#" characters, comparing surviving characters directly without building the full result.
- What if the backspace character could be customized (not always "#")? The same logic applies directly, simply checking for whatever character has been designated as the backspace symbol.
- How would you handle a "select-all and delete" style operation in addition to backspace? A stack could support a "clear" operation directly (empty it entirely); the backward-walk optimization would become significantly more complex to adapt for this case.

### Pattern Connections

- A stack-based "undo the most recent action" simulation, conceptually related to Baseball Game elsewhere in this category, both directly modeling sequential operations with an undo/removal step.

> **Complexity Summary**
> 
> Brute force: O(m + n) time, O(m + n) space.  
> Optimized (backward walk, skip counters): O(m + n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Stack-based typing simulation (or its O(1)-space backward-walk equivalent)
- **Core Idea:** A regular character pushes; "#" pops (backspaces) the most recently typed character; build (or simulate) each string's final result and compare
- **Time:** O(m + n)
- **Space:** O(m + n) for the stack version, O(1) for the backward-walk version
- **Most Important Observation:** "#" always cancels the MOST RECENTLY typed (not yet cancelled) character, which a stack (or a backward walk with a skip counter) captures directly
- **Interview Difficulty:** Easy
- **One-line memory trick:** Push regular characters, pop on "#"; compare the two final stacks

---

# Practice in the code editor

## Problem

Given two strings s and t, return true if they are equal when both are typed into empty text editors. '#' means a backspace character.

Note that after backspacing an empty text, the text will continue empty.

Typing a string means reading it from left to right: a letter is appended to the end of the current text, and a '#' deletes the last character of the current text if there is one. The two texts are compared only after every character, including every backspace, has been processed. Both texts may end up empty, and two empty texts are equal.

Follow up: can you solve it in O(n) time and O(1) space?

Input format: the first line contains the string s and the second line contains the string t.

Output format: print true if the two typed texts are equal, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "ab#c", t = "ad#c"
Output: true
```

Both s and t become "ac".
**Example 2**

```
Input:  s = "ab##", t = "c#d#"
Output: true
```

Both s and t become "".
**Example 3**

```
Input:  s = "a#c", t = "b"
Output: false
```

s becomes "c" while t becomes "b".

## Constraints

- `1 <= s.length, t.length <= 200`
- `s and t only contain lowercase letters and '#' characters`

## Hints

<details><summary>Hint 1</summary>

Use a stack for each string: a regular character pushes; '#' pops (removes the most recently typed character), if any.

</details>

<details><summary>Hint 2</summary>

Compare the two final stacks (or built strings) for equality.

</details>

<details><summary>Hint 3</summary>

For O(1) extra space, walk both strings backward from their ends, tracking a skip counter for consecutive '#' characters.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s, t;
    cin >> s >> t;

    // Write your solution here.
    // Simulate typing each string (a regular character appends, '#'
    // backspaces the most recently typed character), then compare the
    // two final results. Print "true" or "false".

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
        String t = sc.next();

        // Write your solution here.
        // Simulate typing each string (a regular character appends, '#'
        // backspaces the most recently typed character), then compare the
        // two final results. Print "true" or "false".
    }
}

```

**python**

```python
def main():
    s = input().strip()
    t = input().strip()

    # Write your solution here.
    # Simulate typing each string (a regular character appends, '#'
    # backspaces the most recently typed character), then compare the
    # two final results. Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const t = data[1];

// Write your solution here.
// Simulate typing each string (a regular character appends, '#'
// backspaces the most recently typed character), then compare the
// two final results. Print "true" or "false".

```

## Sample test cases

**Test 1**

Input:

```
ab#c
ad#c
```

Expected output:

```
true
```
**Test 2**

Input:

```
ab##
c#d#
```

Expected output:

```
true
```
**Test 3**

Input:

```
a#c
b
```

Expected output:

```
false
```

