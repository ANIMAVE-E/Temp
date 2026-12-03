# Crawler Log Folder

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: a stack of folder names versus a single integer depth counter, since only the depth is ever queried.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/crawler-log-folder  
Code editor: https://algorithmxlr8.io/solve-dsa/crawler-log-folder

## 1. Problem Statement

The Leetcode file system keeps a log of file operations, given as a list of strings logs, where each entry is one of: "../" (move to the parent folder, if not already at the main folder), "./" (stay in the same folder), or "x/" (move to a child folder named x). Return the MINIMUM number of "../" operations needed to go back to the main folder after processing every log entry.

![](../images/crawler-log-folder/1785023306358-366757298.png)

*Only the current nesting DEPTH matters; a stack of actual folder names is unnecessary since names are never queried*

| Aspect | Detail |
|---|---|
| Input | An array of strings, each one of "../", "./", or "x/" (a named child folder) |
| Output | The minimum number of "../" moves needed to return to the main folder |
| Goal | Track the folder nesting depth, since that alone determines the answer |
| Constraints | 1 <= logs.length <= 10^3; logs[i] is one of "../", "./", or a lowercase folder name followed by "/" |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Go to parent folder" and "enter a child folder" mirror push/pop | A stack directly models a file system's folder navigation |
| The answer only asks HOW MANY moves to reach the root, never any actual folder NAME | The stack's actual contents (names) never matter, only its final SIZE (depth), so a simple counter replaces it entirely |

---

## 3. Understand the Problem

Navigating folders behaves exactly like a stack: entering a child folder pushes it, going to the parent pops the most recent one (never going below the root), and staying in place does nothing; the final answer is simply how deep the current folder is nested, which is exactly how many "../" moves are needed to reach the root.

