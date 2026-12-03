# Intersection of Two Linked Lists

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: storing one list's nodes in a set versus two pointers that switch lists upon reaching the end, equalizing length differences.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/intersection-of-two-linked-lists  
Code editor: https://algorithmxlr8.io/solve-dsa/intersection-of-two-linked-lists

## 1. Problem Statement

Given the heads of two singly linked lists **headA** and **headB**, return the node at which the two lists intersect (share the exact same node onward), or null if the two lists do not intersect.

![](../images/intersection-of-two-linked-lists/1785018126215-140536410.png)

*Two pointers, each switching to the other list once they reach the end of their own*

| Aspect | Detail |
|---|---|
| Input | The heads of two singly linked lists, headA and headB, which may share a common tail |
| Output | The first shared node (by reference, not just by value), or null if the lists never intersect |
| Goal | Find the intersection using O(1) extra space, without knowing either list's length in advance |
| Constraints | The number of nodes in each list is in the range [0, 3 * 10^4]; 1 <= Node.val <= 10^5; the intersected portion (if any) has a length in the range [1, 3 * 10^4] |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Two lists may share a common TAIL, of unknown alignment | The two lists have different "extra" lengths before that shared tail begins; equalizing this difference is the key challenge |
| An O(1) space solution is explicitly desired, without pre-computing either list's length | Two pointers, each redirected to the OTHER list's head once they reach their own list's end, naturally equalize the length difference over one combined pass |
| Comparing NODE IDENTITY (not value) matters, since two different nodes could coincidentally share the same value | Pointer/reference equality must be used for the comparison, not a value comparison |

---

## 3. Understand the Problem

Given two singly linked lists that might share a common tail (the exact same nodes from some point onward), find the first shared node, or determine that no such intersection exists.

> **Analogy: Two Roads Merging Into One Shared Final Stretch**
> 
> Like two separate roads of different lengths that eventually merge into the exact same final stretch of highway. Two drivers, one starting on each road, and each driver, upon reaching the end of their own road, immediately continues onto the START of the OTHER road instead; since together they now drive the combined total distance of both roads exactly once each, they're guaranteed to arrive at the merge point (if one exists) at the exact same moment.

![](../images/intersection-of-two-linked-lists/1785018128270-783239485.png)

*Redirecting each pointer to the other list's head exactly equalizes the two lists' differing lengths*

---

## 4. Understand with Examples

### Example: listA-only = [4,1], listB-only = [5,6,1], shared tail = [8,4,5]

| Step | Result | Why |
|---|---|---|
| listA = [4,1,8,4,5] (length 5), listB = [5,6,1,8,4,5] (length 6), sharing the tail starting at value 8 | Intersection node: the one valued 8 | This is the first node that both lists have in common |
| Answer | Node with value 8 | The two lists genuinely share every node from this point onward |

### Example: two lists with no shared nodes at all

| Step | Result | Why |
|---|---|---|
| Both pointers, after being redirected once each, eventually reach null simultaneously | No intersection found | The two lists never actually share any node, even if some values happen to coincide |
| Answer | null | No true (by-reference) intersection exists |

---

## 5. How Should We Think?

Before computing each list's exact length to figure out how to align them, notice that redirecting each pointer to the other list's head, upon reaching its own end, automatically equalizes any length difference.

> 💡 **Building the Intuition**
> 
> Observation 1: If the two lists intersect, they share some common tail, meaning listA's length equals (listA's unique prefix) + (shared tail), and similarly for listB; the two lists' unique prefixes may differ in length.  
>   
> Observation 2: Two pointers starting at headA and headB respectively, each walking forward normally, would reach the shared tail at DIFFERENT times if the unique prefixes have different lengths, making a naive simultaneous walk fail to detect the intersection directly.  
>   
> Observation 3: If, upon reaching the end of its own list (null), a pointer is redirected to the START of the OTHER list, then by the time both pointers have each walked their own full list once and the other list's prefix, they will have each covered the exact same TOTAL distance (lenA + lenB), landing them on the same node at the same time.  
>   
> Observation 4: If the lists genuinely intersect, this guarantees the two pointers meet exactly at the intersection node; if they don't intersect, both pointers simply reach null (undefined/None) at the exact same moment, which is detected by the same equality check.  
>   
> Recognizing that redirecting each pointer to the OTHER list's head exactly compensates for any length difference between the two lists, without ever needing to compute either length explicitly, is the elegant core insight here.

