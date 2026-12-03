# Decode String

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: strings, stacks · Category: Strings

> Brute force to optimized: recursive bracket matching versus an iterative stack based decoder.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/decode-string  
Code editor: https://algorithmxlr8.io/solve-dsa/decode-string

## 1. Problem Statement

**Problem Summary:** Given an encoded string s in the format k[encoded_string], where the encoded_string inside the brackets is repeated exactly k times, decode it back into its fully expanded form. Encodings can be nested inside each other.

![](../images/decode-string/1784801357627-984250899.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Decode a string containing k[encoded_string] patterns, possibly nested, into its fully expanded form. |
| Input | s, a string containing lowercase letters, digits, and matched square brackets. |
| Output | A single string, the fully expanded decoding of s. |
| Constraints | 1 <= s.length <= 30, s is guaranteed to be a valid encoding with correctly matched brackets. |
| Requirements | Nested encodings must be fully expanded from the innermost bracket outward before an outer repeat count is applied. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A stack holding, at each nesting level, the pending repeat count and the string built before that level began. |
| Difficulty | Intermediate |
| Tags | Strings, Stacks |
| Interview Focus | Recognizing that a stack can save exactly the state needed to resume the outer level, removing the need to explicitly search for matching brackets at all. |

---

## 3. Understand the Problem

Given an encoded string **s** in the format k[encoded_string], where the encoded_string inside the brackets is repeated exactly k times, decode it back into its fully expanded form. Encodings can be nested inside each other.

> **Analogy: Unpacking Nested Instructions on a Recipe Card**
> 
> Like following a recipe card that says "repeat this whole sub-step 3 times," where that sub-step might itself contain another "repeat 2 times" instruction nested inside it, needing to be fully unpacked from the innermost instruction outward.

![](../images/decode-string/1784708532053-896143214.png)

*A number just before brackets means repeat everything inside those brackets that many times*

---

## 4. Understand with Examples

### Example: s = "3[a]2[bc]"

| Step | Result | Why |
|---|---|---|
| 3[a] expands to "aaa" | 2[bc] expands to "bcbc" | each bracketed group repeats its own contents independently |
| Concatenated together | "aaabcbc" | the two independently expanded groups sit side by side in the output |

### Example: s = "3[a2[c]]"

| Step | Result | Why |
|---|---|---|
| Inner 2[c] expands first, to "cc" | giving "3[acc]" | a nested bracket must be fully resolved before the group containing it can be repeated |
| Then 3[acc] expands to "accaccacc" | the nested repetition is fully unpacked | the whole inner result "acc" is what gets repeated 3 times, not just "a" or just "c" |

### Edge case: s = "2[abc]3[cd]ef"

Multiple independent encoded groups, plus plain characters, can appear one after another: 2[abc] becomes "abcabc", 3[cd] becomes "cdcdcd", and "ef" stays as is, giving **"abcabccdcdcdef"**.

---

## 5. How Should We Think?

It helps to ask exactly what information is needed to resume the outer level once a nested bracket has finished expanding.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force recursively searches forward for the exact matching closing bracket every single time an opening bracket is found, including separately for every nested one, rescanning overlapping regions of the string repeatedly.  
>   
> Observation 2: Max Chunks to Make Sorted II already showed that a stack can replace explicit index tracking by saving just enough state to resume correctly later, rather than computing exact boundaries up front.  
>   
> Observation 3: Here, the state worth saving at every opening bracket is exactly two things, the pending repeat count and whatever had already been built at the outer level before this nested section began, pushing that pair and starting fresh removes any need to locate a matching bracket index at all.  
>   
> Observation 4: A closing bracket then simply pops that saved pair and combines it with whatever was freshly built inside, confirmed by tracing s equal to "3[a2[c]]" through the stack, which correctly unwinds from the innermost "2[c]" outward to the final answer, "accaccacc", in a single left to right pass with no rescanning.

Recognizing that a stack only needs to save the pending count and the outer string built so far, not an exact matching bracket index, is what replaces repeated bracket-matching scans with a single linear pass.

---

## 6. Brute Force Solution

Whenever an opening bracket is found, search forward character by character to locate its exact matching closing bracket, recursively decode everything in between, and then repeat that decoded result the indicated number of times. Since this search for the matching bracket happens independently every time a bracket is encountered, including for every nested bracket, the same regions of the string end up being rescanned repeatedly.

### Step by step algorithm

- Scan the string looking for digits, which indicate an upcoming repeat count.
- Once an opening bracket is found, scan forward character by character, tracking nested bracket depth, until its exact matching closing bracket is located.
- Recursively decode everything between the brackets, then repeat that result the given number of times.
- Continue scanning from just after the matching closing bracket.

**python**

```python
def decode_string(s):
    def find_matching_bracket(start):
        depth = 0
        for i in range(start, len(s)):                          # rescans forward to find the matching bracket
            if s[i] == '[':
                depth += 1
            elif s[i] == ']':
                depth -= 1
                if depth == 0:
                    return i
        return -1

    def decode(i, end):
        result = ""
        while i < end:
            if s[i].isdigit():
                num_start = i
                while s[i].isdigit():
                    i += 1
                count = int(s[num_start:i])
                close = find_matching_bracket(i)                     # search for the matching bracket every time
                inner = decode(i + 1, close)
                result += inner * count
                i = close + 1
            else:
                result += s[i]
                i += 1
        return result

    return decode(0, len(s))


if __name__ == "__main__":
    s = "3[a2[c]]"
    print(decode_string(s))
```

**java**

```java
public class Main {
    String decodeString(String s) {
        return decode(s, new int[]{0});
    }

    String decode(String s, int[] pos) {
        StringBuilder result = new StringBuilder();
        while (pos[0] < s.length() && s.charAt(pos[0]) != ']') {
            if (Character.isDigit(s.charAt(pos[0]))) {
                int count = 0;
                while (Character.isDigit(s.charAt(pos[0]))) {
                    count = count * 10 + (s.charAt(pos[0]) - '0');
                    pos[0]++;
                }
                pos[0]++;                                                 // skip the opening bracket
                String inner = decode(s, pos);                              // recursively decode the inner content
                pos[0]++;                                                    // skip the matching closing bracket
                for (int i = 0; i < count; i++) result.append(inner);
            } else {
                result.append(s.charAt(pos[0]));
                pos[0]++;
            }
        }
        return result.toString();
    }

    public static void main(String[] args) {
        String s = "3[a2[c]]";
        Main solution = new Main();
        System.out.println(solution.decodeString(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string decodeHelper(const string& s, int& pos) {
    string result;
    while (pos < (int)s.size() && s[pos] != ']') {
        if (isdigit(s[pos])) {
            int count = 0;
            while (isdigit(s[pos])) {
                count = count * 10 + (s[pos] - '0');
                pos++;
            }
            pos++;                                                       // skip the opening bracket
            string inner = decodeHelper(s, pos);                            // recursively decode the inner content
            pos++;                                                          // skip the matching closing bracket
            for (int i = 0; i < count; i++) result += inner;
        } else {
            result += s[pos];
            pos++;
        }
    }
    return result;
}

string decodeString(string s) {
    int pos = 0;
    return decodeHelper(s, pos);
}

int main() {
    string s = "3[a2[c]]";
    cout << decodeString(s) << endl;
    return 0;
}
```

### Why the code is written this way

- Tracking bracket depth while scanning forward is what correctly identifies the true matching closing bracket, even when other brackets are nested in between.
- The recursive call decodes only the substring strictly between the matched brackets, so nested encodings are resolved from the inside out automatically.
- Scanning resumes immediately after the matched closing bracket, so plain characters and further encoded groups following it are still processed correctly.

---

## 7. Analyze the Brute Force

Every bracket pair is correctly matched (even when nested), and every repeat count is applied to the fully decoded inner content, so the final expansion is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n times d) in the worst case, where d is the nesting depth, since matching brackets and recursing can rescan overlapping regions.  
> **Space:** O(n times d), for the recursion stack and the intermediate decoded strings at each level.

