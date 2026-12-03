# Translation

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: strings, implementation · Category: CF implementation And Simulation

> Reversing a string and comparing it directly, replacing a manual backwards loop with a built-in reverse.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-41a-translation  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-41a-translation

## 1. Problem Statement

We are given two words, s and t, made of lowercase letters. A word in one made up language is written the same as the matching word in another made up language, except spelled backwards. We need to check whether t is exactly the reverse of s. If it is, print YES, otherwise print NO.

![Reverse s and check if it matches t exactly.](../images/cf-41a-translation/1786229219059-747666887.png)

*Reverse s and check if it matches t exactly.*

| Field | Detail |
|---|---|
| Problem Summary | Given two words s and t, print YES if t is the exact reverse of s, otherwise print NO. |
| Input | Two lines, the word s, then the word t. |
| Output | YES if t equals the reverse of s, otherwise NO. |
| Constraints | Each word has between 1 and 100 lowercase letters. |
| Requirements | The comparison must be exact. Both the letters and their order must match after reversing s. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | String reversal and direct comparison. |
| Difficulty | Beginner |
| Tags | Strings, Implementation |
| Interview Focus | Handling the length mismatch case up front, and reversing a string cleanly rather than with error prone manual indexing. |

---

## 3. Understand the Problem

Reversing a word means reading it from its last letter back to its first letter. We build that reversed version of s, and then compare it to t letter by letter. If every letter lines up exactly, including the total length, the answer is YES. If anything differs, even by one letter or by length, the answer is NO.

> **A Simple Way to Picture This**
> 
> Imagine writing the word s on a strip of paper, then reading that strip through a mirror. The mirrored text is the reverse of s. We are just checking whether that mirrored text matches t exactly, letter for letter.

---

## 4. Understand with Examples

### Example: s = code, t = edoc

Reversing code gives edoc, reading it backwards, e, d, o, c. This matches t exactly, so the answer is YES.

![Reversing code gives edoc, which matches t exactly.](../images/cf-41a-translation/1786229222116-701214619.png)

*Reversing code gives edoc, which matches t exactly.*

### Example: s = code, t = code

Reversing code still gives edoc, not code. Since edoc does not match t, which is code, the answer is NO, even though s and t look related, they are not reverses of each other.

![Reversing code gives edoc, which does not match t (code), so the answer is NO.](../images/cf-41a-translation/1786229223993-367315643.png)

*Reversing code gives edoc, which does not match t (code), so the answer is NO.*

### Example: s = aba, t = aba

Reversing aba gives aba, since the word reads the same both ways. This matches t exactly, so the answer is YES, a palindrome word is always its own reverse.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: If s and t have different lengths, they can never be reverses of each other, no comparison is even needed.  
>   
> Observation 2: Reversing s means the last letter of s should line up with the first letter of t, and so on, working inward from both ends.  
>   
> Observation 3: Building the full reversed version of s and comparing it directly to t avoids having to juggle two separate index positions moving in opposite directions.  
>   
> Observation 4: A palindrome word, one that reads the same forwards and backwards, is always equal to its own reverse.

![Build the reverse of s, then compare it directly against t.](../images/cf-41a-translation/1786229225799-350554443.png)

*Build the reverse of s, then compare it directly against t.*

This means the whole problem reduces to one reversal and one direct comparison.

---

## 6. Brute Force Solution

A direct way to solve this is to manually build the reversed version of s by walking through it backwards, one letter at a time, then compare the result to t.

### Step by step algorithm

- If s and t have different lengths, the answer is immediately NO.
- Otherwise, walk through s starting from its last letter down to its first letter.
- Append each letter, in that backwards order, to a new piece of text.
- Once the new text is fully built, compare it to t.
- Print YES if they match exactly, otherwise print NO.

![The reverse of s is built manually, one letter at a time, from the last letter to the first.](../images/cf-41a-translation/1786229227766-532456496.png)

*The reverse of s is built manually, one letter at a time, from the last letter to the first.*

**python**

