# Partition List

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: extracting into two arrays versus an in-place stable two-chain partition technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/partition-list  
Code editor: https://algorithmxlr8.io/solve-dsa/partition-list

## 1. Problem Statement

Given the head of a linked list and a value x, partition it such that all nodes LESS THAN x come before all nodes GREATER THAN OR EQUAL to x. Preserve the original relative order of the nodes within each of the two partitions.

![](../images/partition-list/1785020434855-914476054.png)

*Two chains are grown simultaneously (less-than-x and greater-or-equal-x), then joined together*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list, and an integer x |
| Output | The head of the list, reordered so all nodes = x, each group in original relative order |
| Goal | Achieve this partitioning in a single pass, using O(1) extra space |
| Constraints | The number of nodes is in the range [0, 200]; -100 <= Node.val, x <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Nodes need to be split into two groups (based on a comparison to x) while PRESERVING relative order within each group | A stable partition, achieved by building two separate chains simultaneously while walking the list once |
| O(1) extra space, single pass expected | In-place pointer re-linking using two "tail" pointers (one per chain), rather than extracting into arrays |

---

## 3. Understand the Problem

Every node with a value strictly less than x should end up before every node with a value greater than or equal to x, while each group internally keeps its ORIGINAL relative order (this is a "stable" partition).

> **Analogy: Sorting Students Into Two Lines Without Reshuffling Either Line**
> 
> Given a line of students each holding a number, and a threshold x, split them into a "below threshold" line and an "at-or-above threshold" line, walking through the original line once and sending each student to their appropriate new line as they are reached. Since students are always added to the END of their new line, each new line naturally preserves the order the students appeared in originally. Finally, the "at-or-above" line is placed directly after the "below" line.

![](../images/partition-list/1785020436710-49910800.png)

*Two chains (less-than-x and greater-or-equal-x) grow simultaneously; the less chain's tail is finally linked to the geq chain's head*

---

## 4. Understand with Examples

### Example: head = [1,4,3,2,5,2], x = 3

| Step | Result | Why |
|---|---|---|
| Values less than 3, in original order: 1, 2, 2 | Less chain: [1,2,2] | Preserves the original relative order among values < 3 |
| Values >= 3, in original order: 4, 3, 5 | Geq chain: [4,3,5] | Preserves the original relative order among values >= 3 |
| Answer | [1,2,2,4,3,5] | Less chain followed directly by geq chain |

### Example: head = [2,1], x = 2

| Step | Result | Why |
|---|---|---|
| Values less than 2: just 1 | Less chain: [1] | Only value 1 is strictly less than 2 |
| Values >= 2: just 2 | Geq chain: [2] | Value 2 itself is >= 2, going in the geq chain |
| Answer | [1,2] | Less chain followed directly by geq chain |

---

## 5. How Should We Think?

Before extracting values into arrays and rebuilding, notice that two separate chains (less-than-x and greater-or-equal-x) can be grown simultaneously in a single pass, simply by appending each node to whichever chain it belongs to.

> 💡 **Building the Intuition**
> 
> Observation 1: Maintaining a separate "tail" pointer for each of the two target chains lets any node be appended to the correct chain in O(1) time, the moment it is examined.  
>   
> Observation 2: Since nodes are always appended to the END of their chain (never inserted in the middle), each chain automatically preserves the original relative order of its members: this is exactly the "stable partition" property required.  
>   
> Observation 3: Using a dummy head for EACH of the two chains avoids needing special-case logic for "is this the first node added to this chain."  
>   
> Observation 4: After the single pass completes, the geq chain's tail must have its next pointer explicitly set to null, since it may still be pointing at whatever came after it in the ORIGINAL list (a stale pointer).  
>   
> Observation 5: The final step is simply linking the less chain's tail directly to the geq chain's (dummy-skipped) head, joining the two chains into the final result.

This is a stable single-pass partition technique: two chains are grown independently using their own dummy heads and tail pointers, then joined at the very end.

---

## 6. Brute Force Solution

Extract all values into two separate arrays based on their comparison to x, then concatenate the less-than array followed by the greater-or-equal array.

### Step by step algorithm

- Walk through the list once, appending each value to a "less" array (if strictly less than x) or a "geq" array (if greater than or equal to x).
- Concatenate the less array followed by the geq array to produce the final partitioned result.

**python**

