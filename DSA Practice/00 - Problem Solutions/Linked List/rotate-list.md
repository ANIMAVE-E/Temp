# Rotate List

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: linked list, two pointers · Category: Linked List

> Brute force to optimized: moving the last node to the front again and again versus closing the list into a ring and cutting it at the right place.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/rotate-list  
Code editor: https://algorithmxlr8.io/solve-dsa/rotate-list

## 1. Problem Statement

**Problem Summary:** Rotate a linked list to the right by k places: the last k nodes move, in their order, to the front. k can be far larger than the length of the list.

| Aspect | Detail |
|---|---|
| Input | The head of a list with 0 to 500 nodes and an integer k with 0 <= k <= 2 * 10^9 |
| Output | The head of the rotated list |
| Key Insight | Only k mod length matters, and the new tail is the node at position length - k mod length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Rotate by k places" with k up to 2 * 10^9 | Reduce k modulo the length first |
| Linked list with no random access | Count the length and find the tail in one pass |
| The end of the list must connect to its start | Link the tail to the head to form a ring, then cut it |

---

## 3. Understand the Problem

Rotating once to the right takes the last node and puts it in front. Rotating length times gives back the original list, so a rotation by k is the same as a rotation by k mod length. After a rotation by k, with 0 < k < length, the list starts at the node that was k positions from the end, the old tail is followed by the old head, and the node just before the new head becomes the new tail.

> **Analogy: A Train on a Circular Track**
> 
> Picture the carriages coupled into a ring on a circular track. Rotating the train is only a matter of choosing where to uncouple it: open the coupling k carriages before the end, and the carriage behind that gap now leads the train.

---

## 4. Understand with Examples

### Example: head = [1,2,3,4,5], k = 2

The last two nodes, 4 and 5, move to the front: [4,5,1,2,3]. The new tail is 3, the node at position length - k = 3 from the start.

### Example: head = [0,1,2], k = 4

4 mod 3 = 1, so this is a single rotation: the last node 2 moves to the front, giving [2,0,1].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Rotating by the length of the list gives back the same list, so only k mod length rotations matter.  
>   
> Observation 2: With k reduced, the new tail is the (length - k)-th node and the new head is the node right after it.  
>   
> Observation 3: The old tail must point to the old head, which is easy once we connect the tail to the head and close the list into a ring.

So one pass gives the length and the tail, and a second partial pass finds the new tail; no rotation has to be simulated at all.

---

## 6. Brute Force Solution

Simulate the rotations one at a time. Count the length first and reduce k to k mod length, otherwise k = 2 * 10^9 would never finish. Each single rotation walks to the second to last node, detaches the last node and puts it in front of the head.

**python**

```python
def rotate_right(head, k):
    if head is None or head.next is None:
        return head
    length = 0
    node = head
    while node:
        length += 1
        node = node.next
    for _ in range(k % length):
        prev = head
        while prev.next.next:
            prev = prev.next
        last = prev.next
        prev.next = None
        last.next = head
        head = last
    return head
```

**java**

```java
class Solution {
    public ListNode rotateRight(ListNode head, int k) {
        if (head == null || head.next == null) return head;
        int length = 0;
        for (ListNode node = head; node != null; node = node.next) length++;
        int steps = k % length;
        for (int s = 0; s < steps; s++) {
            ListNode prev = head;
            while (prev.next.next != null) prev = prev.next;
            ListNode last = prev.next;
            prev.next = null;
            last.next = head;
            head = last;
        }
        return head;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    ListNode* rotateRight(ListNode* head, int k) {
        if (!head || !head->next) return head;
        int length = 0;
        for (ListNode* node = head; node; node = node->next) length++;
        int steps = k % length;
        for (int s = 0; s < steps; s++) {
            ListNode* prev = head;
            while (prev->next->next) prev = prev->next;
            ListNode* last = prev->next;
            prev->next = nullptr;
            last->next = head;
            head = last;
        }
        return head;
    }
};
```

### Why the code is written this way

- Lists with zero or one node never change, so they are returned right away.
- Reducing k first is essential: without it the loop could run two billion times.
- Each step walks to the node before the last one, because a singly linked list cannot go backwards.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n * min(k, n)), which is O(n^2) in the worst case: up to n - 1 single rotations, each walking the list.  
> **Space:** O(1), only a few pointers.

**Limitation:** every single rotation walks the whole list again just to find the last node, while all the rotations together only move one block of k nodes to the front, which takes a constant number of link changes.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> All k rotations together move the last k nodes, as one block and in their original order, to the front. So we only need to know where to cut. One walk finds the tail and the length n. Reduce k to k mod n; if it is 0 the list does not change. Otherwise the new tail is the (n - k)-th node, reached with n - k - 1 steps from the head, and its next node is the new head. Now change three links: the new tail points to null, the old tail points to the old head, and the new head is returned. Thinking of it as closing the list into a ring and cutting the ring after the new tail makes these three changes easy to remember.

Count the length, reduce k, link the tail to the head and cut after the (n - k)-th node: O(n) time and O(1) space.

---

## 9. Optimized Solution

### Dry run for head = [1,2,3,4,5], k = 2

| Step | Action | State |
|---|---|---|
| 1 | walk to the tail and count the nodes | length = 5, tail = 5 |
| 2 | reduce k | k = 2 mod 5 = 2 |
| 3 | steps from the head to the new tail | length - k - 1 = 2 |
| 4 | move new_tail from 1 two times | new_tail = 3 |
| 5 | new_head = new_tail.next | new_head = 4 |
| 6 | cut after 3 and link the tail 5 to the old head 1 | 4 -> 5 -> 1 -> 2 -> 3 |

**python**

