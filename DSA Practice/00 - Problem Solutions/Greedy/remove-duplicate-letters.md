# Remove Duplicate Letters

Difficulty: **Advanced** · Level 2 · 9 min read · Tags: greedy, monotonic-stack, string · Category: Greedy

> Brute force to optimized: generating every valid subsequence versus a monotonic stack guided by last-occurrence indices.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-duplicate-letters  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-duplicate-letters

## 1. Problem Statement

**Problem Summary:** Given a string s, remove duplicate letters so that every letter appears exactly once, and the result is the LEXICOGRAPHICALLY SMALLEST possible among all such results, while preserving the relative order of the remaining letters from the original string.

![](../images/remove-duplicate-letters/1785426721794-140378137.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | s, a string of lowercase letters |
| Output | The lexicographically smallest string with each letter appearing exactly once, order preserved |
| Goal | Build the result with a monotonic stack, using last-occurrence indices to decide when popping is safe |
| Constraints | 1 <= s.length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Lexicographically smallest subsequence keeping every distinct character" | A monotonic stack, popping a larger character only if it reappears later in the string |
| Order must be preserved, each letter used exactly once | Track last occurrence of every letter to know when popping a character is still safe |

---

## 3. Understand the Problem

Building the result greedily from left to right, a "larger" letter already placed can be safely REMOVED (and re-added later) if it still occurs again further along in the string; if it does not occur again, it must be kept now, since this is the only chance to include it.

> **Analogy: Building the Smallest Possible Word Using Every Letter Exactly Once**
> 
> Picture assembling the smallest possible word from a longer string, using each distinct letter exactly once and preserving their relative order. If a letter placed so far is bigger than the current letter AND it appears again later, it is safe to remove it now (you can add it back when it appears again), always making the earliest possible position as small as possible.

![](../images/remove-duplicate-letters/1785426723509-259238299.png)

*A monotonic stack pops a larger, already-placed letter only if it still appears again later in the string*

---

## 4. Understand with Examples

### Example: s = "bcabc"

Result: "abc". Starting "b","c" get pushed; then "a" arrives, popping "c" (reappears later) and "b" (reappears later), giving "a"; then "b","c" are re-added, giving "abc".

---

## 5. How Should We Think?

Before generating every valid subsequence using each letter once, notice that a greedy, monotonic-stack-based construction, informed by each letter's LAST occurrence, directly builds the lexicographically smallest valid result in a single pass.

> 💡 **Building the Intuition**
> 
> Observation 1: Processing s left to right, if the current letter is already in the result (stack), it must be skipped, since each letter can appear only once in the final answer.  
>   
> Observation 2: If the top of the stack (the most recently placed letter) is LARGER than the current letter, AND that top letter still occurs again later in the string, it is safe to POP it now, since it can be re-added at its later occurrence, and removing it now makes the result smaller.  
>   
> Observation 3: If the top letter does NOT occur again later, it must be KEPT, since this is the only remaining chance to include it in the result.  
>   
> Observation 4: Precomputing the LAST occurrence index of every letter (in one initial pass) lets this "does it occur again later" check be answered in O(1) at each step.

This leads to precomputing last occurrence indices, then a monotonic stack: for each letter (skipping already-used ones), pop any larger, already-placed letter from the stack as long as it reappears later, then push the current letter.

---

## 6. Brute Force Solution

Generate every valid subsequence of s that uses each distinct letter exactly once, preserving relative order, and keep the lexicographically smallest one found.

### Step by step algorithm

- Identify the set of distinct letters in s.
- Generate every possible subsequence of s that includes each distinct letter exactly once, preserving their original relative order.
- Compare all such subsequences lexicographically, keeping the smallest.

**python**

```python
def remove_duplicate_letters_brute(s):
    distinct = sorted(set(s))
    n = len(distinct)
    best = [None]

    def helper(idx_in_s, chosen, remaining):
        if not remaining:
            candidate = ''.join(chosen)
            if best[0] is None or candidate < best[0]:
                best[0] = candidate
            return
        for i in range(idx_in_s, len(s)):                     # try every position for the next needed letter
            if s[i] in remaining:
                helper(i + 1, chosen + [s[i]], remaining - {s[i]})

    helper(0, [], set(distinct))
    return best[0]
```

**java**

```java
// Conceptually: generate every subsequence of s using each distinct letter
// exactly once (preserving order), comparing all candidates to find the
// lexicographically smallest. Correct, but explores an enormous number of
// candidate subsequences.
```

### Why the code is written this way

- Generating every valid subsequence directly explores every possibility, guaranteed correct.
- This costs exponential time in the worst case, far too slow for s up to 10^4 characters.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential in the worst case.  
> **Space:** O(n) recursion depth.

**Limitation:** a monotonic-stack greedy approach, using precomputed last-occurrence indices, builds the answer directly in a single pass, achieving O(n) instead of exponential search.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why generating every subsequence is unnecessary: a greedy, local decision at each character (pop a larger already-placed letter if it is safe to re-add later, otherwise keep it) directly builds the globally optimal result.  
>   
> Precomputing last occurrences: knowing the last index of every letter in O(n) upfront lets the "does this letter reappear later" check happen in O(1) at each step.  
>   
> The monotonic stack construction: process s left to right; skip letters already in the result; otherwise, pop any larger letter at the top of the stack as long as it still reappears later, then push the current letter.  
>   
> The core idea: a monotonic stack, guided by last-occurrence information, replaces exponential subsequence generation with a single O(n) pass.

Precompute last occurrence indices. Process s left to right with a stack and a "currently in result" set: skip already-used letters; pop larger, still-reappearing letters from the stack; push the current letter and mark it used.

---

## 9. Optimized Solution

### Dry run for s = "bcabc"

| Char | Stack before | Action | Stack after |
|---|---|---|---|
| b | [] | push | [b] |
| c | [b] | push (c>b but nothing to compare against for popping b since b<c) | [b,c] |
| a | [b,c] | pop c (reappears later), pop b (reappears later), push a | [a] |
| b | [a] | push (b not in stack) | [a,b] |
| c | [a,b] | push | [a,b,c] |

![](../images/remove-duplicate-letters/1785426726312-68833766.png)

*A monotonic stack, guided by last-occurrence indices, builds the smallest valid result in one pass*

**python**

```python
def remove_duplicate_letters(s):
    last = {c: i for i, c in enumerate(s)}                    # precompute last occurrence
    stack = []
    in_stack = set()
    for i, c in enumerate(s):
        if c in in_stack:
            continue                                            # already used, skip
        while stack and stack[-1] > c and last[stack[-1]] > i:    # safe to pop, reappears later
            in_stack.remove(stack.pop())
        stack.append(c)
        in_stack.add(c)
    return ''.join(stack)
```

**java**

```java
import java.util.*;

public class Main {
    static String removeDuplicateLetters(String s) {
        int[] last = new int[26];
        for (int i = 0; i < s.length(); i++) last[s.charAt(i) - 'a'] = i;   // precompute last occurrence
        Deque<Character> stack = new ArrayDeque<>();
        boolean[] inStack = new boolean[26];
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (inStack[c - 'a']) continue;                                 // already used, skip
            while (!stack.isEmpty() && stack.peek() > c && last[stack.peek() - 'a'] > i) {
                inStack[stack.pop() - 'a'] = false;                             // safe to pop, reappears later
            }
            stack.push(c);
            inStack[c - 'a'] = true;
        }
        StringBuilder sb = new StringBuilder();
        for (char c : stack) sb.append(c);
        return sb.reverse().toString();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string removeDuplicateLetters(string s) {
    vector<int> last(26, 0);
    for (int i = 0; i < (int)s.size(); i++) last[s[i] - 'a'] = i;              // precompute last occurrence
    string stack;
    vector<bool> inStack(26, false);
    for (int i = 0; i < (int)s.size(); i++) {
        char c = s[i];
        if (inStack[c - 'a']) continue;                                          // already used, skip
        while (!stack.empty() && stack.back() > c && last[stack.back() - 'a'] > i) {
            inStack[stack.back() - 'a'] = false;                                     // safe to pop, reappears later
            stack.pop_back();
        }
        stack.push_back(c);
        inStack[c - 'a'] = true;
    }
    return stack;
}
```

### Why This Works

The monotonic stack maintains the smallest valid prefix possible at every step: a larger, already-placed letter is popped only when doing so is SAFE (it reappears later, so it can still be included in the final answer), which strictly improves the result by allowing a smaller letter to take an earlier position. If the larger letter does not reappear, popping it would lose it entirely, so it is correctly kept. This greedy, informed-by-last-occurrence process provably constructs the lexicographically smallest valid result.

> **Time and Space Complexity**
> 
> **Time:** O(n), since each character is pushed and popped from the stack at most once.  
> **Space:** O(1) extra (bounded by the alphabet size, 26 for lowercase letters).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate every valid subsequence | exponential | O(n) recursion depth | Correct, but infeasible for s up to 10^4 characters. |
| Monotonic stack with last-occurrence info | O(n) | O(1) extra (bounded by alphabet size) | The expected, efficient solution. |

---

## 11. Key Takeaways

Remove Duplicate Letters is a strong example of a monotonic stack guided by "future occurrence" information, popping greedily only when doing so is provably safe (the popped element can still be re-added later).

### Common Mistakes

- Forgetting to check whether a letter is already in the result before deciding to push it, potentially adding duplicates.
- Popping a larger letter even when it does NOT reappear later, permanently losing it from the result.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All letters already in alphabetical order with no repeats | The result is simply the original string unchanged. |
| A single repeated letter throughout | The result is just that one letter. |

### Interview Tips

Explicitly stating "pop a larger letter only if it reappears later" as the core safety condition, and justifying it clearly, demonstrates rigorous understanding of why this greedy monotonic stack is correct.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"lexicographically smallest result using each element exactly once, order preserved"**, think: a monotonic stack, popping only when the popped element reappears later.

### Interview Follow-up Questions

- How would you adapt this to find the LEXICOGRAPHICALLY LARGEST such result instead?
- How would you extend this to Smallest Subsequence of Distinct Characters, a nearly identical problem?

### Pattern Connections

- Smallest Subsequence of Distinct Characters, essentially the identical problem under a different name.
- Any "monotonic stack with a future-occurrence safety check" problem, a broadly reusable greedy stack technique.

> **Complexity Summary**
> 
> Generating every valid subsequence costs exponential time; the monotonic stack with last-occurrence information costs O(n) time and O(1) extra space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** a monotonic stack, popping a larger already-placed element only when it is safe (it reappears later).
- **Core Idea:** precompute last occurrence indices; process left to right, popping larger reappearing letters, skipping already-used ones, and pushing the current letter.
- **Time:** exponential for generating every subsequence, O(n) for the optimized monotonic stack.
- **Space:** O(n) recursion depth versus O(1) extra (bounded by alphabet size).
- **Most Important Observation:** popping a larger letter is only safe if it reappears later; otherwise it must be kept now.
- **Interview Difficulty:** a well-known, moderately hard monotonic stack problem.
- **One line memory trick:** pop a larger, already-placed letter only if it reappears later.

---

# Practice in the code editor

## Problem

Given a string s, remove duplicate letters so that every letter appears once and only once. You must make sure your result is the smallest in lexicographical order among all possible results.

The result must keep exactly one occurrence of each distinct letter of s and delete the others, while the kept letters stay in their original relative order. In other words, the result is a subsequence of s that contains every distinct letter of s exactly once, and among all such subsequences you return the lexicographically smallest one. A string a is lexicographically smaller than a string b of the same length if, at the first position where they differ, a has the letter that comes earlier in the alphabet.

A greedy approach with a stack works: keep each letter only once, and pop a larger letter from the top of the stack when it appears again later in s, so that it can be placed after the current smaller letter.

Note: This question is the same as LeetCode 1081: Smallest Subsequence of Distinct Characters.

Input format: a single line containing the string s.

Output format: print the resulting string.

## Examples

**Example 1**

```
Input:  s = "bcabc"
Output: "abc"
```

The distinct letters are a, b and c. Keeping the "a" at index 2 and the "b" and "c" after it gives "abc", the smallest possible result.
**Example 2**

```
Input:  s = "cbacdcbc"
Output: "acdb"
```

The only "a" is at index 2, so the result starts with it. After it we need b, c and d from "cdcbc". Taking the "b" at index 6 next would lose "d" (index 4), so we take "c" at index 3, then "d" at index 4, then "b" at index 6, giving "acdb".

## Constraints

- `1 <= s.length <= 10^4`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Precompute the last occurrence index of every letter.

</details>

<details><summary>Hint 2</summary>

Use a monotonic stack, skipping letters already used.

</details>

<details><summary>Hint 3</summary>

Pop a larger, already-placed letter only if it still reappears later in s.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    getline(cin, s);

    // Write your solution here.
    // Print the result.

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
        // Print the result.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the result.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split('\n');
const s = (data[0] || '').trim();

// Write your solution here.
// Print the result.

```

## Sample test cases

**Test 1**

Input:

```
bcabc
```

Expected output:

```
abc
```

