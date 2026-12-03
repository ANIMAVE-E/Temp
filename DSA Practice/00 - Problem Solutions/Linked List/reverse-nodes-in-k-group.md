# Reverse Nodes in k-Group

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: extracting and rebuilding versus a recursive in-place reversal applied to each fixed-size group, guarded by a look-ahead check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reverse-nodes-in-k-group  
Code editor: https://algorithmxlr8.io/solve-dsa/reverse-nodes-in-k-group

## 1. Problem Statement

Given the head of a linked list, reverse the nodes of the list k at a time, and return the modified list. k is a positive integer, and if the number of nodes is not a multiple of k, the LEFT-OUT nodes at the end should remain in their original order (not reversed).

![](../images/reverse-nodes-in-k-group/1785020913510-927565509.png)

*Every full group of exactly k nodes gets reversed; any leftover partial group at the end is left untouched*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list, and a positive integer k |
| Output | The head of the list, with every full group of k consecutive nodes reversed |
| Goal | Reverse groups of exactly k nodes at a time, leaving any trailing partial group untouched, ideally using O(1) extra space |
| Constraints | The number of nodes is in the range [1, 5000]; 0 <= Node.val <= 1000; 1 <= k <= number of nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Reverse in FIXED-SIZE groups, repeated across the whole list | A direct generalization of Reverse Linked List II's bounded sub-range reversal, applied repeatedly, group by group |
| A trailing partial group must be LEFT UNTOUCHED | A "look-ahead" check is needed before reversing each group, to confirm at least k nodes remain |

---

## 3. Understand the Problem

The list is processed in consecutive chunks of exactly k nodes; each full chunk gets internally reversed, and chunks are then re-linked together in order. If the very last chunk has fewer than k nodes, it is left exactly as-is.

> **Analogy: Reversing Fixed-Size Blocks of a Train**
> 
> Like a train made of many cars, grouped conceptually into blocks of exactly k cars each. Each FULL block of k cars gets internally reversed (the order of cars within that block flips), while the blocks themselves stay in their original sequence relative to each other. If the very last remaining group of cars is smaller than k (not a full block), it is left alone entirely, uncoupled and unreversed.

![](../images/reverse-nodes-in-k-group/1785020915277-683041986.png)

*Before reversing any group, a look-ahead check confirms whether at least k nodes remain; if not, that trailing group is left untouched*

---

## 4. Understand with Examples

### Example: head = [1,2,3,4,5], k = 2

| Step | Result | Why |
|---|---|---|
| Group 1 (nodes 1,2): reversed to 2,1 | First group reversed | A full group of exactly k=2 nodes |
| Group 2 (nodes 3,4): reversed to 4,3 | Second group reversed | Another full group of k=2 |
| Remaining (node 5): only 1 node left, fewer than k=2 | Left untouched | Not a full group, so it stays as-is |
| Answer | [2,1,4,3,5] | Every full group reversed; the trailing partial group untouched |

### Example: head = [1,2,3,4,5], k = 3

| Step | Result | Why |
|---|---|---|
| Group 1 (nodes 1,2,3): reversed to 3,2,1 | First group reversed | A full group of exactly k=3 nodes |
| Remaining (nodes 4,5): only 2 nodes left, fewer than k=3 | Left untouched | Not a full group |
| Answer | [3,2,1,4,5] | The one full group reversed; the trailing partial group untouched |

---

## 5. How Should We Think?

Before reversing everything blindly (or extracting into an array), notice that this problem is exactly the bounded sub-range reversal (as in Reverse Linked List II) applied REPEATEDLY, once per group of k nodes, with a crucial look-ahead check before each reversal.

> 💡 **Building the Intuition**
> 
> Observation 1: Reversing a single group of exactly k nodes uses the same standard iterative reversal technique (prev/curr/next pointers) as the classic Reverse Linked List problem, just bounded to k steps instead of the whole list.  
>   
> Observation 2: BEFORE reversing any group, it must first be confirmed that at least k nodes actually remain from the current position; otherwise that trailing group must be left completely untouched.  
>   
> Observation 3: After reversing a full group, the ORIGINAL head of that group (now its tail, after reversal) needs its next pointer connected to whatever comes after: specifically, the result of applying this SAME process to the rest of the list.  
>   
> Observation 4: This naturally suggests a recursive structure: reverse one group, then recursively solve "the rest of the list" and attach the result, or equivalently, an iterative version using an explicit stack of "previous group's tail" pointers.  
>   
> Recognizing this as "apply Reverse Linked List II's technique repeatedly, guarded by a look-ahead check" directly connects this problem to two already-covered techniques in this category.

This is the standard iterative reversal technique bounded to groups of exactly k nodes, repeated across the list, with a look-ahead check guarding the final possibly-partial group.

