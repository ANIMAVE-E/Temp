# Remove Outermost Parentheses

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: splitting into primitive pieces first versus a single-pass depth counter that decides inclusion directly per character.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-outermost-parentheses  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-outermost-parentheses

## 1. Problem Statement

A valid parentheses string is "primitive" if it is non-empty, and cannot be split into two smaller non-empty valid parentheses strings. Given a valid parentheses string s, it can always be uniquely decomposed into a sequence of primitive valid parentheses strings placed one after another. Return s after removing the OUTERMOST pair of parentheses from every one of these primitive pieces.

![](../images/remove-outermost-parentheses/1785023169209-167215172.png)

*A running nesting depth counter reveals exactly which parentheses are "outermost" for their primitive piece: skip those, keep everything else*

| Aspect | Detail |
|---|---|
| Input | A valid parentheses string s |
| Output | s with each primitive piece's own outermost parentheses pair removed |
| Goal | Achieve this in a single linear pass, without explicitly splitting into primitive pieces first |
| Constraints | 1 <= s.length <= 10^5; s consists of '(' and ')' only; s is a valid parentheses string |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A "primitive" piece is exactly a balanced sub-string where the nesting NEVER returns to 0 in between | A running depth counter, since a primitive piece's boundaries are exactly where that counter touches 0 |
| Only the OUTERMOST pair of each piece must be removed | The specific transitions depth 0->1 (an outermost open) and depth 1->0 (an outermost close) are exactly the characters to skip |

---

## 3. Understand the Problem

