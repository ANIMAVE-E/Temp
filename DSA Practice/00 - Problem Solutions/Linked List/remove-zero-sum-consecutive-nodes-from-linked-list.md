# Remove Zero Sum Consecutive Nodes from Linked List

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: repeatedly rescanning and removing versus a two-pass prefix-sum hash map that handles cascading removals directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-zero-sum-consecutive-nodes-from-linked-list  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-zero-sum-consecutive-nodes-from-linked-list

## 1. Problem Statement

Given the head of a linked list, repeatedly delete consecutive sequences of nodes that sum to 0 until there are no such sequences remaining. Return the head of the final list. (More than one valid answer may exist; any correct one is accepted.)

![](../images/remove-zero-sum-consecutive-nodes-from-linked-list/1785020582136-23256459.png)

*Whenever the running prefix sum repeats, the span between those two repeats sums to exactly 0 and can be removed*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list of integers |
| Output | The head of the list after removing every zero-summing consecutive span |
| Goal | Remove all zero-sum spans efficiently in effectively one pass, rather than repeatedly rescanning |
| Constraints | The number of nodes is in the range [1, 1000]; -1000 <= Node.val <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Consecutive sequence sums to 0" | The classic prefix-sum trick: a span sums to zero exactly when its prefix sum repeats a value seen before |
| Sequences can be removed and then MORE zero-sum sequences can appear from the remaining pieces | Using the LAST occurrence of each prefix sum (not the first) automatically handles this cascading removal in a single pass |

---

## 3. Understand the Problem

Any consecutive span of nodes whose values sum to exactly 0 should be deleted; this may need to happen repeatedly, since removing one span could bring together nodes that ALSO now sum to zero as a combined span.

> **Analogy: Canceling Out Debts and Credits in a Transaction Log**
> 
> Imagine a running log of transactions (deposits and withdrawals) in order. Any CONSECUTIVE block of transactions that nets out to exactly zero can be erased entirely from the log, as if it never happened. Cleverly, this can be spotted by tracking the RUNNING TOTAL after each transaction: if the running total ever returns to a value it had before, everything in between summed to zero and can be erased in one shot, without needing to repeatedly rescan.

![](../images/remove-zero-sum-consecutive-nodes-from-linked-list/1785020583906-723484563.png)

*A hash map from prefix sum to the last node reached with that sum lets any zero-sum span be skipped directly in a single pass*

---

## 4. Understand with Examples

### Example: head = [1,2,3,-3,4]

| Step | Result | Why |
|---|---|---|
| Prefix sums: 1, 3, 6, 3, 7 | The prefix sum 3 repeats (after node valued 2, and again after node valued -3) | Everything strictly between those two points (values 3 and -3) sums to exactly 0 |
| Remove that span (values 3, -3) | [1,2,4] | The zero-sum span is deleted entirely |
| Answer | [1,2,4] | Matches the expected result |

### Example: head = [1,2,3,-3,-2]

| Step | Result | Why |
|---|---|---|
| Prefix sums: 1, 3, 6, 3, 1 | Prefix sum 1 repeats (start, and after node valued -2); prefix sum 3 also repeats | Using the LAST occurrence of prefix sum 1 removes the entire span from the 2nd node all the way to the last node in one shot |
| Answer | [1] | Everything after the very first node collectively sums to zero and is removed |

---

## 5. How Should We Think?

Before repeatedly rescanning the list for zero-sum spans after every removal (a slow, iterative fixup process), notice that tracking prefix sums and always keeping the LAST node seen at each sum value directly identifies the maximal span to remove in one pass.

