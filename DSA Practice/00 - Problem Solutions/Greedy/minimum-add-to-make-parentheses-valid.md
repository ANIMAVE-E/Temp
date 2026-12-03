# Minimum Add to Make Parentheses Valid

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: strings, stack, greedy · Category: Greedy

> Brute force to optimized: repeatedly deleting matched pairs versus one pass with a balance counter.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-add-to-make-parentheses-valid  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-add-to-make-parentheses-valid

## 1. Problem Statement

**Problem Summary:** Given a string of '(' and ')', return the smallest number of parentheses you must insert, anywhere in the string, to make it a valid parentheses string.

| Aspect | Detail |
|---|---|
| Input | A string s of '(' and ')' characters |
| Output | The minimum number of insertions |
| Key Insight | Each unmatched parenthesis needs exactly one insertion, and matched ones need none |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Valid parentheses" | Stack or a balance counter |
| "Minimum number of insertions" | Count the characters that cannot be matched |
| Only one bracket type | A single integer can replace the stack |

---

## 3. Understand the Problem

Match parentheses the usual way: each ')' pairs with the nearest unmatched '(' before it. Some characters stay unmatched: a ')' that has no free '(' before it, and a '(' that never meets a ')'. Every unmatched character needs one inserted partner, and one insertion can only give a partner to one character. So the answer is simply the number of unmatched characters.

> **Analogy: Coats in a Cloakroom**
> 
> Opening brackets are coats handed in and closing brackets are tickets handed back. A ticket that arrives when no coat is stored is a problem, so you must invent a coat for it. Coats still hanging at closing time need a ticket each. The total number of inventions is the answer.

---

## 4. Understand with Examples

### Example: s = "())"

The first ')' matches the '('. The second ')' finds nothing open, so one insertion is needed. Nothing is left open, so the answer is 1.

### Example: s = "()))(("

Two ')' have no partner and two '(' are left open at the end. The answer is 2 + 2 = 4.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Removing an adjacent "()" pair never changes the answer.  
>   
> Observation 2: After all such pairs are removed, the string looks like ")))(((" and every character needs its own insertion.  
>   
> Observation 3: With a single bracket type, the stack only needs to remember how many '(' are open, so a counter is enough.

This means we only need two numbers during the scan: how many '(' are open, and how many ')' arrived with nothing to match.

---

## 6. Brute Force Solution

Keep deleting every "()" substring until none is left. The pairs that disappear are already balanced. What remains has no "()" inside it, so it is some ')' characters followed by some '(' characters, and each of them needs one insertion. Return the length of the leftover string.

**python**

```python
def min_add_to_make_valid(s):
    while "()" in s:
        s = s.replace("()", "")
    return len(s)
```

**java**

```java
class Solution {
    public int minAddToMakeValid(String s) {
        while (s.contains("()")) s = s.replace("()", "");
        return s.length();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minAddToMakeValid(string s) {
        size_t pos = s.find("()");
        while (pos != string::npos) {
            s.erase(pos, 2);
            pos = s.find("()");
        }
        return s.size();
    }
};
```

### Why the code is written this way

- An adjacent "()" is a valid piece, so removing it does not change what the rest of the string needs.
- When no "()" is left, no ')' can come after a '(', so the leftover is ")...)(...(".
- Each leftover character needs its own partner, so the leftover length is the answer.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2), since each round scans the string and a deeply nested string like "((((...))))" loses only one pair per round.  
> **Space:** O(n) for the rebuilt strings.

**Limitation:** nested strings force about n / 2 rounds of scanning and rebuilding, even though a single left to right scan can see all the matches.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The pair deletions are the classic stack matching in disguise: a ')' cancels the nearest '(' still open. Do that in one pass. Push on '(' and pop on ')'. If a ')' arrives when the stack is empty, it is unmatched, so count one insertion. At the end, every '(' left on the stack is unmatched too. Since all stack entries are the same character, the stack can be replaced by a counter of open brackets.

One scan with two counters: open brackets waiting for a partner and closing brackets that needed an inserted '('.

---

## 9. Optimized Solution

### Dry run for s = "()))(("