**Limitation:** the recursive bracket matching approach works, but an iterative version using an explicit stack avoids the recursive call overhead and keeps the logic entirely in one single left to right pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: locating each matching closing bracket requires its own forward scan, and this repeats independently for every nested bracket, rescanning parts of the string more than once.  
>   
> What saving state on a stack fixes directly: instead of computing where a bracket pair ends up front, saving the pending count and outer string at the moment of the opening bracket lets processing continue straight through, resolving each level exactly when its closing bracket is reached.  
>   
> What a closing bracket then needs to do: pop the saved count and outer string, repeat the just finished inner string that many times, and reattach it to the outer string, exactly reversing what was saved.  
>   
> The core idea: one single left to right pass, pushing state at every opening bracket and popping and combining at every closing bracket, with no bracket matching search ever needed.

Use a stack to hold, at each nesting level, the repeat count and the string built so far at that level. Walk through the string exactly once, left to right. On an opening bracket, push the current count and the string built so far onto the stack and start fresh. On a closing bracket, pop the count and previous string, repeat the just finished inner string that many times, and append it onto the popped previous string.

---

## 9. Optimized Solution

A single left to right pass using a stack of (count, previous string) pairs.

### Dry run for s = "3[a2[c]]"

| Character | Action | Stack / current string state |
|---|---|---|
| 3 | start building a count | count so far: 3 |
| [ | push (3, "") onto the stack, reset current string | stack: [(3, "")], current: "" |
| a | append to current string | current: "a" |
| 2 | start building a new count | count so far: 2 |
| [ | push (2, "a") onto the stack, reset current string | stack: [(3, ""), (2, "a")], current: "" |
| c | append to current string | current: "c" |
| ] | pop (2, "a"), repeat "c" twice, append to "a" | stack: [(3, "")], current: "acc" |
| ] | pop (3, ""), repeat "acc" three times, append to "" | stack: [], current: "accaccacc" |

