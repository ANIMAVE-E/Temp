# Reverse Linked List II

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: extracting values and rebuilding versus an in-place fixed-anchor move-to-front reversal of just the target sub-range.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reverse-linked-list-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/reverse-linked-list-ii

## 1. Problem Statement

Given the head of a singly linked list, and two integers **left** and **right** (with left <= right), reverse only the nodes from position left to position right (1-indexed), and return the head of the modified list.

![](../images/reverse-linked-list-ii/1785019583407-53656871.png)

*Repeatedly pull the node right after the fixed "curr" pointer to the front of the sub-range*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list, and integers left and right (1-indexed positions) |
| Output | The head of the list, with only the nodes from position left to right reversed |
| Goal | Reverse just the specified sub-range in a single pass, without disturbing the nodes before or after it |
| Constraints | The number of nodes is in the range [1, 500]; -500 <= Node.val <= 500; 1 <= left <= right <= number of nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only a SUB-RANGE of the list needs reversing, not the whole thing | The standard full-list reversal technique needs to be adapted to operate only within a bounded window, carefully reconnecting the boundaries afterward |
| The reversed portion needs to reconnect correctly to the untouched parts before and after it | Track a fixed "prev" pointer (just before the sub-range) throughout, so its next pointer can be updated to reflect the new sub-range order |

---

## 3. Understand the Problem

Given a linked list and two positions left and right, reverse only the nodes between those two positions (inclusive), leaving every other node exactly where it was.

> **Analogy: Reversing Only One Section of a Line of People**
> 
> Like having a line of people and being asked to reverse the order of just one contiguous SECTION of the line (say, positions 2 through 4), while everyone before and after that section stays exactly where they are. Repeatedly picking up the person right after a fixed "anchor" point and moving them to the very front of the section being reversed, one at a time, achieves the reversal of just that section without disturbing anyone outside it.

![](../images/reverse-linked-list-ii/1785019585216-441982399.png)

*The fixed prev pointer anchors the sub-range; each iteration moves one more node to the front of it*

---

## 4. Understand with Examples

### Example: head = [1,2,3,4,5], left = 2, right = 4

| Step | Result | Why |
|---|---|---|
| Nodes at positions 2, 3, 4 (values 2, 3, 4) get reversed to 4, 3, 2; positions 1 and 5 (values 1 and 5) stay untouched | Reversed sub-range: [4,3,2] | Only the specified positions are affected |
| Answer | [1,4,3,2,5] | The full list with just that middle section reversed |

### Example: head = [5], left = 1, right = 1

| Step | Result | Why |
|---|---|---|
| A sub-range of a single node has nothing to actually reverse | The list stays unchanged | Reversing a single-element range trivially produces the same range |
| Answer | [5] | The list is returned unchanged |

---

## 5. How Should We Think?

Before reversing the whole list and then trying to patch the untouched portions back in afterward, notice that a fixed "anchor" pointer, combined with repeatedly moving one node at a time to the front of the target range, reverses just that range directly.

> 💡 **Building the Intuition**
> 
> Observation 1: Walking to the node just BEFORE position left (call it prev) gives a fixed anchor point whose next pointer needs to end up pointing at the NEW first node of the reversed sub-range.  
>   
> Observation 2: The node originally AT position left (call it curr) will end up as the LAST node of the reversed sub-range, so it can stay fixed in place while everything after it, up to position right, gets moved in front of it one at a time.  
>   
> Observation 3: At each step, the node immediately after curr is detached and re-inserted immediately after prev (at the front of the currently-reversed portion), which is exactly the effect of moving it to the front.  
>   
> Observation 4: Repeating this detach-and-reinsert step exactly (right - left) times completes the reversal of the entire sub-range, with prev.next always correctly pointing at the current front of the (growing) reversed portion.  
>   
> Recognizing that curr can stay FIXED as the sub-range's tail, while nodes are individually detached and moved to the front, avoids needing to reverse the sub-range separately and then reconnect both boundaries afterward.

This is a variation of iterative reversal specifically adapted for a bounded sub-range: a fixed anchor (prev) and a fixed tail (curr), with nodes individually moved to the front of the range one at a time.

---

## 6. Brute Force Solution

Extract every value into a plain array, reverse just the specified sub-range of the array, then rebuild an entirely new linked list from the modified values.

### Step by step algorithm

- Walk through the list, collecting every value into an array.
- Reverse only the sub-array corresponding to positions left through right, then build a brand new linked list from the modified array.