```python
def main():
    s = input()
    t = input()

    if len(s) != len(t):
        print("NO")
        return

    # build the reverse of s manually, one letter at a time
    reversed_s = ""
    for i in range(len(s) - 1, -1, -1):
        reversed_s += s[i]

    print("YES" if reversed_s == t else "NO")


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
        String t = sc.nextLine();

        if (s.length() != t.length()) {
            System.out.println("NO");
            return;
        }

        StringBuilder reversedS = new StringBuilder();
        for (int i = s.length() - 1; i >= 0; i--) {
            reversedS.append(s.charAt(i));
        }

        System.out.println(reversedS.toString().equals(t) ? "YES" : "NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s, t;
    cin >> s >> t;

    if (s.size() != t.size()) {
        cout << "NO\n";
        return 0;
    }

    string reversedS = "";
    for (int i = (int)s.size() - 1; i >= 0; i--) {
        reversedS += s[i];
    }

    cout << (reversedS == t ? "YES" : "NO") << "\n";
    return 0;
}
```

### Why the code is written this way

- The length check happens first, since two words of different lengths can never be exact reverses of each other, no matter what letters they contain.
- The loop walks backwards through s, from the last index down to the first, building the reversed text in the correct order.
- The final comparison only happens once, after the entire reversed text has been built.

---

## 7. Analyze the Brute Force

This method is correct, since it builds the exact reverse of s by visiting every letter in backwards order, then compares it directly to t.

> **Time and Space Complexity**
> 
> Time: O(n), where n is the length of s, one pass to build the reversed text.  
> Space: O(n), for the new reversed text being built.

This method already runs in linear time, which is as fast as this problem can be solved, since every letter of s must be looked at at least once. The manual backwards loop works correctly, but most languages provide a built in way to reverse text that is less likely to contain an indexing mistake.

---

## 8. Optimize the Solution

Instead of manually looping backwards through s, we can use a built in reverse operation, which does exactly the same thing with less room for an indexing error.

- Read s and t.
- Use a built in reverse operation on s.
- Compare the reversed s directly to t.
- Print YES if they match, otherwise print NO.

---

## 9. Optimized Solution

### Dry run for s = code, t = edoc

Reversing code using a built in reverse gives edoc directly, without writing a manual loop. Comparing edoc to t, which is edoc, they match, so the answer is YES, the same result as before.

### Why This Works

A built in reverse operation does exactly what the manual backwards loop does, visiting every letter and placing it in reverse order, just without us having to manage the loop indices ourselves.

![A built in reverse operation replaces the manual backwards loop with a single, less error prone step.](../images/cf-41a-translation/1786229229941-343665029.png)

*A built in reverse operation replaces the manual backwards loop with a single, less error prone step.*

### Code walkthrough

**python**