This is a two-pointer technique that cleverly equalizes an unknown length difference between two sequences by having each pointer walk BOTH sequences (in a different order), guaranteeing they cover the same total distance.

---

## 6. Brute Force Solution

Store every node from list A in a set, then walk through list B checking whether each of its nodes already appears in that set.

### Step by step algorithm

- Walk through list A, storing every node (by reference/identity) in a set.
- Walk through list B; the first node found to already be in the set is the intersection node.

**python**

```python
def get_intersection_node(headA, headB):
    nodes_in_a = set()
    node = headA
    while node:
        nodes_in_a.add(id(node))                                           # remember every node object in list A
        node = node.next
    node = headB
    while node:
        if id(node) in nodes_in_a:                                         # the first node from B also in A is the intersection
            return node
        node = node.next
    return None


if __name__ == "__main__":
    common = ListNode(8, ListNode(4, ListNode(5)))
    headA = ListNode(4, ListNode(1, common))
    headB = ListNode(5, ListNode(6, ListNode(1, common)))
    result = get_intersection_node(headA, headB)
    print(result.val if result else None)
```

**java**

```java
import java.util.*;

public class Main {
    ListNode getIntersectionNode(ListNode headA, ListNode headB) {
        Set<ListNode> nodesInA = new HashSet<>();
        for (ListNode node = headA; node != null; node = node.next) nodesInA.add(node);   // remember every node object in list A
        for (ListNode node = headB; node != null; node = node.next) {
            if (nodesInA.contains(node)) return node;                                       // the first node from B also in A is the intersection
        }
        return null;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode common = new ListNode(8, new ListNode(4, new ListNode(5)));
        ListNode headA = new ListNode(4, new ListNode(1, common));
        ListNode headB = new ListNode(5, new ListNode(6, new ListNode(1, common)));
        ListNode result = solution.getIntersectionNode(headA, headB);
        System.out.println(result != null ? result.val : "null");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

ListNode *getIntersectionNode(ListNode *headA, ListNode *headB) {
    unordered_set<ListNode*> nodesInA;
    for (ListNode* node = headA; node; node = node->next) nodesInA.insert(node);         // remember every node object in list A
    for (ListNode* node = headB; node; node = node->next) {
        if (nodesInA.count(node)) return node;                                             // the first node from B also in A is the intersection
    }
    return nullptr;
}

int main() {
    ListNode* common = new ListNode(8, new ListNode(4, new ListNode(5)));
    ListNode* headA = new ListNode(4, new ListNode(1, common));
    ListNode* headB = new ListNode(5, new ListNode(6, new ListNode(1, common)));
    ListNode* result = getIntersectionNode(headA, headB);
    cout << (result ? to_string(result->val) : "null") << endl;
    return 0;
}
```

### Why the code is written this way

- The set stores node identities (references/pointers), not values, since the intersection must be the exact same node object, not merely a coincidentally equal value.
- List A is fully processed first, since the set needs to be completely built before list B can be checked against it.
- The function returns the first matching node found while walking list B, which is guaranteed to be the true intersection point.

---

## 7. Analyze the Brute Force

Every node of list B is checked against the complete set of list A's nodes, so the true intersection (if any) is always correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(m + n), where m and n are the lengths of the two lists.  
> **Space:** O(m), for storing every node of list A in the set.

**Limitation:** storing every node of one list in a set uses O(m) extra space, when a clever two-pointer technique (redirecting each pointer to the other list once it reaches its own end) can find the exact same intersection using only O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force stores an entire list's nodes in a set. Instead, use two pointers, pA starting at headA and pB starting at headB. Advance each by one node per step; whenever a pointer reaches the end of its own list (becomes null), redirect it to the START of the OTHER list instead of stopping. Continue until the two pointers point to the exact same node (the intersection) or both simultaneously become null (no intersection).

Initialize pA to headA and pB to headB. While pA is not the same node as pB, advance each: if pA is null, set it to headB, otherwise advance it to pA.next (and symmetrically for pB with headA). Return pA once the loop ends, whether that's the intersection node or null.

