# Next Greater Node In Linked List

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: stacks, linked-list · Category: Stacks

> Brute force to optimized: a forward scan per node versus a single monotonic decreasing stack pass over the linked list's values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/next-greater-node-in-linked-list  
Code editor: https://algorithmxlr8.io/solve-dsa/next-greater-node-in-linked-list

## 1. Problem Statement

You are given the head of a linked list with n nodes. For each node, find the value of the NEXT node that has a strictly LARGER value than the current node's value. Return an integer array answer, where answer[i] is that next larger value for the i-th node (0-indexed, in list order), or 0 if no such node exists.

![](../images/next-greater-node-in-linked-list/1785023594441-963260368.png)

*A monotonic decreasing stack of indices resolves every node's "next larger value" in a single linear pass over the list's values*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list |
| Output | An array where each entry is the next strictly larger value in the list, or 0 if none exists |
| Goal | Find every node's next greater value in a single pass over the list |
| Constraints | 1 <= number of nodes <= 10^4; 1 <= Node.val <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Next STRICTLY LARGER value" for every position at once | The classic monotonic decreasing stack technique (identical in spirit to Next Greater Element I) |
| The data lives in a LINKED LIST, not a plain array | Converting to an array of values first makes applying the standard technique straightforward, since the linked list's sequential order is all that matters here |

---

## 3. Understand the Problem

This is the "next greater element" problem applied directly to a linked list's sequence of values: for each node, find the value of the closest LATER node whose value strictly exceeds it, defaulting to 0 if none exists.

> **Analogy: Finding the Next Taller Person in a Line, One Time**
> 
> Exactly like the classic "next taller person" question, except this time it is asked for EVERY single person in the line at once (not just a selected few), and instead of a default of "-1" for "nobody taller exists," the convention here is simply "0."

![](../images/next-greater-node-in-linked-list/1785023596133-397161973.png)

*The stack holds indices still waiting for a bigger value; a new bigger arrival resolves the answer for every smaller value currently waiting*

---

## 4. Understand with Examples

### Example: head = [2,7,4,3,5]

| Node (value) | Next larger value | Why |
|---|---|---|
| 2 (index 0) | 7 | The very next node, 7, already qualifies |
| 7 (index 1) | 0 | Nothing later (4, 3, 5) is larger than 7 |
| 4 (index 2) | 5 | 3 is smaller, but 5 (further ahead) qualifies |
| 3 (index 3) | 5 | The next node, 5, qualifies directly |
| 5 (index 4, the last node) | 0 | Nothing exists after it |

### Example: head = [2,1,5]

| Node (value) | Next larger value | Why |
|---|---|---|
| 2 (index 0) | 5 | 1 is smaller, but 5 qualifies |
| 1 (index 1) | 5 | The very next node, 5, qualifies |
| 5 (index 2, the last node) | 0 | Nothing exists after it |

---

## 5. How Should We Think?