```python
def rotate_right(head, k):
    if head is None or head.next is None:
        return head
    length, tail = 1, head
    while tail.next:
        tail = tail.next
        length += 1
    k %= length
    if k == 0:
        return head
    new_tail = head
    for _ in range(length - k - 1):
        new_tail = new_tail.next
    new_head = new_tail.next
    new_tail.next = None
    tail.next = head
    return new_head
```

**java**

```java
class Solution {
    public ListNode rotateRight(ListNode head, int k) {
        if (head == null || head.next == null) return head;
        int length = 1;
        ListNode tail = head;
        while (tail.next != null) {
            tail = tail.next;
            length++;
        }
        k %= length;
        if (k == 0) return head;
        ListNode newTail = head;
        for (int i = 0; i < length - k - 1; i++) newTail = newTail.next;
        ListNode newHead = newTail.next;
        newTail.next = null;
        tail.next = head;
        return newHead;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    ListNode* rotateRight(ListNode* head, int k) {
        if (!head || !head->next) return head;
        int length = 1;
        ListNode* tail = head;
        while (tail->next) {
            tail = tail->next;
            length++;
        }
        k %= length;
        if (k == 0) return head;
        ListNode* newTail = head;
        for (int i = 0; i < length - k - 1; i++) newTail = newTail->next;
        ListNode* newHead = newTail->next;
        newTail->next = nullptr;
        tail->next = head;
        return newHead;
    }
};
```

### Why This Works

After k mod n rotations to the right, the last k nodes come first, in their original order, followed by the first n - k nodes. The (n - k)-th node is therefore the new tail and its successor is the new head. Linking the old tail to the old head joins the two blocks in the right order, and cutting after the new tail ends the list in the right place. The k == 0 check returns lists that do not change before anything is cut.

> **Time and Space Complexity**
> 
> **Time:** O(n): one pass to find the tail and at most one more partial pass to the new tail.  
> **Space:** O(1), only a few pointers.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| One rotation at a time (k reduced) | O(n^2) | O(1) | Shows the definition, slow for long lists. |
| Copy the values to an array and rotate | O(n) | O(n) | Easy, but rewrites values and uses extra memory. |
| Ring and cut | O(n) | O(1) | Recommended. |

---

## 11. Key Takeaways

For rotations, never simulate step by step: reduce k modulo the length, then find the cut point. In a linked list, connecting the tail to the head turns the rotation into choosing where to break the ring.

### Common Mistakes

- Forgetting k mod n, so the code walks billions of steps or runs off the end of the list.
- Taking k mod 0 when the list is empty, which crashes.
- Forgetting to set the new tail's next to null, which leaves a cycle in the list.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty list | Return null. |
| Single node | Every rotation gives the same list. |
| k is a multiple of the length (including k = 0) | The list is unchanged. |
| k much larger than the length | Only k mod length matters, for example k = 2 * 10^9. |

### Interview Tips

Say the k mod n reduction out loud before writing any loop, and handle the empty list before computing it. Those are the two things interviewers check first.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now rotate to the left by k"**, think: a left rotation by k is a right rotation by (n - k mod n) mod n, so the new tail is simply the (k mod n)-th node.

### Interview Follow-up Questions

- How would you rotate to the left instead of to the right?
- How would you rotate an array in place by k with O(1) extra space?
- How would you rotate only the part of the list between positions left and right?

### Pattern Connections

- Rotate Array (the same rotation on an array, often solved with three reversals).
- Remove Nth Node From End of List (finding a node counted from the end).
- Reverse Linked List II (rewiring one block of a list).
- Split Linked List in Parts (cutting a list at computed positions).

> **Complexity Summary**
> 
> Simulating one rotation at a time costs O(n^2) even after reducing k; finding the length and cutting the ring after the new tail takes O(n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** linked list length plus a cut point.
- **Reduce:** k = k mod n, and return early when it is 0.
- **Cut:** the new tail is node n - k, the new head is its next, the old tail points to the old head.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given the head of a linked list, rotate the list to the right by k places.

Rotating the list to the right by one place moves its last node to the front, so the old last node becomes the new head. Rotating by k places repeats this k times. Note that k can be much larger than the number of nodes in the list.

The list may be empty, in which case it stays empty.

Input format: the first line is n, the number of nodes. The second line has the n node values from head to tail separated by spaces; it is an empty line when n is 0. The third line is k.

Output format: one line with the values of the resulting list from head to tail, separated by single spaces. For an empty list print an empty line.

## Examples

**Example 1**

```
Input:  head = [1,2,3,4,5], k = 2
Output: [4,5,1,2,3]
```

rotate 1 steps to the right: [5,1,2,3,4]. rotate 2 steps to the right: [4,5,1,2,3].
**Example 2**

```
Input:  head = [0,1,2], k = 4
Output: [2,0,1]
```

rotate 1 steps to the right: [2,0,1]. rotate 2 steps to the right: [1,2,0]. rotate 3 steps to the right: [0,1,2]. rotate 4 steps to the right: [2,0,1].

## Constraints

- `The number of nodes in the list is in the range [0, 500].`
- `-100 <= Node.val <= 100`
- `0 <= k <= 2 * 10^9`

## Hints

<details><summary>Hint 1</summary>

Rotating a list of length n by n places gives back the same list. What does that tell you about a large k?

</details>

<details><summary>Hint 2</summary>

After reducing k, which node becomes the new head, and which node becomes the new tail?

</details>

<details><summary>Hint 3</summary>

Find the length and the tail in one pass, connect the tail to the head, walk n - k - 1 steps from the head to the new tail, and break the link after it.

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
5
1 2 3 4 5
2
```

Expected output:

```
4 5 1 2 3
```
**Test 2**

Input:

```
3
0 1 2
4
```

Expected output:

```
2 0 1
```

