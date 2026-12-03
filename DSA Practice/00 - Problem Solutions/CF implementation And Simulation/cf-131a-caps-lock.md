# cAPS lOCK

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: strings, implementation · Category: CF implementation And Simulation

> Checking two case patterns, and correctly handling the single-letter edge case.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-131a-caps-lock  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-131a-caps-lock

## 1. Problem Statement

We are given one word made of uppercase and lowercase Latin letters. If the word looks like it was typed with Caps Lock accidentally on, we correct it by swapping the case of every letter. A word looks like this either if every letter in it is uppercase, or if every letter except the first one is uppercase. If neither of those is true, the word is printed exactly as it was given.

![A word gets its case fully swapped only if it is all uppercase, or all uppercase except its first letter.](../images/cf-131a-caps-lock/1786229177139-587737522.png)

*A word gets its case fully swapped only if it is all uppercase, or all uppercase except its first letter.*

| Field | Detail |
|---|---|
| Problem Summary | Given a word, swap the case of every letter if the word is all uppercase, or all uppercase except its first letter. Otherwise print it unchanged. |
| Input | One word, made of 1 to 100 Latin letters, uppercase and lowercase. |
| Output | The word after applying the rule, either fully case swapped or exactly as given. |
| Constraints | The word has between 1 and 100 letters. |
| Requirements | Only these two specific patterns trigger a swap. Any other mix of cases is left untouched. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pattern matching on letter case, followed by a full case swap. |
| Difficulty | Beginner |
| Tags | Strings, Implementation |
| Interview Focus | Handling the empty remainder correctly for a single letter word, a common off by one style trap. |

---

## 3. Understand the Problem

There are exactly two situations that trigger a case swap. The first is when every letter in the word is uppercase, which usually means Caps Lock was on the whole time. The second is when every letter except the very first one is uppercase, which usually means Caps Lock was on, but Shift was also pressed for the first letter, temporarily cancelling it just for that letter. Any word that does not match either pattern is left completely unchanged.

> **A Simple Way to Picture This**
> 
> Imagine typing with Caps Lock stuck on by accident. Every letter comes out uppercase, unless you also held Shift for one letter, which flips that one letter back to lowercase while everything else still comes out uppercase. Both of these situations look like a mistake worth fixing.

---

## 4. Understand with Examples

### Example: cAPS

The first letter is lowercase, c. The rest of the word, APS, is entirely uppercase. This matches the second pattern, so every letter's case gets swapped, giving Caps.

![cAPS has a lowercase first letter and an all uppercase remainder, so its case is fully swapped.](../images/cf-131a-caps-lock/1786229179122-46795394.png)

*cAPS has a lowercase first letter and an all uppercase remainder, so its case is fully swapped.*

### Example: Lock

The word is not all uppercase, since L is uppercase but the rest are lowercase. Checking the second pattern, the letters after the first, ock, are not all uppercase either. Neither pattern matches, so the word is left exactly as it is, Lock.

![Lock matches neither pattern, so it is printed unchanged.](../images/cf-131a-caps-lock/1786229180861-64843798.png)

*Lock matches neither pattern, so it is printed unchanged.*

### Example: HELLO

Every letter is uppercase, matching the first pattern directly. The case gets swapped, giving hello.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: There are exactly two independent conditions to check, not one combined rule, whether the whole word is uppercase, and whether everything after the first letter is uppercase.  
>   
> Observation 2: For a single letter word, the part after the first letter is empty, and an empty stretch of letters should be treated as trivially satisfying the all uppercase condition, since there is nothing in it to contradict that.  
>   
> Observation 3: If either condition is true, the entire word gets its case swapped, not just the part that matched.  
>   
> Observation 4: Swapping case means every uppercase letter becomes lowercase, and every lowercase letter becomes uppercase, at the same time.

![Two separate checks, the whole word and everything after the first letter, either one being true triggers a full swap.](../images/cf-131a-caps-lock/1786229182615-269481528.png)

*Two separate checks, the whole word and everything after the first letter, either one being true triggers a full swap.*

This means the whole problem comes down to two case checks and one full swap, applied to the entire word at once.

---

## 6. Brute Force Solution

A direct way to solve this is to walk through the word letter by letter, keeping track of both conditions as we go, one for the whole word, and one for everything after the first letter.

### Step by step algorithm

- Start with two trackers, both assumed true, one for the whole word being uppercase, one for the remainder being uppercase.
- For each letter, if it is not uppercase, mark the whole word tracker false. If it is also not the first letter, mark the remainder tracker false too.
- After checking every letter, if either tracker is still true, swap the case of every letter in the word.
- Otherwise, print the word unchanged.

![Two trackers are updated letter by letter, one for the whole word, one for everything after the first letter.](../images/cf-131a-caps-lock/1786229184392-460576717.png)

*Two trackers are updated letter by letter, one for the whole word, one for everything after the first letter.*

**python**