> **Analogy: Counting How Many Doors Away You Are From the Building's Entrance**
> 
> Imagine walking through a building by opening doors: entering a room goes one door deeper, going back through the door you just came from returns one level up (but you cannot go further back than the building's entrance), and standing still does nothing. The number of doors you would need to walk back through to reach the entrance is exactly how deep you currently are, which is all this problem is really asking for.

![](../images/crawler-log-folder/1785023308077-788315727.png)

*Only three possible moves exist: enter a child folder (+1 depth), return to the parent (-1 depth, floored at 0), or stay (+0)*

---

## 4. Understand with Examples

### Example: logs = ["d1/","d2/","../","d21/","./"]

| Operation | Depth after | Why |
|---|---|---|
| "d1/" | 1 | Enter child folder d1 |
| "d2/" | 2 | Enter child folder d2 |
| "../" | 1 | Return to parent (d1) |
| "d21/" | 2 | Enter child folder d21 |
| "./" | 2 | Stay in place |
| Answer | 2 | The final depth: 2 "../" moves needed to reach the root |

### Example: logs = ["d1/","../","../","../"]

| Operation | Depth after | Why |
|---|---|---|
| "d1/" | 1 | Enter child folder d1 |
| "../" | 0 | Return to the root |
| "../" | 0 | Already at the root: floored at 0, no further effect |
| "../" | 0 | Same: floored at 0 |
| Answer | 0 | Already at the main folder, 0 moves needed |

---

## 5. How Should We Think?

Before literally simulating a stack of folder names (which the problem does not actually require, since names are never queried), notice that only the CURRENT DEPTH matters, letting a simple integer counter replace the entire stack.

> 💡 **Building the Intuition**
> 
> Observation 1: A stack of actual folder names would correctly simulate the file system, but the problem only ever asks for a COUNT of moves back to the root, never any folder's actual name.  
>   
> Observation 2: Since the answer only depends on the current DEPTH (how many folders deep the current position is), the entire stack can be replaced by a single integer counter representing exactly that depth.  
>   
> Observation 3: Entering a named child folder increases the depth by 1 (equivalent to pushing); "../" decreases the depth by 1 (equivalent to popping), but must never go below 0 (never popping past the root); "./" leaves the depth unchanged.  
>   
> Observation 4: The final depth, after processing every log entry, is exactly the answer, since it represents exactly how many "../" moves would be needed to walk back to the root from the current position.

This is a simplification of the "stack models folder navigation" pattern: since only the DEPTH (stack size) is ever needed, a plain integer counter replaces the stack entirely.

---

## 6. Brute Force Solution

Actually simulate the file system using a stack of folder names: push on entering a child folder, pop on "../" (if not empty), do nothing on "./". The answer is the final stack's size.

### Step by step algorithm

- Maintain a stack of folder names.
- For each log: push the folder name if entering a child, pop if going to the parent (and the stack is non-empty), or do nothing if staying in place.
- The final stack's size is the answer.

**python**

```python
def min_operations(logs):
    stack = []                                                              # a stack of folder names actually models the real file system
    for log in logs:
        if log == '../':
            if stack:
                stack.pop()                                                 # go up, if not already at the root
        elif log == './':
            pass                                                            # stay in place
        else:
            stack.append(log)                                               # enter a named child folder
    return len(stack)                                                       # the stack's size IS the current depth


if __name__ == "__main__":
    print(min_operations(["d1/", "d2/", "../", "d21/", "./"]))
```

**java**

```java
import java.util.*;

public class Main {
    int minOperations(String[] logs) {
        Deque<String> stack = new ArrayDeque<>();                                    // a stack of folder names actually models the real file system
        for (String log : logs) {
            if (log.equals("../")) {
                if (!stack.isEmpty()) stack.pop();                                       // go up, if not already at the root
            } else if (log.equals("./")) {
                // stay in place
            } else {
                stack.push(log);                                                          // enter a named child folder
            }
        }
        return stack.size();                                                              // the stack's size IS the current depth
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] logs = {"d1/", "d2/", "../", "d21/", "./"};
        System.out.println(solution.minOperations(logs));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minOperations(vector<string>& logs) {
    vector<string> stack;                                                                // a stack of folder names actually models the real file system
    for (const string& log : logs) {
        if (log == "../") {
            if (!stack.empty()) stack.pop_back();                                            // go up, if not already at the root
        } else if (log == "./") {
            // stay in place
        } else {
            stack.push_back(log);                                                              // enter a named child folder
        }
    }
    return (int)stack.size();                                                                // the stack's size IS the current depth
}

int main() {
    vector<string> logs = {"d1/", "d2/", "../", "d21/", "./"};
    cout << minOperations(logs) << endl;
    return 0;
}
```

### Why the code is written this way

- A stack directly and faithfully simulates the actual file system navigation described in the problem.
- The stack's final SIZE is exactly what the problem asks for, though the stack ALSO stores unnecessary information (the actual folder names).

---

## 7. Analyze the Brute Force

Correctly simulates the folder navigation and produces the right answer, since a stack faithfully mirrors how folder depth changes with each operation.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass through the logs.  
> **Space:** O(n), for the stack of folder names in the worst case.

**Limitation:** the stack stores folder NAMES that are never actually needed by the problem; since only the current DEPTH (the stack's size) is ever queried, a single integer counter achieves the identical result with O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force stores full folder names in a stack, but the problem only ever asks for a depth COUNT. Instead, track a single integer depth: increment it for a child folder, decrement it (floored at 0) for "../", and leave it unchanged for "./". The final depth value directly answers the question.

Initialize depth = 0. For each log: if "../", set depth to max(0, depth - 1); if "./", do nothing; otherwise (a named child folder), increment depth. Return the final depth.

---

## 9. Optimized Solution

Track a single integer depth counter directly, since the actual folder names are never needed.

### Dry run for logs = ["d1/","d2/","./","d3/","../","d31/"]

| Operation | Depth after | Why |
|---|---|---|
| "d1/" | 1 | Enter child folder |
| "d2/" | 2 | Enter child folder |
| "./" | 2 | Stay in place |
| "d3/" | 3 | Enter child folder |
| "../" | 2 | Return to parent |
| "d31/" | 3 | Enter child folder |

> **Final answer**
> 
> The final depth is 3, matching the expected result.

**python**

```python
def min_operations(logs):
    depth = 0                                                              # only the DEPTH matters, not the actual folder names
    for log in logs:
        if log == '../':
            depth = max(0, depth - 1)                                     # go up, but never below the root (floor at 0)
        elif log == './':
            pass                                                          # stay in place
        else:
            depth += 1                                                    # enter a child folder
    return depth                                                          # the final depth IS the answer


if __name__ == "__main__":
    print(min_operations(["d1/", "d2/", "./", "d3/", "../", "d31/"]))
```

**java**

```java
import java.util.*;

public class Main {
    int minOperations(String[] logs) {
        int depth = 0;                                                              // only the DEPTH matters, not the actual folder names
        for (String log : logs) {
            if (log.equals("../")) {
                depth = Math.max(0, depth - 1);                                         // go up, but never below the root (floor at 0)
            } else if (log.equals("./")) {
                // stay in place
            } else {
                depth++;                                                                  // enter a child folder
            }
        }
        return depth;                                                                     // the final depth IS the answer
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] logs = {"d1/", "d2/", "./", "d3/", "../", "d31/"};
        System.out.println(solution.minOperations(logs));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minOperations(vector<string>& logs) {
    int depth = 0;                                                                       // only the DEPTH matters, not the actual folder names
    for (const string& log : logs) {
        if (log == "../") {
            depth = max(0, depth - 1);                                                        // go up, but never below the root (floor at 0)
        } else if (log == "./") {
            // stay in place
        } else {
            depth++;                                                                             // enter a child folder
        }
    }
    return depth;                                                                                // the final depth IS the answer
}

int main() {
    vector<string> logs = {"d1/", "d2/", "./", "d3/", "../", "d31/"};
    cout << minOperations(logs) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass.  
> **Space:** O(1) extra, just a single integer counter.

### Why This Works

Since the answer only ever asks "how many parent-folder moves are needed to reach the root," this is EXACTLY the current depth (nesting level), which is precisely what a stack's SIZE would be, without needing to know anything about which specific folder names are involved. Tracking just the depth as an integer discards only the unused information (the names), keeping everything that actually matters.

| Case | What happens |
|---|---|
| "x/" (a named child folder) | depth increases by 1 |
| "../" while depth > 0 | depth decreases by 1 |
| "../" while depth == 0 (already at the root) | depth stays at 0 (floored, cannot go negative) |
| "./" | depth stays unchanged |

### Code walkthrough

- The max(0, depth - 1) (or equivalent floor logic) correctly prevents attempting to move above the root folder, exactly matching the real file system's behavior of ignoring an invalid "../" at the root.
- No actual folder names are ever stored, since the problem never asks about them, only about the final depth.
- The final depth value directly IS the answer, since returning to the root requires exactly that many "../" operations.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (stack of folder names) | O(n) | O(n) | Faithfully simulates the file system, but stores unnecessary folder names |
| Optimized (single integer depth counter) | O(n) | O(1) | Discards the unused folder names, keeping only the depth that actually matters |

---

## 11. Key Takeaways

When a stack-based simulation is only ever QUERIED for its SIZE (never its actual contents), the stack can often be replaced entirely by a single counter, reducing space usage from O(n) to O(1) without losing any needed information.

### Common mistakes

- Forgetting to floor the depth at 0 for "../" when already at the root, which would incorrectly allow a negative depth.
- Overcomplicating the solution with an actual stack of folder names when only the depth was ever needed.
- Mishandling the string comparisons (e.g., comparing against "..") instead of the full "../" and "./" tokens as given in the problem.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| All logs are "../"  starting from the root | The depth stays at 0 throughout, since it is floored and never goes negative |
| All logs are child-folder entries | The depth simply increases by 1 for each one |
| A mix that returns exactly to the root at the end | The final depth is 0, meaning 0 further moves are needed |

### Interview tips

- Explicitly stating "the stack's contents are never queried, only its size, so a counter suffices" demonstrates the key space-optimization insight clearly and directly.

> **If The Interviewer Says This, Think This**
> 
> "Simulate folder/directory navigation, and only the DEPTH (not actual folder names) matters" points toward replacing a stack entirely with a simple counter.

### Interview Follow-up Questions

- When would the actual folder NAMES matter, requiring a real stack instead of just a counter? If the problem asked to return the FULL current path (not just its depth), the actual names would need to be tracked in a genuine stack.
- How would you handle malformed logs (e.g., unexpected formats)? The problem's constraints guarantee well-formed logs, but a real-world implementation would need explicit validation.
- How does this compare to Simplify Path elsewhere in this category? Simplify Path DOES need the actual folder names (since it must return the simplified path string), so it genuinely requires a stack, unlike this counter-only simplification.

### Pattern Connections

- A simplified variant of the stack-based folder-navigation pattern used more fully in Simplify Path elsewhere in this category, here reduced to just a counter since only the depth is ever queried.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (single integer depth counter): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Stack-simulation-as-a-counter (depth tracking)
- **Core Idea:** Since only the current folder depth is ever queried (never actual folder names), a single integer counter replaces an entire stack, incrementing on child-folder entry and decrementing (floored at 0) on "../"
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** When a stack-based simulation is only ever asked for its SIZE, not its contents, it can be replaced entirely by a counter
- **Interview Difficulty:** Easy
- **One-line memory trick:** "x/"=depth++, "../"=depth=max(0,depth-1), "./"=no change; final depth is the answer

---

# Practice in the code editor

## Problem

A file system keeps a log each time some user performs a change folder operation.

The operations are described below:
- "../" : Move to the parent folder of the current folder. (If you are already in the main folder, remain in the same folder).
- "./" : Remain in the same folder.
- "x/" : Move to the child folder named x (This folder is guaranteed to always exist).

You are given a list of strings logs where logs[i] is the operation performed by the user at the ith step.

The file system starts in the main folder, then the operations in logs are performed.

Return the minimum number of operations needed to go back to the main folder after the change folder operations.

Every "x/" goes one level deeper and every "../" goes one level up (never above the main folder), so the answer is the depth of the final folder below the main folder.

Input format: the first line contains n, the number of log entries. Each of the next n lines contains one log entry exactly as written, for example d1/, ../ or ./.

Output format: print a single integer, the minimum number of "../" operations needed to return to the main folder.

## Examples

**Example 1**

```
Input:  logs = ["d1/","d2/","../","d21/","./"]
Output: 2
```

The depth goes 1 (d1), 2 (d2), 1 (back to d1), 2 (d21), 2 (stay). Use this change folder operation "../" 2 times and go back to the main folder.
**Example 2**

```
Input:  logs = ["d1/","../","../","../"]
Output: 0
```

After d1/ and the first ../ we are back in the main folder. The next two ../ operations keep us in the main folder, so no operation is needed.

## Constraints

- `1 <= logs.length <= 10^3`
- `2 <= logs[i].length <= 10`
- `logs[i] contains lowercase English letters, digits, '.', and '/'.`
- `logs[i] follows the format described in the statement.`
- `Folder names consist of lowercase English letters and digits.`

## Hints

<details><summary>Hint 1</summary>

Only the current folder DEPTH matters, never the actual folder names.

</details>

<details><summary>Hint 2</summary>

Track a single integer depth counter: '../' decreases it (floored at 0), './' leaves it unchanged, any other entry (a child folder) increases it.

</details>

<details><summary>Hint 3</summary>

The final depth value is exactly the answer, since that many '../' moves would be needed to return to the root.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> logs(n);
    for (int i = 0; i < n; i++) cin >> logs[i];

    // Write your solution here.
    // Track a folder-depth counter: "x/" increases depth by 1, "../"
    // decreases depth by 1 (never below 0), "./" leaves it unchanged.
    // Print the final depth (the minimum "../" moves needed to reach
    // the main folder).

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
        String[] logs = new String[n];
        for (int i = 0; i < n; i++) logs[i] = sc.next();

        // Write your solution here.
        // Track a folder-depth counter: "x/" increases depth by 1, "../"
        // decreases depth by 1 (never below 0), "./" leaves it unchanged.
        // Print the final depth (the minimum "../" moves needed to reach
        // the main folder).
    }
}

```

**python**

```python
def main():
    n = int(input())
    logs = [input().strip() for _ in range(n)]

    # Write your solution here.
    # Track a folder-depth counter: "x/" increases depth by 1, "../"
    # decreases depth by 1 (never below 0), "./" leaves it unchanged.
    # Print the final depth (the minimum "../" moves needed to reach
    # the main folder).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const logs = data.slice(1, 1 + n);

// Write your solution here.
// Track a folder-depth counter: "x/" increases depth by 1, "../"
// decreases depth by 1 (never below 0), "./" leaves it unchanged.
// Print the final depth (the minimum "../" moves needed to reach
// the main folder).

```

## Sample test cases

**Test 1**

Input:

```
5
d1/
d2/
../
d21/
./
```

Expected output:

```
2
```
**Test 2**

Input:

```
4
d1/
../
../
../
```

Expected output:

```
0
```

