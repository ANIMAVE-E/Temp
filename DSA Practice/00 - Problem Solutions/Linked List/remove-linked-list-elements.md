# Remove Linked List Elements

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: filtering values and rebuilding versus a dummy head that uniformly handles removing even a matching true head.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-linked-list-elements  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-linked-list-elements

## 1. Problem Statement

Given the head of a singly linked list and an integer **val**, remove ALL nodes whose value equals val, and return the new head.

![](../images/remove-linked-list-elements/1785018843214-522644440.png)

*A dummy head handles the case where even the real head needs removing, uniformly with every other node*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list, and an integer val |
| Output | The head of the list with every node valued val removed |
| Goal | Remove every matching node in a single pass, handling a matching HEAD node just as easily as any other |
| Constraints | The number of nodes is in the range [0, 10^4]; 1 <= Node.val <= 50; 0 <= val <= 50 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The node to remove could be ANYWHERE, including the very first node (the head itself) | A dummy (placeholder) head node avoids needing special-case logic just for removing the real head |
| Multiple CONSECUTIVE matching nodes might need removing in a row | Only advance the current pointer past a CONFIRMED non-matching node; stay in place after skipping a match, to re-check the next node immediately |

---

## 3. Understand the Problem

Given a linked list and a target value, remove every single node holding that value, wherever it appears in the list, including possibly the very first node.

> **Analogy: Removing Every Occurrence of a Specific Name From a Guest List**
> 
> Like walking down a guest list crossing out every entry for a specific person's name, wherever it appears, even if that name happens to be the very first entry on the list. Using a blank "placeholder" line before the list even starts makes crossing out the first real entry exactly as easy as crossing out any entry in the middle, with no special first-entry handling needed at all.

![](../images/remove-linked-list-elements/1785018845930-396436865.png)

*The dummy head lets every node, including the first, be checked and removed identically*

---

## 4. Understand with Examples

### Example: head = [1,2,6,3,4,5,6], val = 6

| Step | Result | Why |
|---|---|---|
| Both occurrences of 6 (at position 3 and position 7) are removed | Kept values: 1, 2, 3, 4, 5 | Every node matching val is removed, wherever it appears |
| Answer | [1,2,3,4,5] | The resulting list with all 6s removed |

### Example: head = [7,7,7,7], val = 7

| Step | Result | Why |
|---|---|---|
| Every single node matches val, including the very first one | Every node is removed, leaving nothing | Even a matching head node is removed just as easily as any other match |
| Answer | [] | The entire list becomes empty |

---

## 5. How Should We Think?

Before worrying about special-casing whether the very first node itself needs removing, notice that a placeholder "dummy" node placed just before the real head makes every single node in the list, including the first, follow the exact same removal logic.

> 💡 **Building the Intuition**
> 
> Observation 1: Removing a node in the MIDDLE of a list is easy: just redirect the PRECEDING node's next pointer to skip over it.  
>   
> Observation 2: Removing the very FIRST node (the head) is normally awkward, since there's no preceding node to redirect; a completely different line of code would otherwise be needed just for that one special case.  
>   
> Observation 3: Introducing a dummy node, placed immediately before the real head, gives EVERY node (including the true first one) a "preceding node" to work with, unifying the removal logic into one single, uniform case.  
>   
> Observation 4: Walking forward with a curr pointer (starting at the dummy), checking curr.next's value at each step: if it matches val, skip it directly (curr.next = curr.next.next, without advancing curr, to catch consecutive matches); otherwise, advance curr forward past the confirmed non-match.  
>   
> Recognizing that a dummy head eliminates the need for separate first-node-removal logic is a broadly useful simplification whenever a linked list operation might need to remove or modify the very first node.

This is the dummy head technique, a broadly reusable simplification for any linked list problem where the head itself might need to be modified or removed, unifying that case with every other node's handling.

---

## 6. Brute Force Solution

Filter out every matching value into a plain array, then rebuild an entirely new linked list from the filtered values.

### Step by step algorithm

- Walk through the original list, collecting only the values that do NOT match val into an array.
- Build a brand new linked list from this filtered array of values.

**python**