---

## 9. Optimized Solution

Two pointers walk their own list then the other's, guaranteeing they cover equal total distance and meet at the intersection.

### Dry run for listA-only=[4,1], listB-only=[5,6,1], shared tail=[8,4,5] (listA length 5, listB length 6)

| Step | pA | pB | Same node? |
|---|---|---|---|
| 1 | 1 | 6 | No |
| 2 | 8 | 1 | No |
| 3 | 4 | 8 | No |
| 4 | 5 | 4 | No |
| 5 | null (redirect to headB next) | 5 | No |
| 6 | 5 (B's head) | null (redirect to headA next) | No |
| 7 | 6 | 4 (A's head) | No |
| 8 | 1 | 1 | No (same value, different position in walk, continue) |
| 9 | 8 | 8 | Yes! Same node, intersection found |

> **Final answer**
> 
> Both pointers land on the node valued 8 at step 9, correctly identifying the intersection.

**python**

```python
def get_intersection_node(headA, headB):
    p_a, p_b = headA, headB
    while p_a is not p_b:
        p_a = headB if p_a is None else p_a.next                           # once A's pointer runs out, redirect it to B's head
        p_b = headA if p_b is None else p_b.next                           # once B's pointer runs out, redirect it to A's head
    return p_a                                                              # they meet at the intersection, or both become None together


if __name__ == "__main__":
    common = ListNode(8, ListNode(4, ListNode(5)))
    headA = ListNode(4, ListNode(1, common))
    headB = ListNode(5, ListNode(6, ListNode(1, common)))
    result = get_intersection_node(headA, headB)
    print(result.val if result else None)
```

**java**

```java
import java.util.*;

public class Main {
    ListNode getIntersectionNode(ListNode headA, ListNode headB) {
        ListNode pA = headA, pB = headB;
        while (pA != pB) {
            pA = (pA == null) ? headB : pA.next;                                    // once A's pointer runs out, redirect it to B's head
            pB = (pB == null) ? headA : pB.next;                                    // once B's pointer runs out, redirect it to A's head
        }
        return pA;                                                                    // they meet at the intersection, or both become null together
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode common = new ListNode(8, new ListNode(4, new ListNode(5)));
        ListNode headA = new ListNode(4, new ListNode(1, common));
        ListNode headB = new ListNode(5, new ListNode(6, new ListNode(1, common)));
        ListNode result = solution.getIntersectionNode(headA, headB);
        System.out.println(result != null ? result.val : "null");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

ListNode *getIntersectionNode(ListNode *headA, ListNode *headB) {
    ListNode *pA = headA, *pB = headB;
    while (pA != pB) {
        pA = (pA == nullptr) ? headB : pA->next;                                   // once A's pointer runs out, redirect it to B's head
        pB = (pB == nullptr) ? headA : pB->next;                                   // once B's pointer runs out, redirect it to A's head
    }
    return pA;                                                                       // they meet at the intersection, or both become nullptr together
}

int main() {
    ListNode* common = new ListNode(8, new ListNode(4, new ListNode(5)));
    ListNode* headA = new ListNode(4, new ListNode(1, common));
    ListNode* headB = new ListNode(5, new ListNode(6, new ListNode(1, common)));
    ListNode* result = getIntersectionNode(headA, headB);
    cout << (result ? to_string(result->val) : "null") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(m + n), since each pointer traverses at most its own list plus the other list once.  
> **Space:** O(1) extra, using only the 2 pointer variables.

### Why This Works

By the time both pointers have each traversed their own list once, plus however much of the other list they've covered, they will have BOTH walked exactly (length of A + length of B) nodes total. If an intersection exists at some point, both pointers arrive at that exact node simultaneously, since the "extra" unique-prefix length difference between the two lists gets exactly compensated for by this redirect-to-the-other-list mechanism. If no intersection exists, both pointers simply reach null at exactly the same step (having each traversed the full combined length), satisfying the same termination check.

| Case | What happens |
|---|---|
| pA reaches null (end of its current list) | Redirect it to headB (or, on its second pass, effectively continues into B's list) |
| pB reaches null (end of its current list) | Redirect it to headA (symmetrically) |
| pA and pB point to the same node | This is the intersection (or both are null, meaning no intersection) |

### Code walkthrough

- The pA == pB comparison checks node IDENTITY (reference/pointer equality), correctly distinguishing a true intersection from merely coincidentally equal values.
- The redirect logic (pA = pA == null ? headB : pA.next) elegantly combines "keep advancing normally" and "switch to the other list" into a single line.
- Returning pA (rather than pB) is arbitrary but sufficient, since by the time the loop ends, both pointers point to the exact same node (or both are null).

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (store list A's nodes in a set) | O(m + n) | O(m) | Requires storing an entire list's worth of node references |
| Optimized (two pointers, redirect to the other list) | O(m + n) | O(1) extra | Elegantly equalizes any length difference without ever computing either list's length |

---

## 11. Key Takeaways

The "redirect each pointer to the other sequence's start" technique is a broadly elegant way to equalize an unknown length difference between two sequences without ever computing either length explicitly, guaranteeing both pointers cover the exact same total distance.

### Common mistakes

- Comparing node VALUES instead of node references/identities, which would incorrectly report an "intersection" whenever two unrelated nodes happen to share the same value.
- Forgetting to redirect a pointer to the OTHER list's head when it reaches null, instead simply stopping, which breaks the length-equalizing guarantee.
- Assuming both lists must have the same length before intersecting, which isn't required at all; the technique works correctly regardless of how different the two "unique prefix" lengths are.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| The two lists never intersect at all | Both pointers reach null (None) at exactly the same step, correctly returning null |
| One or both lists are empty | The loop condition handles this correctly, immediately returning null since both pointers start as null-equivalent |
| The two lists are IDENTICAL (same head) | The pointers are equal from the very first comparison, immediately returning that shared head |

### Interview tips

- Explicitly explain WHY redirecting each pointer to the other list's head equalizes any length difference (both pointers end up covering length A + length B total, regardless of how that's split between the two lists), since this justification is the elegant core of the solution.

> **If The Interviewer Says This, Think This**
> 
> "Find where two linked lists intersect, using O(1) space, without knowing their lengths" points toward the two-pointer technique where each pointer switches to the other list upon reaching its own end.

### Interview Follow-up Questions

- How would you solve this if you were allowed to compute each list's length first? Compute both lengths, advance the pointer of the longer list by the length difference first, then walk both pointers together in lockstep until they match, an equivalent but less elegant approach.
- How would this change for DOUBLY linked lists? The core two-pointer redirect technique still applies identically, since it only relies on forward traversal.
- What if the lists could have a cycle as well as an intersection? This combination would require first detecting and handling any cycles (via Floyd's algorithm) before this intersection technique could be safely applied, since an infinite loop could otherwise occur.

### Pattern Connections

- A distinctive two-pointer technique, different in spirit from the classic slow/fast speed-ratio pointers seen in Linked List Cycle and Middle of the Linked List, instead using a "switch lists upon reaching the end" trick to equalize length differences.

> **Complexity Summary**
> 
> Brute force: O(m + n) time, O(m) space.  
> Optimized (two pointers, redirect to the other list): O(m + n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Two pointers, each redirected to the OTHER list's head upon reaching the end of its own
- **Core Idea:** By the time both pointers have traversed length A + length B total nodes, they must meet at the intersection (or both reach null together)
- **Time:** O(m + n)
- **Space:** O(1)
- **Most Important Observation:** Redirecting each pointer to the other list's head exactly equalizes any unknown length difference, without ever computing either list's length
- **Interview Difficulty:** Easy
- **One-line memory trick:** pA = pA ? pA.next : headB; pB = pB ? pB.next : headA; they meet at the intersection

---

# Practice in the code editor

## Problem

Given the heads of two singly linked-lists headA and headB, return the node at which the two lists intersect. If the two linked lists have no intersection at all, return null.

Two lists intersect when, from some node on, they share the very same nodes (not just equal values). From the intersection node to the end, both lists continue through exactly the same nodes. It is guaranteed that there are no cycles anywhere in the linked structure, and the lists must retain their original structure after your function returns.

Follow-up: could you write a solution that runs in O(m + n) time and use only O(1) memory?

Input format: the first line contains three integers nA, nB and nC. List A is made of nA nodes of its own followed by the nC shared nodes, and list B is made of nB nodes of its own followed by the same nC shared nodes. The second line contains the nA values of list A's own part, the third line contains the nB values of list B's own part, and the fourth line contains the nC values of the shared part. A line is empty when its count is 0.

Output format: print the value of the intersection node (the first shared node), or -1 if the lists do not intersect (nC is 0). This version prints -1 in place of null.

## Examples

**Example 1**

```
Input:  listA = [4,1,8,4,5], listB = [5,6,1,8,4,5], shared part = [8,4,5]
Output: 8
```

List A is 4 -> 1 -> 8 -> 4 -> 5 and list B is 5 -> 6 -> 1 -> 8 -> 4 -> 5. The nodes 8 -> 4 -> 5 are shared, so the intersection node has value 8. The two nodes with value 1 have equal values but are different nodes, so they are not the intersection.
**Example 2**

```
Input:  listA = [2,6,4], listB = [1,5], shared part = []
Output: -1
```

The two lists do not intersect, so the answer is null, printed as -1.

## Constraints

- `0 <= nA, nB, nC`
- `1 <= nA + nC <= 3 * 10^4`
- `1 <= nB + nC <= 3 * 10^4`
- `1 <= Node.val <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Use two pointers, pA starting at headA and pB starting at headB, advancing one node per step.

</details>

<details><summary>Hint 2</summary>

When a pointer reaches the end of its own list (null), redirect it to the START of the OTHER list instead of stopping.

</details>

<details><summary>Hint 3</summary>

This equalizes any length difference between the two lists; the pointers meet exactly at the intersection, or both become null together if none exists.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int nA, nB, nC;
    cin >> nA >> nB >> nC;
    vector<int> aOnly(nA), bOnly(nB), common(nC);
    for (int i = 0; i < nA; i++) cin >> aOnly[i];
    for (int i = 0; i < nB; i++) cin >> bOnly[i];
    for (int i = 0; i < nC; i++) cin >> common[i];

    // Write your solution here.
    // Build list A as aOnly followed by the shared common tail, and list
    // B as bOnly followed by the SAME shared common tail (or no shared
    // tail if nC == 0). Print the value at the intersection node, or -1
    // if the lists do not intersect.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int nA = sc.nextInt(), nB = sc.nextInt(), nC = sc.nextInt();
        int[] aOnly = new int[nA], bOnly = new int[nB], common = new int[nC];
        for (int i = 0; i < nA; i++) aOnly[i] = sc.nextInt();
        for (int i = 0; i < nB; i++) bOnly[i] = sc.nextInt();
        for (int i = 0; i < nC; i++) common[i] = sc.nextInt();

        // Write your solution here.
        // Build list A as aOnly followed by the shared common tail, and list
        // B as bOnly followed by the SAME shared common tail (or no shared
        // tail if nC == 0). Print the value at the intersection node, or -1
        // if the lists do not intersect.
    }
}