---

## 6. Brute Force Solution

Extract every value into an array, reverse each full k-sized chunk of the array in place, leaving any trailing partial chunk untouched, then rebuild the list from the modified array.

### Step by step algorithm

- Walk through the list, collecting every value into an array.
- Repeatedly reverse each consecutive chunk of exactly k elements, advancing by k each time, stopping once fewer than k elements remain.

**python**

```python
def reverse_k_group(values, k):
    result = values[:]
    i = 0
    while i + k <= len(result):                                            # only reverse FULL groups of exactly k
        result[i:i + k] = reversed(result[i:i + k])
        i += k
    return result


if __name__ == "__main__":
    print(reverse_k_group([1, 2, 3, 4, 5], 2))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> reverseKGroup(List<Integer> values, int k) {
        List<Integer> result = new ArrayList<>(values);
        int i = 0;
        while (i + k <= result.size()) {                                            // only reverse FULL groups of exactly k
            Collections.reverse(result.subList(i, i + k));
            i += k;
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<Integer> values = Arrays.asList(1, 2, 3, 4, 5);
        System.out.println(solution.reverseKGroup(values, 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> reverseKGroup(vector<int>& values, int k) {
    vector<int> result = values;
    int i = 0;
    while (i + k <= (int)result.size()) {                                          // only reverse FULL groups of exactly k
        reverse(result.begin() + i, result.begin() + i + k);
        i += k;
    }
    return result;
}

int main() {
    vector<int> values = {1, 2, 3, 4, 5};
    vector<int> result = reverseKGroup(values, 2);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The loop condition (i + k <= size) naturally stops BEFORE processing any trailing group smaller than k, correctly leaving it untouched.
- Reversing each chunk directly in the array mirrors exactly what the linked-list version must achieve using pointer re-linking instead.

---

## 7. Analyze the Brute Force

Correctly reverses every full group of k while leaving any trailing partial group untouched, since the loop bound naturally excludes it.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to collect plus one to reverse chunks and rebuild.  
> **Space:** O(n), for the intermediate array and the entirely new set of nodes created.

**Limitation:** extracting values and creating brand new nodes ignores that the EXISTING nodes can simply be re-linked in place, achieving the same result with O(1) extra space (aside from recursion, if used).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds an entirely new list. Instead, first check (via a look-ahead walk) whether at least k nodes remain; if not, return the list unchanged from here. Otherwise, reverse exactly k nodes using the standard iterative technique, then RECURSIVELY apply this same process to whatever comes after, and connect the (now-tail) original head of this group to that recursive result.

Define hasKNodes(node, k): walk up to k steps, confirming k nodes exist. In reverseKGroup(head, k): if hasKNodes(head, k) is false, return head unchanged. Otherwise, reverse exactly k nodes (standard prev/curr/next iteration), then set head.next (head is now this group's tail) to reverseKGroup(curr, k) (curr is now positioned right after this group), and return prev (this group's new head).

---

## 9. Optimized Solution

Reverse each full group of exactly k nodes using the standard iterative technique, recursively handling the rest of the list, guarded by a look-ahead check.

### Dry run for head = [1,2,3,4,5], k = 2

| Step | Action | Result so far |
|---|---|---|
| Check | hasKNodes([1,2,3,4,5], 2) is true (at least 2 nodes remain) | - |
| Reverse group 1 | Reverse nodes 1,2 -> 2,1; curr now at node 3 | Group 1: [2,1] |
| Recurse on [3,4,5] | hasKNodes([3,4,5], 2) is true; reverse nodes 3,4 -> 4,3; curr now at node 5 | Group 2: [4,3] |
| Recurse on [5] | hasKNodes([5], 2) is false (only 1 node remains): return [5] unchanged | Remaining: [5] |
| Connect | Group 1's tail (node 1) links to group 2's head (node 4); group 2's tail (node 3) links to [5] | [2,1,4,3,5] |

> **Final answer**
> 
> The fully reversed-in-groups result is [2,1,4,3,5], matching the expected output.

**python**

```python
def has_k_nodes(node, k):
    count = 0
    while node and count < k:
        node = node.next
        count += 1
    return count == k                                                       # confirms at least k nodes remain from here