The string first needs to be understood as a sequence of independent, self-contained balanced pieces (each one's nesting depth starts and ends at 0, never touching 0 in between); within EACH piece, only its own single outermost opening and closing parenthesis should be removed, keeping everything else (including any inner nested parentheses) intact.

> **Analogy: Removing the Outer Envelope From Each Separately Mailed Letter**
> 
> Imagine several letters, each sealed in its own separate outer envelope, placed one after another in a single stack of mail. This problem asks to remove just the OUTER envelope from each individual letter (keeping any inner folders or smaller envelopes inside each letter completely intact), then restack all the now-unwrapped letters back together in their original order.

![](../images/remove-outermost-parentheses/1785023170907-443421335.png)

*A depth transition from 0 to 1 marks an outermost opening parenthesis; a transition from 1 to 0 marks an outermost closing parenthesis, both skipped*

---

## 4. Understand with Examples

### Example: s = "(()())(())"

| Step | Result | Why |
|---|---|---|
| Primitive pieces: "(()())" and "(())" | Two independent balanced pieces | Each one's depth returns to 0 only at its very end |
| Remove each piece's own outermost pair: "(()())" -> "()()"; "(())" -> "()" | Two stripped pieces | Only the SINGLE outermost pair per piece is removed |
| Answer | "()()" + "()" = "()()()" | The stripped pieces concatenated back together |

### Example: s = "()()"

| Step | Result | Why |
|---|---|---|
| Primitive pieces: "()" and "()" | Two independent single-pair pieces | Each one's depth returns to 0 immediately |
| Remove each piece's outermost (and ONLY) pair: both become empty | "" | Stripping a piece's single pair of parentheses leaves nothing |
| Answer | "" | An empty result |

---

## 5. How Should We Think?

Before explicitly splitting the string into its primitive pieces and then stripping each one's outer characters separately, notice that a SINGLE running depth counter directly identifies exactly which characters are "outermost" for their piece, without ever needing to materialize the pieces at all.

> 💡 **Building the Intuition**
> 
> Observation 1: An opening parenthesis encountered while the current depth is 0 is, BY DEFINITION, the start of a new primitive piece: it is that piece's own outermost open, and should be skipped.  
>   
> Observation 2: A closing parenthesis that brings the depth BACK DOWN to 0 is, by definition, the end of that primitive piece: it is that piece's own outermost close, and should also be skipped.  
>   
> Observation 3: Every OTHER parenthesis (opened or closed while depth is already greater than the relevant threshold) is an INNER character of its piece, and must be kept exactly as-is.  
>   
> Observation 4: This means a single pass, incrementing/decrementing a depth counter and checking its value at each step (BEFORE incrementing for opens, AFTER decrementing for closes), directly identifies and skips exactly the right characters, without ever needing to actually split the string into separate primitive pieces first.

This is a single-pass depth-tracking technique: the depth counter itself reveals exactly which characters are each primitive piece's own outermost pair, without materializing the pieces at all.

---

## 6. Brute Force Solution

First explicitly split the string into its primitive pieces (each ending exactly where a running depth counter returns to 0), then strip each piece's own first and last character (its outermost pair) and concatenate the results.

### Step by step algorithm

- Walk through the string, tracking a running depth counter; whenever it returns to 0, the substring since the last split point is one complete primitive piece.
- For each primitive piece, strip its first and last character (the outermost pair), then concatenate all the stripped pieces together.

**python**

```python
def remove_outer_parentheses(s):
    primitives = []                                                        # split s into its primitive (balanced, non-empty) pieces first
    depth = 0
    start = 0
    for i, c in enumerate(s):
        depth += 1 if c == '(' else -1
        if depth == 0:                                                     # a primitive piece ends exactly when depth returns to 0
            primitives.append(s[start:i + 1])
            start = i + 1
    return ''.join(p[1:-1] for p in primitives)                            # strip each primitive's own outermost pair of parentheses


if __name__ == "__main__":
    print(remove_outer_parentheses("(()())(())"))
```

**java**

```java
import java.util.*;

public class Main {
    String removeOuterParentheses(String s) {
        List<String> primitives = new ArrayList<>();                                // split s into its primitive (balanced, non-empty) pieces first
        int depth = 0, start = 0;
        for (int i = 0; i < s.length(); i++) {
            depth += (s.charAt(i) == '(') ? 1 : -1;
            if (depth == 0) {                                                          // a primitive piece ends exactly when depth returns to 0
                primitives.add(s.substring(start, i + 1));
                start = i + 1;
            }
        }
        StringBuilder result = new StringBuilder();
        for (String p : primitives) result.append(p.substring(1, p.length() - 1));       // strip each primitive's own outermost pair of parentheses
        return result.toString();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.removeOuterParentheses("(()())(())"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string removeOuterParentheses(string s) {
    vector<string> primitives;                                                       // split s into its primitive (balanced, non-empty) pieces first
    int depth = 0, start = 0;
    for (int i = 0; i < (int)s.size(); i++) {
        depth += (s[i] == '(') ? 1 : -1;
        if (depth == 0) {                                                                // a primitive piece ends exactly when depth returns to 0
            primitives.push_back(s.substr(start, i - start + 1));
            start = i + 1;
        }
    }
    string result;
    for (auto& p : primitives) result += p.substr(1, p.size() - 2);                          // strip each primitive's own outermost pair of parentheses
    return result;
}

int main() {
    cout << removeOuterParentheses("(()())(())") << endl;
    return 0;
}
```

### Why the code is written this way

- A primitive piece is precisely identified by tracking where the running depth counter returns to exactly 0, which is the formal definition given in the problem.
- Explicitly materializing each piece as its own substring makes stripping its outer pair straightforward (simply substring[1:-1]).

---

## 7. Analyze the Brute Force

Correctly identifies every primitive piece and strips exactly its outermost pair, following the problem's definition directly.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass to split plus a linear amount of work to strip and rejoin.  
> **Space:** O(n), for the list of primitive substrings.

**Limitation:** explicitly materializing each primitive piece as a separate substring is unnecessary overhead; the SAME depth counter can directly decide, character by character, whether to include it in the final result, without ever forming intermediate substrings.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force splits into substrings first, then strips each one. Instead, track the SAME depth counter directly against the final result: for an opening parenthesis, include it only if depth is ALREADY greater than 0 (meaning it is NOT this piece's outermost open), then increment depth; for a closing parenthesis, decrement depth first, then include it only if depth is STILL greater than 0 (meaning it was NOT this piece's outermost close).

Walk through the string once with a running depth counter. For "(": if depth > 0, append it to the result; then increment depth. For ")": decrement depth first; then if depth > 0, append it to the result.

---

## 9. Optimized Solution

Track a single running depth counter directly against the final result, skipping exactly the outermost open/close of each primitive piece.

### Dry run for s = "(()())(())"

| Character | Action | Depth after | Included? |
|---|---|---|---|
| ( | depth was 0: skip (outermost open); depth becomes 1 | 1 | No |
| ( | depth was 1 (>0): include; depth becomes 2 | 2 | Yes |
| ) | depth becomes 1 (still >0): include | 1 | Yes |
| ( | depth was 1 (>0): include; depth becomes 2 | 2 | Yes |
| ) | depth becomes 1 (still >0): include | 1 | Yes |
| ) | depth becomes 0: skip (outermost close) | 0 | No |
| ( (starts the 2nd piece) | depth was 0: skip; depth becomes 1 | 1 | No |
| ( | depth was 1: include; depth becomes 2 | 2 | Yes |
| ) | depth becomes 1: include | 1 | Yes |
| ) | depth becomes 0: skip | 0 | No |

> **Final answer**
> 
> The included characters form "()()" + "()" = "()()()", matching the expected result.

**python**

```python
def remove_outer_parentheses(s):
    result = []
    depth = 0
    for c in s:
        if c == '(':
            if depth > 0:
                result.append(c)                                            # an INNER open paren: keep it
            depth += 1                                                     # entering one level deeper
        else:
            depth -= 1                                                    # leaving one level (do this BEFORE checking, for closes)
            if depth > 0:
                result.append(c)                                           # an INNER close paren: keep it
    return ''.join(result)


if __name__ == "__main__":
    print(remove_outer_parentheses("(()())(())"))
```

**java**

```java
import java.util.*;

public class Main {
    String removeOuterParentheses(String s) {
        StringBuilder result = new StringBuilder();
        int depth = 0;
        for (char c : s.toCharArray()) {
            if (c == '(') {
                if (depth > 0) result.append(c);                                          // an INNER open paren: keep it
                depth++;                                                                     // entering one level deeper
            } else {
                depth--;                                                                     // leaving one level (do this BEFORE checking, for closes)
                if (depth > 0) result.append(c);                                              // an INNER close paren: keep it
            }
        }
        return result.toString();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.removeOuterParentheses("(()())(())"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string removeOuterParentheses(string s) {
    string result;
    int depth = 0;
    for (char c : s) {
        if (c == '(') {
            if (depth > 0) result += c;                                                     // an INNER open paren: keep it
            depth++;                                                                           // entering one level deeper
        } else {
            depth--;                                                                           // leaving one level (do this BEFORE checking, for closes)
            if (depth > 0) result += c;                                                           // an INNER close paren: keep it
        }
    }
    return result;
}

int main() {
    cout << removeOuterParentheses("(()())(())") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass.  
> **Space:** O(n), for the result string (excluding this, O(1) extra beyond the output).

### Why This Works

The depth counter's value at the exact moment each character is processed directly reveals whether that character is an outermost boundary of its primitive piece. An opening parenthesis is outermost exactly when depth was 0 just before it (the very start of a new piece); a closing parenthesis is outermost exactly when depth becomes 0 immediately after it (the very end of a piece). Checking these conditions with the correct ordering (check-then-increment for opens, decrement-then-check for closes) correctly identifies and skips exactly those two characters per piece.

| Case | What happens |
|---|---|
| An opening parenthesis when depth == 0 | This is a piece's outermost open: skip it, then increment depth |
| An opening parenthesis when depth > 0 | This is an inner character: include it, then increment depth |
| A closing parenthesis that brings depth back to 0 | This is a piece's outermost close: decrement depth, then skip it (since depth is now 0) |

### Code walkthrough

- For opening parentheses, the depth check happens BEFORE incrementing, since the relevant question is "was I already inside a piece before this character?"
- For closing parentheses, the depth check happens AFTER decrementing, since the relevant question is "does this character bring me back down to the piece's baseline (0)?"
- This asymmetric ordering (check-then-increment vs. decrement-then-check) is the subtle detail that makes the single-pass approach correct without ever materializing substrings.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (split into primitives, then strip each) | O(n) | O(n) | Correct, but materializes intermediate substrings unnecessarily |
| Optimized (single-pass depth tracking) | O(n) | O(n) (output only) | Decides inclusion directly per character, no intermediate substrings |

---

## 11. Key Takeaways

A running nesting-depth counter, tracked directly against a single pass over the string, can identify structural boundaries (like "outermost" characters of independent balanced pieces) without ever needing to explicitly split the string into those pieces first.

### Common mistakes

- Getting the check/increment (or decrement/check) ORDER backward for opens versus closes, which subtly breaks the correctness of exactly which characters get skipped.
- Explicitly splitting into primitive substrings first when the single-pass version achieves the identical result more directly.
- Forgetting that MULTIPLE primitive pieces can exist back-to-back in the same string, each needing its own outermost pair removed independently.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single primitive piece with deep nesting (e.g., "((()))") | Only the very first and very last character are removed, keeping all inner nesting intact |
| Many small pieces back-to-back (e.g., "()()()") | Every piece is just "()", so the result is completely empty |
| A single piece with no inner nesting at all (e.g., "()") | Both characters are that piece's outermost pair, so nothing remains |

### Interview tips

- Explicitly explaining WHY the check happens before incrementing for opens but after decrementing for closes (the asymmetry is intentional and meaningful) demonstrates precise understanding rather than just memorized code.

> **If The Interviewer Says This, Think This**
> 
> "Remove the OUTERMOST layer from each independent/primitive balanced piece" points toward tracking a running nesting depth counter directly against the final result, in a single pass.

### Interview Follow-up Questions

- How would you instead COUNT the number of primitive pieces, rather than stripping them? Simply count how many times the depth counter returns to exactly 0.
- How would you find the MAXIMUM nesting depth reached anywhere in the string? Track the running maximum of the depth counter throughout the same single pass.
- How does this connect to Score of Parentheses, which also tracks nesting depth? Both rely on the SAME core insight: a running depth counter directly reveals structural properties of nested balanced parentheses without needing to explicitly parse a tree.

### Pattern Connections

- The "track nesting depth directly against the output" technique, shared conceptually with Score of Parentheses elsewhere in this category, both avoiding an explicit parse tree in favor of a single running counter.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space (intermediate substrings).  
> Optimized (single-pass depth tracking): O(n) time, O(n) output space only.

---

## 12. Final Summary

- **Pattern:** Single-pass nesting-depth tracking
- **Core Idea:** A running depth counter directly reveals each primitive piece's outermost open (depth was 0 before it) and outermost close (depth becomes 0 after it), both skipped; everything else is kept
- **Time:** O(n)
- **Space:** O(n) (output only)
- **Most Important Observation:** The check/increment order must be asymmetric: check-then-increment for opens, decrement-then-check for closes
- **Interview Difficulty:** Easy
- **One-line memory trick:** "(": include if depth>0, then depth++. ")": depth--, then include if depth>0

---

# Practice in the code editor

## Problem

A valid parentheses string is either empty "", "(" + A + ")", or A + B, where A and B are valid parentheses strings, and + represents string concatenation. For example, "", "()", "(())()", and "(()(()))" are all valid parentheses strings.

A valid parentheses string s is primitive if it is nonempty, and there does not exist a way to split it into s = A + B, with A and B nonempty valid parentheses strings.

Given a valid parentheses string s, consider its primitive decomposition: s = P1 + P2 + ... + Pk, where each Pi is a primitive valid parentheses string. Return s after removing the outermost parentheses of every primitive string in the primitive decomposition of s.

The decomposition is found by keeping a depth counter: a primitive piece starts when the depth goes from 0 to 1 and ends when it returns to 0. Its first and last characters are the outermost pair, and everything between them is kept. A piece "()" contributes nothing, so the whole result can be empty.

Input format: a single line containing s.

Output format: print the resulting string. If the result is the empty string, print (empty) instead.

## Examples

**Example 1**

```
Input:  s = "(()())(())"
Output: ()()()
```

The primitive decomposition is "(()())" + "(())". Removing the outer parentheses of each piece gives "()()" + "()" = "()()()".
**Example 2**

```
Input:  s = "()()"
Output: (empty)
```

The primitive decomposition is "()" + "()". Removing the outer parentheses of each piece gives "" + "" = "", so the output is (empty).

## Constraints

- `1 <= s.length <= 10^5`
- `s[i] is either '(' or ')'`
- `s is a valid parentheses string`

## Hints

<details><summary>Hint 1</summary>

Track a running nesting-depth counter as you walk through the string.

</details>

<details><summary>Hint 2</summary>

For '(', include it only if depth was already > 0 (not this piece's outermost open), then increment depth.

</details>

<details><summary>Hint 3</summary>

For ')', decrement depth first, then include it only if depth is still > 0 (not this piece's outermost close).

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
    // s is a valid parentheses string, decomposable into primitive
    // (independently balanced) pieces. Remove each piece's own
    // outermost pair of parentheses (a running nesting-depth counter
    // reveals exactly which characters those are). Print the result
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
        // s is a valid parentheses string, decomposable into primitive
        // (independently balanced) pieces. Remove each piece's own
        // outermost pair of parentheses (a running nesting-depth counter
        // reveals exactly which characters those are). Print the result
        // (or "(empty)" if it fully cancels out).
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # s is a valid parentheses string, decomposable into primitive
    # (independently balanced) pieces. Remove each piece's own
    # outermost pair of parentheses (a running nesting-depth counter
    # reveals exactly which characters those are). Print the result
    # (or "(empty)" if it fully cancels out).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];

// Write your solution here.
// s is a valid parentheses string, decomposable into primitive
// (independently balanced) pieces. Remove each piece's own
// outermost pair of parentheses (a running nesting-depth counter
// reveals exactly which characters those are). Print the result
// (or "(empty)" if it fully cancels out).

```

## Sample test cases

**Test 1**

Input:

```
(()())(())
```

Expected output:

```
()()()
```
**Test 2**

Input:

```
()()
```

Expected output:

```
(empty)
```

