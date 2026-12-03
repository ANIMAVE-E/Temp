# Baseball Game

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: stacks · Category: Stacks

> A direct stack simulation: each operation ("C", "D", "+", or a direct score) maps one-to-one onto a basic stack operation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/baseball-game  
Code editor: https://algorithmxlr8.io/solve-dsa/baseball-game

## 1. Problem Statement

You are keeping the scores for a baseball game with strange rules. At the beginning of the game, you start with an empty record. Given a list of strings ops, where each string represents an operation: an integer x (record a new score of x), "+" (record a new score that is the sum of the previous two scores), "D" (record a new score that is double the previous score), or "C" (invalidate/remove the previous score). Return the sum of all the scores on the record after applying all operations.

![](../images/baseball-game/1785022711483-607060522.png)

*A stack directly represents the running valid score record, since each operation only ever needs to look at the MOST RECENT entries*

| Aspect | Detail |
|---|---|
| Input | An array of strings, each representing one operation |
| Output | The sum of all scores remaining on the record after all operations |
| Goal | Correctly simulate each operation, especially "C" (removal) and "+"/"D" (which depend on recent entries) |
| Constraints | 1 <= ops.length <= 1000; ops[i] is "C", "D", "+", or a string representing an integer in the range [-3*10^4, 3*10^4] |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Operations depend only on the MOST RECENT entries (the last one or two scores) | A stack, since it naturally provides direct access to whatever was most recently added |
| "C" must UNDO the previous entry entirely | A stack's pop operation directly models "remove the most recent entry" |

---

## 3. Understand the Problem

Each operation either adds a new score directly, computes a new score based on recent scores ("+"/"D"), or removes the most recently added score entirely ("C"); the final answer is simply the sum of everything remaining.

> **Analogy: A Referee's Running Scoresheet With an "Undo" Button**
> 
> Like a referee keeping a running scoresheet where most entries are simply written down directly, some entries are computed from the last one or two entries already written, and there is a special "undo" button that erases the most recently written entry completely, as if it never happened. A stack (a pile of paper where you can only see and remove the TOP sheet) is a natural fit for exactly this kind of running record.

![](../images/baseball-game/1785022713130-452850520.png)

*Each operation reads or removes only from the recent end of the stack: "C" pops, "D" doubles the top, "+" sums the top two*

---

## 4. Understand with Examples

### Example: ops = ["5","2","C","D","+"]

| Operation | Stack after | Why |
|---|---|---|
| "5" | [5] | Record a direct score |
| "2" | [5,2] | Record another direct score |
| "C" | [5] | Invalidate (remove) the previous score, 2 |
| "D" | [5,10] | Double the previous score (5 * 2 = 10) |
| "+" | [5,10,15] | Sum of the previous two scores (5 + 10 = 15) |
| Answer | 5 + 10 + 15 = 30 | Sum of everything remaining on the record |

### Example: ops = ["1"]

| Operation | Stack after | Why |
|---|---|---|
| "1" | [1] | A single direct score |
| Answer | 1 | Sum of the single remaining score |

---

## 5. How Should We Think?

Since every operation only ever depends on the MOST RECENTLY recorded score(s), a stack directly models the entire problem: each operation simply reads from or modifies the top of the stack.

> 💡 **Building the Intuition**
> 
> Observation 1: A direct number always just gets added as a new score.  
>   
> Observation 2: "D" needs only the SINGLE most recent score (doubled); "+" needs the two MOST RECENT scores (summed); both are directly available as the top one or two entries of a stack.  
>   
> Observation 3: "C" needs to completely remove the most recently added entry, exactly matching a stack's pop operation.  
>   
> Observation 4: Since operations only ever reference the recent END of the record (never anything further back), no other data structure is needed beyond a simple stack.  
>   
> Recognizing that every single operation maps DIRECTLY onto a basic stack operation (push, pop, peek) is the key simplifying insight here.

This is a direct simulation problem: process each operation in order, using a stack as the running record, since every operation only ever needs the most recent entry or entries.

---

## 6. Brute Force Solution

Use a plain dynamic array (list) to represent the running record, applying each operation exactly as specified using standard list operations.

### Step by step algorithm

- For each operation: if it is "C", remove the last score; if "D", append double the last score; if "+", append the sum of the last two scores; otherwise, parse and append the direct integer score.
- Sum all remaining scores after processing every operation.

**python**