def reverse_k_group(head, k):
    if not has_k_nodes(head, k):
        return head                                                         # fewer than k nodes left: leave this final group untouched

    prev, curr = None, head
    for _ in range(k):
        next_node = curr.next
        curr.next = prev                                                    # standard iterative reversal, but bounded to exactly k steps
        prev = curr
        curr = next_node

    head.next = reverse_k_group(curr, k)                                    # head is now this group's TAIL; link it to the next reversed group
    return prev                                                             # prev is now this group's new head


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(3, ListNode(4, ListNode(5)))))
    result = reverse_k_group(head, 2)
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
    boolean hasKNodes(ListNode node, int k) {
        int count = 0;
        while (node != null && count < k) {
            node = node.next;
            count++;
        }
        return count == k;                                                           // confirms at least k nodes remain from here
    }

    ListNode reverseKGroup(ListNode head, int k) {
        if (!hasKNodes(head, k)) return head;                                           // fewer than k nodes left: leave this final group untouched

        ListNode prev = null, curr = head;
        for (int i = 0; i < k; i++) {
            ListNode next = curr.next;
            curr.next = prev;                                                              // standard iterative reversal, but bounded to exactly k steps
            prev = curr;
            curr = next;
        }

        head.next = reverseKGroup(curr, k);                                                // head is now this group's TAIL; link it to the next reversed group
        return prev;                                                                       // prev is now this group's new head
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
        ListNode result = solution.reverseKGroup(head, 2);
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

bool hasKNodes(ListNode* node, int k) {
    int count = 0;
    while (node && count < k) {
        node = node->next;
        count++;
    }
    return count == k;                                                                 // confirms at least k nodes remain from here
}

ListNode* reverseKGroup(ListNode* head, int k) {
    if (!hasKNodes(head, k)) return head;                                                 // fewer than k nodes left: leave this final group untouched

    ListNode *prev = nullptr, *curr = head;
    for (int i = 0; i < k; i++) {
        ListNode* next = curr->next;
        curr->next = prev;                                                                    // standard iterative reversal, but bounded to exactly k steps
        prev = curr;
        curr = next;
    }

    head->next = reverseKGroup(curr, k);                                                      // head is now this group's TAIL; link it to the next reversed group
    return prev;                                                                              // prev is now this group's new head
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
    ListNode* result = reverseKGroup(head, 2);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), each node is visited a constant number of times overall (once for the look-ahead check, once for reversal).  
> **Space:** O(n/k) for the recursion stack (or O(1) with an iterative version using explicit tracking of each group's boundary).

### Why This Works

The look-ahead check (hasKNodes) guarantees that reversal is ONLY ever attempted on a full group of exactly k nodes, correctly leaving any trailing partial group untouched by simply returning it as-is. After each group's standard iterative reversal, the group's ORIGINAL head (now correctly positioned as its tail after reversal) is linked to the result of recursively processing everything after this group, correctly chaining groups together in their original relative order.

| Case | What happens |
|---|---|
| Fewer than k nodes remain | hasKNodes returns false; that group is returned completely unchanged |
| Exactly k or more nodes remain | The next k nodes are reversed using the standard technique, then linked to the recursively processed rest |
| The very last group happens to be exactly k nodes | It gets reversed just like any other full group; only a group SMALLER than k is left untouched |

### Code walkthrough

- hasKNodes performs a bounded walk (stopping early at k), making the look-ahead check itself O(k), not O(n).
- The reversal loop is identical in structure to the classic iterative Reverse Linked List, just bounded to exactly k iterations.
- head.next = reverseKGroup(curr, k) is the critical connecting step: head is now this group's tail (after reversal), and curr correctly points to the node right after this group, ready to be recursively processed.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (extract, reverse each chunk, rebuild) | O(n) | O(n) | Creates an entirely new set of nodes from the modified values |
| Optimized (recursive bounded reversal with look-ahead) | O(n) | O(n/k) recursion (O(1) iteratively) | Reuses existing nodes, reversing each full group directly in place |

---

## 11. Key Takeaways

Reversing a linked list in fixed-size groups directly reuses the standard bounded-reversal technique (as in Reverse Linked List II), applied repeatedly, guarded by a look-ahead check that correctly leaves any trailing partial group untouched.

### Common mistakes

- Forgetting the look-ahead check entirely, which would incorrectly reverse a trailing partial group that should be left untouched.
- Connecting a reversed group's tail to the WRONG node (forgetting that the group's original head becomes its tail after reversal, and is what needs the forward connection).
- Off-by-one errors in the look-ahead walk, either overcounting or undercounting the k nodes needed.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k = 1 | Every "group" is a single node; reversing a group of 1 changes nothing, so the list is returned unchanged |
| k equals the total number of nodes | The entire list is treated as one single group and fully reversed |
| The list length is not a multiple of k | The trailing partial group (fewer than k nodes) is correctly left untouched, exactly as required |

### Interview tips

- Explicitly connecting this problem to the simpler Reverse Linked List II (bounded sub-range reversal) demonstrates strong pattern transfer: this problem is essentially "apply that same technique repeatedly."

> **If The Interviewer Says This, Think This**
> 
> "Reverse in FIXED-SIZE groups, leaving a trailing partial group untouched" points toward the bounded iterative reversal technique applied repeatedly, guarded by a look-ahead check.

### Interview Follow-up Questions

- How would you convert the recursive solution to an iterative one (true O(1) extra space)? Track the previous group's tail explicitly, reconnecting it to each new group's head as groups are processed left to right.
- What if the trailing partial group should ALSO be reversed (a common follow-up variant)? Simply remove the look-ahead check's early-return behavior and reverse whatever nodes remain, however many there are.
- How does this problem build on Reverse Linked List II? It applies that exact same bounded-reversal mechanic, but repeated across the ENTIRE list in fixed-size groups, rather than just once on a single specified sub-range.

### Pattern Connections

- A repeated application of the bounded sub-range reversal technique from Reverse Linked List II, both relying on the same core iterative prev/curr/next reversal mechanic, elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (recursive bounded reversal with look-ahead): O(n) time, O(n/k) space (O(1) with an iterative version).

---

## 12. Final Summary

- **Pattern:** Bounded iterative reversal, repeated in fixed-size groups, guarded by a look-ahead check
- **Core Idea:** Confirm at least k nodes remain before reversing each group; after reversing, connect the group's (now-tail) original head to the recursively processed rest of the list
- **Time:** O(n)
- **Space:** O(n/k) recursion stack (O(1) iteratively)
- **Most Important Observation:** A trailing group with fewer than k nodes must be detected via a look-ahead check and left completely untouched
- **Interview Difficulty:** Hard
- **One-line memory trick:** If fewer than k nodes remain, stop; else reverse k, then head.next = recurse(rest)

---

# Practice in the code editor

## Problem

Given the head of a linked list, reverse the nodes of the list k at a time, and return the modified list.

k is a positive integer and is less than or equal to the length of the linked list. If the number of nodes is not a multiple of k then left-out nodes, in the end, should remain as it is.

You may not alter the values in the list's nodes, only nodes themselves may be changed.

Split the list from the head into consecutive groups of exactly k nodes. Every complete group is reversed in place and linked to the next group. The final group with fewer than k nodes (if any) keeps its original order. With k = 1 the list does not change.

Follow up: can you solve the problem in O(1) extra memory space?

Input format: the first line contains two integers n and k, where n is the number of nodes. The second line contains the n node values from head to tail, separated by spaces.

Output format: print the values of the resulting list from head to tail on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  head = [1,2,3,4,5], k = 2
Output: [2,1,4,3,5]
```

The groups are [1,2], [3,4] and the leftover [5]. The two full groups are reversed to [2,1] and [4,3], and 5 stays at the end.
**Example 2**

```
Input:  head = [1,2,3,4,5], k = 3
Output: [3,2,1,4,5]
```

The first group [1,2,3] is reversed to [3,2,1]. Only two nodes, 4 and 5, are left, which is fewer than k, so they keep their order.

## Constraints

- `The number of nodes in the list is n`
- `1 <= k <= n <= 5000`
- `0 <= Node.val <= 1000`

## Hints

<details><summary>Hint 1</summary>

Before reversing a group, check (via a bounded look-ahead walk) whether at least k nodes remain; if not, leave that trailing group untouched.

</details>

<details><summary>Hint 2</summary>

Reverse exactly k nodes using the standard iterative prev/curr/next technique.

</details>

<details><summary>Hint 3</summary>

After reversing a group, its original head (now the group's tail) must connect to the result of applying this same process to the rest of the list.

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
    // Build the linked list from values, reverse the nodes k at a time.
    // If the number of nodes is not a multiple of k, leave the left-out
    // nodes at the end as they are. Print the resulting list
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
        int k = sc.nextInt();
        int[] values = new int[n];
        for (int i = 0; i < n; i++) values[i] = sc.nextInt();

        // Write your solution here.
        // Build the linked list from values, reverse the nodes k at a time.
        // If the number of nodes is not a multiple of k, leave the left-out
        // nodes at the end as they are. Print the resulting list
        // space-separated.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    values = list(map(int, input().split()))

    # Write your solution here.
    # Build the linked list from values, reverse the nodes k at a time.
    # If the number of nodes is not a multiple of k, leave the left-out
    # nodes at the end as they are. Print the resulting list
    # space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const values = data[1].split(' ').map(Number);

// Write your solution here.
// Build the linked list from values, reverse the nodes k at a time.
// If the number of nodes is not a multiple of k, leave the left-out
// nodes at the end as they are. Print the resulting list
// space-separated.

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
2 1 4 3 5
```
**Test 2**

Input:

```
5 3
1 2 3 4 5
```

Expected output:

```
3 2 1 4 5
```