```python
def main():
    s = input()
    all_upper = True
    rest_upper = True
    for i, ch in enumerate(s):
        if not ch.isupper():
            all_upper = False
            if i > 0:
                rest_upper = False
    if all_upper or rest_upper:
        print(s.swapcase())
    else:
        print(s)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.nextLine();
        boolean allUpper = true;
        boolean restUpper = true;
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            if (!Character.isUpperCase(ch)) {
                allUpper = false;
                if (i > 0) restUpper = false;
            }
        }
        if (allUpper || restUpper) {
            StringBuilder sb = new StringBuilder();
            for (char ch : s.toCharArray()) {
                sb.append(Character.isUpperCase(ch) ? Character.toLowerCase(ch) : Character.toUpperCase(ch));
            }
            System.out.println(sb.toString());
        } else {
            System.out.println(s);
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;
    bool allUpper = true, restUpper = true;
    for (int i = 0; i < (int)s.size(); i++) {
        if (!isupper((unsigned char)s[i])) {
            allUpper = false;
            if (i > 0) restUpper = false;
        }
    }
    if (allUpper || restUpper) {
        for (char& ch : s) {
            ch = isupper((unsigned char)ch) ? tolower(ch) : toupper(ch);
        }
    }
    cout << s << "\n";
    return 0;
}
```

### Why the code is written this way

- Both trackers start as true, since an all uppercase claim about zero letters checked so far is trivially still true, only a lowercase letter can break it.
- The first letter, at index 0, is allowed to fail the remainder tracker without disqualifying it, since the remainder specifically excludes the first letter.
- The swap only happens once, at the end, after both trackers have been fully checked across the whole word.

---

## 7. Analyze the Brute Force

This method is correct, since it checks every letter exactly once and correctly separates the first letter from the rest when updating the two trackers.

> **Time and Space Complexity**
> 
> Time: O(n), where n is the length of the word, one pass to check both conditions.  
> Space: O(1) extra, beyond the word itself, just two boolean trackers.

This method is already efficient. The only real risk is getting the bookkeeping for the two trackers slightly wrong, especially around the very first letter.

---

## 8. Optimize the Solution

Instead of manually tracking two booleans letter by letter, we can build the uppercase version of the word (and of the word without its first letter), and simply compare them directly to the originals. If a string already equals its own uppercase version, it must already be all uppercase.

- Take the word, and separately take everything after its first letter.
- Build the uppercase version of each of those two pieces.
- Compare each piece to its own uppercase version, a match means that piece is already all uppercase.
- If either comparison matches, swap the case of the whole original word.

---

## 9. Optimized Solution

### Dry run for cAPS

The whole word cAPS compared to its own uppercase version, CAPS, does not match. The remainder, APS, compared to its own uppercase version, APS, does match, since it is already all uppercase. Since the second comparison matched, the whole word gets swapped, giving Caps, the same result as before.

### Why This Works

A string equals its own uppercase version exactly when it has no lowercase letters left to change, which is exactly the definition of being all uppercase. This turns two letter by letter checks into two direct string comparisons instead.

![Comparing a string to its own uppercase version is a direct way to check if it is already all uppercase.](../images/cf-131a-caps-lock/1786229189977-792038251.png)

*Comparing a string to its own uppercase version is a direct way to check if it is already all uppercase.*

### Code walkthrough

**python**