```python
def main():
    s = input()
    t = input()
    print("YES" if s[::-1] == t else "NO")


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
        String t = sc.nextLine();
        String reversedS = new StringBuilder(s).reverse().toString();
        System.out.println(reversedS.equals(t) ? "YES" : "NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s, t;
    cin >> s >> t;
    reverse(s.begin(), s.end());
    cout << (s == t ? "YES" : "NO") << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Both methods already run in O(n) time, which is the fastest this problem can be solved, since every letter of s has to be examined at least once to build or check its reverse. There is no algorithmic speedup left to find, the only real improvement available is writing the reversal in a cleaner, less error prone way.

> **Why There Is Only One Real Rule Here**
> 
> This problem has exactly one check, does the reverse of s equal t. There is no second condition to combine it with, so further optimization here is entirely about code clarity, not about reducing the amount of work done.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (manual backwards loop) | O(n) | O(n) | Correct, but the manual index management is a common source of small mistakes. |
| Optimized (built in reverse) | O(n) | O(n) | The expected answer, same speed, clearer and safer to write. |

---

## 12. Key Takeaways

The core idea is a straightforward reversal and comparison, with an early exit whenever the lengths already disagree.

### Common Mistakes

- Forgetting to check the lengths first, and instead comparing letters one by one until running past the end of one of the words.
- Getting the loop direction backwards, accidentally comparing s to t without ever actually reversing anything.
- Assuming a palindrome word is a special case that needs separate handling, when the general reverse and compare logic already handles it correctly.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| s and t of different lengths | Answer is NO immediately, no letter by letter comparison needed. |
| s is a palindrome, and t equals s | Answer is YES, since a palindrome equals its own reverse. |
| Single letter words, like s = a, t = a | Answer is YES, a single letter is always its own reverse. |
| s and t are both empty length words | Not possible here, since words are guaranteed to be non-empty. |

### Interview Tips

This problem is a quick check for whether you handle the length mismatch case up front, rather than letting a letter by letter comparison run past the end of a shorter string. Reaching for a built in reverse also signals comfort with standard string tools.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the words could contain uppercase letters too, think about whether the comparison should be case sensitive.  
> If they say can you check this without allocating a new reversed string, think about comparing s and t from opposite ends inward, using two pointers instead.  
> If they say what if we needed to check many pairs of words at once, think about how the same reverse and compare logic can just be repeated for each pair.

### Interview Follow up Questions

- Can you check this without building a new reversed string at all, using two pointers moving toward each other?
- What would change if the comparison needed to ignore letter case?
- How would you check many pairs of words efficiently, instead of just one?

### Pattern Connections

- Palindrome checking, which is really just checking if a word equals its own reverse.
- Two pointer string comparison, where two indices move toward each other from opposite ends.
- Any problem where an early length check can avoid unnecessary work before a full comparison begins.

> **Complexity Summary**
> 
> Both methods run in O(n) time and O(n) space, where n is the length of s, the fastest this problem can be solved since every letter must be examined.

---

## 13. Final Summary

- Pattern: string reversal and direct comparison.
- Core Idea: build the reverse of s and check if it matches t exactly, letter for letter.
- Time: O(n) for both the brute force and optimized methods.
- Space: O(n) for both methods, to hold the reversed text.
- Most Important Observation: a length mismatch between s and t rules out a match immediately, no letter comparison needed.
- Interview Difficulty: easy, a clean example of string reversal and comparison.
- One line memory trick: reverse s, then check if it matches t exactly.

---

# Practice in the code editor

## Problem

Translating from the Berland language into the Birland language is not an easy task. The two languages are very similar: a Berlandish word differs from the Birlandish word with the same meaning only in that it is spelled (and pronounced) in reverse. For example, the Berlandish word "code" corresponds to the Birlandish word "edoc".

However, it is easy to make a mistake during the translation. Vasya translated the word s from Berlandish into Birlandish as t. Help him find out whether he translated the word correctly, that is, whether t is exactly s written backwards.

Note that a word that reads the same in both directions, such as "aba", is translated into itself, so in that case s and t are equal and the answer is "YES".

Input format: the first line contains the word s and the second line contains the word t. Both words are non empty and consist of lowercase Latin letters.

Output format: print "YES" if t is s reversed, otherwise print "NO".

## Examples

**Example 1**

```
Input:  s = "code", t = "edoc"
Output: YES
```

Reading code backwards gives e, d, o, c, which is exactly edoc.
**Example 2**

```
Input:  s = "abb", t = "aba"
Output: NO
```

The reverse of abb is bba, which differs from aba.
**Example 3**

```
Input:  s = "code", t = "code"
Output: NO
```

The reverse of code is edoc, not code.

## Constraints

- `1 <= length of s, length of t <= 100`
- `both words consist of lowercase Latin letters only`

## Hints

<details><summary>Hint 1</summary>

If s and t have different lengths, they can never be exact reverses of each other.

</details>

<details><summary>Hint 2</summary>

Reversing a word means reading it from its last letter back to its first.

</details>

<details><summary>Hint 3</summary>

Most languages have a built-in way to reverse a string, use it instead of writing a manual backwards loop.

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
    // Print "YES" if t equals the reverse of s, otherwise print "NO".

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
        String t = sc.nextLine();

        // Write your solution here.
        // Print "YES" if t equals the reverse of s, otherwise print "NO".
    }
}

```

**python**

```python
def main():
    s = input()
    t = input()

    # Write your solution here.
    # Print "YES" if t equals the reverse of s, otherwise print "NO".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = lines[0];
const t = lines[1];

// Write your solution here.
// Print "YES" if t equals the reverse of s, otherwise print "NO".

```

## Sample test cases

**Test 1**

Input:

```
code
edoc
```

Expected output:

```
YES
```
**Test 2**

Input:

```
abb
aba
```

Expected output:

```
NO
```