```python
def partition(values, x):
    less = [v for v in values if v < x]                                    # collect all values strictly less than x, in original order
    geq = [v for v in values if v >= x]                                    # collect all values >= x, in original order
    return less + geq                                                       # less-than partition first, then greater-or-equal partition


if __name__ == "__main__":
    print(partition([1, 4, 3, 2, 5, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> partition(List<Integer> values, int x) {
        List<Integer> less = new ArrayList<>();
        List<Integer> geq = new ArrayList<>();
        for (int v : values) {
            if (v < x) less.add(v);                                                   // collect all values strictly less than x, in original order
            else geq.add(v);                                                          // collect all values >= x, in original order
        }
        less.addAll(geq);                                                              // less-than partition first, then greater-or-equal partition
        return less;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<Integer> values = Arrays.asList(1, 4, 3, 2, 5, 2);
        System.out.println(solution.partition(values, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> partition(vector<int>& values, int x) {
    vector<int> less, geq;
    for (int v : values) {
        if (v < x) less.push_back(v);                                                // collect all values strictly less than x, in original order
        else geq.push_back(v);                                                       // collect all values >= x, in original order
    }
    less.insert(less.end(), geq.begin(), geq.end());                                    // less-than partition first, then greater-or-equal partition
    return less;
}

int main() {
    vector<int> values = {1, 4, 3, 2, 5, 2};
    vector<int> result = partition(values, 3);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Two separate arrays, filled via a single linear scan, naturally preserve each group's original relative order, since elements are appended in the order they are encountered.
- Concatenating "less" before "geq" directly matches the required output structure.

---

## 7. Analyze the Brute Force

Correctly partitions all values while preserving relative order within each group, since a single left-to-right scan naturally does this.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to classify plus one to rebuild.  
> **Space:** O(n), for the two intermediate arrays.

**Limitation:** extracting into arrays ignores that the EXISTING nodes can simply be re-linked in place into two chains, then joined, achieving the same result in O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds two entirely new arrays. Instead, maintain two separate dummy-headed chains (less and geq) with their own tail pointers. Walk the original list once, appending each node directly to whichever chain's tail it belongs after. Finally, terminate the geq chain properly (its tail may still point at a stale "next"), and join the less chain's tail to the geq chain's head.

Initialize lessDummy and geqDummy, with lessTail and geqTail both starting at their respective dummies. Walk node through the original list: append it to the less chain if its value is < x, otherwise to the geq chain, always updating the corresponding tail. After the pass, set geqTail.next = null (cleanup), then lessTail.next = geqDummy.next (the join).

---

## 9. Optimized Solution

Grow the less-than-x and greater-or-equal-x chains simultaneously in a single pass, then join them.

### Dry run for head = [1,4,3,2,5,2], x = 3

| Node value | Goes to chain | less chain so far | geq chain so far |
|---|---|---|---|
| 1 | less (1 < 3) | [1] | [] |
| 4 | geq (4 >= 3) | [1] | [4] |
| 3 | geq (3 >= 3) | [1] | [4,3] |
| 2 | less (2 < 3) | [1,2] | [4,3] |
| 5 | geq (5 >= 3) | [1,2] | [4,3,5] |
| 2 | less (2 < 3) | [1,2,2] | [4,3,5] |

> **Final answer**
> 
> After the pass, geqTail.next is set to null, and lessTail.next is set to the geq chain's head, giving [1,2,2,4,3,5], matching the expected result.

**python**

```python
def partition(head, x):
    less_dummy = ListNode(0)
    geq_dummy = ListNode(0)
    less_tail = less_dummy
    geq_tail = geq_dummy

    node = head
    while node:
        if node.val < x:
            less_tail.next = node                                          # append this node to the "less than x" chain
            less_tail = node
        else:
            geq_tail.next = node                                           # append this node to the "greater-or-equal x" chain
            geq_tail = node
        node = node.next

    geq_tail.next = None                                                   # terminate the geq chain (it may hold a stale next pointer)
    less_tail.next = geq_dummy.next                                        # join: less chain's tail connects to geq chain's head
    return less_dummy.next