```python
def remove_elements(head, val):
    values = []
    node = head
    while node:
        if node.val != val:
            values.append(node.val)                                       # keep only values that don't match
        node = node.next
    dummy = ListNode(0)
    cur = dummy
    for v in values:
        cur.next = ListNode(v)                                             # rebuild a brand new list from the filtered values
        cur = cur.next
    return dummy.next


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(6, ListNode(3, ListNode(4, ListNode(5, ListNode(6)))))))
    result = remove_elements(head, 6)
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
    ListNode removeElements(ListNode head, int val) {
        List<Integer> values = new ArrayList<>();
        for (ListNode node = head; node != null; node = node.next) {
            if (node.val != val) values.add(node.val);                            // keep only values that don't match
        }
        ListNode dummy = new ListNode(0);
        ListNode cur = dummy;
        for (int v : values) {
            cur.next = new ListNode(v);                                             // rebuild a brand new list from the filtered values
            cur = cur.next;
        }
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(6, new ListNode(3, new ListNode(4, new ListNode(5, new ListNode(6)))))));
        ListNode result = solution.removeElements(head, 6);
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

ListNode* removeElements(ListNode* head, int val) {
    vector<int> values;
    for (ListNode* node = head; node; node = node->next) {
        if (node->val != val) values.push_back(node->val);                       // keep only values that don't match
    }
    ListNode* dummy = new ListNode(0);
    ListNode* cur = dummy;
    for (int v : values) {
        cur->next = new ListNode(v);                                               // rebuild a brand new list from the filtered values
        cur = cur->next;
    }
    return dummy->next;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(6, new ListNode(3, new ListNode(4, new ListNode(5, new ListNode(6)))))));
    ListNode* result = removeElements(head, 6);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Values are filtered directly during the first pass, since only non-matching values need to survive into the final list.
- A brand new linked list is built from the filtered values, since this brute force does not reuse any of the original nodes.
- The dummy head simplifies building the NEW list, though it doesn't address the original list's head-removal problem directly (since the whole list is rebuilt anyway).

---

## 7. Analyze the Brute Force

Every matching value is correctly filtered out, so the resulting list is always accurate.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to filter plus one pass to rebuild.  
> **Space:** O(n), for the intermediate array and the entirely new set of nodes created.

**Limitation:** creating brand new nodes ignores that the EXISTING nodes can simply be re-linked in place, skipping over matching ones directly, achieving the same result with O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force creates entirely new nodes. Instead, introduce a dummy node pointing to the real head, and maintain a curr pointer starting at dummy. At each step, check curr.next's value: if it matches val, skip it directly by setting curr.next = curr.next.next (without moving curr, to catch any immediately following match too); otherwise, advance curr to curr.next. This uniformly handles removing the true head just like any other matching node.

Create dummy pointing to head, and set curr to dummy. While curr.next is not null: if curr.next.val equals val, set curr.next = curr.next.next (skip the match); otherwise, advance curr to curr.next. Return dummy.next once the loop ends.

---

## 9. Optimized Solution

Use a dummy head so every node, including a matching true head, is removed using the exact same uniform logic.

### Dry run for head = [1,2,6,3,4,5,6], val = 6

| curr.next.val | Action | List so far (from dummy.next) |
|---|---|---|
| 1 | No match: advance curr | [1,2,6,3,4,5,6] |
| 2 | No match: advance curr | [1,2,6,3,4,5,6] |
| 6 | Match: skip it (curr stays put) | [1,2,3,4,5,6] |
| 3 | No match: advance curr | [1,2,3,4,5,6] |
| 4 | No match: advance curr | [1,2,3,4,5,6] |
| 5 | No match: advance curr | [1,2,3,4,5,6] |
| 6 | Match: skip it (curr stays put) | [1,2,3,4,5] |

> **Final answer**
> 
> curr.next becomes null, ending the loop, leaving dummy.next as [1,2,3,4,5], matching the expected result.

**python**

```python
def remove_elements(head, val):
    dummy = ListNode(0, head)                                              # placeholder head, in case the real head itself needs removing
    curr = dummy
    while curr.next:
        if curr.next.val == val:
            curr.next = curr.next.next                                    # skip the matching node directly, curr stays in place
        else:
            curr = curr.next                                              # advance only past confirmed non-matching nodes
    return dummy.next


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(6, ListNode(3, ListNode(4, ListNode(5, ListNode(6)))))))
    result = remove_elements(head, 6)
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
    ListNode removeElements(ListNode head, int val) {
        ListNode dummy = new ListNode(0, head);                                    // placeholder head, in case the real head itself needs removing
        ListNode curr = dummy;
        while (curr.next != null) {
            if (curr.next.val == val) {
                curr.next = curr.next.next;                                          // skip the matching node directly, curr stays in place
            } else {
                curr = curr.next;                                                    // advance only past confirmed non-matching nodes
            }
        }
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(6, new ListNode(3, new ListNode(4, new ListNode(5, new ListNode(6)))))));
        ListNode result = solution.removeElements(head, 6);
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