```python
def cal_points(ops):
    scores = []                                                            # a plain list, mutated the same way a stack would be
    for op in ops:
        if op == 'C':
            scores.pop()                                                   # remove the invalid previous score entirely
        elif op == 'D':
            scores.append(scores[-1] * 2)                                  # double the previous score
        elif op == '+':
            scores.append(scores[-1] + scores[-2])                         # sum of the previous TWO scores
        else:
            scores.append(int(op))                                         # a direct new score
    return sum(scores)


if __name__ == "__main__":
    print(cal_points(["5", "2", "C", "D", "+"]))
```

**java**

```java
import java.util.*;

public class Main {
    int calPoints(String[] ops) {
        List<Integer> scores = new ArrayList<>();                                   // a plain list, mutated the same way a stack would be
        for (String op : ops) {
            if (op.equals("C")) {
                scores.remove(scores.size() - 1);                                       // remove the invalid previous score entirely
            } else if (op.equals("D")) {
                scores.add(scores.get(scores.size() - 1) * 2);                             // double the previous score
            } else if (op.equals("+")) {
                scores.add(scores.get(scores.size() - 1) + scores.get(scores.size() - 2));    // sum of the previous TWO scores
            } else {
                scores.add(Integer.parseInt(op));                                             // a direct new score
            }
        }
        int total = 0;
        for (int s : scores) total += s;
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] ops = {"5", "2", "C", "D", "+"};
        System.out.println(solution.calPoints(ops));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int calPoints(vector<string>& ops) {
    vector<int> scores;                                                                // a plain vector, mutated the same way a stack would be
    for (const string& op : ops) {
        if (op == "C") {
            scores.pop_back();                                                            // remove the invalid previous score entirely
        } else if (op == "D") {
            scores.push_back(scores.back() * 2);                                             // double the previous score
        } else if (op == "+") {
            scores.push_back(scores[scores.size() - 1] + scores[scores.size() - 2]);          // sum of the previous TWO scores
        } else {
            scores.push_back(stoi(op));                                                       // a direct new score
        }
    }
    int total = 0;
    for (int s : scores) total += s;
    return total;
}

int main() {
    vector<string> ops = {"5", "2", "C", "D", "+"};
    cout << calPoints(ops) << endl;
    return 0;
}
```

### Why the code is written this way

- A plain list already supports "remove the last element" and "read the last one or two elements" directly, making it functionally identical to a stack here.
- This IS essentially the optimal approach already, since a list used only from one end behaves exactly like a stack.

---

## 7. Analyze the Brute Force

Correctly simulates every operation exactly as specified, since a list accessed only from its end behaves identically to a stack.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass through the operations (each operation is O(1)).  
> **Space:** O(n), for the record itself.

This "brute force" is effectively already optimal in this specific problem, since the natural solution already uses stack-like access exclusively; no further optimization beyond using an actual stack data structure (identical in behavior here) is meaningful.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since every operation naturally maps onto a basic stack operation (push a computed or direct value, or pop to undo), formalizing the "record" as an explicit stack type (rather than a general list) makes the intent of the code clearer, though the underlying behavior and complexity are identical.

Use an explicit stack. For each operation: "C" pops; "D" pushes double the current top; "+" pushes the sum of the top two (without permanently removing them from the record); any other string is parsed as a direct integer and pushed. Sum the stack at the end.

---

## 9. Optimized Solution

Process each operation directly against a stack, since every operation only ever needs the most recent one or two entries.

### Dry run for ops = ["5","-2","4","C","D","9","+","+"]

| Operation | Stack after |
|---|---|
| "5" | [5] |
| "-2" | [5,-2] |
| "4" | [5,-2,4] |
| "C" | [5,-2] |
| "D" | [5,-2,-4] |
| "9" | [5,-2,-4,9] |
| "+" | [5,-2,-4,9,5] |
| "+" | [5,-2,-4,9,5,14] |

> **Final answer**
> 
> Summing [5,-2,-4,9,5,14] gives 27, matching the expected result.

**python**

```python
def cal_points(ops):
    stack = []                                                              # the stack IS the running valid record
    for op in ops:
        if op == 'C':
            stack.pop()
        elif op == 'D':
            stack.append(stack[-1] * 2)
        elif op == '+':
            stack.append(stack[-1] + stack[-2])
        else:
            stack.append(int(op))
    return sum(stack)                                                       # the final sum of everything still on the stack


if __name__ == "__main__":
    print(cal_points(["5", "-2", "4", "C", "D", "9", "+", "+"]))
```

**java**