if __name__ == "__main__":
    head = ListNode(1, ListNode(4, ListNode(3, ListNode(2, ListNode(5, ListNode(2))))))
    result = partition(head, 3)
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
    ListNode partition(ListNode head, int x) {
        ListNode lessDummy = new ListNode(0);
        ListNode geqDummy = new ListNode(0);
        ListNode lessTail = lessDummy;
        ListNode geqTail = geqDummy;

        ListNode node = head;
        while (node != null) {
            if (node.val < x) {
                lessTail.next = node;                                                  // append this node to the "less than x" chain
                lessTail = node;
            } else {
                geqTail.next = node;                                                     // append this node to the "greater-or-equal x" chain
                geqTail = node;
            }
            node = node.next;
        }

        geqTail.next = null;                                                            // terminate the geq chain (it may hold a stale next pointer)
        lessTail.next = geqDummy.next;                                                    // join: less chain's tail connects to geq chain's head
        return lessDummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(4, new ListNode(3, new ListNode(2, new ListNode(5, new ListNode(2))))));
        ListNode result = solution.partition(head, 3);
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

ListNode* partition(ListNode* head, int x) {
    ListNode lessDummy(0);
    ListNode geqDummy(0);
    ListNode* lessTail = &lessDummy;
    ListNode* geqTail = &geqDummy;

    ListNode* node = head;
    while (node) {
        if (node->val < x) {
            lessTail->next = node;                                                    // append this node to the "less than x" chain
            lessTail = node;
        } else {
            geqTail->next = node;                                                        // append this node to the "greater-or-equal x" chain
            geqTail = node;
        }
        node = node->next;
    }

    geqTail->next = nullptr;                                                            // terminate the geq chain (it may hold a stale next pointer)
    lessTail->next = geqDummy.next;                                                       // join: less chain's tail connects to geq chain's head
    return lessDummy.next;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(4, new ListNode(3, new ListNode(2, new ListNode(5, new ListNode(2))))));
    ListNode* result = partition(head, 3);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass through the list.  
> **Space:** O(1) extra, reusing the existing nodes.

### Why This Works

Since each node is appended directly to the END of whichever chain it belongs to (never inserted elsewhere), both chains automatically preserve the original relative order of their members. The final geqTail.next = null step is essential because geqTail might still hold a "next" pointer left over from the ORIGINAL list (pointing at a node that has since been reassigned into the less chain), which would silently create an incorrect structure (or even a cycle) if left unset.

| Case | What happens |
|---|---|
| A node belongs to the less chain | Appended directly to lessTail, which then advances to it |
| A node belongs to the geq chain | Appended directly to geqTail, which then advances to it |
| After the full pass | geqTail.next is explicitly nulled, then lessTail.next is joined to geqDummy.next |

### Code walkthrough

- Two separate dummy nodes cleanly avoid any special-casing for "is this the first node in this chain," since lessTail and geqTail simply start there.
- The explicit geqTail.next = null step is a subtle but essential correctness fix, addressing a stale pointer that would otherwise persist from the original list structure.
- The single final join (lessTail.next = geqDummy.next) correctly handles even the case where one of the two chains ends up completely empty.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (extract into two arrays, concatenate) | O(n) | O(n) | Simple and direct, but uses extra array space |
| Optimized (simultaneous two-chain partition) | O(n) | O(1) extra | Reuses existing nodes, partitioning in a single pass |

---

## 11. Key Takeaways

A stable partition of a linked list (splitting by a comparison, while preserving relative order) can be done in a single pass by growing two separate chains, each with its own tail pointer, then joining them at the end.

### Common mistakes

- Forgetting to set geqTail.next = null after the pass, leaving a stale pointer from the original list structure that can corrupt the result or create a cycle.
- Using a single dummy/tail pair and trying to insert into the middle of a growing list, which would not naturally preserve relative order the way appending to two separate tails does.
- Mishandling the case where one partition ends up completely empty (for example, if every value is >= x).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Empty list | Both chains stay empty; the result is an empty list |
| Every value is less than x | The geq chain stays empty; the result is the list unchanged (in original order) |
| Every value is greater than or equal to x | The less chain stays empty; the result is the list unchanged (in original order) |

### Interview tips