> 💡 **Building the Intuition**
> 
> Observation 1: A consecutive span from node A (exclusive) to node B (inclusive) sums to zero exactly when the prefix sum just AFTER A equals the prefix sum just AFTER B (their difference, the span's sum, is then zero).  
>   
> Observation 2: Building a map from prefix-sum-value to "the node where that prefix sum was reached" lets any later repeat of the same value instantly reveal a zero-sum span.  
>   
> Observation 3: Crucially, always OVERWRITING the map with the LATEST node at each prefix sum (rather than keeping only the first) ensures that if a span is removed and this creates an EVEN LARGER zero-sum span, the map already reflects the correct final endpoints.  
>   
> Observation 4: A single first pass builds the complete prefix-sum map; a single second pass then uses it to re-link each node directly past whatever span (if any) sums to zero starting right after it.  
>   
> Recognizing that using the LAST (not first) occurrence of each prefix sum handles ALL cascading removals simultaneously is the key insight that avoids needing to repeat the process multiple times.

This is the prefix-sum-map technique (the same core idea as Subarray Sum Equals K), adapted to a linked list and applied to REMOVE spans rather than count them.

---

## 6. Brute Force Solution

Repeatedly scan the entire list for ANY consecutive span summing to zero; remove the first one found; repeat this whole process from scratch until no such span exists anywhere.

### Step by step algorithm

- Scan every possible starting index i and ending index j (i <= j), tracking the running sum from i to j.
- The moment any span sums to exactly 0, remove it entirely and restart the whole scanning process from the beginning, since the remaining values may now form new zero-sum spans.
- Repeat until a full scan finds no more zero-sum spans.

**python**

```python
def remove_zero_sum_sublists(values):
    values = values[:]
    changed = True
    while changed:                                                          # keep repeating until no zero-sum span remains
        changed = False
        n = len(values)
        for i in range(n):
            total = 0
            for j in range(i, n):
                total += values[j]
                if total == 0:                                             # found a zero-sum span from i to j
                    values = values[:i] + values[j + 1:]                    # remove that entire span
                    changed = True
                    break
            if changed:
                break
    return values


if __name__ == "__main__":
    print(remove_zero_sum_sublists([1, 2, 3, -3, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> removeZeroSumSublists(List<Integer> values) {
        List<Integer> result = new ArrayList<>(values);
        boolean changed = true;
        while (changed) {                                                             // keep repeating until no zero-sum span remains
            changed = false;
            outer:
            for (int i = 0; i < result.size(); i++) {
                int total = 0;
                for (int j = i; j < result.size(); j++) {
                    total += result.get(j);
                    if (total == 0) {                                                     // found a zero-sum span from i to j
                        result.subList(i, j + 1).clear();                                    // remove that entire span
                        changed = true;
                        break outer;
                    }
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<Integer> values = new ArrayList<>(Arrays.asList(1, 2, 3, -3, 4));
        System.out.println(solution.removeZeroSumSublists(values));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> removeZeroSumSublists(vector<int>& values) {
    vector<int> result = values;
    bool changed = true;
    while (changed) {                                                                 // keep repeating until no zero-sum span remains
        changed = false;
        for (int i = 0; i < (int)result.size() && !changed; i++) {
            int total = 0;
            for (int j = i; j < (int)result.size(); j++) {
                total += result[j];
                if (total == 0) {                                                         // found a zero-sum span from i to j
                    result.erase(result.begin() + i, result.begin() + j + 1);                // remove that entire span
                    changed = true;
                    break;
                }
            }
        }
    }
    return result;
}

int main() {
    vector<int> values = {1, 2, 3, -3, 4};
    vector<int> result = removeZeroSumSublists(values);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Restarting the scan from the beginning after every removal is necessary in this brute force, since a removal can create brand new adjacencies (and thus new zero-sum spans) anywhere in the list.
- The nested loop directly checks every possible (i, j) span using a running total, the most straightforward way to detect a zero-sum span.

---

## 7. Analyze the Brute Force

Eventually removes every zero-sum span, including cascading ones created by earlier removals, since it fully restarts after each single removal.

> **Time and Space Complexity**
> 
> **Time:** O(n^3) in the worst case: O(n^2) to find one span, potentially repeated O(n) times as removals cascade.  
> **Space:** O(n), for the working array.

**Limitation:** repeatedly rescanning from scratch after every single removal is highly wasteful; the prefix-sum-map technique identifies and removes ALL zero-sum spans (including cascading ones) using only two linear passes total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force restarts its entire scan after every single removal. Instead, recognize that a repeated prefix sum ALWAYS marks a zero-sum span, and using the LAST node seen at each prefix sum value (overwriting earlier ones as the list is walked) automatically produces the correct FINAL span boundaries, even accounting for cascading removals, without ever needing to actually restart.

Use a dummy head (representing prefix sum 0, "before the list starts"). First pass: walk the list once, accumulating a running sum and recording (overwriting) the LAST node reached at each sum value in a hash map. Second pass: walk the list again with a fresh running sum; at each node, re-link its next pointer to seen[currentSum].next, directly skipping over any zero-sum span that starts right after it.

---

## 9. Optimized Solution

Track prefix sums in a hash map (keeping the last node at each sum), then re-link every node to skip past whatever zero-sum span (if any) follows it.

### Dry run for head = [1,2,3,-3,-2]

| Node | Prefix sum | Map after this node |
|---|---|---|
| (dummy) | 0 | {0: dummy} |
| 1 | 1 | {0: dummy, 1: node(1)} |
| 2 | 3 | {0: dummy, 1: node(1), 3: node(2)} |
| 3 | 6 | {..., 6: node(3)} |
| -3 | 3 | {..., 3: node(-3)}  (overwrites the earlier node(2) entry) |
| -2 | 1 | {..., 1: node(-2)}  (overwrites the earlier node(1) entry) |

> **Second pass re-linking**
> 
> At dummy (sum=0): dummy.next = seen[0].next = node(-2).next = null. So the result is just [1] (the dummy links directly to node valued 1, then that node re-links to seen[1].next = null, terminating). Final answer: [1], matching the expected result.

**python**

```python
def remove_zero_sum_sublists(head):
    dummy = ListNode(0, head)
    seen = {0: dummy}                                                       # prefix sum 0 corresponds to "before the list starts"

    total = 0
    node = dummy.next
    while node:
        total += node.val
        seen[total] = node                                                  # always keep the LAST node seen with this exact prefix sum
        node = node.next

    total = 0
    node = dummy
    while node:
        total += node.val
        node.next = seen[total].next                                        # jump directly past everything summing to zero in between
        node = node.next
    return dummy.next


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(3, ListNode(-3, ListNode(-2)))))
    result = remove_zero_sum_sublists(head)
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
    ListNode removeZeroSumSublists(ListNode head) {
        ListNode dummy = new ListNode(0, head);
        Map<Integer, ListNode> seen = new HashMap<>();
        seen.put(0, dummy);                                                            // prefix sum 0 corresponds to "before the list starts"

        int total = 0;
        for (ListNode node = dummy.next; node != null; node = node.next) {
            total += node.val;
            seen.put(total, node);                                                        // always keep the LAST node seen with this exact prefix sum
        }

        total = 0;
        for (ListNode node = dummy; node != null; node = node.next) {
            total += node.val;
            node.next = seen.get(total).next;                                             // jump directly past everything summing to zero in between
        }
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(-3, new ListNode(-2)))));
        ListNode result = solution.removeZeroSumSublists(head);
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

