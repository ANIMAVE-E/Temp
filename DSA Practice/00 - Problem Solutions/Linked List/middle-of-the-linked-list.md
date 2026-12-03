# Middle of the Linked List

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: counting the length first versus a single-pass slow/fast pointer technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/middle-of-the-linked-list  
Code editor: https://algorithmxlr8.io/solve-dsa/middle-of-the-linked-list

## 1. Problem Statement

Given the head of a singly linked list, return the middle node of the linked list. If there are two middle nodes (an even number of nodes), return the SECOND middle node.

![](../images/middle-of-the-linked-list/1785017727786-429548574.png)

*A fast pointer moving twice as fast as a slow pointer reaches the end exactly when slow reaches the middle*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list |
| Output | The middle node (or the second of two middle nodes, if the length is even) |
| Goal | Find the middle in a SINGLE pass, without first counting the list's length |
| Constraints | The number of nodes is in the range [1, 100]; 1 <= Node.val <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Need to find the middle of a linked list WITHOUT knowing its length in advance | The slow/fast (tortoise and hare) two-pointer technique, moving at a 1:2 speed ratio |
| A linked list can only be traversed forward, with no random access to "the middle" directly | Since fast covers exactly twice the distance of slow, slow naturally lands on the middle exactly when fast reaches the end |

---

## 3. Understand the Problem

Given the head of a linked list, find its middle node in a single pass, without first walking through to count the total number of nodes.

> **Analogy: Two Hikers on the Same Trail, One Twice as Fast**
> 
> Like sending two hikers down the same trail at the same time, one walking at normal pace and the other jogging at exactly twice that pace. By the time the faster hiker reaches the end of the trail, the slower hiker, having covered exactly half the total distance, must be standing right at the trail's midpoint.

![](../images/middle-of-the-linked-list/1785017729975-780033385.png)

*Fast always covers exactly double the distance slow does, landing slow precisely at the midpoint*

---

## 4. Understand with Examples

### Example: head = [1,2,3,4,5]

| Step | Result | Why |
|---|---|---|
| A list of 5 nodes has a single, unambiguous middle: the 3rd node | Middle node: 3 | With an odd number of nodes, there's exactly one middle position |
| Answer | [3,4,5] | The problem returns the node itself, so the rest of the list from that point onward is shown |

### Example: head = [1,2,3,4,5,6]

| Step | Result | Why |
|---|---|---|
| A list of 6 nodes has two middle candidates (3rd and 4th); the SECOND one is required | Middle node: 4 | The problem specifically asks for the second middle when there are two |
| Answer | [4,5,6] | Returning node 4 and everything after it |

---

## 5. How Should We Think?

Before walking through the list once just to count its length, then walking through it again to reach the halfway point, notice that a single coordinated pass with two pointers at different speeds can find the middle directly.

> 💡 **Building the Intuition**
> 
> Observation 1: If one pointer moves exactly twice as fast as another, starting from the same position, the faster pointer will always have covered exactly twice the distance of the slower one at any given moment.  
>   
> Observation 2: This means that by the time the fast pointer reaches the END of the list, the slow pointer must have covered exactly HALF that distance, landing it precisely at the middle.  
>   
> Observation 3: For an odd-length list, this naturally lands slow on the single true middle node. For an even-length list, this specific loop condition (checking fast AND fast.next both exist) naturally lands slow on the SECOND of the two middle nodes, matching the problem's required tie-breaking rule.  
>   
> Observation 4: No separate length-counting pass is ever needed, since the fast pointer's progress toward the end IS the signal for when slow has reached the middle.  
>   
> Recognizing that a 1:2 speed ratio between two pointers directly finds the halfway point in a single pass is the same fundamental insight behind Floyd's cycle detection, just applied here to find a MIDPOINT instead of detecting a cycle.

This is the classic slow/fast pointer technique, the same fundamental idea as Floyd's cycle detection, applied here to locate the middle of the list in a single pass.

---

## 6. Brute Force Solution

First walk through the entire list once to count its length, then walk through it again to reach the halfway point.

### Step by step algorithm

