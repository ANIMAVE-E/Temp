# Linked List Cycle II

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: a visited-node set versus the two-phase Floyd's algorithm that locates the exact cycle-start node in O(1) space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/linked-list-cycle-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/linked-list-cycle-ii

## 1. Problem Statement

Given the head of a linked list, return the node where the cycle begins, if the linked list has a cycle. If there is no cycle, return null.

![](../images/linked-list-cycle-ii/1785019745268-802051690.png)

*Slow/fast pointers detect a cycle; a second phase then locates exactly where it begins*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list, which may contain a cycle |
| Output | The node where the cycle begins, or null if there is no cycle |
| Goal | Detect AND locate the exact starting node of a cycle, using O(1) extra space |
| Constraints | The number of nodes is in the range [0, 10^4]; -10^5 <= Node.val <= 10^5; pos is -1 or a valid index representing where the tail connects back to |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Need to find not just WHETHER a cycle exists, but WHERE it starts | A direct extension of Floyd's cycle detection: after slow and fast meet, a mathematical relationship between the pointers pinpoints the cycle's start |
| O(1) extra space is implicitly expected for the ideal solution | Two-pointer (slow/fast) technique, avoiding any extra hash set of visited nodes |

---

## 3. Understand the Problem

This builds directly on detecting whether a cycle exists (Linked List Cycle), but now the exact node where the cycle begins must be identified and returned, not just a true/false answer.

> **Analogy: Finding Where a Running Track's Loop Begins**
> 
> Two runners, one twice as fast as the other, start at the same point on a track that has a straight starting stretch leading into a circular loop. If they ever meet again, it proves the loop exists. Surprisingly, if one runner then goes back to the very start and both continue at the SAME (slow) pace, they will meet again exactly at the point where the loop begins. This is not a coincidence, it follows directly from the distances involved.

![](../images/linked-list-cycle-ii/1785019747256-301108601.png)

*After the first meeting point, resetting one pointer to the head and moving both at equal speed lands exactly on the cycle's start*

---

## 4. Understand with Examples

### Example: head = [3,2,0,-4], the tail (-4) connects back to index 1 (value 2)

| Step | Result | Why |
|---|---|---|
| Slow/fast pointers eventually meet somewhere inside the cycle | A cycle is confirmed to exist | A faster pointer confined to a loop must eventually catch up to a slower one |
| A third pointer starts at head; it and slow both advance 1 step at a time until they meet | They meet at the node valued 2 (index 1) | This is exactly the cycle's starting node |
| Answer | The node valued 2 | Matches the known cycle entry point |

### Example: head = [1], no cycle (pos = -1)

| Step | Result | Why |
|---|---|---|
| fast reaches the end of the list (null) without ever meeting slow | No cycle exists | fast.next becomes null, ending the search |
| Answer | null | There is no cycle to locate |

---

## 5. How Should We Think?

Before reaching for a hash set of visited nodes, notice that the classic slow/fast pointer technique used to DETECT a cycle can be extended with one extra phase to also LOCATE where it begins, using no extra memory.

> 💡 **Building the Intuition**
> 
> Observation 1: Using slow (1 step) and fast (2 steps) pointers, if a cycle exists, they are guaranteed to meet somewhere inside it, exactly as in the plain cycle-detection problem.  
>   
> Observation 2: Let the distance from the head to the cycle's start be "a", and the distance from the cycle's start to the meeting point be "b". By the time they meet, fast has traveled exactly twice the distance slow has.  
>   
> Observation 3: Working through the distance equations (a well-known derivation), it turns out that the remaining distance from the meeting point back around to the cycle's start is exactly equal to "a", the distance from the ORIGINAL head to the cycle's start.  
>   
> Observation 4: This means: reset one pointer to the head, keep the other at the meeting point, and advance BOTH one step at a time. They are mathematically guaranteed to meet again exactly at the cycle's starting node.  
>   
> Recognizing this second phase (reset-and-walk-together) turns a simple yes/no cycle detector into a full cycle-locator, still using only O(1) extra space.

This is Floyd's cycle detection algorithm extended with a second phase that exploits a precise distance relationship between the meeting point and the cycle's actual start.

---

## 6. Brute Force Solution

Walk the list one node at a time, remembering every node visited. The first node seen for a SECOND time is exactly where the cycle begins.

### Step by step algorithm

- Walk the list, adding each node to a visited set as it is reached.
- The moment a node is encountered that is ALREADY in the visited set, that node is the cycle's starting point; if the list ends (null) first, there is no cycle.

**python**

