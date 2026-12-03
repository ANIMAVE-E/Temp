# To Lower Case

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: strings, ascii · Category: Programming Fundamentals

> Brute force to optimized: looking every letter up in a table versus converting it with ASCII arithmetic.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/to-lower-case  
Code editor: https://algorithmxlr8.io/solve-dsa/to-lower-case

## 1. Problem Statement

**Problem Summary:** Given a string s, return a copy where every uppercase English letter is replaced by its lowercase letter. All other characters stay the same.

| Aspect | Detail |
|---|---|
| Input | A string s of printable ASCII characters |
| Output | The same string with 'A' to 'Z' turned into 'a' to 'z' |
| Key Insight | In ASCII, a lowercase letter is its uppercase letter plus 32 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Change every character of one kind" | Single pass over the string |
| Letters and their case | ASCII codes and character arithmetic |
| Only a fixed set of 26 characters change | A range check 'A' <= c <= 'Z' |

---

## 3. Understand the Problem

We look at each character. If it is one of the 26 uppercase letters we output its lowercase partner, otherwise we output it unchanged. The only real question is how to find the lowercase partner. A lookup table works, but the ASCII table already places 'a' exactly 32 positions after 'A', 'b' 32 after 'B', and so on.

> **Analogy: Two Floors of a Building**
> 
> Picture uppercase letters on floor 2 and lowercase letters on floor 3, with every room in the same position on both floors. To go from room 'H' on floor 2 to room 'h' on floor 3 you do not search the building, you just take the stairs up one floor. Adding 32 is that staircase.

---

## 4. Understand with Examples

### Example: s = "Hello"

Only 'H' (code 72) is uppercase. 72 + 32 = 104, which is 'h'. The answer is "hello".

### Example: s = "Al&Phab3t"

'A' and 'P' change. '&' and '3' are not letters and stay as they are, giving "al&phab3t".

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Only characters from 'A' (65) to 'Z' (90) need to change.  
>   
> Observation 2: The distance between a letter and its lowercase form is always 32.  
>   
> Observation 3: 32 is a single bit (bit 5), so setting that bit also works: c | 32.

This means the conversion is one comparison and one addition per character, with no extra table needed.

---

## 6. Brute Force Solution

Build a dictionary from each uppercase letter to its lowercase letter by listing the two alphabets side by side. Then replace each character of s using the dictionary, keeping characters that are not in it.

**python**

```python
def to_lower_case(s):
    upper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    lower = "abcdefghijklmnopqrstuvwxyz"
    table = {}
    for i in range(26):
        table[upper[i]] = lower[i]
    return "".join(table.get(ch, ch) for ch in s)
```

**java**

```java
import java.util.*;

class Solution {
    public String toLowerCase(String s) {
        String upper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        String lower = "abcdefghijklmnopqrstuvwxyz";
        Map<Character, Character> table = new HashMap<>();
        for (int i = 0; i < 26; i++) table.put(upper.charAt(i), lower.charAt(i));
        StringBuilder sb = new StringBuilder();
        for (char ch : s.toCharArray()) sb.append(table.getOrDefault(ch, ch));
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
    string toLowerCase(string s) {
        string upper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        string lower = "abcdefghijklmnopqrstuvwxyz";
        unordered_map<char, char> table;
        for (int i = 0; i < 26; i++) table[upper[i]] = lower[i];
        string result;
        for (char ch : s) result += table.count(ch) ? table[ch] : ch;
        return result;
    }
};
```

### Why the code is written this way

- The table spells out the mapping explicitly, which is easy to read.
- Characters missing from the table (digits, symbols, lowercase letters) fall through unchanged.
- It still makes one pass over s, but every character pays for a hash lookup.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) with an extra hashing cost per character.  
> **Space:** O(1) for the 26 entry table, plus O(n) for the output.

**Limitation:** the table repeats information the character encoding already gives us for free. A hash lookup is much slower than a comparison and an addition.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Instead of storing the mapping, compute it. Check whether the character is between 'A' and 'Z'. If it is, add 32 (or OR it with 32). This removes the table and the hashing, and in C++ we can even change the string in place.

Character arithmetic replaces the lookup table, giving the simplest and fastest single pass.

---

## 9. Optimized Solution

### Dry run for s = "Hello"

| Character | Code | Uppercase? | Output |
|---|---|---|---|
| H | 72 | yes, 72 + 32 = 104 | h |
| e | 101 | no | e |
| l | 108 | no | l |
| l | 108 | no | l |
| o | 111 | no | o |

**python**