ListNode* removeElements(ListNode* head, int val) {
    ListNode dummy(0, head);                                                      // placeholder head, in case the real head itself needs removing
    ListNode* curr = &dummy;
    while (curr->next) {
        if (curr->next->val == val) {
            curr->next = curr->next->next;                                          // skip the matching node directly, curr stays in place
        } else {
            curr = curr->next;                                                       // advance only past confirmed non-matching nodes
        }
    }
    return dummy.next;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(6, new ListNode(3, new ListNode(4, new ListNode(5, new ListNode(6)))))));
    ListNode* result = removeElements(head, 6);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass through the list.  
> **Space:** O(1) extra, reusing the existing nodes and only the dummy plus a single curr pointer.

### Why This Works

The dummy node gives every node in the ORIGINAL list, including the true head, a valid "preceding node" (dummy itself, or some node reached via dummy) whose next pointer can be redirected. curr only ever advances past a node CONFIRMED not to match val; when a match is found, curr.next is redirected to skip it, and curr deliberately stays in place, since the node that slides into curr.next's position might ALSO match val (handling consecutive matches correctly without any extra logic).

| Case | What happens |
|---|---|
| curr.next.val == val | Skip curr.next directly (curr.next = curr.next.next); curr stays in place to re-check the new next node |
| curr.next.val != val | Advance curr forward to curr.next, since this node is confirmed to stay in the list |

### Code walkthrough

- dummy.next is initialized to the real head, so the dummy node correctly represents "the node before the list begins".
- curr starts at dummy (not head), ensuring even a matching true head is handled by the same uniform logic as every other node.
- The function returns dummy.next at the end, which correctly reflects the new head, whether or not the original head was removed.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (filter values, rebuild list) | O(n) | O(n) | Creates an entirely new set of nodes from the filtered values |
| Optimized (dummy head, in-place skip) | O(n) | O(1) extra | Reuses existing nodes, uniformly handling even a matching head node |

---

## 11. Key Takeaways

The dummy head technique is a broadly reusable simplification whenever a linked list operation might need to remove or modify the very first node, since it gives every node (including the true head) a uniform "preceding node" to work with.

### Common mistakes

- Forgetting to advance curr only after confirming a non-match, which would incorrectly skip past a SECOND consecutive matching node without removing it.
- Not using a dummy head, forcing separate special-case logic for the specific scenario where the true head itself needs removing.
- Returning head instead of dummy.next at the end, which would incorrectly return the ORIGINAL head even if it had already been removed.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| head is null (empty list) | The loop never executes; dummy.next stays null, correctly returning an empty list |
| Every single node matches val | Every node is removed one by one, correctly leaving an empty list |
| No node matches val at all | curr simply advances through the entire list without ever skipping anything, leaving it completely unchanged |

### Interview tips

- Explicitly justify the dummy head's purpose (uniformly handling a potentially-removed true head), since this is a broadly transferable technique interviewers want to see recognized and applied correctly.

> **If The Interviewer Says This, Think This**
> 
> "Remove all nodes matching some condition, INCLUDING possibly the head itself" points toward the dummy head technique, unifying the head-removal case with every other node's handling.

### Interview Follow-up Questions