- Explicitly stating the "stable partition" requirement (preserving relative order within each group) up front shows awareness of exactly why a naive swap-based partition (like quicksort's in-place partition) would NOT work here.

> **If The Interviewer Says This, Think This**
> 
> "Partition while PRESERVING RELATIVE ORDER" points toward growing two separate chains with their own tails (a stable partition), rather than an in-place swap-based partition.

### Interview Follow-up Questions

- Why can't a simple swap-based (quicksort-style) partition be used here? Swapping values in place would NOT preserve each group's original relative order, violating the stability requirement.
- How would you extend this to partition into THREE groups (less than, equal to, greater than x)? A third dummy-headed chain (for values exactly equal to x) could be grown simultaneously, then all three joined in order.
- How would you verify the geqTail.next = null step is actually necessary? Trace an example where geqTail's original "next" pointer (before reassignment) would otherwise still reference a node that has since moved into the less chain.

### Pattern Connections

- A "simultaneous multi-chain" technique shared conceptually with Odd Even Linked List elsewhere in this category, both growing two separate chains in a single pass before joining them.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (simultaneous two-chain partition): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Stable single-pass two-chain partition
- **Core Idea:** Grow a "less than x" chain and a "greater-or-equal x" chain simultaneously, each with its own dummy head and tail pointer, preserving relative order by always appending to the tail, then join the two chains
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** The geq chain's tail must have its next pointer explicitly nulled after the pass, since it may still hold a stale reference from the original list
- **Interview Difficulty:** Medium
- **One-line memory trick:** Two dummy-headed chains, append by comparison to x, null the geq tail, then join less.tail to geq.head

---

# Practice in the code editor

## Problem

Given the head of a linked list and a value x, partition it such that all nodes less than x come before nodes greater than or equal to x.

You should preserve the original relative order of the nodes in each of the two partitions.

Nodes whose value is exactly x belong to the second group (greater than or equal to x). The value x does not have to appear in the list. If every node is smaller than x, or every node is at least x, the list stays unchanged.

Input format: The first line contains two integers n and x, where n is the number of nodes. The second line contains n space-separated integers, the node values from head to tail.

Output format: Print the values of the partitioned list from head to tail, separated by single spaces. If the list is empty, the output is empty.

## Examples

**Example 1**

```
Input:  head = [1,4,3,2,5,2], x = 3
Output: [1,2,2,4,3,5]
```

The values less than 3, in their original order, are 1, 2, 2. The values greater than or equal to 3, in their original order, are 4, 3, 5. Joined, the list is [1,2,2,4,3,5].
**Example 2**

```
Input:  head = [2,1], x = 2
Output: [1,2]
```

1 is less than 2 and moves to the front; 2 is not less than 2 and goes to the second group.

## Constraints

- `The number of nodes in the list is in the range [0, 200]`
- `-100 <= Node.val <= 100`
- `-200 <= x <= 200`

## Hints

<details><summary>Hint 1</summary>

Build two separate chains: one for values less than x, one for values greater than or equal to x, each with its own dummy head and tail pointer.

</details>

<details><summary>Hint 2</summary>

Walk the list once, appending each node directly to the tail of whichever chain it belongs to; this naturally preserves relative order.

</details>

<details><summary>Hint 3</summary>

After the pass, explicitly set the geq chain's tail.next to null (it may hold a stale pointer), then join the less chain's tail to the geq chain's head.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, x;
    cin >> n >> x;
    vector<int> values(n);
    for (int i = 0; i < n; i++) cin >> values[i];

    // Write your solution here.
    // Build the linked list from values, partition it so all nodes < x
    // come before all nodes >= x, preserving relative order within each
    // group. Print the resulting list space-separated.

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
        int x = sc.nextInt();
        int[] values = new int[n];
        for (int i = 0; i < n; i++) values[i] = sc.nextInt();

        // Write your solution here.
        // Build the linked list from values, partition it so all nodes < x
        // come before all nodes >= x, preserving relative order within each
        // group. Print the resulting list space-separated.
    }
}

```

**python**

```python
def main():
    n, x = map(int, input().split())
    values = list(map(int, input().split())) if n > 0 else []

    # Write your solution here.
    # Build the linked list from values, partition it so all nodes < x
    # come before all nodes >= x, preserving relative order within each
    # group. Print the resulting list space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, x] = data[0].split(' ').map(Number);
const values = n > 0 ? data[1].split(' ').map(Number) : [];

// Write your solution here.
// Build the linked list from values, partition it so all nodes < x
// come before all nodes >= x, preserving relative order within each
// group. Print the resulting list space-separated.

```

## Sample test cases

**Test 1**

Input:

```
6 3
1 4 3 2 5 2
```

Expected output:

```
1 2 2 4 3 5
```
**Test 2**

Input:

```
2 2
2 1
```

Expected output:

```
1 2
```