```python
def to_lower_case(s):
    out = []
    for ch in s:
        if "A" <= ch <= "Z":
            out.append(chr(ord(ch) + 32))
        else:
            out.append(ch)
    return "".join(out)
```

**java**

```java
class Solution {
    public String toLowerCase(String s) {
        char[] chars = s.toCharArray();
        for (int i = 0; i < chars.length; i++) {
            if (chars[i] >= 'A' && chars[i] <= 'Z') chars[i] = (char) (chars[i] + 32);
        }
        return new String(chars);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    string toLowerCase(string s) {
        for (char &ch : s) {
            if (ch >= 'A' && ch <= 'Z') ch = ch + 32;
        }
        return s;
    }
};
```

### Why This Works

The ASCII codes of 'A' to 'Z' are 65 to 90 and those of 'a' to 'z' are 97 to 122, so each uppercase letter maps to its lowercase letter by adding exactly 32. Characters outside 'A' to 'Z' fail the range check and are left alone, so nothing else changes.

> **Time and Space Complexity**
> 
> **Time:** O(n), one comparison and at most one addition per character.  
> **Space:** O(n) for the output in Java and Python, O(1) extra in C++ where the string is changed in place.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Lookup table | O(n) | O(1) table | Works, but repeats what ASCII already tells us. |
| ASCII arithmetic | O(n) | O(1) extra | Recommended: shortest and fastest. |
| Built in lower() | O(n) | O(n) | Fine in real code; interviewers usually want the manual version. |

---

## 11. Key Takeaways

Many character problems become easy once you remember the ASCII layout: letters are contiguous and the two cases are 32 apart. Range checks and small arithmetic replace lookup tables.

### Common Mistakes

- Adding 32 to every character, which breaks digits, spaces and symbols.
- Checking c < 'Z' instead of c <= 'Z' and missing the letter 'Z'.
- Assuming the string only has letters.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No uppercase letters | The string is returned unchanged. |
| Only symbols and digits | Unchanged, because none of them are in 'A' to 'Z'. |
| Single character "A" | "a" |

### Interview Tips

Say why 32 works: 'a' minus 'A' is 97 minus 65. Mentioning that 32 is bit 5 (so c | 32 lowers a letter) shows a deeper understanding of encodings.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now support all Unicode letters"**, think: the 32 trick only holds for ASCII. Use the language's locale aware lower case functions instead.

### Interview Follow-up Questions

- How would you write toUpperCase with the same idea?
- How would you toggle the case of every letter? (XOR with 32.)
- Why does the 32 trick fail for letters outside ASCII, such as accented letters?

### Pattern Connections

- Detect Capital (checking letter cases).
- Reverse Only Letters (filtering by character class).
- Shifting Letters (character arithmetic on the alphabet).

> **Complexity Summary**
> 
> Both approaches are linear; ASCII arithmetic avoids the table and runs in O(n) time with O(1) extra space.

---

## 12. Final Summary

- **Pattern:** character arithmetic.
- **Check:** 'A' <= c <= 'Z'.
- **Convert:** c + 32 (or c | 32).
- **Time:** O(n); **Space:** O(1) extra.

---

# Practice in the code editor

## Problem

Given a string s, return the string after replacing every uppercase letter with the same lowercase letter.

Only the 26 English uppercase letters 'A' to 'Z' change. Lowercase letters, digits, spaces and every other printable character must stay exactly as they are.

Try to do it without calling a built in lower case function, by using the fact that every uppercase letter and its lowercase partner are exactly 32 positions apart in the ASCII table.

Input format: one line containing the string s.

Output format: one line containing s with every uppercase letter changed to lowercase.

## Examples

**Example 1**

```
Input:  s = "Hello"
Output: "hello"
```

Only 'H' is uppercase, so it becomes 'h'.
**Example 2**

```
Input:  s = "here"
Output: "here"
```

There are no uppercase letters, so nothing changes.
**Example 3**

```
Input:  s = "LOVELY"
Output: "lovely"
```

Every letter is uppercase and becomes lowercase.

## Constraints

- `1 <= s.length <= 100`
- `s consists of printable ASCII characters.`

## Hints

<details><summary>Hint 1</summary>

Look at the ASCII codes: 'A' is 65 and 'a' is 97.

</details>

<details><summary>Hint 2</summary>

A character is uppercase when it lies between 'A' and 'Z'.

</details>

<details><summary>Hint 3</summary>

Add 32 to its code (or set bit 5) to get the lowercase letter.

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
Hello
```

Expected output:

```
hello
```
**Test 2**

Input:

```
here
```

Expected output:

```
here
```
**Test 3**

Input:

```
LOVELY
```

Expected output:

```
lovely
```

