# Remove Nth Node From End of List

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: counting the length first versus a single-pass fixed-gap two-pointer technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-nth-node-from-end-of-list  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-nth-node-from-end-of-list

## 1. Problem Statement

Given the head of a linked list, remove the n-th node FROM THE END of the list, and return its head.

![](../images/remove-nth-node-from-end-of-list/1785019212844-741018315.png)

*A fast pointer starts n nodes ahead; walking both together lands slow right before the target*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list, and an integer n |
| Output | The head of the list with the n-th node from the end removed |
| Goal | Remove the target node in a SINGLE pass, without first counting the list's total length |
| Constraints | The number of nodes is in the range [1, 30]; 0 <= Node.val <= 100; 1 <= n <= number of nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Position is specified relative to the END of the list, not the start | Establish a FIXED gap between two pointers, so that when the leading one reaches the end, the trailing one is exactly at the target |
| The target node to remove might be the very first node (the head itself) | A dummy head handles this uniformly, exactly as in other node-removal problems in this category |

---

## 3. Understand the Problem

Given a linked list and an integer n, remove the node that is exactly n positions from the end of the list, and return the resulting list's head.

> **Analogy: Keeping a Fixed Following Distance in a Line of Cars**
> 
> Like one car (fast) starting exactly n car-lengths ahead of another car (slow) in a line of traffic, both then driving forward together at the same speed, maintaining that exact n-car gap the whole time. The moment the lead car reaches the very end of the line, the trailing car must be sitting exactly n cars back from the end, precisely the position needed to remove.

![](../images/remove-nth-node-from-end-of-list/1785019214695-152360013.png)

*A fixed n-node gap between two pointers lands the trailing one exactly before the target*

---

## 4. Understand with Examples

### Example: head = [1,2,3,4,5], n = 2

| Step | Result | Why |
|---|---|---|
| The 2nd node from the end is the node valued 4 (counting 5 as 1st from the end, 4 as 2nd) | Target node: 4 | This is exactly n=2 positions from the end |
| Answer | [1,2,3,5] | The list with the node valued 4 removed |

### Example: head = [1], n = 1

| Step | Result | Why |
|---|---|---|
| The only node is trivially both the 1st from the end and the head | Target node: 1 (the only node) | Removing the sole node leaves an empty list |
| Answer | [] | The list becomes empty |

---

## 5. How Should We Think?

Before counting the list's total length first (to convert "n from the end" into "some position from the start"), notice that a fixed gap between two pointers achieves the same result in a single combined pass.

> 💡 **Building the Intuition**
> 
> Observation 1: "The n-th node from the end" is hard to identify directly while walking forward from the head, since the list's total length isn't known in advance without a separate counting pass.  
>   
> Observation 2: If a "fast" pointer is advanced n steps ahead of a "slow" pointer FIRST, then advancing both together (one step each) maintains that exact same n-node gap between them throughout.  
>   
> Observation 3: By the time fast reaches the very last node (or one past it, depending on exact implementation), slow must be sitting exactly n nodes behind it, which is precisely the node needing removal (or, using a dummy head and stopping slow one step earlier, the node just BEFORE the target, ready to skip over it).  
>   
> Observation 4: Using a dummy head (as in other removal problems) uniformly handles the case where the target node to remove is the actual head of the list.  
>   
> Recognizing that establishing a FIXED gap between two pointers converts "count from the end" into a problem solvable in a single forward pass is a broadly reusable technique whenever a position is specified relative to a sequence's end rather than its start.

This is the classic two-pointer "fixed gap" technique: advancing one pointer a set number of steps ahead first, then moving both together, to find a position measured from the end of a sequence in a single pass.

---

## 6. Brute Force Solution

First walk through the list once to count its total length, then walk through it a second time to reach the node just before the target.

### Step by step algorithm

- Walk through the list once, counting the total number of nodes.
- Compute the target's position from the start (length - n), then walk through the list a second time to reach the node just before that position, and skip over the target.

**python**