![](../images/decode-string/1784708533570-727555399.png)

*Optimized: a stack of pending counts and partial strings, combined on every closing bracket*

**python**

```python
def decode_string(s):
    stack = []                                              # each entry is (count, string built before this level)
    current = ""
    count = 0
    for ch in s:
        if ch.isdigit():
            count = count * 10 + int(ch)
        elif ch == '[':
            stack.append((count, current))                      # save this level's state before going deeper
            current = ""
            count = 0
        elif ch == ']':
            previous_count, previous_string = stack.pop()
            current = previous_string + current * previous_count   # repeat and reattach to the outer level
        else:
            current += ch
    return current


if __name__ == "__main__":
    s = "3[a2[c]]"
    print(decode_string(s))
```

**java**

```java
import java.util.*;

public class Main {
    String decodeString(String s) {
        Deque<Integer> countStack = new ArrayDeque<>();
        Deque<String> stringStack = new ArrayDeque<>();             // each entry is the string built before this level
        StringBuilder current = new StringBuilder();
        int count = 0;
        for (char ch : s.toCharArray()) {
            if (Character.isDigit(ch)) {
                count = count * 10 + (ch - '0');
            } else if (ch == '[') {
                countStack.push(count);
                stringStack.push(current.toString());                    // save this level's state before going deeper
                current = new StringBuilder();
                count = 0;
            } else if (ch == ']') {
                int previousCount = countStack.pop();
                StringBuilder previousString = new StringBuilder(stringStack.pop());
                for (int i = 0; i < previousCount; i++) previousString.append(current);
                current = previousString;                                    // repeat and reattach to the outer level
            } else {
                current.append(ch);
            }
        }
        return current.toString();
    }

    public static void main(String[] args) {
        String s = "3[a2[c]]";
        Main solution = new Main();
        System.out.println(solution.decodeString(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string decodeString(string s) {
    stack<int> countStack;
    stack<string> stringStack;                                    // each entry is the string built before this level
    string current = "";
    int count = 0;
    for (char ch : s) {
        if (isdigit(ch)) {
            count = count * 10 + (ch - '0');
        } else if (ch == '[') {
            countStack.push(count);
            stringStack.push(current);                                 // save this level's state before going deeper
            current = "";
            count = 0;
        } else if (ch == ']') {
            int previousCount = countStack.top(); countStack.pop();
            string previousString = stringStack.top(); stringStack.pop();
            string repeated;
            for (int i = 0; i < previousCount; i++) repeated += current;
            current = previousString + repeated;                           // repeat and reattach to the outer level
        } else {
            current += ch;
        }
    }
    return current;
}

int main() {
    string s = "3[a2[c]]";
    cout << decodeString(s) << endl;
    return 0;
}
```