ListNode* removeZeroSumSublists(ListNode* head) {
    ListNode dummy(0, head);
    unordered_map<int, ListNode*> seen;
    seen[0] = &dummy;                                                                 // prefix sum 0 corresponds to "before the list starts"

    int total = 0;
    for (ListNode* node = dummy.next; node; node = node->next) {
        total += node->val;
        seen[total] = node;                                                              // always keep the LAST node seen with this exact prefix sum
    }

    total = 0;
    for (ListNode* node = &dummy; node; node = node->next) {
        total += node->val;
        node->next = seen[total]->next;                                                  // jump directly past everything summing to zero in between
    }
    return dummy.next;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(3, new ListNode(-3, new ListNode(-2)))));
    ListNode* result = removeZeroSumSublists(head);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), two linear passes total.  
> **Space:** O(n), for the prefix-sum hash map.

### Why This Works

Overwriting the map with the LAST node seen at each prefix sum value is the crucial detail: it guarantees that during the second pass, seen[currentSum] always points to the FURTHEST node sharing the current running sum, meaning node.next = seen[currentSum].next skips over the LARGEST possible zero-sum span starting at that point, correctly handling cascading removals without ever needing to physically restart the process.

| Case | What happens |
|---|---|
| A prefix sum value never repeats | seen[sum] simply refers to the current node itself, so its "next" link is left unchanged |
| A prefix sum value repeats (possibly several times) | Since the map holds the LAST occurrence, re-linking directly skips the entire (possibly cascaded) zero-sum span in one step |
| The prefix sum returns to 0 | This means everything from the true start up to that point sums to zero and gets removed via the dummy node's entry in the map |

