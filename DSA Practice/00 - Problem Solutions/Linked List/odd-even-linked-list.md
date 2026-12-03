# Odd Even Linked List

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: extracting into two arrays versus an in-place simultaneous two-chain leapfrog technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/odd-even-linked-list  
Code editor: https://algorithmxlr8.io/solve-dsa/odd-even-linked-list

## 1. Problem Statement

Given the head of a singly linked list, group all the nodes at ODD positions together, followed by all the nodes at EVEN positions (1-indexed), and return the reordered list. The first node is at position 1, considered odd.

![](../images/odd-even-linked-list/1785020039522-909578607.png)

*All odd-position nodes are grouped first, followed by all even-position nodes, preserving their relative order within each group*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list |
| Output | The head of the list, reordered so all odd-position nodes come first, followed by all even-position nodes |
| Goal | Achieve this reordering in a single pass, using O(1) extra space and preserving relative order within each group |
| Constraints | The number of nodes is in the range [0, 10^4]; -10^6 <= Node.val <= 10^6 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Nodes need to be split into two interleaved groups (odd vs even positions) and then reconnected | Building TWO separate chains simultaneously while walking the list once, then joining them at the end |
| O(1) extra space, single pass expected | In-place pointer manipulation using two "tracking" pointers (one per chain), rather than extracting into arrays |

---

## 3. Understand the Problem

The list's nodes alternate between "odd position" and "even position" (1st, 2nd, 3rd, 4th, ...). All odd-position nodes should end up first (in their original relative order), followed by all even-position nodes (also in their original relative order).

> **Analogy: Splitting a Deck by Alternating Cards**
> 
> Like dealing a shuffled-in deck of cards into two separate piles by alternating (1st card to pile A, 2nd card to pile B, 3rd card to pile A, and so on), then finally placing pile B directly on top of pile A. Each pile individually keeps its cards in the order they were dealt; only the TWO piles themselves are reordered relative to each other.

![](../images/odd-even-linked-list/1785020041731-146551737.png)

*Two chains (odd and even) grow simultaneously while walking the list once; the odd chain's tail is finally linked to the even chain's head*

---

## 4. Understand with Examples

### Example: head = [1,2,3,4,5]

| Step | Result | Why |
|---|---|---|
| Odd-position nodes (1st, 3rd, 5th): values 1, 3, 5 | Odd chain: [1,3,5] | Positions 1, 3, 5 are odd (1-indexed) |
| Even-position nodes (2nd, 4th): values 2, 4 | Even chain: [2,4] | Positions 2, 4 are even |
| Answer | [1,3,5,2,4] | Odd chain followed directly by even chain |

### Example: head = [2,1,3,5,6,4,7]

| Step | Result | Why |
|---|---|---|
| Odd-position nodes (1st,3rd,5th,7th): values 2,3,6,7 | Odd chain: [2,3,6,7] | Preserves original relative order among odd positions |
| Even-position nodes (2nd,4th,6th): values 1,5,4 | Even chain: [1,5,4] | Preserves original relative order among even positions |
| Answer | [2,3,6,7,1,5,4] | Odd chain followed directly by even chain |

---

## 5. How Should We Think?

Before extracting values into separate arrays and rebuilding, notice that two chains (odd and even) can be grown SIMULTANEOUSLY while walking the list just once, using pointer re-linking alone.

> 💡 **Building the Intuition**
> 
> Observation 1: Starting two pointers, "odd" at the 1st node and "even" at the 2nd node, each one represents the current TAIL of its respective growing chain.  
>   
> Observation 2: At each step, odd.next can be set directly to even.next (the node two positions ahead), correctly skipping over the in-between even node and extending the odd chain.  
>   
> Observation 3: Symmetrically, even.next can be set to the (new) odd.next, extending the even chain past the in-between odd node.  
>   
> Observation 4: This "leapfrog" pattern (odd skips ahead by 2, even skips ahead by 2) naturally separates the two chains in a single pass, without ever needing to know the list's length in advance.  
>   
> Observation 5: The only remaining step is remembering the even chain's ORIGINAL head (before it gets modified), so it can be attached to the odd chain's final tail at the very end.

This is a two-pointer "leapfrog" technique: both chains are built simultaneously in a single pass, each pointer skipping over the other chain's in-between node.

---

## 6. Brute Force Solution

Extract all values into two separate arrays based on their 0-indexed position's parity, then concatenate the odd-position array followed by the even-position array.