**python**

```python
def reverse_between(head, left, right):
    values = []
    node = head
    while node:
        values.append(node.val)                                            # collect every value into a plain array
        node = node.next
    values[left - 1:right] = reversed(values[left - 1:right])              # reverse only the specified sub-range
    dummy = ListNode(0)
    cur = dummy
    for v in values:
        cur.next = ListNode(v)                                             # rebuild a brand new list from the modified values
        cur = cur.next
    return dummy.next


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(3, ListNode(4, ListNode(5)))))
    result = reverse_between(head, 2, 4)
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
    ListNode reverseBetween(ListNode head, int left, int right) {
        List<Integer> values = new ArrayList<>();
        for (ListNode node = head; node != null; node = node.next) values.add(node.val);   // collect every value into a plain list
        Collections.reverse(values.subList(left - 1, right));                                // reverse only the specified sub-range
        ListNode dummy = new ListNode(0);
        ListNode cur = dummy;
        for (int v : values) {
            cur.next = new ListNode(v);                                                        // rebuild a brand new list from the modified values
            cur = cur.next;
        }
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
        ListNode result = solution.reverseBetween(head, 2, 4);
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

ListNode* reverseBetween(ListNode* head, int left, int right) {
    vector<int> values;
    for (ListNode* node = head; node; node = node->next) values.push_back(node->val);     // collect every value into a plain vector
    reverse(values.begin() + (left - 1), values.begin() + right);                            // reverse only the specified sub-range
    ListNode* dummy = new ListNode(0);
    ListNode* cur = dummy;
    for (int v : values) {
        cur->next = new ListNode(v);                                                           // rebuild a brand new list from the modified values
        cur = cur->next;
    }
    return dummy->next;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
    ListNode* result = reverseBetween(head, 2, 4);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Values are collected first, since reversing a specific sub-range is trivial with array slicing, but awkward directly on a singly linked list.
- Only the sub-array from index (left-1) to (right-1) is reversed, using 0-indexed array positions corresponding to the 1-indexed problem positions.
- A brand new linked list is built from the modified values, since this brute force does not reuse any of the original nodes.

---

## 7. Analyze the Brute Force

The specified sub-range is correctly identified and reversed, so the resulting list is always accurate.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to collect values plus one pass to rebuild.  
> **Space:** O(n), for the intermediate array and the entirely new set of nodes created.

**Limitation:** extracting values and creating brand new nodes ignores that the EXISTING nodes can simply be re-linked in place, reversing just the specified sub-range directly with O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds an entirely new list. Instead, walk to the node just before position left (prev), then keep curr fixed at position left itself (which becomes the sub-range's tail). Repeatedly detach the node right after curr and re-insert it immediately after prev, effectively moving it to the front of the currently-reversed portion. Repeating this exactly (right - left) times reverses the entire sub-range in place.

Use a dummy head. Walk prev forward (left - 1) times to reach the node just before the sub-range. Set curr to prev.next. Repeat (right - left) times: detach curr.next (call it next), set curr.next to next.next, set next.next to prev.next, and set prev.next to next. Return dummy.next.

---

## 9. Optimized Solution

Keep prev and curr fixed as anchors, repeatedly moving the node right after curr to the front of the sub-range.

### Dry run for head = [1,2,3,4,5], left = 2, right = 4

| Step | Action | List so far |
|---|---|---|
| Setup | prev = node valued 1 (just before position 2); curr = node valued 2 (position 2, the future tail) | [1,2,3,4,5] |
| Iteration 1 | Detach node valued 3 (curr.next), insert it right after prev | [1,3,2,4,5] |
| Iteration 2 | Detach node valued 4 (curr.next, since curr is still at 2), insert it right after prev | [1,4,3,2,5] |

> **Final answer**
> 
> After 2 iterations (right - left = 4 - 2 = 2), the list is [1,4,3,2,5], matching the expected result.

**python**

```python
def reverse_between(head, left, right):
    dummy = ListNode(0, head)
    prev = dummy
    for _ in range(left - 1):
        prev = prev.next                                                   # walk to the node just before the sub-range begins

    curr = prev.next                                                       # curr stays fixed as the sub-range's (shrinking) tail
    for _ in range(right - left):
        next_node = curr.next
        curr.next = next_node.next                                        # detach the node right after curr
        next_node.next = prev.next                                        # insert it at the very front of the sub-range
        prev.next = next_node
    return dummy.next


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(3, ListNode(4, ListNode(5)))))
    result = reverse_between(head, 2, 4)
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
    ListNode reverseBetween(ListNode head, int left, int right) {
        ListNode dummy = new ListNode(0, head);
        ListNode prev = dummy;
        for (int i = 0; i < left - 1; i++) {
            prev = prev.next;                                                       // walk to the node just before the sub-range begins
        }

        ListNode curr = prev.next;                                                   // curr stays fixed as the sub-range's (shrinking) tail
        for (int i = 0; i < right - left; i++) {
            ListNode next = curr.next;
            curr.next = next.next;                                                     // detach the node right after curr
            next.next = prev.next;                                                     // insert it at the very front of the sub-range
            prev.next = next;
        }
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
        ListNode result = solution.reverseBetween(head, 2, 4);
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

ListNode* reverseBetween(ListNode* head, int left, int right) {
    ListNode dummy(0, head);
    ListNode* prev = &dummy;
    for (int i = 0; i < left - 1; i++) {
        prev = prev->next;                                                         // walk to the node just before the sub-range begins
    }

    ListNode* curr = prev->next;                                                     // curr stays fixed as the sub-range's (shrinking) tail
    for (int i = 0; i < right - left; i++) {
        ListNode* next = curr->next;
        curr->next = next->next;                                                       // detach the node right after curr
        next->next = prev->next;                                                       // insert it at the very front of the sub-range
        prev->next = next;
    }
    return dummy.next;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
    ListNode* result = reverseBetween(head, 2, 4);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass to reach the sub-range plus a bounded number of steps to reverse it.  
> **Space:** O(1) extra, reusing the existing nodes.

### Why This Works

curr, fixed at the original position-left node, correctly ends up as the LAST node of the reversed sub-range, since it never moves while every node originally after it gets pulled in front of it one at a time. prev.next always points to whatever is currently the FRONT of the (partially) reversed sub-range, so each new node inserted right after prev correctly becomes the new front. After exactly (right - left) iterations, every node from left+1 to right has been moved to the front in reverse order, completing the reversal, with prev and curr correctly bounding the untouched parts of the list on either side.

| Case | What happens |
|---|---|
| Each iteration | The node right after curr is detached and re-inserted immediately after prev, becoming the new front of the reversed portion |
| After (right - left) iterations | The entire sub-range from left to right has been reversed in place |

### Code walkthrough

- The dummy head lets prev correctly walk to "the node before position left" even when left is 1 (meaning the reversal starts at the true head).
- curr never moves during the reversal loop, correctly ending up as the tail of the reversed sub-range.
- The three-line detach-and-reinsert sequence (curr.next = next.next; next.next = prev.next; prev.next = next) must happen in exactly this order to avoid losing track of any pointer.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (extract, reverse sub-array, rebuild) | O(n) | O(n) | Creates an entirely new set of nodes from the modified values |
| Optimized (fixed anchor, move-to-front reversal) | O(n) | O(1) extra | Reuses existing nodes, reversing just the specified sub-range directly |

---

## 11. Key Takeaways

Reversing only a bounded sub-range of a linked list can be done in place by keeping a fixed anchor just before the range and a fixed tail at the range's original start, repeatedly moving each subsequent node to the front of the range.

### Common mistakes

- Getting the three-line pointer reassignment out of order, which can lose track of part of the list entirely.
- Off-by-one errors in the number of iterations (right - left) or in walking prev to the correct starting position (left - 1 steps).
- Forgetting the dummy head, which would require awkward special-case logic when left = 1 (reversing starting from the true head).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| left equals right | No actual reversal occurs (the loop runs 0 times), leaving the list unchanged |
| left = 1 (the sub-range starts at the true head) | The dummy head correctly allows prev to "precede" the true head |
| right equals the list's full length | The sub-range extends all the way to the true tail, correctly handled by the same logic |

### Interview tips

- Explicitly describe the "fixed anchor, fixed tail, move-to-front" mental model before coding, since walking through why curr never moves (while everything after it does) is exactly the insight this problem is testing.

> **If The Interviewer Says This, Think This**
> 
> "Reverse only a SUB-RANGE of a linked list" points toward a fixed anchor pointer just before the range, combined with repeatedly moving each subsequent node to the front of the range, rather than reversing the whole list.

### Interview Follow-up Questions

- How would you extend this to reverse the list in groups of k, repeated across the WHOLE list? This becomes Reverse Nodes in k-Group, applying this same sub-range reversal technique repeatedly, once per group.
- How would you verify your solution handles left = 1 correctly? Trace through an example where the dummy head's role (letting prev "exist" before the true head) is essential, confirming no special-casing is needed.
- What if the list were doubly linked instead? The same core technique still applies, though each node's "previous" pointer would also need updating to remain consistent throughout the reversal.

### Pattern Connections

- A bounded-range variation of Reverse Linked List's core reversal technique, directly extended (and applied repeatedly) in Reverse Nodes in k-Group elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (fixed anchor, move-to-front reversal): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Fixed anchor (prev) and fixed tail (curr), repeatedly moving each subsequent node to the front of the sub-range
- **Core Idea:** curr stays fixed as the sub-range's eventual tail; each iteration detaches the next node and re-inserts it right after the fixed anchor
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** The node originally at position left never moves; it becomes the reversed sub-range's tail while everything after it is moved to the front one at a time
- **Interview Difficulty:** Medium
- **One-line memory trick:** next=curr.next; curr.next=next.next; next.next=prev.next; prev.next=next, repeated (right-left) times

---

# Practice in the code editor

## Problem

Given the head of a singly linked list and two integers left and right where left <= right, reverse the nodes of the list from position left to position right, and return the reversed list.

Positions are 1-indexed: the head is position 1. Only the nodes at positions left, left + 1, ..., right change their order; the nodes before position left and after position right stay where they are, and the reversed part is linked back between them. When left equals right nothing changes. When left is 1 the head of the list changes.

Follow up: could you do it in one pass? A dummy node before the head lets you treat left = 1 like any other position.

Input format: the first line contains three integers n, left and right, where n is the number of nodes. The second line contains the n node values from head to tail, separated by spaces.

Output format: print the values of the resulting list from head to tail on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  head = [1,2,3,4,5], left = 2, right = 4
Output: [1,4,3,2,5]
```

Positions 2 to 4 hold 2, 3, 4. Reversed they become 4, 3, 2, while 1 and 5 stay in place, giving 1 -> 4 -> 3 -> 2 -> 5.
**Example 2**

```
Input:  head = [5], left = 1, right = 1
Output: [5]
```

The range contains a single node, so the list is unchanged.
**Example 3**

```
Input:  head = [1,2,3,4,5], left = 1, right = 5
Output: [5,4,3,2,1]
```

The range covers the whole list, so the entire list is reversed and 5 becomes the head.

## Constraints

- `The number of nodes in the list is n`
- `1 <= n <= 500`
- `-500 <= Node.val <= 500`
- `1 <= left <= right <= n`

## Hints

<details><summary>Hint 1</summary>

Use a dummy head, and walk a 'prev' pointer to the node just before position left.

</details>

<details><summary>Hint 2</summary>

Let 'curr' stay fixed at position left; it will end up as the tail of the reversed sub-range.

</details>

<details><summary>Hint 3</summary>

Repeat (right - left) times: detach the node right after curr, and re-insert it immediately after prev.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, left, right;
    cin >> n >> left >> right;
    vector<int> values(n);
    for (int i = 0; i < n; i++) cin >> values[i];

    // Write your solution here.
    // Build the linked list from values, reverse only the nodes from
    // position left to right (1-indexed), and print the resulting list
    // space-separated.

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
        int left = sc.nextInt();
        int right = sc.nextInt();
        int[] values = new int[n];
        for (int i = 0; i < n; i++) values[i] = sc.nextInt();

        // Write your solution here.
        // Build the linked list from values, reverse only the nodes from
        // position left to right (1-indexed), and print the resulting list
        // space-separated.
    }
}

```

**python**

```python
def main():
    n, left, right = map(int, input().split())
    values = list(map(int, input().split()))

    # Write your solution here.
    # Build the linked list from values, reverse only the nodes from
    # position left to right (1-indexed), and print the resulting list
    # space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, left, right] = data[0].split(' ').map(Number);
const values = data[1].split(' ').map(Number);

// Write your solution here.
// Build the linked list from values, reverse only the nodes from
// position left to right (1-indexed), and print the resulting list
// space-separated.

```

## Sample test cases

**Test 1**

Input:

```
5 2 4
1 2 3 4 5
```

Expected output:

```
1 4 3 2 5
```
**Test 2**

Input:

```
1 1 1
5
```

Expected output:

```
5
```
**Test 3**

Input:

```
5 1 5
1 2 3 4 5
```

Expected output:

```
5 4 3 2 1
```