```python
def detect_cycle(head):
    visited = set()
    node = head
    while node:
        if id(node) in visited:                                            # a node seen twice means this is where the cycle begins
            return node
        visited.add(id(node))
        node = node.next
    return None                                                             # reached the end with no repeats: no cycle


if __name__ == "__main__":
    head = ListNode(3, ListNode(2, ListNode(0, ListNode(-4))))
    head.next.next.next.next = head.next
    result = detect_cycle(head)
    print(result.val if result else "None")
```

**java**

```java
import java.util.*;

public class Main {
    ListNode detectCycle(ListNode head) {
        Set<ListNode> visited = new HashSet<>();
        ListNode node = head;
        while (node != null) {
            if (visited.contains(node)) {                                          // a node seen twice means this is where the cycle begins
                return node;
            }
            visited.add(node);
            node = node.next;
        }
        return null;                                                                // reached the end with no repeats: no cycle
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(3, new ListNode(2, new ListNode(0, new ListNode(-4))));
        head.next.next.next.next = head.next;
        ListNode result = solution.detectCycle(head);
        System.out.println(result != null ? result.val : "null");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

ListNode* detectCycle(ListNode* head) {
    unordered_set<ListNode*> visited;
    ListNode* node = head;
    while (node) {
        if (visited.count(node)) {                                               // a node seen twice means this is where the cycle begins
            return node;
        }
        visited.insert(node);
        node = node->next;
    }
    return nullptr;                                                               // reached the end with no repeats: no cycle
}

int main() {
    ListNode* head = new ListNode(3, new ListNode(2, new ListNode(0, new ListNode(-4))));
    head->next->next->next->next = head->next;
    ListNode* result = detectCycle(head);
    cout << (result ? to_string(result->val) : "null") << endl;
    return 0;
}
```

### Why the code is written this way

- A set of visited node references (identity, not value) is used, since two different nodes could coincidentally share the same value.
- The very first repeated node encountered must be the cycle's start, since every node strictly before the cycle is visited exactly once, and the cycle's start is the first node reachable a second time.

---

## 7. Analyze the Brute Force

This correctly identifies the cycle's start (or confirms no cycle exists) by definition, since it directly tracks every node ever visited.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass through the list.  
> **Space:** O(n), for the set of visited node references.

**Limitation:** the O(n) extra space for tracking every visited node is unnecessary; a two-phase two-pointer approach solves the exact same problem using only O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force needs O(n) space just to remember which nodes have been seen. Instead, run the standard slow/fast pointer race until they meet (confirming a cycle exists). Then, reset ONE pointer back to the head, and advance both remaining pointers at the SAME speed (1 step each). The mathematically guaranteed meeting point of this second phase is exactly the cycle's starting node.

Phase 1: advance slow by 1 and fast by 2 until they meet, or fast reaches the end (no cycle, return null). Phase 2: reset a pointer to head; advance it and slow together, 1 step at a time, until they meet; that meeting point is the cycle's start.

---

## 9. Optimized Solution

Use the two-phase slow/fast pointer technique: detect the cycle first, then locate its start with a second, equal-speed walk.

### Dry run for head = [3,2,0,-4], tail connects back to index 1 (value 2)

| Phase | Step | slow | fast |
|---|---|---|---|
| 1 (detect) | Start | 3 | 3 |
| 1 (detect) | Step 1 | 2 | 0 |
| 1 (detect) | Step 2 | 0 | 2 (met!) |
| 2 (locate) | Reset ptr to head; ptr=3, slow=0 | 0 | - |
| 2 (locate) | Step 1: ptr=2, slow=-4 | -4 | - |
| 2 (locate) | Step 2: ptr=2, slow=2 (met!) | 2 | - |

> **Final answer**
> 
> Both pointers meet at the node valued 2 (index 1), confirming it as the cycle's starting node, matching the expected result.

**python**

```python
def detect_cycle(head):
    slow = fast = head
    while fast and fast.next:
        slow = slow.next
        fast = fast.next.next
        if slow is fast:                                                    # slow and fast met: a cycle exists somewhere
            ptr = head
            while ptr is not slow:                                          # both now move at the SAME speed (1 step)
                ptr = ptr.next
                slow = slow.next
            return ptr                                                      # they must meet exactly at the cycle's start
    return None                                                             # fast reached the end: no cycle


if __name__ == "__main__":
    head = ListNode(3, ListNode(2, ListNode(0, ListNode(-4))))
    head.next.next.next.next = head.next
    result = detect_cycle(head)
    print(result.val if result else "None")
```

**java**