```python
def main():
    s = input()
    rest = s[1:]
    if s == s.upper() or rest == rest.upper():
        print(s.swapcase())
    else:
        print(s)


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        java.util.Scanner sc = new java.util.Scanner(System.in);
        String s = sc.nextLine();
        String rest = s.substring(1);
        if (s.equals(s.toUpperCase()) || rest.equals(rest.toUpperCase())) {
            StringBuilder sb = new StringBuilder();
            for (char ch : s.toCharArray()) {
                sb.append(Character.isUpperCase(ch) ? Character.toLowerCase(ch) : Character.toUpperCase(ch));
            }
            System.out.println(sb.toString());
        } else {
            System.out.println(s);
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string toUpperStr(string s) {
    for (char& ch : s) ch = toupper((unsigned char)ch);
    return s;
}

int main() {
    string s;
    cin >> s;
    string rest = s.substr(1);
    if (s == toUpperStr(s) || rest == toUpperStr(rest)) {
        for (char& ch : s) {
            ch = isupper((unsigned char)ch) ? tolower(ch) : toupper(ch);
        }
    }
    cout << s << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Both versions here already run in a single pass over the word, so there is no meaningful speed difference between them, especially with the word capped at 100 letters. The optimized version is preferred mainly because comparing to an uppercase version directly is less error prone than manually tracking two booleans by hand.

> **Why There Is Only One Real Rule Here**
> 
> This problem has exactly two conditions to check, and both reduce to the same underlying question, does a piece of text equal its own uppercase version. There is nothing left to combine further beyond checking that question twice, once for the whole word and once for the remainder.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (manual letter by letter trackers) | O(n) | O(1) | Correct, but easy to get the first letter bookkeeping subtly wrong. |
| Optimized (compare to uppercase version) | O(n) | O(n) | The expected answer, clearer to read and less likely to contain an off by one mistake. |

---

## 12. Key Takeaways

The core idea is recognizing that being all uppercase can be checked either by scanning letter by letter, or by comparing directly to an uppercase transformed version of the same text, and the second style is usually clearer to write correctly.

### Common Mistakes

- Forgetting to handle a single letter word, where the remainder after the first letter is empty, and should still count as trivially all uppercase.
- Swapping only part of the word instead of every letter, once either condition has been found true.
- Checking whether the first letter itself is uppercase as part of the remainder condition, when it should be excluded entirely from that check.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single letter, like a | The remainder is empty, which trivially counts as all uppercase, so the letter is swapped to A. |
| A single letter, like A | Already all uppercase by the first condition, swapped to a. |
| All lowercase, like lock | Matches neither condition, printed unchanged. |
| All uppercase, like LOCK | Matches the first condition, swapped to lock. |

### Interview Tips

This problem is a good test of careful edge case handling, especially the single letter case. Stating out loud how an empty remainder should be treated, before writing any code, helps avoid a subtle off by one bug.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what about a one letter word, think about how the remainder after the first letter becomes empty, and should still count as satisfying the all uppercase check.  
> If they say can you avoid manually tracking two booleans, think about comparing directly to an uppercase transformed version instead.  
> If they say what if the rule involved the last letter instead of the first, think about how the two conditions and their edge cases would shift accordingly.

### Interview Follow up Questions

- What would change if the rule were based on the last letter instead of the first?
- How would you handle a word that also contains digits or punctuation, if that were allowed?
- Can you solve this in a single pass without building any new strings?

### Pattern Connections

- Any problem that checks a string against a transformed version of itself, such as comparing to a reversed or case changed copy.
- Pattern matching problems with more than one independent condition, where any one condition being true is enough to trigger an action.
- Off by one style edge cases involving the first or last element of a sequence being treated specially.

> **Complexity Summary**
> 
> Both methods run in O(n) time, where n is the length of the word. The optimized method uses a little more space to build comparison strings, in exchange for code that is easier to read correctly.

---

## 13. Final Summary

- Pattern: case pattern matching, followed by a full case swap.
- Core Idea: swap the whole word's case if it is entirely uppercase, or entirely uppercase except for its first letter.
- Time: O(n) for both the brute force and optimized methods.
- Space: O(1) extra for the brute force method, O(n) for the optimized method's comparison strings.
- Most Important Observation: a single letter word has an empty remainder, which should count as trivially all uppercase.
- Interview Difficulty: easy, but a strong test of correct edge case handling around the first letter.
- One line memory trick: check the whole word and the word without its first letter, either being all uppercase means swap everything.

---

# Practice in the code editor

## Problem

Caps Lock is a computer keyboard key. Pressing it turns on a mode in which typed letters are capital by default. If it is pressed by accident, words come out with the wrong case, like "wHAT DO WE NEED cAPS LOCK FOR?".

A word is considered to have been typed with Caps Lock accidentally switched on if either:

- it contains only uppercase letters; or
- all letters except the first one are uppercase.

In that case the case of every letter in the word must be changed: uppercase letters become lowercase and lowercase letters become uppercase. For example, the words "hELLO", "HTTP" and "z" must have their case changed. A single letter word always satisfies the rule (all letters after the first, of which there are none, are uppercase).

If the rule does not apply, the word must be left unchanged.

Input format: a single line containing a word made of uppercase and lowercase Latin letters.

Output format: print the word after applying the rule.

## Examples

**Example 1**

```
Input:  word = "cAPS"
Output: Caps
```

Every letter except the first is uppercase, so the case of every letter is swapped: cAPS becomes Caps.
**Example 2**

```
Input:  word = "Lock"
Output: Lock
```

The letters after the first are lowercase, so the rule does not apply and the word stays the same.
**Example 3**

```
Input:  word = "HELLO"
Output: hello
```

The word is entirely uppercase, so every letter becomes lowercase.

## Constraints

- `1 <= word length <= 100`
- `The word consists only of uppercase and lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

There are two separate conditions to check: is the whole word uppercase, or is everything after the first letter uppercase.

</details>

<details><summary>Hint 2</summary>

For a one letter word, the part after the first letter is empty, and should be treated as trivially all uppercase.

</details>

<details><summary>Hint 3</summary>

If either condition is true, swap the case of every letter in the whole word, not just part of it.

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
    // Swap every letter's case if s is all uppercase, or all uppercase after
    // its first letter. Otherwise print s unchanged.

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
        // Swap every letter's case if s is all uppercase, or all uppercase after
        // its first letter. Otherwise print s unchanged.
    }
}

```

**python**

```python
def main():
    s = input()

    # Write your solution here.
    # Swap every letter's case if s is all uppercase, or all uppercase after
    # its first letter. Otherwise print s unchanged.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Swap every letter's case if s is all uppercase, or all uppercase after
// its first letter. Otherwise print s unchanged.

```

## Sample test cases

**Test 1**

Input:

```
cAPS
```

Expected output:

```
Caps
```
**Test 2**

Input:

```
Lock
```

Expected output:

```
Lock
```