### Why This Works

This works because every opening bracket saves exactly the information needed to resume its outer level later, and every closing bracket restores that exact information, so nesting to any depth is handled correctly simply by the stack growing and shrinking, with no separate bookkeeping of bracket positions required.

| Case | What Happens | Result |
|---|---|---|
| An opening bracket is encountered | The current pending count and the string built so far are pushed, then both reset | The next nested level starts fresh, with its outer context safely preserved |
| A closing bracket is encountered | The saved count and outer string are popped and combined with the just finished inner string | The nested level's result is folded back into its outer context, exactly reversing the push |

> **Time and Space Complexity**
> 
> **Time:** O(n times the maximum repeat count), since each character's final expanded appearance is produced exactly once as the stack unwinds.  
> **Space:** O(n), for the stack and the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Bracket Handling | Interview Recommendation |
|---|---|---|---|---|
| Brute force (recursive bracket matching) | O(n times nesting depth) | O(n times nesting depth) | Explicit forward scan to find each matching bracket | Correct, but rescans overlapping regions for deep nesting. |
| Optimized (iterative stack) | O(n times maximum repeat count) | O(n) | Implicit, resolved naturally as the stack unwinds | The expected answer, a single clean left to right pass. |

---

## 11. Key Takeaways

This is a classic showcase for the stack based "save state, go deeper, restore and combine" pattern used for any nested bracket structure, whether decoding strings, evaluating nested arithmetic expressions, or parsing nested file paths.

### Common Mistakes

- Forgetting to reset both the running count and the current string buffer immediately after pushing them onto the stack at an opening bracket.
- Reading a multi digit repeat count as only its first digit, instead of accumulating every digit before the bracket.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Deeply nested brackets | The stack naturally handles regardless of nesting depth. |
| Plain characters appearing outside of any brackets | Simply appended directly to the current string being built. |

### Interview Tips

Draw the stack state at each bracket transition on a whiteboard for a nested example, since visualizing exactly what gets pushed and combined at each step is what makes this pattern click.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid searching for matching brackets"**, think: a stack that saves the pending count and outer string at every opening bracket instead.  
> If the interviewer says **"what about deeply nested input"**, think: the stack grows and shrinks naturally with nesting depth, with no special handling needed.  
> If the interviewer says **"how would you evaluate nested arithmetic expressions"**, think: the same save-state-go-deeper-restore-and-combine stack pattern applies directly.

### Interview Follow-up Questions

- Why does pushing the pending count and outer string, rather than a bracket index, remove the need for explicit bracket matching?
- How would you adapt this approach to evaluate a nested arithmetic expression with parentheses instead of decoding a string?
- How would you validate that the input string has correctly matched brackets before attempting to decode it?
- How would this approach change if the repeat count could be very large, making the fully expanded output impractically long to build directly?
- How would you count the total length of the fully decoded string without actually constructing it?

### Pattern Connections

- Max Chunks to Make Sorted II, whose stack based "merge on violation" is a related instance of saving just enough state instead of tracking explicit boundaries.
- Any nested bracket or delimiter problem, such as evaluating expressions or validating balanced parentheses, where the same save-then-restore stack pattern is the standard technique.
- Basic Calculator, which uses a very similar stack based approach to save outer context before descending into a nested parenthesized sub-expression.