### Step by step algorithm

- Walk through the list once, appending each value to an "odd" array (0-indexed even positions) or an "even" array (0-indexed odd positions), based on its index parity.
- Concatenate the odd array followed by the even array to produce the final reordered result.

**python**

```python
def odd_even_list(values):
    odd = [values[i] for i in range(0, len(values), 2)]                    # collect values at 0-indexed EVEN positions (1st, 3rd, 5th...)
    even = [values[i] for i in range(1, len(values), 2)]                    # collect values at 0-indexed ODD positions (2nd, 4th, 6th...)
    return odd + even                                                       # rebuild: all odd-position nodes first, then all even-position nodes


if __name__ == "__main__":
    print(odd_even_list([1, 2, 3, 4, 5]))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> oddEvenList(List<Integer> values) {
        List<Integer> odd = new ArrayList<>();
        List<Integer> even = new ArrayList<>();
        for (int i = 0; i < values.size(); i++) {
            if (i % 2 == 0) odd.add(values.get(i));                                 // 0-indexed EVEN positions are the 1st, 3rd, 5th... nodes
            else even.add(values.get(i));                                           // 0-indexed ODD positions are the 2nd, 4th, 6th... nodes
        }
        odd.addAll(even);                                                            // rebuild: all odd-position nodes first, then all even-position nodes
        return odd;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<Integer> values = Arrays.asList(1, 2, 3, 4, 5);
        System.out.println(solution.oddEvenList(values));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> oddEvenList(vector<int>& values) {
    vector<int> odd, even;
    for (int i = 0; i < (int)values.size(); i++) {
        if (i % 2 == 0) odd.push_back(values[i]);                                  // 0-indexed EVEN positions are the 1st, 3rd, 5th... nodes
        else even.push_back(values[i]);                                            // 0-indexed ODD positions are the 2nd, 4th, 6th... nodes
    }
    odd.insert(odd.end(), even.begin(), even.end());                                 // rebuild: all odd-position nodes first, then all even-position nodes
    return odd;
}

int main() {
    vector<int> values = {1, 2, 3, 4, 5};
    vector<int> result = oddEvenList(values);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- 0-indexed position i corresponds to the (i+1)-th (1-indexed) node, so 1-indexed ODD positions are exactly the 0-indexed EVEN indices.
- Two separate arrays keep the odd-position and even-position values cleanly separated before the final concatenation.

---

## 7. Analyze the Brute Force

Every node is correctly classified by its position parity, and relative order within each group is naturally preserved by iterating in order.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to classify plus one to rebuild.  
> **Space:** O(n), for the two intermediate arrays.

**Limitation:** extracting into arrays ignores that the EXISTING nodes can simply be re-linked in place into two chains, then joined, achieving the same result in O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds two entirely new arrays. Instead, keep two pointers, odd and even, starting at the 1st and 2nd nodes respectively. Remember the even chain's original head. Repeatedly re-link odd.next to skip ahead 2 nodes (to the next odd-position node), and even.next likewise (to the next even-position node), advancing both. When even (or even.next) runs out, attach the remembered even-chain head directly after the odd chain's final tail.

Handle the 0 or 1 node case directly (nothing to reorder). Otherwise, initialize odd = head, even = head.next, evenHead = even. While even and even.next are non-null: set odd.next = even.next, advance odd; set even.next = odd.next, advance even. Finally, set odd.next = evenHead.

---

## 9. Optimized Solution

Grow the odd and even chains simultaneously in a single pass, then join the odd chain's tail to the even chain's head.

### Dry run for head = [1,2,3,4,5]

| Step | Action | odd chain so far | even chain so far |
|---|---|---|---|
| Setup | odd=1, even=2, evenHead=2 | [1] | [2] |
| Iteration 1 | odd.next=even.next(3); odd=3. even.next=odd.next(4); even=4 | [1,3] | [2,4] |
| Iteration 2 | even.next is null (5.next), so odd.next=even.next(5); odd=5. even.next=odd.next(null); even=null | [1,3,5] | [2,4] |
| Loop ends | even is null, stop | [1,3,5] | [2,4] |
| Join | odd.next = evenHead (2) | [1,3,5,2,4] | - |

> **Final answer**
> 
> The joined list is [1,3,5,2,4], matching the expected result.

**python**

```python
def odd_even_list(head):
    if not head or not head.next:
        return head

    odd = head                                                              # odd starts at the 1st node
    even = head.next                                                        # even starts at the 2nd node
    even_head = even                                                        # remembered so it can be attached at the very end

    while even and even.next:
        odd.next = even.next                                                # skip odd past the in-between even node
        odd = odd.next
        even.next = odd.next                                                # skip even past the in-between odd node
        even = even.next

    odd.next = even_head                                                    # attach the even chain right after the odd chain
    return head


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(3, ListNode(4, ListNode(5)))))
    result = odd_even_list(head)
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
    ListNode oddEvenList(ListNode head) {
        if (head == null || head.next == null) return head;

        ListNode odd = head;                                                        // odd starts at the 1st node
        ListNode even = head.next;                                                    // even starts at the 2nd node
        ListNode evenHead = even;                                                      // remembered so it can be attached at the very end

        while (even != null && even.next != null) {
            odd.next = even.next;                                                        // skip odd past the in-between even node
            odd = odd.next;
            even.next = odd.next;                                                        // skip even past the in-between odd node
            even = even.next;
        }

        odd.next = evenHead;                                                            // attach the even chain right after the odd chain
        return head;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
        ListNode result = solution.oddEvenList(head);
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

ListNode* oddEvenList(ListNode* head) {
    if (!head || !head->next) return head;

    ListNode* odd = head;                                                           // odd starts at the 1st node
    ListNode* even = head->next;                                                      // even starts at the 2nd node
    ListNode* evenHead = even;                                                          // remembered so it can be attached at the very end

    while (even && even->next) {
        odd->next = even->next;                                                          // skip odd past the in-between even node
        odd = odd->next;
        even->next = odd->next;                                                          // skip even past the in-between odd node
        even = even->next;
    }

    odd->next = evenHead;                                                                // attach the even chain right after the odd chain
    return head;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(4, new ListNode(5)))));
    ListNode* result = oddEvenList(head);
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

