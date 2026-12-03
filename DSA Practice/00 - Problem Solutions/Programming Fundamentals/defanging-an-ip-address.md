# Defanging an IP Address

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: strings, simulation · Category: Programming Fundamentals

> Brute force to optimized: rebuilding the string with repeated concatenation versus one pass with a string builder.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/defanging-an-ip-address  
Code editor: https://algorithmxlr8.io/solve-dsa/defanging-an-ip-address

## 1. Problem Statement

**Problem Summary:** Given a valid IPv4 address, return a new string where every period "." is replaced with "[.]". All digits stay in the same order.

| Aspect | Detail |
|---|---|
| Input | A valid IPv4 address such as "1.1.1.1" |
| Output | The same address with every "." written as "[.]" |
| Key Insight | This is a single left to right scan: copy digits, expand periods |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Replace every occurrence of a character" | Linear scan with a string builder |
| The output is longer than the input | Build a new string instead of editing in place |
| Only one kind of character changes | A simple branch inside one loop is enough |

---

## 3. Understand the Problem

Read the address from left to right. A digit is copied to the answer unchanged. A period is not copied; instead we write the three characters "[", "." and "]". When the scan ends, the answer holds the defanged address. Since an IPv4 address has exactly three periods, the answer is always exactly six characters longer than the input.

> **Analogy: Wrapping Fragile Items**
> 
> Imagine packing a row of objects where only the glass ones need bubble wrap. You move along the row, put every normal item straight into the box, and wrap each glass item before it goes in. The periods are the glass items and the brackets are the bubble wrap.

---

## 4. Understand with Examples

### Example: address = "1.1.1.1"

The output is "1[.]1[.]1[.]1". Three periods become three "[.]" groups.

### Example: address = "255.100.50.0"

The output is "255[.]100[.]50[.]0". Multi digit numbers are copied unchanged.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Digits never change, so they can be copied straight to the output.  
>   
> Observation 2: Each period turns into exactly three characters.  
>   
> Observation 3: Strings are immutable in Java and Python, so adding one character at a time to a plain string creates a new copy every time.

So the real question is not the replacement rule, which is easy, but how to build the output efficiently.

---

## 6. Brute Force Solution

Start with an empty string and add one piece at a time using plain string concatenation. For a period we add "[.]" and for any other character we add the character itself.

**python**

```python
def defang_ip_addr(address):
    result = ""
    for ch in address:
        if ch == ".":
            result = result + "[.]"
        else:
            result = result + ch
    return result
```

**java**

```java
class Solution {
    public String defangIPaddr(String address) {
        String result = "";
        for (char ch : address.toCharArray()) {
            if (ch == '.') result = result + "[.]";
            else result = result + ch;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    string defangIPaddr(string address) {
        string result = "";
        for (char ch : address) {
            if (ch == '.') result = result + "[.]";
            else result = result + ch;
        }
        return result;
    }
};
```

### Why the code is written this way

- The loop visits every character exactly once.
- The if statement is the whole replacement rule.
- Writing result = result + piece builds a brand new string each time, copying everything written so far.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, because each concatenation copies the whole result built so far.  
> **Space:** O(n) for the result, plus temporary copies.

**Limitation:** repeated concatenation copies the growing result again and again. For a 15 character IP address this does not matter, but the same habit on long strings becomes quadratic.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> We keep the same single pass but write into a growable buffer: a list of pieces in Python joined at the end, a StringBuilder in Java, or a string with reserved capacity and push_back or append in C++. Appending to a buffer is amortised O(1), so the total work becomes linear. Built in replace functions do the same thing internally.

The rule stays the same; only the way we assemble the output changes, from repeated copying to appending into one buffer.

---

## 9. Optimized Solution

### Dry run for address = "1.1.1.1"

| Character | Action | Buffer after step |
|---|---|---|
| 1 | copy | 1 |
| . | write [.] | 1[.] |
| 1 | copy | 1[.]1 |
| . | write [.] | 1[.]1[.] |
| 1 | copy | 1[.]1[.]1 |
| . | write [.] | 1[.]1[.]1[.] |
| 1 | copy | 1[.]1[.]1[.]1 |