### Code walkthrough

- The dummy node is seeded into the map at prefix sum 0, correctly representing "the state before any node has been included."
- The first pass ONLY builds the map (overwriting as needed); no re-linking happens yet, since the map must be COMPLETE before any skipping decisions are made.
- The second pass re-computes the running sum independently and uses the now-complete map to perform every re-link in a single linear scan.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (repeatedly rescan and remove) | O(n^3) worst case | O(n) | Restarts scanning from scratch after every single removal |
| Optimized (prefix-sum map, two passes) | O(n) | O(n) | Handles all zero-sum spans, including cascading ones, in two linear passes |

---

## 11. Key Takeaways

Detecting a zero-sum consecutive span (in an array or a linked list) is a direct application of the prefix-sum trick; keeping the LAST occurrence of each prefix sum value (rather than the first) elegantly handles cascading removals without any need to repeat the process.

### Common mistakes

- Keeping only the FIRST occurrence of each prefix sum, which fails to correctly handle cascading zero-sum spans created by earlier (conceptual) removals.
- Forgetting the dummy node (representing prefix sum 0 before the list starts), which is needed to correctly handle a zero-sum span starting from the true head.
- Performing the re-linking DURING the first pass (while the map is still incomplete), rather than in a separate second pass.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| No zero-sum span exists anywhere | Every prefix sum is unique; the second pass leaves every next pointer unchanged |
| The entire list sums to zero | The dummy node's prefix sum (0) repeats at the very end, causing the entire list to be removed |
| Multiple overlapping/cascading zero-sum spans | Correctly collapsed into their maximal combined span by the "keep the last occurrence" rule |

### Interview tips

- Explicitly connecting this problem to the more commonly seen "Subarray Sum Equals K" prefix-sum pattern demonstrates strong pattern transfer, even though this problem REMOVES spans rather than counting them.

> **If The Interviewer Says This, Think This**
> 
> "Consecutive sequence sums to zero" (especially with possible CASCADING removals) points toward a prefix-sum hash map, specifically keeping the LAST occurrence of each sum value.

### Interview Follow-up Questions

- How does this connect to the standard "Subarray Sum Equals K" problem? Both rely on the exact same prefix-sum-repeats-means-zero-sum-span insight, just applied to removal here instead of counting.
- Why must the LAST (not first) occurrence of each prefix sum be kept? Keeping the first occurrence would miss larger, cascaded zero-sum spans that only become apparent by considering the furthest matching point.
- How would you adapt this if the list were doubly linked? The same two-pass technique applies directly, with the added step of correctly reconnecting each remaining node's "previous" pointer during the second pass.

### Pattern Connections

- A direct linked-list adaptation of the prefix-sum technique also seen in Subarray Sum Equals K and related array problems, repurposed here for span REMOVAL rather than counting.