At every point during the loop, odd.next always points to the NEXT odd-position node (correctly skipping over the in-between even node), and symmetrically for even.next. This means both chains are already correctly ordered internally by the time the loop ends; only the two chains themselves (as a whole) need joining, which the final odd.next = evenHead step accomplishes.

| Case | What happens |
|---|---|
| even or even.next becomes null | The loop stops; the even chain has been fully traversed and separated |
| Loop iteration | Both odd and even advance by exactly one "slot" in their own chain, correctly leapfrogging over the other chain's node |
| Final join | odd (now the odd chain's true tail) connects directly to evenHead, completing the reordering |

### Code walkthrough

- evenHead must be saved BEFORE the loop begins, since even.next gets reassigned repeatedly during the loop, losing the original head otherwise.
- The loop condition (even != null && even.next != null) correctly handles both even and odd total list lengths, stopping exactly when there are no more even-position nodes left to link.
- A 0 or 1 node list is handled as a direct early return, since there is nothing meaningful to reorder.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (extract into two arrays, concatenate) | O(n) | O(n) | Simple and direct, but uses extra array space |
| Optimized (simultaneous two-chain leapfrog) | O(n) | O(1) extra | Reuses existing nodes, reordering in a single pass |

---

## 11. Key Takeaways

When nodes need to be regrouped by an alternating pattern (odd/even position), growing two chains SIMULTANEOUSLY with a leapfrog re-linking pattern achieves the regrouping in a single pass with O(1) extra space.

### Common mistakes

- Forgetting to save evenHead before the loop begins, losing the ability to reattach the even chain at the end.
- Using the wrong loop condition (for example, checking only "even != null" without also checking "even.next != null"), causing a null pointer error when even.next is accessed.
- Confusing 1-indexed "odd position" with 0-indexed array logic when translating the brute force to the optimized in-place version.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Empty list or single node | Returned unchanged, since there is nothing to reorder |
| Exactly two nodes | The odd chain is just the 1st node, the even chain just the 2nd; joining them leaves the list unchanged |
| Odd total length vs even total length | Both are correctly handled by the same loop condition, since it naturally stops once even-position nodes are exhausted |

### Interview tips

- Drawing out the "leapfrog" pointer movements on a small example (5-6 nodes) before writing any code makes the exact re-linking order much easier to get right on the first attempt.

> **If The Interviewer Says This, Think This**
> 
> "Regroup a list by an ALTERNATING position pattern" points toward growing two separate chains simultaneously in a single pass, rather than extracting and rebuilding.

### Interview Follow-up Questions

- How would this change if positions needed to be grouped by "every 3rd node" instead of alternating? A similar simultaneous multi-chain technique could work, though tracking three (or k) chains at once adds complexity.
- Can you do this while ALSO reversing each individual chain? That would require additionally re-linking each chain's internal pointers, combining this technique with the standard iterative reversal technique.
- How would you verify the two chains are being built correctly without printing the whole list? Tracing just the odd and even pointers' positions after each iteration (as in the dry run) confirms the leapfrog logic directly.

### Pattern Connections

- A "simultaneous multi-chain" variation of general linked-list re-linking techniques, conceptually related to the interleave/weave technique used in Copy List with Random Pointer elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (simultaneous two-chain leapfrog): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Simultaneous two-chain leapfrog re-linking
- **Core Idea:** Grow the odd-position and even-position chains at the same time in a single pass, each pointer skipping over the other chain's in-between node, then join the odd chain's tail to the remembered even chain's head
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Both chains stay correctly ordered internally throughout the single pass; only a final join between the two whole chains is needed
- **Interview Difficulty:** Medium
- **One-line memory trick:** odd.next=even.next, even.next=odd.next, repeat, then odd.next=evenHead

---

# Practice in the code editor

## Problem

Given the head of a singly linked list, group all the nodes with odd indices together followed by the nodes with even indices, and return the reordered list.

The first node is considered odd, and the second node is even, and so on. The indices here are the positions of the nodes in the list, counted from 1, not the values stored in the nodes.

Note that the relative order inside both the even and odd groups should remain as it was in the input.

You must solve the problem in O(1) extra space complexity and O(n) time complexity.

Input format: The first line contains an integer n, the number of nodes. The second line contains n space-separated integers, the node values from head to tail.

Output format: Print the values of the reordered list from head to tail, separated by single spaces. If the list is empty, the output is empty.

## Examples

**Example 1**

```
Input:  head = [1,2,3,4,5]
Output: [1,3,5,2,4]
```

The nodes at odd positions 1, 3, 5 hold 1, 3, 5 and the nodes at even positions 2, 4 hold 2, 4. Keeping each group in its original order and putting the odd group first gives [1,3,5,2,4].
**Example 2**

```
Input:  head = [2,1,3,5,6,4,7]
Output: [2,3,6,7,1,5,4]
```

The odd positions hold 2, 3, 6, 7 and the even positions hold 1, 5, 4. Joined, the list is [2,3,6,7,1,5,4].
**Example 3**

```
Input:  head = [1,2,3]
Output: [1,3,2]
```

The odd group is [1,3] and the even group is [2].

## Constraints

- `The number of nodes in the linked list is in the range [0, 10^4]`
- `-10^6 <= Node.val <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Use two pointers, odd and even, starting at the 1st and 2nd nodes; remember the even chain's original head.

</details>

<details><summary>Hint 2</summary>

Repeatedly set odd.next = even.next (skipping the in-between even node) and even.next = odd.next (skipping the in-between odd node), advancing both.

</details>

<details><summary>Hint 3</summary>

Once even (or even.next) becomes null, attach the remembered even-chain head after the odd chain's final tail.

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
    // Build the linked list from values, group all odd-position nodes
    // (1st, 3rd, 5th...) first, followed by all even-position nodes
    // (2nd, 4th, 6th...), preserving relative order within each group.
    // Print the resulting list space-separated.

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
        // Build the linked list from values, group all odd-position nodes
        // (1st, 3rd, 5th...) first, followed by all even-position nodes
        // (2nd, 4th, 6th...), preserving relative order within each group.
        // Print the resulting list space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split())) if n > 0 else []

    # Write your solution here.
    # Build the linked list from values, group all odd-position nodes
    # (1st, 3rd, 5th...) first, followed by all even-position nodes
    # (2nd, 4th, 6th...), preserving relative order within each group.
    # Print the resulting list space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const values = n > 0 ? data[1].split(' ').map(Number) : [];

// Write your solution here.
// Build the linked list from values, group all odd-position nodes
// (1st, 3rd, 5th...) first, followed by all even-position nodes
// (2nd, 4th, 6th...), preserving relative order within each group.
// Print the resulting list space-separated.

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
1 3 5 2 4
```
**Test 2**

Input:

```
7
2 1 3 5 6 4 7
```

Expected output:

```
2 3 6 7 1 5 4
```
**Test 3**

Input:

```
3
1 2 3
```

Expected output:

```
1 3 2
```