```python
def remove_nth_from_end(head, n):
    length = 0
    node = head
    while node:
        length += 1                                                        # first pass: count the total number of nodes
        node = node.next
    dummy = ListNode(0, head)
    cur = dummy
    for _ in range(length - n):                                            # walk to just before the node that needs removing
        cur = cur.next
    cur.next = cur.next.next                                               # skip over the target node directly
    return dummy.next


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(3, ListNode(4, ListNode(5)))))
    result = remove_nth_from_end(head, 2)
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
    ListNode removeNthFromEnd(ListNode head, int n) {
        int length = 0;
        for (ListNode node = head; node != null; node = node.next) length++;       // first pass: count the total number of nodes
        ListNode dummy = new ListNode(0, head);
        ListNode cur = dummy;
        for (int i = 0; i < length - n; i++) cur = cur.next;                         // walk to just before the node that needs removing
        cur.next = cur.next.next;                                                     // skip over the target node directly
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
        ListNode result = solution.removeNthFromEnd(head, 2);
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

ListNode* removeNthFromEnd(ListNode* head, int n) {
    int length = 0;
    for (ListNode* node = head; node; node = node->next) length++;               // first pass: count the total number of nodes
    ListNode dummy(0, head);
    ListNode* cur = &dummy;
    for (int i = 0; i < length - n; i++) cur = cur->next;                          // walk to just before the node that needs removing
    cur->next = cur->next->next;                                                     // skip over the target node directly
    return dummy.next;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
    ListNode* result = removeNthFromEnd(head, 2);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The dummy head handles the case where the target node to remove is the actual head, uniformly with every other position.
- The first pass counts nodes without modifying anything, purely to determine the list's total length.
- The second pass walks exactly (length - n) steps from the dummy to land just before the target, ready to skip over it.

---

## 7. Analyze the Brute Force

The list length is correctly counted, and the target node is correctly identified and removed, so the result is always accurate.

> **Time and Space Complexity**
> 
> **Time:** O(L), where L is the list's length, across two separate passes.  
> **Space:** O(1) extra.

**Limitation:** requiring two separate passes through the list (one to count, one to reach the target) ignores that a single coordinated pass, using two pointers maintaining a fixed gap, can find and remove the exact same target node directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force needs two separate passes. Instead, use a dummy head and two pointers, fast and slow, both starting at dummy. Advance fast n steps ahead first, establishing a fixed gap. Then advance both fast and slow together, one step each, until fast reaches the last node. At that point, slow sits exactly one node before the target, ready to skip over it directly.

Initialize dummy pointing to head, with fast and slow both starting at dummy. Advance fast n times. Then, while fast.next is not null, advance both fast and slow by one step each. Once the loop ends, set slow.next = slow.next.next, skipping the target node. Return dummy.next.

---

## 9. Optimized Solution

Establish a fixed n-node gap between two pointers, then advance both together until the leading one reaches the end.

### Dry run for head = [1,2,3,4,5], n = 2

| Phase | fast | slow |
|---|---|---|
| After advancing fast 2 steps from dummy | At node valued 2 | Still at dummy |
| Advance both: step 1 | At node valued 3 | At node valued 1 |
| Advance both: step 2 | At node valued 4 | At node valued 2 |
| Advance both: step 3 | At node valued 5 (fast.next is now null, loop ends) | At node valued 3 |

> **Final answer**
> 
> slow sits at the node valued 3, so slow.next (valued 4) is the target; skipping it gives [1,2,3,5], matching the expected result.

**python**

```python
def remove_nth_from_end(head, n):
    dummy = ListNode(0, head)
    fast = dummy
    slow = dummy
    for _ in range(n):
        fast = fast.next                                                    # advance fast n steps ahead first, establishing a fixed gap
    while fast.next:
        fast = fast.next                                                    # advance both pointers together, maintaining the same gap
        slow = slow.next
    slow.next = slow.next.next                                              # slow now sits exactly before the target; skip over it
    return dummy.next


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(3, ListNode(4, ListNode(5)))))
    result = remove_nth_from_end(head, 2)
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
    ListNode removeNthFromEnd(ListNode head, int n) {
        ListNode dummy = new ListNode(0, head);
        ListNode fast = dummy;
        ListNode slow = dummy;
        for (int i = 0; i < n; i++) {
            fast = fast.next;                                                       // advance fast n steps ahead first, establishing a fixed gap
        }
        while (fast.next != null) {
            fast = fast.next;                                                       // advance both pointers together, maintaining the same gap
            slow = slow.next;
        }
        slow.next = slow.next.next;                                                  // slow now sits exactly before the target; skip over it
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
        ListNode result = solution.removeNthFromEnd(head, 2);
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

ListNode* removeNthFromEnd(ListNode* head, int n) {
    ListNode dummy(0, head);
    ListNode* fast = &dummy;
    ListNode* slow = &dummy;
    for (int i = 0; i < n; i++) {
        fast = fast->next;                                                         // advance fast n steps ahead first, establishing a fixed gap
    }
    while (fast->next) {
        fast = fast->next;                                                         // advance both pointers together, maintaining the same gap
        slow = slow->next;
    }
    slow->next = slow->next->next;                                                  // slow now sits exactly before the target; skip over it
    return dummy.next;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
    ListNode* result = removeNthFromEnd(head, 2);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(L), a single combined pass through the list.  
> **Space:** O(1) extra, using only the dummy node and 2 pointers.

### Why This Works

Advancing fast n steps ahead first establishes a fixed gap of exactly n nodes between fast and slow. Since both pointers then advance at the same rate (one step each), this gap never changes throughout the rest of the walk. By the time fast reaches the last node (fast.next becomes null), slow, being exactly n nodes behind, must be sitting exactly one node before the true target (the n-th from the end), ready to skip over it directly.

| Case | What happens |
|---|---|
| fast.next becomes null (fast has reached the last node) | slow is now exactly one node before the target; skip over it via slow.next = slow.next.next |

### Code walkthrough

- The dummy head ensures slow can correctly skip over the target even if the target is the true head of the list.
- fast is advanced n times BEFORE the main loop begins, establishing the fixed gap upfront.
- The main loop condition (fast.next != null) stops at exactly the right moment, since it checks fast.next rather than fast itself, correctly positioning slow just before the target rather than at it.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (count length, then walk to target) | O(L) | O(1) extra | Requires two separate passes through the list |
| Optimized (fixed-gap two pointers) | O(L) | O(1) extra | A single combined pass finds and removes the target directly |

---

## 11. Key Takeaways

The fixed-gap two-pointer technique is a broadly reusable way to locate a position measured from the END of a sequence in a single pass, without first needing to know the sequence's total length.

### Common mistakes

- Advancing fast n+1 times (or n-1 times) instead of exactly n, causing slow to land one position off from where it should be.
- Not using a dummy head, missing the case where the target to remove is the true head of the list.
- Using the wrong loop condition (checking fast instead of fast.next), causing slow to land ON the target instead of just before it.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| The list has only 1 node, and n = 1 | The dummy head correctly allows removing that single (head) node, leaving an empty list |
| n equals the list's exact total length | The target is the true head, and the dummy head technique handles this correctly |
| n = 1 (removing the very last node) | fast reaches the end after advancing just 1 step ahead, and slow correctly ends up just before the true last node |

### Interview tips

- Explicitly explain why advancing fast n steps ahead FIRST (before the main loop) establishes and maintains a fixed gap, since walking through this logic carefully is exactly what demonstrates true understanding of the technique.

> **If The Interviewer Says This, Think This**
> 
> "Find/remove a node measured from the END of a linked list, in a single pass" points toward the fixed-gap two-pointer technique: advance one pointer ahead first, then move both together.

### Interview Follow-up Questions

- How would you find the n-th node from the end WITHOUT removing it? Use the exact same fixed-gap technique, but without the dummy head's skip step; simply return slow once fast reaches the end (no dummy needed if just reading, not removing).
- How would you remove multiple nodes measured from the end, given several different n values? Sort the n values, and either make multiple passes or track multiple simultaneous "slow" pointers, each launched at the appropriate offset.
- What if the list's length were needed for OTHER purposes too? In that case, a single length-counting pass followed by direct indexing (the brute force shown here) might be equally reasonable, sharing that computed length across multiple uses.

### Pattern Connections

- The fixed-gap two-pointer technique, a distinct cousin of the equal-speed slow/fast technique seen in Middle of the Linked List and Linked List Cycle, here using an initial HEAD START instead of a speed difference to establish the needed positional relationship.

> **Complexity Summary**
> 
> Brute force: O(L) time (two passes), O(1) space.  
> Optimized (fixed-gap two pointers): O(L) time (one pass), O(1) space.

---

## 12. Final Summary

- **Pattern:** Fixed-gap two-pointer technique: advance one pointer n steps ahead first, then move both together
- **Core Idea:** A fixed n-node gap between two pointers means the trailing pointer sits exactly n nodes from the end when the leading one reaches it
- **Time:** O(L)
- **Space:** O(1)
- **Most Important Observation:** Establishing a fixed positional gap between two pointers converts "measured from the end" into a single-pass problem, without needing the list's length in advance
- **Interview Difficulty:** Medium
- **One-line memory trick:** Advance fast n steps first; then move both together until fast.next is null; slow.next is the target

---

# Practice in the code editor

## Problem

Given the head of a linked list, remove the nth node from the end of the list and return its head.

Counting from the end, the last node is the 1st node from the end, the one before it is the 2nd, and so on. Exactly one node is removed. If n equals the length of the list, the node to remove is the head, so the second node becomes the new head; if the list has only one node, the result is empty. The remaining nodes keep their order.

Follow up: could you do this in one pass? Two pointers placed n nodes apart reach the node before the target when the leading pointer hits the end.

Input format: the first line contains two integers sz and n, where sz is the number of nodes in the list. The second line contains the sz node values from head to tail, separated by spaces.

Output format: print the values of the resulting list from head to tail on one line, separated by single spaces. If the resulting list is empty, print (empty).

## Examples

**Example 1**

```
Input:  head = [1,2,3,4,5], n = 2
Output: [1,2,3,5]
```

Counting from the end, 5 is 1st and 4 is 2nd. Removing the node with value 4 leaves 1 -> 2 -> 3 -> 5.
**Example 2**

```
Input:  head = [1], n = 1
Output: (empty)
```

The only node is also the 1st from the end. Removing it leaves an empty list, printed as (empty).
**Example 3**

```
Input:  head = [1,2], n = 1
Output: [1]
```

The 1st node from the end is the tail with value 2. Removing it leaves just 1.

## Constraints

- `The number of nodes in the list is sz`
- `1 <= sz <= 30`
- `0 <= Node.val <= 100`
- `1 <= n <= sz`

## Hints

<details><summary>Hint 1</summary>

Use a dummy head, and two pointers, fast and slow, both starting at dummy.

</details>

<details><summary>Hint 2</summary>

Advance fast n steps ahead FIRST, establishing a fixed gap of n nodes.

</details>

<details><summary>Hint 3</summary>

Then advance both fast and slow together until fast.next is null; slow now sits exactly before the target node, ready to skip over it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> values(n);
    for (int i = 0; i < n; i++) cin >> values[i];

    // Write your solution here.
    // Build the linked list from values, remove the k-th node from the
    // end, and print the resulting list space-separated (or "(empty)"
    // if empty).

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
        int k = sc.nextInt();
        int[] values = new int[n];
        for (int i = 0; i < n; i++) values[i] = sc.nextInt();

        // Write your solution here.
        // Build the linked list from values, remove the k-th node from the
        // end, and print the resulting list space-separated (or "(empty)"
        // if empty).
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    values = list(map(int, input().split()))

    # Write your solution here.
    # Build the linked list from values, remove the k-th node from the
    # end, and print the resulting list space-separated (or "(empty)"
    # if empty).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const values = data[1].split(' ').map(Number);

// Write your solution here.
// Build the linked list from values, remove the k-th node from the
// end, and print the resulting list space-separated (or "(empty)"
// if empty).

```

## Sample test cases

**Test 1**

Input:

```
5 2
1 2 3 4 5
```

Expected output:

```
1 2 3 5
```
**Test 2**

Input:

```
1 1
1
```

Expected output:

```
(empty)
```
**Test 3**

Input:

```
2 1
1 2
```

Expected output:

```
1
```

