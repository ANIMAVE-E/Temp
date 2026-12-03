# Delete Node in a Linked List

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: linked-list · Category: Linked List

> A distinctive constraint (no head access) rules out every conventional deletion approach; the only technique is to make the target node impersonate its successor.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/delete-node-in-a-linked-list  
Code editor: https://algorithmxlr8.io/solve-dsa/delete-node-in-a-linked-list

## 1. Problem Statement

There is a singly linked list, and you are given ONLY access to a specific **node** to be deleted (NOT access to the head of the list). It is guaranteed that this node is not the last node (the tail) in the list. Delete this node from the list, given only this direct access to it.

![](../images/delete-node-in-a-linked-list/1785018639473-63955940.png)

*Copy the next node's value into the target, then bypass the (now duplicated) next node*

| Aspect | Detail |
|---|---|
| Input | Direct access to a single node within a linked list (NOT the list's head, and NOT its tail) |
| Output | The list, with that specific node effectively removed |
| Goal | Delete the node WITHOUT access to the head or any way to find the preceding node |
| Constraints | The number of nodes is in the range [2, 1000]; -1000 <= Node.val <= 1000; the node to delete is not the tail node |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| No access to the head, or to the node BEFORE the target, is given | A traditional deletion (redirecting the PREVIOUS node's pointer) is impossible; a completely different trick is needed |
| The node to delete is guaranteed NOT to be the last node | This guarantee ensures the target always HAS a next node whose value and connections can be "borrowed" |
| Only the target node itself can be modified directly | Overwrite the target's own value and next pointer using information from the node AFTER it, effectively making the target "become" its successor |

---

## 3. Understand the Problem

Given direct access to a node within a linked list (but no access to the head or any preceding node), remove that specific node from the list.

> **Analogy: Erasing Yourself From a Line by Becoming the Person Behind You**
> 
> Like being stuck in the middle of a line of people with no way to tell the person in front of you to skip past you (since you don't know who they are or have any way to reach them). Instead, you simply take on the identity and place of the person directly BEHIND you (copying their name badge and their spot in line), and that person quietly steps out of the line; from everyone else's perspective, the line looks exactly as if the ORIGINAL you had been removed instead.

![](../images/delete-node-in-a-linked-list/1785018641211-804003773.png)

*The target impersonates its successor, then bypasses it, achieving the same visible effect as a normal deletion*

---

## 4. Understand with Examples

### Example: list = [4,5,1,9], delete the node with value 5

| Step | Result | Why |
|---|---|---|
| Copy the next node's value (1) into the target node (previously 5); bypass the next node (skip directly to 9) | The node valued 5 becomes valued 1, and its next pointer now points to 9 | The target node has effectively "become" what used to be the node after it |
| Answer | [4,1,9] | From the outside, the list looks exactly as if the original node valued 5 had been removed directly |

### Example: list = [4,5,1,9], delete the node with value 1

| Step | Result | Why |
|---|---|---|
| Copy the next node's value (9) into the target node (previously 1); bypass the next node (there's nothing after 9, so next becomes null) | The node valued 1 becomes valued 9, with its next pointer set to null | The target node has effectively "become" the last node, and the true last node is discarded |
| Answer | [4,5,9] | From the outside, the list looks exactly as if the original node valued 1 had been removed directly |

---

## 5. How Should We Think?

Since a normal deletion (redirecting the previous node's next pointer) is impossible without access to that previous node, the trick is to make the target node itself disappear by having it impersonate the node right after it instead.

> 💡 **Building the Intuition**
> 
> Observation 1: A linked list node is fully defined by exactly two things: its value, and its next pointer. If both of these can be changed to make the target node INDISTINGUISHABLE from its successor, the effect (from outside) is exactly as if the target had been removed and its successor took its place.  
>   
> Observation 2: Copying the next node's value directly into the target node makes the target node now "read" as if it always held that value.  
>   
> Observation 3: Setting the target node's next pointer to skip past the (now redundant) next node removes that duplicate node from the chain entirely, since nothing points to it anymore.  
>   
> Observation 4: The guarantee that the target is never the tail node is essential here, since this trick specifically requires a "next" node to borrow information from; without one, there would be nothing to copy.  
>   
> Recognizing that "deleting a node" can be reframed as "making this node BECOME its successor, then discard the true successor" is the clever reversal of perspective that solves this otherwise seemingly impossible problem.

This is a distinctive technique specific to this exact constraint: since the previous node can't be reached, the target node is instead transformed into a copy of its successor, and the true successor is discarded.

---

## 6. Brute Force Solution

There is no meaningful brute force alternative here: the problem's core constraint (no access to the head or the previous node) rules out every standard deletion technique, which all fundamentally require redirecting the PRECEDING node's pointer. The single valid technique is the "impersonate the successor" trick shown directly in the optimized solution below.

### Step by step algorithm

- There is no alternative algorithm to compare against here; every standard linked list deletion technique requires access to the node before the target, which this problem explicitly withholds.

**python**

```python
# Not applicable here: this problem specifically forbids access to the
# list's head, so techniques requiring a previous-node pointer (which
# would normally need traversal from head) cannot be used at all.
# There is no meaningful "brute force" alternative; the single valid
# technique is shown directly as the optimized solution below.


if __name__ == "__main__":
    print("No brute force applies to this specific constraint; see the optimized solution.")
```

**java**

```java
import java.util.*;

public class Main {
    // Not applicable here: this problem specifically forbids access to the
    // list's head, so techniques requiring a previous-node pointer (which
    // would normally need traversal from head) cannot be used at all.
    // There is no meaningful "brute force" alternative; the single valid
    // technique is shown directly as the optimized solution below.

    public static void main(String[] args) {
        System.out.println("No brute force applies to this specific constraint; see the optimized solution.");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

// Not applicable here: this problem specifically forbids access to the
// list's head, so techniques requiring a previous-node pointer (which
// would normally need traversal from head) cannot be used at all.
// There is no meaningful "brute force" alternative; the single valid
// technique is shown directly as the optimized solution below.

int main() {
    cout << "No brute force applies to this specific constraint; see the optimized solution." << endl;
    return 0;
}
```

### Why the code is written this way

- This section is intentionally a placeholder, since the problem's unique constraint (no head access) eliminates every conventional deletion approach before any comparison could even be made.

---

## 7. Analyze the Brute Force

Since no valid brute force technique exists under this problem's specific constraints, this analysis section does not apply; proceed directly to the single correct technique below.

> **Time and Space Complexity**
> 
> Not applicable, since no alternative technique exists to compare against under this problem's constraints.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since redirecting a preceding node's pointer is impossible without access to it, the only viable approach is to transform the target node into an indistinguishable copy of its successor, then discard the true successor. Copy node.next.val into node.val, then set node.next to node.next.next, bypassing the (now redundant) successor entirely.

Set node.val to node.next.val (copying the successor's value into the target). Set node.next to node.next.next (bypassing the successor, removing it from the chain).

---

## 9. Optimized Solution

Copy the next node's value into the target, then bypass that next node, effectively deleting the target from the list's perspective.

### Dry run for list = [4,5,1,9], target = the node valued 5

| Step | Action | Target node's state | List (conceptually) |
|---|---|---|---|
| 1 | node.val = node.next.val (copy 1 into the target) | val: 5 -> 1 | [4,1,1,9] (target and its old successor briefly appear duplicated) |
| 2 | node.next = node.next.next (bypass the old successor) | next: skips the duplicate, now points to 9 | [4,1,9] (the duplicate is no longer reachable at all) |

> **Final answer**
> 
> The list, viewed from its head, now reads [4,1,9], exactly as if the original node valued 5 had been directly removed.

**python**

```python
def delete_node(node):
    node.val = node.next.val                                                # impersonate the next node by copying its value in
    node.next = node.next.next                                              # then bypass that now-duplicated next node entirely


if __name__ == "__main__":
    n4 = ListNode(9)
    n3 = ListNode(1, n4)
    n2 = ListNode(5, n3)
    n1 = ListNode(4, n2)
    delete_node(n2)
    values = []
    node = n1
    while node:
        values.append(node.val)
        node = node.next
    print(values)
```

**java**

```java
import java.util.*;

public class Main {
    void deleteNode(ListNode node) {
        node.val = node.next.val;                                                  // impersonate the next node by copying its value in
        node.next = node.next.next;                                                // then bypass that now-duplicated next node entirely
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode n4 = new ListNode(9);
        ListNode n3 = new ListNode(1, n4);
        ListNode n2 = new ListNode(5, n3);
        ListNode n1 = new ListNode(4, n2);
        solution.deleteNode(n2);
        StringBuilder sb = new StringBuilder();
        ListNode node = n1;
        while (node != null) { sb.append(node.val).append(" "); node = node.next; }
        System.out.println(sb.toString().trim());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void deleteNode(ListNode* node) {
    node->val = node->next->val;                                                 // impersonate the next node by copying its value in
    node->next = node->next->next;                                                // then bypass that now-duplicated next node entirely
}

int main() {
    ListNode* n4 = new ListNode(9);
    ListNode* n3 = new ListNode(1, n4);
    ListNode* n2 = new ListNode(5, n3);
    ListNode* n1 = new ListNode(4, n2);
    deleteNode(n2);
    ListNode* node = n1;
    while (node) { cout << node->val << " "; node = node->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1), since only 2 direct assignments are needed, regardless of the list's size.  
> **Space:** O(1) extra.

### Why This Works

A linked list node is entirely characterized by its value and its next pointer; there is no other identifying information visible to the rest of the list. By overwriting BOTH of these on the target node to exactly match what its successor would have contributed, the target effectively "becomes" its successor from the perspective of every other part of the list, while the true successor (now an orphaned duplicate that nothing points to) is silently discarded.

| Case | What happens |
|---|---|
| The target has a next node (guaranteed, since it's never the tail) | Copy that next node's value in, then bypass it entirely |

### Code walkthrough

- node.val = node.next.val must happen BEFORE node.next is reassigned, since it needs to read the successor's value first.
- node.next = node.next.next then discards the (now redundant) successor from the chain.
- No loop or traversal from the head is ever needed, since only the target node itself (and its immediate successor) are touched.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| No valid brute force alternative exists | N/A | N/A | This problem's constraint (no head access) rules out every conventional deletion technique |
| Optimized (impersonate the successor) | O(1) | O(1) | The only viable technique given this problem's specific constraints |

---

## 11. Key Takeaways

When a problem's constraints eliminate the "obvious" approach entirely (here, redirecting a preceding node's pointer), reframing the goal itself (deleting a node becomes "making it become its successor instead") can reveal an elegant, constraint-respecting solution.

### Common mistakes

- Reassigning node.next before reading node.next.val, which would lose access to the value that needed copying.
- Forgetting that this technique fundamentally REQUIRES the target to have a next node, which is exactly why the problem guarantees the target is never the tail.
- Trying to search for or somehow reach the list's head or the preceding node, missing that the problem is specifically designed to make that approach impossible.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| The target is the second-to-last node | Its next pointer becomes null after the operation, correctly making it the new (and final) last node |
| The target has many nodes after it | Only the immediately next node is affected; everything further along the list remains completely untouched |
| The target IS the tail node | This case is explicitly excluded by the problem's constraints, since this technique has no next node to borrow from in that scenario |

### Interview tips

- Explicitly state upfront why the standard deletion approach (redirecting the previous node) is impossible here, before presenting the impersonation trick, since demonstrating awareness of WHY a different technique is needed is exactly what this problem is designed to test.

> **If The Interviewer Says This, Think This**
> 
> "Delete a node given ONLY a reference to it, with no access to the head" points toward the "copy the next node's value in, then bypass it" trick, since a normal deletion is fundamentally impossible under this constraint.

### Interview Follow-up Questions

- Why does this technique fail if the target IS the tail node? There would be no next node to copy a value from or bypass, making the trick inapplicable; this is exactly why the problem explicitly guarantees the target is never the tail.
- How would this differ if the list were doubly linked? A doubly linked list's node would also have a "previous" pointer, which COULD be used to reach the preceding node directly, making the standard deletion technique viable again without needing this workaround.
- What if two separate references to nodes with the same value existed elsewhere, would deleting one accidentally affect the other? No, since this technique only ever modifies the target node's own value and next pointer directly; any other node holding an equal value remains a completely separate, unaffected object.

### Pattern Connections

- A distinctive, problem-specific trick rather than part of a broader reusable pattern family; its core insight (redefining "delete this node" as "make it become its successor") is nonetheless a valuable example of reframing a problem's goal when its literal constraints block the obvious approach.

> **Complexity Summary**
> 
> No valid brute force alternative exists under this problem's constraints.  
> Optimized (impersonate the successor): O(1) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** A distinctive "impersonate the successor" trick, specific to the no-head-access constraint
- **Core Idea:** Copy the next node's value into the target, then bypass that next node, making the target effectively vanish from the list's perspective
- **Time:** O(1)
- **Space:** O(1)
- **Most Important Observation:** A node is fully defined by its value and next pointer; overwriting both makes it indistinguishable from its former successor
- **Interview Difficulty:** Easy
- **One-line memory trick:** node.val = node.next.val; node.next = node.next.next

---

# Practice in the code editor

## Problem

There is a singly linked list head and we want to delete a node node in it.

You are given the node to be deleted node. You will not be given access to the first node of head.

All the values of the linked list are unique, and it is guaranteed that the given node node is not the last node in the linked list.

Delete the given node. Note that by deleting the node, we do not mean removing it from memory. We mean:
- The value of the given node should not exist in the linked list.
- The number of nodes in the linked list should decrease by one.
- All the values before node should be in the same order.
- All the values after node should be in the same order.

Since you cannot reach the node before node, the usual trick is to copy the value of the next node into node and then unlink that next node.

Input format: the first line contains two integers n and idx, the number of nodes and the 0 indexed position of the node to delete (idx is never the last position). The second line contains the n node values in list order, separated by spaces.

Output format: print the values of the list after the deletion, in order, separated by single spaces.

## Examples

**Example 1**

```
Input:  head = [4,5,1,9], node = 5 (index 1)
Output: [4,1,9]
```

You are given the second node with value 5, the linked list should become 4 -> 1 -> 9 after calling your function.
**Example 2**

```
Input:  head = [4,5,1,9], node = 1 (index 2)
Output: [4,5,9]
```

You are given the third node with value 1, the linked list should become 4 -> 5 -> 9 after calling your function.

## Constraints

- `The number of the nodes in the given list is in the range [2, 1000].`
- `-1000 <= Node.val <= 1000`
- `The value of each node in the list is unique.`
- `The node to be deleted is in the list and is not a tail node.`

## Hints

<details><summary>Hint 1</summary>

A normal deletion (redirecting the PRECEDING node's pointer) is impossible without access to the head or that preceding node.

</details>

<details><summary>Hint 2</summary>

Instead, copy the target node's next node's value directly into the target node itself.

</details>

<details><summary>Hint 3</summary>

Then set the target's next pointer to skip past that (now redundant) next node, effectively removing the target from the list's perspective.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, idx;
    cin >> n >> idx;
    vector<int> values(n);
    for (int i = 0; i < n; i++) cin >> values[i];

    // Write your solution here.
    // Build the linked list from values. Given a reference to the node
    // at index "idx" (guaranteed not the last node), delete it using
    // only that reference (no traversal from the head). Print the
    // resulting list, space-separated.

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
        int idx = sc.nextInt();
        int[] values = new int[n];
        for (int i = 0; i < n; i++) values[i] = sc.nextInt();

        // Write your solution here.
        // Build the linked list from values. Given a reference to the node
        // at index "idx" (guaranteed not the last node), delete it using
        // only that reference (no traversal from the head). Print the
        // resulting list, space-separated.
    }
}

```

**python**

```python
def main():
    n, idx = map(int, input().split())
    values = list(map(int, input().split()))

    # Write your solution here.
    # Build the linked list from values. Given a reference to the node
    # at index "idx" (guaranteed not the last node), delete it using
    # only that reference (no traversal from the head). Print the
    # resulting list, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, idx] = data[0].split(' ').map(Number);
const values = data[1].split(' ').map(Number);

// Write your solution here.
// Build the linked list from values. Given a reference to the node
// at index "idx" (guaranteed not the last node), delete it using
// only that reference (no traversal from the head). Print the
// resulting list, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
4 1
4 5 1 9
```

Expected output:

```
4 1 9
```
**Test 2**

Input:

```
4 2
4 5 1 9
```

Expected output:

```
4 5 9
```