- Walk through the list once, counting the total number of nodes.
- Walk through the list a second time, advancing exactly (length // 2) steps from the head to reach the correct middle node.

**python**

```python
def middle_node(head):
    length = 0
    node = head
    while node:
        length += 1                                                        # first pass: count the total number of nodes
        node = node.next
    node = head
    for _ in range(length // 2):                                           # second pass: walk exactly halfway to reach the middle
        node = node.next
    return node


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(3, ListNode(4, ListNode(5)))))
    result = middle_node(head)
    values = []
    while result:
        values.append(result.val)
        result = result.next
    print(values)
```

**java**

```java
import java.util.*;

public class Main {
    ListNode middleNode(ListNode head) {
        int length = 0;
        for (ListNode node = head; node != null; node = node.next) length++;       // first pass: count the total number of nodes
        ListNode node = head;
        for (int i = 0; i < length / 2; i++) node = node.next;                      // second pass: walk exactly halfway to reach the middle
        return node;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
        ListNode result = solution.middleNode(head);
        StringBuilder sb = new StringBuilder();
        while (result != null) { sb.append(result.val).append(" "); result = result.next; }
        System.out.println(sb.toString().trim());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

ListNode* middleNode(ListNode* head) {
    int length = 0;
    for (ListNode* node = head; node; node = node->next) length++;               // first pass: count the total number of nodes
    ListNode* node = head;
    for (int i = 0; i < length / 2; i++) node = node->next;                        // second pass: walk exactly halfway to reach the middle
    return node;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
    ListNode* result = middleNode(head);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The first pass counts nodes without modifying anything, purely to determine the list's total length.
- Integer division (length // 2) correctly identifies the SECOND middle node for even-length lists, matching the problem's requirement.
- The second pass walks exactly that many steps from the head to land precisely on the correct middle node.

---

## 7. Analyze the Brute Force

The list length is correctly counted, and the middle node is correctly reached by walking exactly halfway, so the answer is always accurate.

> **Time and Space Complexity**
> 
> **Time:** O(n), across two separate passes through the list (though still linear overall).  
> **Space:** O(1) extra.

**Limitation:** requiring two separate passes through the list (one to count, one to walk halfway) ignores that a single coordinated pass, using two pointers moving at different speeds, can find the exact same middle node directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force needs two separate passes. Instead, use two pointers, slow and fast, both starting at head. Advance slow by 1 node and fast by 2 nodes at each step, as long as fast and fast.next both exist. The moment fast can no longer advance (having reached or passed the end), slow has landed exactly on the middle node, in a single combined pass.

Initialize slow and fast to head. While fast is not null and fast.next is not null, advance slow by 1 node and fast by 2 nodes. Return slow once the loop ends.

---

## 9. Optimized Solution

Advance a slow pointer by 1 and a fast pointer by 2 each step; slow lands on the middle exactly when fast reaches the end.

### Dry run for head = [1,2,3,4,5,6]

| Step | slow (after advancing 1) | fast (after advancing 2) | Loop continues? |
|---|---|---|---|
| 1 | 2 | 3 | Yes (fast and fast.next exist) |
| 2 | 3 | 5 | Yes (fast and fast.next exist) |
| 3 | 4 | null | No (fast is now null); loop ends |

> **Final answer**
> 
> slow ends at node 4, matching the expected second-middle-node answer for this even-length list.

**python**

```python
def middle_node(head):
    slow = head
    fast = head
    while fast and fast.next:
        slow = slow.next                                                   # slow advances 1 node per step
        fast = fast.next.next                                              # fast advances 2 nodes per step
    return slow                                                            # once fast reaches the end, slow sits at the middle


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(3, ListNode(4, ListNode(5, ListNode(6))))))
    result = middle_node(head)
    values = []
    while result:
        values.append(result.val)
        result = result.next
    print(values)
```

**java**

```java
import java.util.*;

public class Main {
    ListNode middleNode(ListNode head) {
        ListNode slow = head;
        ListNode fast = head;
        while (fast != null && fast.next != null) {
            slow = slow.next;                                                     // slow advances 1 node per step
            fast = fast.next.next;                                                // fast advances 2 nodes per step
        }
        return slow;                                                                // once fast reaches the end, slow sits at the middle
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5, new ListNode(6))))));
        ListNode result = solution.middleNode(head);
        StringBuilder sb = new StringBuilder();
        while (result != null) { sb.append(result.val).append(" "); result = result.next; }
        System.out.println(sb.toString().trim());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

ListNode* middleNode(ListNode* head) {
    ListNode* slow = head;
    ListNode* fast = head;
    while (fast && fast->next) {
        slow = slow->next;                                                      // slow advances 1 node per step
        fast = fast->next->next;                                                // fast advances 2 nodes per step
    }
    return slow;                                                                  // once fast reaches the end, slow sits at the middle
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5, new ListNode(6))))));
    ListNode* result = middleNode(head);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single combined pass through the list.  
> **Space:** O(1) extra, using only the 2 pointer variables.

### Why This Works

Since fast always covers exactly twice the number of nodes that slow does (moving 2 versus 1 per step, starting together), by the time fast has traversed the full length of the list, slow must have traversed exactly half that length, landing it precisely at the middle. The specific loop condition (checking both fast and fast.next) naturally produces the SECOND middle node for even-length lists, matching this problem's exact tie-breaking requirement, without any extra special-case logic needed.

| Case | What happens |
|---|---|
| List has an odd number of nodes | fast exactly reaches the last node when the loop ends, and slow sits at the single true middle |
| List has an even number of nodes | fast becomes null exactly when slow reaches the SECOND of the two middle nodes |

### Code walkthrough

- Both pointers start at head, requiring no special initialization for short lists.
- The loop condition (fast != null && fast.next != null) safely allows fast to advance by 2 without ever dereferencing a null pointer.
- The function returns slow directly, since by the time the loop naturally ends, slow already holds the correct middle node.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (count length, then walk halfway) | O(n) | O(1) extra | Requires two separate passes through the list |
| Optimized (slow/fast pointers) | O(n) | O(1) extra | A single combined pass finds the middle directly |