Recognizing this as a direct application of the "next greater element" pattern (just on a linked list's sequence of values instead of a plain array) is the key step; a monotonic decreasing stack then resolves every node's answer in a single pass.

> 💡 **Building the Intuition**
> 
> Observation 1: The linked list's SEQUENTIAL order is all that matters here; converting it into a plain array of values first turns this directly into the standard "next greater element" problem.  
>   
> Observation 2: Walking through the values left to right, maintaining a stack of indices still WAITING to find a bigger value further along: whenever a new value arrives that is bigger than the value at the stack's top index, that new value IS the answer for the top (and possibly more indices below it too).  
>   
> Observation 3: Repeatedly popping and resolving while the stack's top value is still smaller correctly handles a single new arrival resolving MULTIPLE waiting indices at once.  
>   
> Observation 4: Indices remaining on the stack after the full scan never found a bigger value, so those default to 0, exactly as the problem specifies.

This is the classic monotonic decreasing stack technique for "next greater element," applied to a linked list's sequence of values after converting it to a plain array.

---

## 6. Brute Force Solution

For each node's value, scan forward through every later value until the first one strictly greater is found.

### Step by step algorithm

- Convert the linked list into a plain array of values.
- For each index i, scan every index j > i in order; the first value found strictly greater than values[i] is the answer; if none is found, the answer defaults to 0.

**python**

```python
def next_larger_nodes(values):
    result = [0] * len(values)
    for i in range(len(values)):
        for j in range(i + 1, len(values)):                                # scan forward for the FIRST strictly larger value
            if values[j] > values[i]:
                result[i] = values[j]
                break
    return result


if __name__ == "__main__":
    print(next_larger_nodes([2, 7, 4, 3, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] nextLargerNodes(int[] values) {
        int[] result = new int[values.length];
        for (int i = 0; i < values.length; i++) {
            for (int j = i + 1; j < values.length; j++) {                              // scan forward for the FIRST strictly larger value
                if (values[j] > values[i]) {
                    result[i] = values[j];
                    break;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] values = {2, 7, 4, 3, 5};
        System.out.println(Arrays.toString(solution.nextLargerNodes(values)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> nextLargerNodes(vector<int>& values) {
    vector<int> result(values.size(), 0);
    for (int i = 0; i < (int)values.size(); i++) {
        for (int j = i + 1; j < (int)values.size(); j++) {                            // scan forward for the FIRST strictly larger value
            if (values[j] > values[i]) {
                result[i] = values[j];
                break;
            }
        }
    }
    return result;
}

int main() {
    vector<int> values = {2, 7, 4, 3, 5};
    vector<int> result = nextLargerNodes(values);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Working with a plain array of values (rather than actual linked list node references) simplifies the algorithm, since only the sequential order and values matter.
- The result array is initialized to all 0s by default, directly matching the problem's "0 if none exists" requirement.

---

## 7. Analyze the Brute Force

Correctly finds each node's next larger value, since it directly scans exactly as the definition requires.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case (for example, a strictly decreasing sequence, where every scan reaches all the way to the end).  
> **Space:** O(n), for the array converted from the linked list.

**Limitation:** repeating a forward scan for every node is wasteful; a single monotonic stack pass resolves ALL nodes' answers simultaneously.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans forward for every node independently. Instead, walk through the values ONCE, maintaining a monotonic decreasing stack of indices still waiting for their next bigger value. Whenever a new value is bigger than the value at the stack's top index, pop and record that new value as the top's answer, repeating until the stack's top no longer qualifies.

Convert the linked list to an array of values. Initialize a result array of 0s. Walk through the values with a stack of indices: while the stack is non-empty and the value at its top index is smaller than the current value, pop and set that index's result to the current value. Push the current index.

---

## 9. Optimized Solution

Use a monotonic decreasing stack of indices to resolve every node's next larger value in a single linear pass.

### Dry run for values = [2,7,4,3,5]

| Index (value) | Action | Stack after | Resolved this step |
|---|---|---|---|
| 0 (2) | Push (stack empty) | [0] | - |
| 1 (7) | values[0]=2 < 7: pop 0, result[0]=7. Push 1 | [1] | index 0 -> 7 |
| 2 (4) | values[1]=7 is not < 4: just push | [1,2] | - |
| 3 (3) | values[2]=4 is not < 3: just push | [1,2,3] | - |
| 4 (5) | values[3]=3 < 5: pop 3, result[3]=5. values[2]=4 < 5: pop 2, result[2]=5. values[1]=7 is not < 5: stop. Push 4 | [1,4] | index 3 -> 5, index 2 -> 5 |
| End | Indices 1 and 4 remain: default to 0 | - | index 1 -> 0, index 4 -> 0 |

> **Final answer**
> 
> The results are [7,0,5,5,0], matching the expected output.

**python**

```python
def next_larger_nodes(values):
    result = [0] * len(values)
    stack = []                                                              # a monotonic DECREASING stack of indices still awaiting their answer
    for i, val in enumerate(values):
        while stack and values[stack[-1]] < val:                           # val is the first bigger value for everything smaller on top
            result[stack.pop()] = val
        stack.append(i)
    return result                                                           # anything left on the stack never found a bigger value (stays 0)


if __name__ == "__main__":
    print(next_larger_nodes([2, 7, 4, 3, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] nextLargerNodes(int[] values) {
        int[] result = new int[values.length];
        Deque<Integer> stack = new ArrayDeque<>();                                    // a monotonic DECREASING stack of indices still awaiting their answer
        for (int i = 0; i < values.length; i++) {
            while (!stack.isEmpty() && values[stack.peek()] < values[i]) {              // values[i] is the first bigger value for everything smaller on top
                result[stack.pop()] = values[i];
            }
            stack.push(i);
        }
        return result;                                                                   // anything left on the stack never found a bigger value (stays 0)
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] values = {2, 7, 4, 3, 5};
        System.out.println(Arrays.toString(solution.nextLargerNodes(values)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> nextLargerNodes(vector<int>& values) {
    vector<int> result(values.size(), 0);
    vector<int> stack;                                                                  // a monotonic DECREASING stack of indices still awaiting their answer
    for (int i = 0; i < (int)values.size(); i++) {
        while (!stack.empty() && values[stack.back()] < values[i]) {                        // values[i] is the first bigger value for everything smaller on top
            result[stack.back()] = values[i];
            stack.pop_back();
        }
        stack.push_back(i);
    }
    return result;                                                                          // anything left on the stack never found a bigger value (stays 0)
}

int main() {
    vector<int> values = {2, 7, 4, 3, 5};
    vector<int> result = nextLargerNodes(values);
    for (int v : result) cout << v << " "; 
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), each index is pushed and popped at most once.  
> **Space:** O(n), for the stack in the worst case.

### Why This Works

Each index pushed onto the stack represents "a value still waiting to find something bigger further ahead." The moment a bigger value arrives, it is guaranteed to be the FIRST (nearest) bigger value for every smaller value currently sitting on top of the stack, since anything even bigger would have already resolved them earlier. This is the exact same reasoning underlying Next Greater Element I, applied here directly to the linked list's own sequence of values.

| Case | What happens |
|---|---|
| A new value is bigger than the value at the stack's top index | Pop and resolve, possibly repeating for multiple smaller indices below it |
| A new value is smaller than (or equal to) the top | Simply pushed, joining the "waiting" indices |
| Indices remain on the stack after the full scan | They never found a next larger value, defaulting to 0 |

### Code walkthrough

- Converting the linked list to a plain array first is a reasonable simplification, since only the values and their sequential order matter, not the actual node references.
- The result array's default value of 0 directly matches the problem's specified default for "no next larger value exists."
- The stack stores INDICES (not values), allowing direct updates to the correct position in the result array once resolved.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (forward scan per node) | O(n^2) | O(n) | Repeats scanning work across every node |
| Optimized (monotonic decreasing stack) | O(n) | O(n) | Resolves every node's answer simultaneously in one pass |

---

## 11. Key Takeaways

This problem is a direct application of the "next greater element" monotonic stack pattern, simply relocated onto a linked list's sequence of values (after converting to a plain array), with a default answer of 0 instead of -1.

### Common mistakes

- Trying to solve this by walking the actual linked list node pointers directly with a stack of NODE references, when converting to a plain array of values first is simpler and equally correct.
- Using the wrong default value (-1 instead of 0), which this specific problem requires.
- Forgetting to repeatedly pop (using a while loop, not a single if) when a new value resolves multiple waiting indices at once.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single-node list | The result is simply [0], since there is no later node to compare against |
| Strictly decreasing values throughout | Every entry (except handled by later, larger values if any exist) may default to 0 if nothing ever increases |
| Strictly increasing values throughout | Every node (except the last) immediately resolves to the very next value |

### Interview tips

- Explicitly stating "this is Next Greater Element I, applied to a linked list's values" demonstrates strong pattern recognition and reuse across data structures.

> **If The Interviewer Says This, Think This**
> 
> "Next greater/larger VALUE" for every position in a sequence (array OR linked list) points directly to the monotonic decreasing stack technique.

### Interview Follow-up Questions

- Why is converting to an array a reasonable first step here, rather than working with the linked list directly? Because only the values and their sequential order matter for this specific algorithm; the linked list's pointer structure itself is not otherwise needed.
- How would you solve this while walking the ACTUAL linked list, without ever converting to an array? Track indices alongside actual node references on the stack, resolving the result array the same way, just deriving indices as the list is walked rather than upfront.
- How does this compare to Next Greater Element II (a circular variant)? That problem additionally requires wrapping around to the START of the array/list if nothing qualifies within the initial single pass, requiring either a doubled iteration or modular indexing.

### Pattern Connections

- A direct application of the "next greater element" monotonic stack pattern from Next Greater Element I, relocated onto a linked list's sequence of values.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(n) space.  
> Optimized (monotonic decreasing stack): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Monotonic decreasing stack for "next greater element"
- **Core Idea:** Convert the linked list to a plain array of values; a single monotonic decreasing stack pass resolves every node's next larger value simultaneously
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** This is exactly the Next Greater Element I pattern, just relocated onto a linked list's values, with a default of 0 instead of -1
- **Interview Difficulty:** Medium
- **One-line memory trick:** Monotonic decreasing stack; a bigger arrival resolves every smaller value waiting on top; unresolved indices default to 0

---

# Practice in the code editor

## Problem

You are given the head of a linked list with n nodes.

For each node in the list, find the value of the next greater node. That is, for each node, find the value of the first node that is next to it and has a strictly larger value than it.

Return an integer array answer where answer[i] is the value of the next greater node of the ith node (1-indexed). If the ith node does not have a next greater node, set answer[i] = 0.

The search for each node only moves forward towards the tail of the list; it never wraps around. A node with an equal value is not greater. The last node always gets 0.

Input format: The first line contains an integer n, the number of nodes. The second line contains n space-separated integers, the node values from head to tail.

Output format: Print n integers, answer[1] to answer[n], space-separated on a single line.

## Examples

**Example 1**

```
Input:  head = [2,1,5]
Output: [5,5,0]
```

The first node (2) and the second node (1) both see 5 as the first larger value after them. The last node (5) has nothing after it, so its answer is 0.
**Example 2**

```
Input:  head = [2,7,4,3,5]
Output: [7,0,5,5,0]
```

2 -> 7. 7 has no larger value after it, so 0. 4 -> 5 and 3 -> 5. The last node 5 gets 0.

## Constraints

- `The number of nodes in the list is n`
- `1 <= n <= 10^4`
- `1 <= Node.val <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Convert the linked list to a plain array of values first; only the sequential order matters.

</details>

<details><summary>Hint 2</summary>

Use a monotonic decreasing stack of indices, walking through the values once.

</details>

<details><summary>Hint 3</summary>

Whenever a new value is bigger than the value at the stack's top index, pop and record that new value as the top's answer, repeating while the top keeps qualifying.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> values(n);
    for (int i = 0; i < n; i++) cin >> values[i];

    // Write your solution here.
    // Build the linked list from values. For each node, find the value
    // of the next node with a strictly larger value, or 0 if none
    // exists. A monotonic decreasing stack of indices resolves all of
    // them in one pass. Print the results space-separated.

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
        int[] values = new int[n];
        for (int i = 0; i < n; i++) values[i] = sc.nextInt();

        // Write your solution here.
        // Build the linked list from values. For each node, find the value
        // of the next node with a strictly larger value, or 0 if none
        // exists. A monotonic decreasing stack of indices resolves all of
        // them in one pass. Print the results space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split()))

    # Write your solution here.
    # Build the linked list from values. For each node, find the value
    # of the next node with a strictly larger value, or 0 if none
    # exists. A monotonic decreasing stack of indices resolves all of
    # them in one pass. Print the results space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const values = data[1].split(' ').map(Number);

// Write your solution here.
// Build the linked list from values. For each node, find the value
// of the next node with a strictly larger value, or 0 if none
// exists. A monotonic decreasing stack of indices resolves all of
// them in one pass. Print the results space-separated.

```

## Sample test cases

**Test 1**

Input:

```
3
2 1 5
```

Expected output:

```
5 5 0
```
**Test 2**

Input:

```
5
2 7 4 3 5
```

Expected output:

```
7 0 5 5 0
```