| Character | Action | open | added |
|---|---|---|---|
| ( | open one | 1 | 0 |
| ) | match an open '(' | 0 | 0 |
| ) | nothing open, insert '(' | 0 | 1 |
| ) | nothing open, insert '(' | 0 | 2 |
| ( | open one | 1 | 2 |
| ( | open one | 2 | 2 |
| end | answer = added + open | 2 | 4 |

**python**

```python
def min_add_to_make_valid(s):
    open_count = 0
    added = 0
    for ch in s:
        if ch == "(":
            open_count += 1
        elif open_count > 0:
            open_count -= 1
        else:
            added += 1
    return added + open_count
```

**java**

```java
class Solution {
    public int minAddToMakeValid(String s) {
        int open = 0, added = 0;
        for (char ch : s.toCharArray()) {
            if (ch == '(') open++;
            else if (open > 0) open--;
            else added++;
        }
        return added + open;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minAddToMakeValid(string s) {
        int open = 0, added = 0;
        for (char ch : s) {
            if (ch == '(') open++;
            else if (open > 0) open--;
            else added++;
        }
        return added + open;
    }
};
```

### Why This Works

Greedily matching each ')' with an open '(' never hurts, because any open '(' is as good as any other for a later ')'. A ')' that finds nothing open can only become valid if a '(' is inserted before it, so added counts insertions that are forced. The '(' still open at the end each need a ')' after them. Every insertion fixes exactly one unmatched character and every unmatched character needs one, so added + open is both achievable and the minimum.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass over the string.  
> **Space:** O(1), two integer counters.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Delete "()" pairs until none remain | O(n^2) | O(n) | Easy to explain, slow on nested input. |
| Stack of open brackets | O(n) | O(n) | Correct, but the stack only stores '('. |
| Balance counter | O(n) | O(1) | Recommended. |

---

## 11. Key Takeaways

With a single bracket type, a stack of identical symbols is just a number. Count what cannot be matched on the left (stray ')') and what is left open at the end (stray '('), and their sum is the minimum fix.

### Common Mistakes

- Returning the absolute value of (count of '(' minus count of ')'), which gives 0 for ")(" instead of 2.
- Letting the balance go negative and continuing, so a later '(' wrongly cancels an earlier ')'.
- Forgetting to add the '(' still open at the end.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Already valid, "(()())" | 0. |
| Reversed pair, ")(" | 2. |
| Only one kind, "(((" | 3. |

### Interview Tips

Test your idea on ")(" out loud. It has equal numbers of both brackets but needs 2 insertions, which shows why the order of characters matters and why a plain count difference is wrong.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now remove characters instead of inserting"**, think: Minimum Remove to Make Valid Parentheses, where the same scan marks the unmatched indices to delete.

### Interview Follow-up Questions

- How would you return one valid string with the fewest insertions, not just the count?
- What if a ')' must be written as "))" to close one '(' (Minimum Insertions to Balance a Parentheses String)?
- How would you handle three bracket types?

### Pattern Connections

- Valid Parentheses (stack matching).
- Minimum Remove to Make Valid Parentheses (same scan, different fix).
- Minimum Insertions to Balance a Parentheses String (weighted closing brackets).

> **Complexity Summary**
> 
> Deleting matched pairs repeatedly is O(n^2); a single scan with a balance counter is O(n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** parentheses balance counting.
- **Stray ')':** added++ when nothing is open.
- **Stray '(':** whatever is open at the end.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

A parentheses string is valid if and only if:
- It is the empty string,
- It can be written as AB (A concatenated with B), where A and B are valid strings, or
- It can be written as (A), where A is a valid string.

You are given a parentheses string s. In one move, you can insert a parenthesis at any position of the string.
- For example, if s = "()))", you can insert an opening parenthesis to be "(()))" or a closing parenthesis to be "())))".

Return the minimum number of moves required to make s valid.

Input format: one line containing the string s.

Output format: a single integer, the minimum number of insertions.

## Examples

**Example 1**

```
Input:  s = "())"
Output: 1
```

The last ')' has no partner. Inserting one '(' gives a valid string such as "(())".
**Example 2**

```
Input:  s = "((("
Output: 3
```

Each of the three '(' needs its own ')', so three insertions are required.

## Constraints

- `1 <= s.length <= 1000`
- `s[i] is either '(' or ')'.`

## Hints

<details><summary>Hint 1</summary>

Scan from left to right and count how many '(' are still waiting for a partner.

</details>

<details><summary>Hint 2</summary>

A ')' that arrives when nothing is waiting can only be fixed by inserting a '(' for it.

</details>

<details><summary>Hint 3</summary>

The answer is the number of such ')' plus the number of '(' still waiting at the end.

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
())
```

Expected output:

```
1
```
**Test 2**

Input:

```
(((
```

Expected output:

```
3
```

