# Swap Nodes in Pairs

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: linked list, recursion · Category: Linked List

> Brute force to optimized: collecting the nodes in an array and relinking them versus swapping each pair in place with a dummy head.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/swap-nodes-in-pairs  
Code editor: https://algorithmxlr8.io/solve-dsa/swap-nodes-in-pairs

## 1. Problem Statement

**Problem Summary:** Swap every two adjacent nodes of a linked list, the 1st with the 2nd, the 3rd with the 4th and so on, by changing links only. An odd last node stays where it is.

| Aspect | Detail |
|---|---|
| Input | The head of a list with 0 to 100 nodes |
| Output | The head of the list after every adjacent pair is swapped |
| Key Insight | Swapping one pair changes three links: the node before the pair, the first node and the second node |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Swap every two adjacent nodes" | Pointer rewiring in groups of two |
| "Without modifying the values" | Only the next pointers may change |
| The head itself changes | A dummy node in front of the head removes the special case |

---

## 3. Understand the Problem

Group the nodes into pairs from the start: (1st, 2nd), (3rd, 4th), and so on. Inside each pair the order is reversed, while the pairs keep their original order. If the number of nodes is odd, the last node has no partner and stays last. The values must not be swapped; the nodes themselves must be moved by changing next pointers.

> **Analogy: Dance Partners Changing Places**
> 
> Couples stand in one line, everyone holding hands with their neighbours. In every couple the two dancers swap places, and then they must take the right hands again: the dancer in front of the couple, the partner, and the next couple behind. Exactly three handholds change for every couple.

---

## 4. Understand with Examples

### Example: head = [1,2,3,4]

The pairs (1,2) and (3,4) are both reversed, giving [2,1,4,3].

### Example: head = [1,2,3]

The pair (1,2) becomes (2,1). Node 3 has no partner and stays last, giving [2,1,3].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Swapping the pair (a, b) that follows the node prev needs three changes: prev.next = b, a.next = b.next and b.next = a.  
>   
> Observation 2: After the swap, a is the last node of the pair, so it plays the role of prev for the next pair.  
>   
> Observation 3: The first pair has no node in front of it; a dummy node placed before the head gives it one, and dummy.next is the answer.

So a single loop with a prev pointer, starting at a dummy node, swaps every pair in place.

---

## 6. Brute Force Solution

Copy the node references into an array, swap the entries at positions 0 and 1, 2 and 3, and so on, then walk the array and set every node's next pointer to the following entry, with null for the last one. The values are untouched; only the links are rebuilt.

**python**

```python
def swap_pairs(head):
    nodes = []
    while head:
        nodes.append(head)
        head = head.next
    if not nodes:
        return None
    for i in range(0, len(nodes) - 1, 2):
        nodes[i], nodes[i + 1] = nodes[i + 1], nodes[i]
    for i in range(len(nodes) - 1):
        nodes[i].next = nodes[i + 1]
    nodes[-1].next = None
    return nodes[0]
```

**java**

```java
import java.util.*;

class Solution {
    public ListNode swapPairs(ListNode head) {
        List<ListNode> nodes = new ArrayList<>();
        for (ListNode cur = head; cur != null; cur = cur.next) nodes.add(cur);
        if (nodes.isEmpty()) return null;
        for (int i = 0; i + 1 < nodes.size(); i += 2) Collections.swap(nodes, i, i + 1);
        for (int i = 0; i + 1 < nodes.size(); i++) nodes.get(i).next = nodes.get(i + 1);
        nodes.get(nodes.size() - 1).next = null;
        return nodes.get(0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    ListNode* swapPairs(ListNode* head) {
        vector<ListNode*> nodes;
        for (ListNode* cur = head; cur; cur = cur->next) nodes.push_back(cur);
        if (nodes.empty()) return nullptr;
        for (size_t i = 0; i + 1 < nodes.size(); i += 2) swap(nodes[i], nodes[i + 1]);
        for (size_t i = 0; i + 1 < nodes.size(); i++) nodes[i]->next = nodes[i + 1];
        nodes.back()->next = nullptr;
        return nodes[0];
    }
};
```

### Why the code is written this way

- The array gives random access, so swapping two neighbours is just swapping two entries.
- Rebuilding every next pointer from the array makes the new order explicit and leaves no stale links.
- The last node must point to null, otherwise an old link could create a cycle.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), two passes over the nodes.  
> **Space:** O(n) for the array of node references.

**Limitation:** the array only exists to remember the order, but each swap touches three links that sit right next to each other in the list, so they can be changed in place without any extra memory.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Look at one pair a, b with the node prev in front of it and the node c after it: prev -> a -> b -> c. The goal is prev -> b -> a -> c. That is three assignments: a.next = c (which is b.next), b.next = a and prev.next = b. Now a sits right before c, the start of the next pair, so set prev = a and repeat while at least two nodes follow prev. To avoid treating the head differently, put a dummy node in front and start with prev = dummy; the answer is dummy.next. A recursive version also runs in O(n) time: swap the first two nodes and attach the result of the recursion on the rest of the list, but it uses O(n) stack space.

A dummy head and three link changes per pair swap the whole list in one pass with O(1) extra space.

---

## 9. Optimized Solution

### Dry run for head = [1,2,3,4]

| Step | prev | first | second | List after the step |
|---|---|---|---|---|
| 1 | dummy | 1 | 2 | 2 -> 1 -> 3 -> 4 |
| 2 | 1 | 3 | 4 | 2 -> 1 -> 4 -> 3 |
| 3 | 3 | none | none | fewer than two nodes after prev, stop |