```java
import java.util.*;

public class Main {
    ListNode detectCycle(ListNode head) {
        ListNode slow = head, fast = head;
        while (fast != null && fast.next != null) {
            slow = slow.next;
            fast = fast.next.next;
            if (slow == fast) {                                                    // slow and fast met: a cycle exists somewhere
                ListNode ptr = head;
                while (ptr != slow) {                                                // both now move at the SAME speed (1 step)
                    ptr = ptr.next;
                    slow = slow.next;
                }
                return ptr;                                                           // they must meet exactly at the cycle's start
            }
        }
        return null;                                                                    // fast reached the end: no cycle
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(3, new ListNode(2, new ListNode(0, new ListNode(-4))));
        head.next.next.next.next = head.next;
        ListNode result = solution.detectCycle(head);
        System.out.println(result != null ? result.val : "null");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

ListNode* detectCycle(ListNode* head) {
    ListNode *slow = head, *fast = head;
    while (fast && fast->next) {
        slow = slow->next;
        fast = fast->next->next;
        if (slow == fast) {                                                        // slow and fast met: a cycle exists somewhere
            ListNode* ptr = head;
            while (ptr != slow) {                                                     // both now move at the SAME speed (1 step)
                ptr = ptr->next;
                slow = slow->next;
            }
            return ptr;                                                                // they must meet exactly at the cycle's start
        }
    }
    return nullptr;                                                                     // fast reached the end: no cycle
}

int main() {
    ListNode* head = new ListNode(3, new ListNode(2, new ListNode(0, new ListNode(-4))));
    head->next->next->next->next = head->next;
    ListNode* result = detectCycle(head);
    cout << (result ? to_string(result->val) : "null") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), both phases together still visit each node a bounded number of times.  
> **Space:** O(1) extra, only a few pointers are used.

### Why This Works

Let "a" be the distance from head to the cycle's start, "b" the distance from the cycle's start to the meeting point, and "c" the remaining distance around the cycle back to the start. When slow and fast first meet, slow has traveled (a + b), and fast has traveled (a + b + c + b), which is exactly double slow's distance. Solving that equation shows a = c (the distance from the ORIGINAL head to the cycle start equals the distance from the meeting point onward back to the start). That is precisely why resetting one pointer to the head and advancing both remaining pointers at equal speed causes them to meet exactly at the cycle's start.

| Case | What happens |
|---|---|
| Phase 1: fast reaches null | No cycle exists; return null immediately |
| Phase 1: slow and fast meet | A cycle exists; proceed to phase 2 to locate its start |
| Phase 2: pointer from head and slow meet | This meeting point is exactly the cycle's starting node |

### Code walkthrough

- Phase 1 is identical to the plain Linked List Cycle detection: slow advances 1 step, fast advances 2, checked for a meeting after each step.
- Phase 2 only begins once a meeting is confirmed; it resets exactly one of the two pointers to head, keeping the other at the meeting point.
- Both pointers in phase 2 move at the SAME speed (1 step), which is what makes the distance relationship (a = c) produce a guaranteed meeting at the cycle's start.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (visited set) | O(n) | O(n) | Tracks every visited node explicitly to find the first repeat |
| Optimized (two-phase Floyd's algorithm) | O(n) | O(1) extra | Detects the cycle, then locates its start using a proven distance relationship |

---

## 11. Key Takeaways

Floyd's cycle detection extends naturally into a second phase: once slow and fast meet, resetting one pointer to the head and advancing both at equal speed locates the exact cycle-start node, using no extra memory.

### Common mistakes

- Forgetting that phase 2 must advance BOTH pointers at the SAME speed (1 step each), not continuing the 1-vs-2 speed ratio from phase 1.
- Not handling the no-cycle case, where fast (or fast.next) becomes null before any meeting ever occurs.
- Assuming the meeting point from phase 1 IS the cycle's start, without running the required second phase.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Empty list | fast starts as null, the loop never executes, correctly returning null |
| No cycle at all | fast eventually reaches null, correctly returning null without running phase 2 |
| The entire list is one big cycle (tail connects back to the head itself) | The cycle's start is correctly identified as the head, since a = 0 in that case |

### Interview tips

- Being able to derive (or at least clearly explain) WHY the phase-2 reset works, using the a = c distance relationship, demonstrates a much deeper understanding than simply memorizing the two-phase steps.

> **If The Interviewer Says This, Think This**
> 
> "Find WHERE a cycle begins" (not just whether one exists) points toward extending Floyd's slow/fast detection with a second, equal-speed phase starting from the head.

### Interview Follow-up Questions

- How would you also determine the LENGTH of the cycle? Once slow and fast meet, keep one pointer fixed and advance the other until it returns to the same node, counting the steps taken.
- Can you prove the a = c distance relationship rather than just stating it? Walk through the algebra: fast's distance (a + b + c + b) equals 2 times slow's distance (a + b), which simplifies directly to a = c.
- How does this compare to the plain Linked List Cycle (detection only) problem? This is a direct two-phase extension of that same slow/fast pointer foundation.

### Pattern Connections

- A direct two-phase extension of the plain Linked List Cycle detection problem elsewhere in this category, reusing its exact slow/fast pointer foundation.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (two-phase Floyd's algorithm): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Two-phase Floyd's cycle detection (detect, then locate the start)
- **Core Idea:** After slow and fast meet, resetting one pointer to head and advancing both at equal speed meets exactly at the cycle's start, due to a proven distance relationship
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** The distance from the original head to the cycle's start always equals the remaining distance from the meeting point back around to that same start
- **Interview Difficulty:** Medium
- **One-line memory trick:** Meet once (detect), reset one pointer to head, meet again at equal speed (locate)

---

# Practice in the code editor

## Problem

Given the head of a linked list, return the node where the cycle begins. If there is no cycle, return null.

There is a cycle in a linked list if there is some node in the list that can be reached again by continuously following the next pointer. Internally, pos is used to denote the index of the node that the tail's next pointer is connected to (0-indexed). It is -1 if there is no cycle. Note that pos is not passed as a parameter, so the cycle has to be found by following the pointers.

Do not modify the linked list.

On this judge you report the node by its position: print the 0-indexed position (counted from the head of the original list) of the node where the cycle begins, or -1 if there is no cycle (instead of null).

Follow up: Can you solve it using O(1) (constant) memory?

Input format: The first line contains two integers n and pos, where n is the number of nodes and pos is the 0-indexed position of the node that the tail's next pointer connects to, or -1 if there is no cycle. The second line contains the n node values in order from the head, separated by spaces (it is empty when n is 0). The list is built from these values and the tail is linked to node pos before your code runs.

Output format: Print a single integer, the 0-indexed position of the node where the cycle begins, or -1 if the list has no cycle.

## Examples

**Example 1**

```
Input:  head = [3,2,0,-4], pos = 1
Output: 1
```

There is a cycle in the linked list, where the tail connects to the second node (index 1, value 2). Walking from the head, index 1 is the first node that is visited twice, so the cycle begins there.
**Example 2**

```
Input:  head = [1,2], pos = 0
Output: 0
```

There is a cycle in the linked list, where the tail connects to the first node, so the cycle begins at index 0.
**Example 3**

```
Input:  head = [1], pos = -1
Output: -1
```

There is no cycle in the linked list, so the answer is -1.

## Constraints

- `The number of nodes in the list is in the range [0, 10^4]`
- `-10^5 <= Node.val <= 10^5`
- `pos is -1 or a valid index in the linked list`

## Hints

<details><summary>Hint 1</summary>

First use slow/fast pointers (1 step vs 2 steps) to detect whether a cycle exists at all.

</details>

<details><summary>Hint 2</summary>

Once slow and fast meet, reset ONE pointer back to the head.

</details>

<details><summary>Hint 3</summary>

Advance both remaining pointers at the SAME speed (1 step each); they are guaranteed to meet again exactly at the cycle's starting node.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, pos;
    cin >> n >> pos;
    vector<int> values(n);
    for (int i = 0; i < n; i++) cin >> values[i];

    // Write your solution here.
    // Build the linked list from values, with the tail's next pointer
    // connecting back to index "pos" (or no cycle if pos == -1).
    // Print the index (0-based) of the node where the cycle begins,
    // or -1 if there is no cycle.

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
        int pos = sc.nextInt();
        int[] values = new int[n];
        for (int i = 0; i < n; i++) values[i] = sc.nextInt();

        // Write your solution here.
        // Build the linked list from values, with the tail's next pointer
        // connecting back to index "pos" (or no cycle if pos == -1).
        // Print the index (0-based) of the node where the cycle begins,
        // or -1 if there is no cycle.
    }
}

```

**python**

```python
def main():
    n, pos = map(int, input().split())
    values = list(map(int, input().split())) if n > 0 else []

    # Write your solution here.
    # Build the linked list from values, with the tail's next pointer
    # connecting back to index "pos" (or no cycle if pos == -1).
    # Print the index (0-based) of the node where the cycle begins,
    # or -1 if there is no cycle.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, pos] = data[0].split(' ').map(Number);
const values = n > 0 ? data[1].split(' ').map(Number) : [];

// Write your solution here.
// Build the linked list from values, with the tail's next pointer
// connecting back to index "pos" (or no cycle if pos == -1).
// Print the index (0-based) of the node where the cycle begins,
// or -1 if there is no cycle.

```

## Sample test cases

**Test 1**

Input:

```
4 1
3 2 0 -4
```

Expected output:

```
1
```
**Test 2**

Input:

```
2 0
1 2
```

Expected output:

```
0
```
**Test 3**

Input:

```
1 -1
1
```

Expected output:

```
-1
```