- How would you solve this recursively instead? Recursively process the rest of the list first, then decide whether to include the current node based on whether its value matches val, naturally handling removal at any position including the head.
- How would you remove nodes matching any value from a given SET of values, not just one? The exact same technique applies directly, just checking curr.next.val against set membership instead of a single equality check.
- What if you needed to remove nodes based on their POSITION rather than their value (e.g., every 3rd node)? The same dummy-head-plus-skip technique still applies, just tracking a position counter instead of checking values.

### Pattern Connections

- The dummy head technique, a broadly reusable simplification also seen in Merge Two Sorted Lists and applicable to many other linked list problems where the head itself might need modification.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (dummy head, in-place skip): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Dummy head technique, unifying head-node removal with every other node's removal logic
- **Core Idea:** A placeholder node before the true head lets every node, including the head, be checked and removed using identical logic
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** A dummy head eliminates the need for separate special-case logic whenever a linked list's true head might need to be removed or modified
- **Interview Difficulty:** Easy
- **One-line memory trick:** Dummy head; if curr.next.val == val skip it (stay put), else advance curr

---

# Practice in the code editor

## Problem

Given the head of a linked list and an integer val, remove all the nodes of the linked list that have Node.val == val, and return the new head.

Every matching node must be removed, wherever it is: at the head, in the middle, at the tail, or in several consecutive positions. The other nodes keep their original order. The head itself may be removed (possibly many times in a row), so the returned head can differ from the original head, and the result can be an empty list. A dummy node placed before the head makes removing the head the same as removing any other node.

Input format: the first line contains two integers n and val, where n is the number of nodes. If n > 0, the second line contains the n node values from head to tail, separated by spaces.

Output format: print the values of the resulting list from head to tail on one line, separated by single spaces. If the resulting list is empty, print (empty).

## Examples

**Example 1**

```
Input:  head = [1,2,6,3,4,5,6], val = 6
Output: [1,2,3,4,5]
```

There are two nodes with value 6, one in the middle and one at the tail. Both are removed, leaving 1 -> 2 -> 3 -> 4 -> 5.
**Example 2**

```
Input:  head = [7,7,7,7], val = 7
Output: (empty)
```

Every node has value 7, so all of them are removed and the list becomes empty, which is printed as (empty).

## Constraints

- `The number of nodes in the list is in the range [0, 10^4]`
- `1 <= Node.val <= 50`
- `0 <= val <= 50`

## Hints

<details><summary>Hint 1</summary>

Use a dummy node pointing to the real head, so even the true head can be removed using the same uniform logic as any other node.

</details>

<details><summary>Hint 2</summary>

Maintain a curr pointer starting at dummy; if curr.next.val equals val, skip it directly (curr.next = curr.next.next) without advancing curr.

</details>

<details><summary>Hint 3</summary>

Only advance curr past a node once it's confirmed NOT to match val, correctly handling runs of consecutive matches.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, val;
    cin >> n >> val;
    vector<int> values(n);
    for (int i = 0; i < n; i++) cin >> values[i];

    // Write your solution here.
    // Build the linked list from values, remove every node whose value
    // equals val, and print the result space-separated (or "(empty)"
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
        int val = sc.nextInt();
        int[] values = new int[n];
        for (int i = 0; i < n; i++) values[i] = sc.nextInt();

        // Write your solution here.
        // Build the linked list from values, remove every node whose value
        // equals val, and print the result space-separated (or "(empty)"
        // if empty).
    }
}

```

**python**

```python
def main():
    n, val = map(int, input().split())
    values = list(map(int, input().split())) if n > 0 else []

    # Write your solution here.
    # Build the linked list from values, remove every node whose value
    # equals val, and print the result space-separated (or "(empty)"
    # if empty).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, val] = data[0].split(' ').map(Number);
const values = n > 0 ? data[1].split(' ').map(Number) : [];

// Write your solution here.
// Build the linked list from values, remove every node whose value
// equals val, and print the result space-separated (or "(empty)"
// if empty).

```

## Sample test cases

**Test 1**

Input:

```
7 6
1 2 6 3 4 5 6
```

Expected output:

```
1 2 3 4 5
```
**Test 2**

Input:

```
4 7
7 7 7 7
```

Expected output:

```
(empty)
```