**python**

```python
def swap_pairs(head):
    dummy = ListNode(0, head)
    prev = dummy
    while prev.next and prev.next.next:
        first = prev.next
        second = first.next
        first.next = second.next
        second.next = first
        prev.next = second
        prev = first
    return dummy.next
```

**java**

```java
class Solution {
    public ListNode swapPairs(ListNode head) {
        ListNode dummy = new ListNode(0, head);
        ListNode prev = dummy;
        while (prev.next != null && prev.next.next != null) {
            ListNode first = prev.next;
            ListNode second = first.next;
            first.next = second.next;
            second.next = first;
            prev.next = second;
            prev = first;
        }
        return dummy.next;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    ListNode* swapPairs(ListNode* head) {
        ListNode dummy(0, head);
        ListNode* prev = &dummy;
        while (prev->next && prev->next->next) {
            ListNode* first = prev->next;
            ListNode* second = first->next;
            first->next = second->next;
            second->next = first;
            prev->next = second;
            prev = first;
        }
        return dummy.next;
    }
};
```

### Why This Works

The loop keeps the invariant that the list from dummy up to prev is already in its final order, and prev.next is the first node of the next unprocessed pair. The three assignments place second before first and attach the rest of the list after first, so the invariant holds again with prev = first. The loop stops when fewer than two nodes remain, which leaves a final odd node in place. Writing first.next = second.next before second.next = first keeps the reference to the rest of the list from being lost.

> **Time and Space Complexity**
> 
> **Time:** O(n), every node is visited once.  
> **Space:** O(1), only a few pointers.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Array of nodes, then relink | O(n) | O(n) | Simple, but uses extra memory. |
| Recursion | O(n) | O(n) | Short code, uses the call stack. |
| Iterative with a dummy head | O(n) | O(1) | Recommended. |

---

## 11. Key Takeaways

Rewiring a linked list is easiest with a dummy node and a pointer to the node just before the part you change. For pair swaps, three link changes in the right order are all it takes.

### Common Mistakes

- Swapping the values instead of the nodes, which the problem forbids.
- Setting second.next = first before saving second.next, which loses the rest of the list.
- Advancing prev to second instead of first; after the swap, first is the last node of the pair.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty list | Return null. |
| Single node | Nothing to swap, return it unchanged. |
| Odd length | The last node keeps its place. |
| Two nodes | The second node becomes the head. |

### Interview Tips

Draw prev -> a -> b -> c before coding and write the target prev -> b -> a -> c below it. Reading the three changed arrows off the drawing gives both the code and the safe order of the assignments.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now reverse every k nodes"**, think: Reverse Nodes in k-Group. The same dummy and prev pattern works, but each group is reversed with the standard list reversal, and a final group shorter than k is left as it is.

### Interview Follow-up Questions

- How would you reverse the nodes in groups of k instead of 2?
- How would you write the recursive version, and what does it cost in space?
- How would you swap the k-th node from the start with the k-th node from the end?

### Pattern Connections

- Reverse Nodes in k-Group (the general version).
- Reverse Linked List (rewiring next pointers).
- Swapping Nodes in a Linked List (swapping two chosen nodes).
- Odd Even Linked List (regrouping nodes by position).

> **Complexity Summary**
> 
> Collecting the nodes in an array takes O(n) time and O(n) space; swapping in place with a dummy head takes O(n) time and only O(1) extra space.

---

## 12. Final Summary

- **Pattern:** in place pointer rewiring with a dummy head.
- **Per pair:** first.next = second.next, second.next = first, prev.next = second.
- **Advance:** prev = first.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given a linked list, swap every two adjacent nodes and return its head. You must solve the problem without modifying the values in the list's nodes (i.e., only nodes themselves may be changed.)

The first node is swapped with the second, the third with the fourth, and so on. If the list has an odd number of nodes, the last node has no partner and stays where it is.

On this website your program prints the values of the resulting list. The judge only sees those values, but the intended solution changes the links between the nodes, not the values stored in them.

Input format: the first line is n, the number of nodes. The second line has the n node values from head to tail separated by spaces; it is an empty line when n is 0.

Output format: one line with the values of the resulting list from head to tail, separated by single spaces. For an empty list print an empty line.

## Examples

**Example 1**

```
Input:  head = [1,2,3,4]
Output: [2,1,4,3]
```

The pairs (1,2) and (3,4) are both swapped.
**Example 2**

```
Input:  head = []
Output: []
```

The list is empty, so there is nothing to swap.
**Example 3**

```
Input:  head = [1,2,3]
Output: [2,1,3]
```

The pair (1,2) is swapped. Node 3 has no partner, so it stays last.

## Constraints

- `The number of nodes in the list is in the range [0, 100].`
- `0 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

Draw a pair a, b together with the node before it and the node after it. Which next pointers change when the pair is swapped?

</details>

<details><summary>Hint 2</summary>

The head of the list changes. Put a dummy node in front of it so the first pair is not a special case.

</details>

<details><summary>Hint 3</summary>

Keep a pointer prev to the node before the current pair. Swap with three link changes, move prev to the node that is now second in the pair, and stop when fewer than two nodes are left after prev.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2 3 4
```

Expected output:

```
2 1 4 3
```
**Test 2**

Input:

```
0

```

Expected output:

```

```
**Test 3**

Input:

```
3
1 2 3
```

Expected output:

```
2 1 3
```