> **Complexity Summary**
> 
> Brute force: O(n^3) time (worst case), O(n) space.  
> Optimized (prefix-sum map, two passes): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Prefix-sum hash map (keeping the last occurrence of each sum)
- **Core Idea:** A repeated prefix sum marks a zero-sum span; always keeping the LAST node at each sum value correctly resolves cascading removals in just two linear passes
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Overwriting (not preserving) earlier entries in the prefix-sum map is what correctly handles cascading zero-sum spans without repeated rescans
- **Interview Difficulty:** Medium
- **One-line memory trick:** Build a prefix-sum map (last node wins), then re-link node.next = map[currentSum].next in a second pass

---

# Practice in the code editor

## Problem

Given the head of a linked list, we repeatedly delete consecutive sequences of nodes that sum to 0 until there are no such sequences.

After doing so, return the head of the final linked list.

A consecutive sequence is a run of one or more adjacent nodes; it is deleted when the sum of its values is exactly 0. Deleting a run joins the nodes on both sides, which can create a new zero-sum run, so the process continues until no run with sum 0 is left. The remaining nodes keep their original order.

A common way to do this in O(n) is with prefix sums: if the prefix sum after node a equals the prefix sum after a later node b, then the nodes after a up to and including b sum to 0 and can be skipped. A dummy node with prefix sum 0 before the head handles runs that start at the head.

Input format: the first line contains an integer n, the number of nodes. The second line contains the n node values from head to tail, separated by spaces.

Output format: print the values of the final list from head to tail on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  head = [1,2,3,-3,4]
Output: [1,2,4]
```

The adjacent nodes 3 and -3 sum to 0 and are deleted. No other run in 1 -> 2 -> 4 sums to 0, so the final list is 1 -> 2 -> 4.
**Example 2**

```
Input:  head = [1,2,3,-3,-2]
Output: [1]
```

The run 2, 3, -3, -2 sums to 0 (2 + 3 - 3 - 2 = 0) and is deleted, leaving just 1.

## Constraints

- `The given linked list will contain between 1 and 1000 nodes`
- `-1000 <= Node.val <= 1000`

## Hints

<details><summary>Hint 1</summary>

A consecutive span sums to 0 exactly when its prefix sum repeats a value seen earlier.

</details>

<details><summary>Hint 2</summary>

Build a hash map from prefix sum to node, always OVERWRITING with the LAST node reached at each sum value (this handles cascading removals).

</details>

<details><summary>Hint 3</summary>

In a second pass, re-link each node's next pointer to seen[currentSum].next, skipping directly over any zero-sum span.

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
    // Build the linked list from values. Repeatedly delete consecutive
    // sequences of nodes that sum to 0 until none remain (a prefix-sum
    // hash map, keeping the LAST node at each sum, does this in two
    // passes). Print the resulting list space-separated.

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
        // Build the linked list from values. Repeatedly delete consecutive
        // sequences of nodes that sum to 0 until none remain (a prefix-sum
        // hash map, keeping the LAST node at each sum, does this in two
        // passes). Print the resulting list space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split())) if n > 0 else []

    # Write your solution here.
    # Build the linked list from values. Repeatedly delete consecutive
    # sequences of nodes that sum to 0 until none remain (a prefix-sum
    # hash map, keeping the LAST node at each sum, does this in two
    # passes). Print the resulting list space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const values = n > 0 ? data[1].split(' ').map(Number) : [];

// Write your solution here.
// Build the linked list from values. Repeatedly delete consecutive
// sequences of nodes that sum to 0 until none remain (a prefix-sum
// hash map, keeping the LAST node at each sum, does this in two
// passes). Print the resulting list space-separated.

```

## Sample test cases

**Test 1**

Input:

```
5
1 2 3 -3 4
```

Expected output:

```
1 2 4
```
**Test 2**

Input:

```
5
1 2 3 -3 -2
```

Expected output:

```
1
```

