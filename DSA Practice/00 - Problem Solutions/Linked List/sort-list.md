# Sort List

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: an O(n^2) array-based sort versus merge sort adapted directly to a linked list's sequential access pattern.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sort-list  
Code editor: https://algorithmxlr8.io/solve-dsa/sort-list

## 1. Problem Statement

Given the head of a linked list, return the list after sorting it in ascending order.

![](../images/sort-list/1785020180739-24314561.png)

*Split at the middle using slow/fast pointers, recursively sort each half, then merge the two sorted halves*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list |
| Output | The head of the same list, with its nodes rearranged in ascending sorted order |
| Goal | Sort the list in O(n log n) time, ideally using O(1) extra space (excluding recursion stack) |
| Constraints | The number of nodes is in the range [0, 5*10^4]; -10^5 <= Node.val <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| O(n log n) time is explicitly expected for a linked list (no random access, unlike an array) | Merge sort, since it naturally works well with sequential access, unlike quicksort or heap-based approaches which rely on random access |
| The list needs splitting into halves repeatedly | The slow/fast pointer technique to find a list's middle, reused here to divide-and-conquer |

---

## 3. Understand the Problem

The linked list's nodes need to end up in ascending order by value, using the SAME nodes (typically), just re-linked into the correct order.

> **Analogy: Merge Sort on a Line of People, Not a Shuffled Deck**
> 
> Since a linked list can only be walked forward (no direct "jump to the middle" like an array's index access), sorting it efficiently means adapting merge sort: repeatedly split the line of people in half (by walking two pointers, one twice as fast as the other, to find the midpoint), sort each half independently, then merge the two now-sorted halves back together by always taking whichever front-of-line person has the smaller value.

![](../images/sort-list/1785020182418-219218228.png)

*The classic merge sort recursion tree: keep splitting in half until single nodes remain, then merge back up level by level*

---

## 4. Understand with Examples

### Example: head = [4,2,1,3]

| Step | Result | Why |
|---|---|---|
| Split at the middle: [4,2] and [1,3] | Two halves to sort independently | Slow/fast pointers find the midpoint in one pass |
| Recursively sort each half: [2,4] and [1,3] | Both halves now individually sorted | Recursion bottoms out at single nodes (trivially sorted) |
| Merge [2,4] and [1,3] | [1,2,3,4] | Always take the smaller of the two fronts |
| Answer | [1,2,3,4] | Fully sorted list |

### Example: head = [-1,5,3,4,0]

| Step | Result | Why |
|---|---|---|
| Split, sort each half, merge (same recursive process) | [-1,0,3,4,5] | Merge sort correctly handles negative values just like any other |
| Answer | [-1,0,3,4,5] | Fully sorted list |

---

## 5. How Should We Think?

Before reaching for an O(n^2) approach (simple but slow), recognize that merge sort is the natural fit here, since it never needs random access, only splitting and sequential merging, both of which work fine on a linked list.

> 💡 **Building the Intuition**
> 
> Observation 1: Sorting algorithms that rely on random access (like quicksort's partitioning around an arbitrary pivot index, or heapsort's array-index-based heap) are awkward on a linked list, since jumping to an arbitrary position requires walking from the head each time.  
>   
> Observation 2: Merge sort only ever needs to (a) find a list's midpoint and (b) merge two ALREADY-sorted lists, both of which are naturally sequential operations, perfectly suited to a linked list's forward-only traversal.  
>   
> Observation 3: Finding the midpoint reuses the exact slow/fast pointer technique from Middle of the Linked List, with one adjustment: the node just BEFORE the midpoint must be tracked, so its next pointer can be cut to null, splitting the list into two independent halves.  
>   
> Observation 4: Merging two sorted linked lists reuses the exact technique from Merge Two Sorted Lists, using a dummy head and always attaching whichever list's front node currently has the smaller value.  
>   
> Recognizing that BOTH of merge sort's core operations map directly onto previously-solved linked-list techniques (find-the-middle, merge-two-sorted-lists) is what makes this problem approachable despite sounding complex.

This is merge sort adapted to a linked list: recursively split at the midpoint (slow/fast pointers), then merge sorted halves back together (dummy head technique).

---

## 6. Brute Force Solution

Extract every value into an array, and sort it using a simple O(n^2) algorithm like selection sort, ignoring the O(n log n) requirement, as a naive baseline for comparison.

### Step by step algorithm

- Walk through the list, collecting every value into an array.
- Repeatedly find the minimum of the remaining unsorted portion and swap it into place (selection sort), producing a fully sorted array.

**python**

```python
def sort_list(values):
    values = values[:]
    for i in range(len(values)):                                           # simple O(n^2) selection sort as the naive baseline
        min_idx = i
        for j in range(i + 1, len(values)):
            if values[j] < values[min_idx]:
                min_idx = j
        values[i], values[min_idx] = values[min_idx], values[i]
    return values


if __name__ == "__main__":
    print(sort_list([4, 2, 1, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> sortList(List<Integer> values) {
        List<Integer> result = new ArrayList<>(values);
        for (int i = 0; i < result.size(); i++) {                                   // simple O(n^2) selection sort as the naive baseline
            int minIdx = i;
            for (int j = i + 1; j < result.size(); j++) {
                if (result.get(j) < result.get(minIdx)) minIdx = j;
            }
            Collections.swap(result, i, minIdx);
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<Integer> values = Arrays.asList(4, 2, 1, 3);
        System.out.println(solution.sortList(values));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> sortList(vector<int>& values) {
    vector<int> result = values;
    for (int i = 0; i < (int)result.size(); i++) {                                // simple O(n^2) selection sort as the naive baseline
        int minIdx = i;
        for (int j = i + 1; j < (int)result.size(); j++) {
            if (result[j] < result[minIdx]) minIdx = j;
        }
        swap(result[i], result[minIdx]);
    }
    return result;
}

int main() {
    vector<int> values = {4, 2, 1, 3};
    vector<int> result = sortList(values);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Selection sort is used purely as an illustrative naive baseline; its O(n^2) time is exactly what the optimized solution must improve upon.
- Working on a plain array sidesteps the linked-list-specific challenges (like finding a midpoint) entirely, which is precisely why it fails to meet the O(n log n) requirement expected of a proper solution.

---

## 7. Analyze the Brute Force

Selection sort always produces a correctly sorted result, but its quadratic time complexity does not scale to the problem's constraint of up to 5*10^4 nodes.

> **Time and Space Complexity**
> 
> **Time:** O(n^2), due to the nested minimum-finding loop.  
> **Space:** O(n), for the intermediate array (plus O(1) if sorting were done truly in place on an array, though the underlying data structure here is a linked list).

**Limitation:** O(n^2) time is far too slow for the given constraints; merge sort achieves the required O(n log n) time and is naturally suited to a linked list's sequential-only access pattern.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force is a generic O(n^2) sort ignoring the linked list's structure. Instead, apply merge sort directly on the linked list: find the midpoint using slow/fast pointers (cutting the list into two independent halves), recursively sort each half, then merge the two sorted halves using the standard dummy-head merge technique.

Base case: an empty list or single node is already sorted, return it directly. Otherwise: find the midpoint (tracking the node just before it, so its next can be set to null), recursively sort both the left half (starting at head) and the right half (starting at mid), then merge the two sorted results.

---

## 9. Optimized Solution

Recursively split the list at its midpoint, sort each half, then merge the two sorted halves.

### Dry run for head = [4,2,1,3]

| Step | Action | Result |
|---|---|---|
| Split | Midpoint found between 2 and 1; split into [4,2] and [1,3] | - |
| Recurse left | Sort [4,2]: split into [4] and [2], merge -> [2,4] | [2,4] |
| Recurse right | Sort [1,3]: split into [1] and [3], merge -> [1,3] | [1,3] |
| Merge | Merge [2,4] and [1,3]: compare fronts repeatedly (1<2, 2<3, 3<4, then 4 remains) | [1,2,3,4] |

> **Final answer**
> 
> The fully merged result is [1,2,3,4], matching the expected sorted output.

**python**

```python
def get_mid(head):
    slow, fast, prev = head, head, None
    while fast and fast.next:
        prev = slow
        slow = slow.next
        fast = fast.next.next
    prev.next = None                                                        # cut the list into two halves right here
    return slow

def merge(l1, l2):
    dummy = ListNode(0)
    tail = dummy
    while l1 and l2:
        if l1.val <= l2.val:
            tail.next, l1 = l1, l1.next
        else:
            tail.next, l2 = l2, l2.next
        tail = tail.next
    tail.next = l1 if l1 else l2
    return dummy.next

def sort_list(head):
    if not head or not head.next:
        return head
    mid = get_mid(head)                                                     # find the middle and split into two halves
    left = sort_list(head)                                                  # recursively sort the left half
    right = sort_list(mid)                                                  # recursively sort the right half
    return merge(left, right)                                               # merge the two sorted halves


if __name__ == "__main__":
    head = ListNode(4, ListNode(2, ListNode(1, ListNode(3))))
    result = sort_list(head)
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
    ListNode getMid(ListNode head) {
        ListNode slow = head, fast = head, prev = null;
        while (fast != null && fast.next != null) {
            prev = slow;
            slow = slow.next;
            fast = fast.next.next;
        }
        prev.next = null;                                                            // cut the list into two halves right here
        return slow;
    }

    ListNode merge(ListNode l1, ListNode l2) {
        ListNode dummy = new ListNode(0);
        ListNode tail = dummy;
        while (l1 != null && l2 != null) {
            if (l1.val <= l2.val) { tail.next = l1; l1 = l1.next; }
            else { tail.next = l2; l2 = l2.next; }
            tail = tail.next;
        }
        tail.next = (l1 != null) ? l1 : l2;
        return dummy.next;
    }

    ListNode sortList(ListNode head) {
        if (head == null || head.next == null) return head;
        ListNode mid = getMid(head);                                                    // find the middle and split into two halves
        ListNode left = sortList(head);                                                 // recursively sort the left half
        ListNode right = sortList(mid);                                                 // recursively sort the right half
        return merge(left, right);                                                      // merge the two sorted halves
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(4, new ListNode(2, new ListNode(1, new ListNode(3))));
        ListNode result = solution.sortList(head);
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

ListNode* getMid(ListNode* head) {
    ListNode *slow = head, *fast = head, *prev = nullptr;
    while (fast && fast->next) {
        prev = slow;
        slow = slow->next;
        fast = fast->next->next;
    }
    prev->next = nullptr;                                                          // cut the list into two halves right here
    return slow;
}

ListNode* merge(ListNode* l1, ListNode* l2) {
    ListNode dummy(0);
    ListNode* tail = &dummy;
    while (l1 && l2) {
        if (l1->val <= l2->val) { tail->next = l1; l1 = l1->next; }
        else { tail->next = l2; l2 = l2->next; }
        tail = tail->next;
    }
    tail->next = l1 ? l1 : l2;
    return dummy.next;
}

ListNode* sortList(ListNode* head) {
    if (!head || !head->next) return head;
    ListNode* mid = getMid(head);                                                     // find the middle and split into two halves
    ListNode* left = sortList(head);                                                  // recursively sort the left half
    ListNode* right = sortList(mid);                                                  // recursively sort the right half
    return merge(left, right);                                                        // merge the two sorted halves
}

int main() {
    ListNode* head = new ListNode(4, new ListNode(2, new ListNode(1, new ListNode(3))));
    ListNode* result = sortList(head);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n log n), the standard merge sort recurrence: log n levels of splitting, each doing O(n) total merge work.  
> **Space:** O(log n) for the recursion call stack (the merging itself uses only O(1) extra pointers, reusing existing nodes).

### Why This Works

Merge sort's correctness relies on a simple invariant: merging two ALREADY-sorted lists always produces a correctly sorted combined list, by repeatedly taking whichever front node is smaller. Since the recursion bottoms out at single nodes (trivially sorted), every merge step operates on genuinely sorted inputs, guaranteeing the final result is fully sorted.

| Case | What happens |
|---|---|
| Base case: 0 or 1 node | Already sorted by definition, returned directly without further recursion |
| Splitting | Slow/fast pointers find the midpoint in one pass; the node just before it has its next set to null, cutting the list into two independent halves |
| Merging | A dummy head simplifies attaching whichever list's current front node is smaller, repeated until one list is exhausted, then the remainder is attached directly |

### Code walkthrough

- getMid tracks "prev" (the node just before slow) specifically so its next pointer can be cut, physically separating the list into two halves.
- merge uses a dummy head to avoid special-casing which list contributes the very first node of the merged result.
- sortList's recursive calls operate on head (the left half, up to but not including mid) and mid (the right half), which only works correctly because getMid already cut the connection between them.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (array-based selection sort) | O(n^2) | O(n) | Simple, but far too slow for the problem's constraints |
| Optimized (linked-list merge sort) | O(n log n) | O(log n) | Recursion stack space only; merging itself reuses existing nodes |

---

## 11. Key Takeaways

Sorting a linked list efficiently calls for merge sort specifically, since its two core operations (finding a midpoint, merging two sorted sequences) are both naturally sequential, unlike quicksort or heapsort which rely on random access.

### Common mistakes

- Forgetting to cut the list into two truly independent halves (setting prev.next = null), which would cause infinite recursion or incorrect results.
- Getting the slow/fast pointer midpoint-finding logic slightly wrong, producing an off-by-one split (which merge sort can still tolerate, but which should be understood precisely).
- Reimplementing the merge step incorrectly, forgetting to attach the remaining (non-empty) list after one list is exhausted.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Empty list | Returned as-is (null), the base case handles this directly |
| Single node | Already trivially sorted, returned directly |
| All nodes have the same value | Merge sort still works correctly, since a stable comparison (<=) simply preserves their relative order |

### Interview tips

- Explicitly naming the two reused sub-techniques (find-the-middle from Middle of the Linked List, and merge-two-sorted-lists from Merge Two Sorted Lists) demonstrates strong pattern recognition across the linked-list category.

> **If The Interviewer Says This, Think This**
> 
> "Sort a LINKED LIST" (as opposed to an array) points strongly toward merge sort, since it avoids the random-access requirement that quicksort and heapsort rely on.

### Interview Follow-up Questions

- How would you achieve truly O(1) extra space (avoiding even the recursion stack)? An iterative, bottom-up merge sort (merging pairs of size 1, then 2, then 4, and so on) avoids recursion entirely.
- Why is merge sort preferred over quicksort here? Quicksort's partitioning step relies on efficient random access to compare and swap arbitrary elements, which a linked list cannot provide efficiently.
- How would you adapt this to sort a doubly linked list instead? The same splitting and merging logic applies, with the added step of correctly maintaining each node's "previous" pointer during merging.

### Pattern Connections

- Directly combines two previously-covered linked-list techniques in this category: the slow/fast pointer midpoint-finding from Middle of the Linked List, and the dummy-head merging from Merge Two Sorted Lists.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(n) space.  
> Optimized (linked-list merge sort): O(n log n) time, O(log n) space.

---

## 12. Final Summary

- **Pattern:** Merge sort adapted to a singly linked list
- **Core Idea:** Recursively split at the midpoint (slow/fast pointers), sort each half, then merge the two sorted halves using a dummy head
- **Time:** O(n log n)
- **Space:** O(log n) (recursion stack)
- **Most Important Observation:** Merge sort's two core operations (find-the-middle, merge-two-sorted-lists) are both naturally sequential, making it the ideal sort for a linked list
- **Interview Difficulty:** Medium
- **One-line memory trick:** Split at the middle (slow/fast), sort each half recursively, merge with a dummy head

---

# Practice in the code editor

## Problem

Given the head of a linked list, return the list after sorting it in ascending order.

The list is built from the values in input order, and the sorted list must contain exactly the same values, including duplicates, in non-decreasing order. An empty list stays empty.

Follow up: Can you sort the linked list in O(n logn) time and O(1) memory (i.e. constant space)?

Input format: The first line contains an integer n, the number of nodes. The second line contains the n node values from head to tail, separated by single spaces.

Output format: Print the values of the sorted list from head to tail on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  head = [4,2,1,3]
Output: [1,2,3,4]
```

The values 4, 2, 1, 3 are rearranged into ascending order 1, 2, 3, 4.
**Example 2**

```
Input:  head = [-1,5,3,4,0]
Output: [-1,0,3,4,5]
```

Negative values come first: -1, then 0, 3, 4 and 5.
**Example 3**

```
Input:  head = [1]
Output: [1]
```

A list with one node is already sorted.

## Constraints

- `The number of nodes in the list is in the range [0, 5 * 10^4]`
- `-10^5 <= Node.val <= 10^5`

## Hints

<details><summary>Hint 1</summary>

For O(n log n) time, use merge sort, since it only needs sequential access, which suits a linked list well.

</details>

<details><summary>Hint 2</summary>

Find the list's midpoint using slow/fast pointers, cutting the list into two independent halves.

</details>

<details><summary>Hint 3</summary>

Recursively sort each half, then merge the two sorted halves using a dummy head, always attaching whichever front node is smaller.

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
    // Build the linked list from values, sort it in ascending order
    // (ideally using merge sort, O(n log n) time), and print the
    // resulting list space-separated.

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
        // Build the linked list from values, sort it in ascending order
        // (ideally using merge sort, O(n log n) time), and print the
        // resulting list space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split())) if n > 0 else []

    # Write your solution here.
    # Build the linked list from values, sort it in ascending order
    # (ideally using merge sort, O(n log n) time), and print the
    # resulting list space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const values = n > 0 ? data[1].split(' ').map(Number) : [];

// Write your solution here.
// Build the linked list from values, sort it in ascending order
// (ideally using merge sort, O(n log n) time), and print the
// resulting list space-separated.

```

## Sample test cases

**Test 1**

Input:

```
4
4 2 1 3
```

Expected output:

```
1 2 3 4
```
**Test 2**

Input:

```
5
-1 5 3 4 0
```

Expected output:

```
-1 0 3 4 5
```
**Test 3**

Input:

```
1
1
```

Expected output:

```
1
```