**python**

```python
def defang_ip_addr(address):
    parts = []
    for ch in address:
        parts.append("[.]" if ch == "." else ch)
    return "".join(parts)
```

**java**

```java
class Solution {
    public String defangIPaddr(String address) {
        StringBuilder sb = new StringBuilder(address.length() + 6);
        for (char ch : address.toCharArray()) {
            if (ch == '.') sb.append("[.]");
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
    string defangIPaddr(string address) {
        string result;
        result.reserve(address.size() + 6);
        for (char ch : address) {
            if (ch == '.') result += "[.]";
            else result.push_back(ch);
        }
        return result;
    }
};
```

### Why This Works

Every character of the input is examined once and produces either itself or "[.]" in the output, so the output is exactly the defanged address. Appending to a buffer never copies earlier characters again, so each character costs constant time.

> **Time and Space Complexity**
> 
> **Time:** O(n), where n is the length of the address.  
> **Space:** O(n) for the output buffer.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Repeated string concatenation | O(n^2) | O(n) | Mention it, then explain why it copies too much. |
| String builder in one pass | O(n) | O(n) | Recommended: simple and linear. |
| Built in replace | O(n) | O(n) | Fine in practice, but be ready to write the loop yourself. |

---

## 11. Key Takeaways

Defanging an IP address is a warm up for a skill used everywhere: building an output string piece by piece. Choose a buffer such as StringBuilder or a list of parts so that appending stays cheap.

### Common Mistakes

- Using result += ch on an immutable string inside a long loop and getting quadratic time.
- Trying to edit the input string in place even though the output is longer.
- Forgetting that the replacement is three characters, not one.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Address with single digit numbers, "0.0.0.0" | "0[.]0[.]0[.]0" |
| Address with three digit numbers | Digits are copied unchanged. |
| Always exactly three periods | The output is always 6 characters longer than the input. |

### Interview Tips

Mention that the output length is known in advance (input length plus 6) and that you can reserve that capacity. It shows you think about memory, even on an easy problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"do it without any built in replace"**, think: one loop over the characters with a StringBuilder, appending either the character or "[.]".

### Interview Follow-up Questions

- How would you undo the defanging and get the original address back?
- How would you validate that the input really is an IPv4 address?
- What changes if several different characters need different replacements?

### Pattern Connections

- Replace All Digits with Characters (character by character rewriting).
- Goal Parser Interpretation (expanding tokens into longer output).
- URLify a string (replacing spaces with %20).

> **Complexity Summary**
> 
> The plain concatenation approach can be quadratic; a single pass with a string builder is O(n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** single pass string rewriting.
- **Rule:** copy digits, write "[.]" for every period.
- **Tool:** a string builder or list of parts.
- **Time:** O(n); **Space:** O(n).

---

# Practice in the code editor

## Problem

Given a valid (IPv4) IP address, return a defanged version of that IP address.

A defanged IP address replaces every period "." with "[.]". Every other character stays exactly where it is.

An IPv4 address is made of four numbers between 0 and 255 separated by three periods, so the defanged address always contains exactly three "[.]" groups.

Input format: one line containing the IP address.

Output format: one line containing the defanged IP address.

## Examples

**Example 1**

```
Input:  address = "1.1.1.1"
Output: "1[.]1[.]1[.]1"
```

Each of the three periods is replaced by "[.]".
**Example 2**

```
Input:  address = "255.100.50.0"
Output: "255[.]100[.]50[.]0"
```

The numbers stay the same and only the periods change.

## Constraints

- `The given address is a valid IPv4 address.`

## Hints

<details><summary>Hint 1</summary>

Walk through the address one character at a time.

</details>

<details><summary>Hint 2</summary>

Copy every digit as it is, and write "[.]" whenever you see a period.

</details>

<details><summary>Hint 3</summary>

Use a string builder so you do not create a new string on every step.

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
1.1.1.1
```

Expected output:

```
1[.]1[.]1[.]1
```
**Test 2**

Input:

```
255.100.50.0
```

Expected output:

```
255[.]100[.]50[.]0
```