```

**python**

```python
def main():
    nA, nB, nC = map(int, input().split())
    a_only = list(map(int, input().split())) if nA > 0 else []
    b_only = list(map(int, input().split())) if nB > 0 else []
    common = list(map(int, input().split())) if nC > 0 else []

    # Write your solution here.
    # Build list A as a_only followed by the shared common tail, and list
    # B as b_only followed by the SAME shared common tail (or no shared
    # tail if nC == 0). Print the value at the intersection node, or -1
    # if the lists do not intersect.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split('\n');
const [nA, nB, nC] = data[0].split(' ').map(Number);
const aOnly = data[1] ? data[1].trim().split(' ').filter(Boolean).map(Number) : [];
const bOnly = data[2] ? data[2].trim().split(' ').filter(Boolean).map(Number) : [];
const common = data[3] ? data[3].trim().split(' ').filter(Boolean).map(Number) : [];

// Write your solution here.
// Build list A as aOnly followed by the shared common tail, and list
// B as bOnly followed by the SAME shared common tail (or no shared
// tail if nC == 0). Print the value at the intersection node, or -1
// if the lists do not intersect.

```

## Sample test cases

**Test 1**

Input:

```
2 3 3
4 1
5 6 1
8 4 5
```

Expected output:

```
8
```
**Test 2**

Input:

```
3 2 0
2 6 4
1 5

```

Expected output:

```
-1
```