---

## 11. Key Takeaways

The slow/fast pointer technique, moving at a 1:2 speed ratio, is a broadly reusable way to find the midpoint of a linked list in a single pass, the same fundamental mechanism behind Floyd's cycle detection.

### Common mistakes

- Using a wrong loop condition (e.g., only checking fast != null, not fast.next != null), which can cause a null pointer dereference when advancing fast by 2.
- Counting the list length first and then walking halfway in a separate pass, missing the opportunity to combine both into one single pass.
- Getting the "which middle node for even length" tie-break backward, returning the first middle instead of the required second one.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| List has exactly 1 node | The loop never executes (fast.next is null immediately); slow correctly stays at that single node |
| List has exactly 2 nodes | The loop executes once; slow lands on the second node, matching the "second middle" rule |
| List has a large number of nodes | The technique scales linearly, with no need for any length pre-computation |

### Interview tips

- Explicitly connect this technique to Linked List Cycle's Floyd's algorithm, since both rely on the exact same "fast covers twice the distance of slow" mechanism, just applied to different goals (finding a midpoint here, versus detecting a cycle there).

> **If The Interviewer Says This, Think This**
> 
> "Find the middle of a linked list in a single pass" points directly to the slow/fast pointer technique, moving at a 1:2 speed ratio.

### Interview Follow-up Questions

- How would you modify this to return the FIRST middle node instead, for even-length lists? Change the loop condition to stop one step earlier (e.g., checking fast.next and fast.next.next before advancing), shifting where slow ends up.
- How would you find the middle of a list that might also contain a cycle? Floyd's cycle detection would need to run first to confirm no cycle exists (or determine its length), since a genuinely cyclic list has no well-defined "middle" in the traditional sense.
- How would you delete the middle node instead of just finding it? Track one additional pointer (the node just before slow) as the traversal proceeds, so its next pointer can be adjusted to skip over the middle node once found.

### Pattern Connections

- The same slow/fast pointer mechanism as Linked List Cycle's Floyd's algorithm, applied here to locate a midpoint instead of detecting a loop; also a common building block within Palindrome Linked List and Sort List elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(n) time (two passes), O(1) space.  
> Optimized (slow/fast pointers): O(n) time (one pass), O(1) space.

---

## 12. Final Summary

- **Pattern:** Slow/fast pointer technique, moving at a 1:2 speed ratio
- **Core Idea:** By the time the fast pointer reaches the end, the slow pointer has covered exactly half the distance, landing precisely at the middle
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** A 1:2 speed ratio between two pointers finds the midpoint in a single pass, without ever needing to know the list's length in advance
- **Interview Difficulty:** Easy
- **One-line memory trick:** slow moves 1, fast moves 2; when fast hits the end, slow is at the middle

---

# Practice in the code editor

## Problem

Given the head of a singly linked list, return the middle node of the linked list.

If there are two middle nodes, return the second middle node.

For a list with n nodes numbered from 1, the middle node is node number floor(n / 2) + 1. So a list of 5 nodes returns node 3, and a list of 6 nodes returns node 4. Returning a node means returning the rest of the list starting at that node.

Input format: the first line contains an integer n, the number of nodes. The second line contains the n node values in order from head to tail, separated by spaces.

Output format: print the values of the list starting from the middle node through the end of the list, on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  head = [1,2,3,4,5]
Output: [3,4,5]
```

The middle node of the list is node 3, so the list printed from there is 3 4 5.
**Example 2**

```
Input:  head = [1,2,3,4,5,6]
Output: [4,5,6]
```

Since the list has two middle nodes with values 3 and 4, we return the second one, so the list printed from there is 4 5 6.

## Constraints

- `The number of nodes in the list is in the range [1, 100]`
- `1 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

Use two pointers, slow and fast, both starting at the head.

</details>

<details><summary>Hint 2</summary>

Advance slow by 1 node and fast by 2 nodes at each step, as long as fast and fast.next both exist.

</details>

<details><summary>Hint 3</summary>

The moment fast can no longer advance, slow has landed exactly on the middle node (the second middle, for even-length lists).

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
    // Build the linked list from values, find its middle node (the
    // second of two middles if the length is even), and print the
    // middle node onward, space-separated.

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
        // Build the linked list from values, find its middle node (the
        // second of two middles if the length is even), and print the
        // middle node onward, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split()))

    # Write your solution here.
    # Build the linked list from values, find its middle node (the
    # second of two middles if the length is even), and print the
    # middle node onward, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const values = data[1].split(' ').map(Number);

// Write your solution here.
// Build the linked list from values, find its middle node (the
// second of two middles if the length is even), and print the
// middle node onward, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
5
1 2 3 4 5
```

Expected output:

```
3 4 5
```
**Test 2**

Input:

```
6
1 2 3 4 5 6
```

Expected output:

```
4 5 6
```