```java
import java.util.*;

public class Main {
    int calPoints(String[] ops) {
        Deque<Integer> stack = new ArrayDeque<>();                                       // the stack IS the running valid record
        for (String op : ops) {
            if (op.equals("C")) {
                stack.pop();
            } else if (op.equals("D")) {
                stack.push(stack.peek() * 2);
            } else if (op.equals("+")) {
                int top = stack.pop();
                int second = stack.peek();
                stack.push(top);
                stack.push(top + second);
            } else {
                stack.push(Integer.parseInt(op));
            }
        }
        int total = 0;
        for (int s : stack) total += s;                                                       // the final sum of everything still on the stack
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] ops = {"5", "-2", "4", "C", "D", "9", "+", "+"};
        System.out.println(solution.calPoints(ops));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int calPoints(vector<string>& ops) {
    vector<int> stack;                                                                      // the stack IS the running valid record
    for (const string& op : ops) {
        if (op == "C") {
            stack.pop_back();
        } else if (op == "D") {
            stack.push_back(stack.back() * 2);
        } else if (op == "+") {
            stack.push_back(stack[stack.size() - 1] + stack[stack.size() - 2]);
        } else {
            stack.push_back(stoi(op));
        }
    }
    int total = 0;
    for (int s : stack) total += s;                                                            // the final sum of everything still on the stack
    return total;
}

int main() {
    vector<string> ops = {"5", "-2", "4", "C", "D", "9", "+", "+"};
    cout << calPoints(ops) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), each operation is processed in O(1).  
> **Space:** O(n), for the stack in the worst case (no "C" operations).

### Why This Works

Each operation is defined ENTIRELY in terms of the most recently recorded score(s), which is exactly what a stack exposes directly (its top, and the element just below it). Since no operation ever needs to reach further back into the record's history, a stack captures the full problem faithfully with no extra bookkeeping required.

| Case | What happens |
|---|---|
| A direct integer score | Pushed onto the stack as-is |
| "D" | The current top is read, doubled, and the result is pushed (the original top remains, now with the doubled value on top of it) |
| "+" | The top two entries are read (not removed) and their sum is pushed as a new top entry |
| "C" | The current top is popped (permanently removed) from the record |

### Code walkthrough

- The "+" operation must NOT remove the two entries it reads, since "record a new score" means ADDING to the record, not replacing existing entries.
- Care must be taken in languages where popping to read a value (as in the Java version) requires pushing it back before computing the sum, to avoid corrupting the stack's existing contents.
- Summing the entire stack at the end directly answers the question, since every operation correctly maintains the stack as the exact current valid record.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (plain list used stack-like) | O(n) | O(n) | Already effectively optimal, since a list accessed from one end behaves identically to a stack |
| Optimized (explicit stack) | O(n) | O(n) | Identical complexity, clearer intent using an explicit stack type |

---

## 11. Key Takeaways

Whenever every operation in a simulation only ever needs the MOST RECENT entry or entries (and possibly an "undo" of the most recent one), a stack is the natural and sufficient data structure, with no further optimization needed beyond recognizing this fit.

### Common mistakes

- Accidentally REMOVING the two entries read by "+" instead of just reading them and adding a new sum entry.
- Forgetting that "D" doubles the PREVIOUS score (the current top), not some fixed or unrelated value.
- Mishandling the stack read-then-modify sequence for "+" in languages where peeking two levels deep is not directly supported (careful pop/push-back sequencing needed).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single direct score with no other operations | The sum is simply that one score |
| Multiple consecutive "C" operations | Each one removes exactly one more entry, correctly undoing multiple recent scores in sequence |
| Negative scores | Handled identically to positive ones throughout every operation |

### Interview tips

- Recognizing (and stating) that this is a direct simulation problem, with each operation mapping one-to-one onto a basic stack operation, keeps the implementation simple and avoids overengineering.

> **If The Interviewer Says This, Think This**
> 
> "Each operation depends only on the MOST RECENT entry/entries, plus an UNDO" points directly toward a stack-based simulation.

### Interview Follow-up Questions

- How would you extend this to support an operation that undoes the last TWO scores at once? A stack still works directly; simply pop twice for that new operation type.
- What if scores needed to be looked up by an arbitrary PAST position, not just the most recent ones? A stack alone would no longer suffice; a plain indexed array (or a separate history log) would be needed instead.
- How would you validate malformed input (e.g., "C" with an empty record)? Add an explicit check before popping/peeking, though the problem's constraints guarantee well-formed operation sequences here.

### Pattern Connections

- A straightforward simulation problem demonstrating the core stack pattern (push, pop, peek) in its most direct form, foundational to the more complex monotonic-stack problems elsewhere in this category.

> **Complexity Summary**
> 
> Both approaches: O(n) time, O(n) space (functionally identical; the optimized version simply uses an explicit stack for clarity).

---

## 12. Final Summary

- **Pattern:** Direct stack-based simulation
- **Core Idea:** Every operation ("C", "D", "+", or a direct score) maps one-to-one onto a basic stack operation, since none of them ever need anything beyond the most recent entry or two
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** "+" and "D" READ recent entries without removing them, while "C" is the only operation that actually REMOVES an entry
- **Interview Difficulty:** Easy
- **One-line memory trick:** "C"=pop, "D"=push(top*2), "+"=push(top+second), else push(number)

---

# Practice in the code editor

## Problem

You are keeping the scores for a baseball game with strange rules. At the beginning of the game, you start with an empty record.

You are given a list of strings operations, where operations[i] is the ith operation you must apply to the record and is one of the following:

- An integer x: record a new score of x.
- '+': record a new score that is the sum of the previous two scores.
- 'D': record a new score that is the double of the previous score.
- 'C': invalidate the previous score, removing it from the record.

Return the sum of all the scores on the record after applying all the operations.

The test cases are generated such that the answer and all intermediate calculations fit in a 32-bit integer and that all operations are valid: '+' always has at least two previous scores, and 'C' and 'D' always have at least one. "Previous" always refers to the scores currently on the record, so after a 'C' the score before the removed one becomes the previous score again.

Input format: the first line contains an integer n, the number of operations. Each of the next n lines contains one operation: an integer, +, D or C.

Output format: print a single integer, the sum of the scores left on the record (0 if the record is empty).

## Examples

**Example 1**

```
Input:  ops = ["5","2","C","D","+"]
Output: 30
```

"5" adds 5 to the record, record is now [5]. "2" adds 2, record is now [5, 2]. "C" invalidates and removes the previous score, record is now [5]. "D" adds 2 * 5 = 10, record is now [5, 10]. "+" adds 5 + 10 = 15, record is now [5, 10, 15]. The total sum is 5 + 10 + 15 = 30.
**Example 2**

```
Input:  ops = ["5","-2","4","C","D","9","+","+"]
Output: 27
```

"5" gives [5]. "-2" gives [5, -2]. "4" gives [5, -2, 4]. "C" removes 4, giving [5, -2]. "D" adds 2 * -2 = -4, giving [5, -2, -4]. "9" gives [5, -2, -4, 9]. "+" adds -4 + 9 = 5, giving [5, -2, -4, 9, 5]. "+" adds 9 + 5 = 14, giving [5, -2, -4, 9, 5, 14]. The total sum is 27.

## Constraints

- `1 <= operations.length <= 1000`
- `operations[i] is "C", "D", "+", or a string representing an integer in the range [-3 * 10^4, 3 * 10^4]`
- `For operation "+", there will always be at least two previous scores on the record`
- `For operations "C" and "D", there will always be at least one previous score on the record`

## Hints

<details><summary>Hint 1</summary>

Use a stack to represent the running record of valid scores.

</details>

<details><summary>Hint 2</summary>

"D" pushes double the current top; "+" pushes the sum of the top two entries (without removing them).

</details>

<details><summary>Hint 3</summary>

"C" pops the current top (the only operation that removes an entry); a direct integer is simply pushed.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> ops(n);
    for (int i = 0; i < n; i++) cin >> ops[i];

    // Write your solution here.
    // Process each operation ("C" = remove previous score, "D" = double
    // previous score, "+" = sum of previous two scores, or a direct
    // integer score) using a stack as the running record. Print the sum
    // of all remaining scores.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        String[] ops = new String[n];
        for (int i = 0; i < n; i++) ops[i] = sc.next();

        // Write your solution here.
        // Process each operation ("C" = remove previous score, "D" = double
        // previous score, "+" = sum of previous two scores, or a direct
        // integer score) using a stack as the running record. Print the sum
        // of all remaining scores.
    }
}

```

**python**

```python
def main():
    n = int(input())
    ops = [input().strip() for _ in range(n)]

    # Write your solution here.
    # Process each operation ("C" = remove previous score, "D" = double
    # previous score, "+" = sum of previous two scores, or a direct
    # integer score) using a stack as the running record. Print the sum
    # of all remaining scores.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const ops = data.slice(1, 1 + n);

// Write your solution here.
// Process each operation ("C" = remove previous score, "D" = double
// previous score, "+" = sum of previous two scores, or a direct
// integer score) using a stack as the running record. Print the sum
// of all remaining scores.

```

## Sample test cases

**Test 1**

Input:

```
5
5
2
C
D
+
```

Expected output:

```
30
```
**Test 2**

Input:

```
8
5
-2
4
C
D
9
+
+
```

Expected output:

```
27
```