> **Complexity Summary**
> 
> Brute force (recursive bracket matching): O(n times nesting depth) time, O(n times nesting depth) space. Optimized (iterative stack): O(n times maximum repeat count) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** a stack holding, at each nesting level, the pending repeat count and the string built before that level began.
- **Core Idea:** saving exactly the count and outer string at every opening bracket, then popping and combining at every closing bracket, resolves any nesting depth in a single left to right pass with no explicit bracket matching.
- **Time:** O(n times nesting depth) for the brute force, O(n times maximum repeat count) for the optimized approach.
- **Space:** O(n times nesting depth) for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** a stack can replace explicit index-based bracket matching entirely, by saving only the minimal state needed to resume the outer level later.
- **Interview Difficulty:** the stack pattern itself is standard once seen; correctly resetting the count and current string buffer at every push is the detail most likely to be forgotten.
- **One line memory trick:** push count and outer string on an open bracket, pop and combine on a close bracket.

---

# Practice in the code editor

## Problem

Given an encoded string, return its decoded string.

The encoding rule is: k[encoded_string], where the encoded_string inside the square brackets is being repeated exactly k times. Note that k is guaranteed to be a positive integer.

You may assume that the input string is always valid; there are no extra white spaces, square brackets are well formed, etc. Furthermore, you may assume that the original data does not contain any digits and that digits are only for those repeat numbers, k. For example, there will not be input like 3a or 2[4].

Encodings can be nested, for example 3[a2[c]] decodes to accaccacc because the inner 2[c] becomes cc first. A number k can have more than one digit (10[a] is ten letters a). Letters outside any brackets are copied as they are.

The test cases are generated so that the length of the output will never exceed 10^5.

Input format: a single line containing the encoded string s.

Output format: print the decoded string on a single line.

## Examples

**Example 1**

```
Input:  s = "3[a]2[bc]"
Output: "aaabcbc"
```

3[a] becomes aaa and 2[bc] becomes bcbc, so the result is aaabcbc.
**Example 2**

```
Input:  s = "3[a2[c]]"
Output: "accaccacc"
```

The inner 2[c] becomes cc, so a2[c] becomes acc, and that whole part is repeated 3 times.
**Example 3**

```
Input:  s = "2[abc]3[cd]ef"
Output: "abcabccdcdcdef"
```

abc is repeated twice, then cd three times, then the plain suffix ef is copied.

## Constraints

- `1 <= s.length <= 30`
- `s consists of lowercase English letters, digits, and square brackets '[]'.`
- `s is guaranteed to be a valid input.`
- `All the integers in s are in the range [1, 300].`

## Hints

<details><summary>Hint 1</summary>

Whenever you see an opening bracket, you're about to start decoding a fresh nested piece; whatever you've built so far (and the multiplier waiting for it) needs to be remembered for later.

</details>

<details><summary>Hint 2</summary>

A stack is a natural fit here: push the current number and the string built so far every time you hit '[', then pop and combine them every time you hit ']'.

</details>

<details><summary>Hint 3</summary>

When a ']' is encountered, pop the saved count and the saved outer string, then set the current string to the saved outer string plus the just-finished inner string repeated that many times.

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
    // Print the decoded string, where k[encodedString] means encodedString
    // repeated k times.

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
        // Print the decoded string, where k[encodedString] means encodedString
        // repeated k times.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the decoded string, where k[encodedString] means encodedString
    # repeated k times.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the decoded string, where k[encodedString] means encodedString
// repeated k times.

```

## Sample test cases

**Test 1**

Input:

```
3[a]2[bc]
```

Expected output:

```
aaabcbc
```
**Test 2**

Input:

```
3[a2[c]]
```

Expected output:

```
accaccacc
```
**Test 3**

Input:

```
2[abc]3[cd]ef
```

Expected output:

```
abcabccdcdcdef
```

