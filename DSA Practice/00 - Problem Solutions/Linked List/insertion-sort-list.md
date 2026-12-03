# Insertion Sort List

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: an array-based insertion sort versus a direct linked-list adaptation that reuses existing nodes.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/insertion-sort-list  
Code editor: https://algorithmxlr8.io/solve-dsa/insertion-sort-list

## 1. Problem Statement

Given the head of a singly linked list, sort the list using INSERTION SORT, and return the sorted list's head.

![](../images/insertion-sort-list/1785021875039-332016498.png)

*Each node from the unsorted portion is taken one at a time and inserted directly into its correct position within the growing sorted portion*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list |
| Output | The head of the same list, sorted in ascending order using the insertion sort algorithm specifically |
| Goal | Implement insertion sort directly on the linked list, reusing existing nodes |
| Constraints | The number of nodes is in the range [1, 5000]; -5000 <= Node.val <= 5000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The specific algorithm (insertion sort) is explicitly named | A direct simulation of the classic card-sorting technique: grow a sorted portion one element at a time, inserting each new element into its correct spot |
| Applied to a LINKED LIST rather than an array | Insertion into the sorted portion is O(1) once positioned (pointer re-linking), unlike an array's O(n) shift, though FINDING that position is still a linear walk |

---

## 3. Understand the Problem

Insertion sort works by maintaining a growing SORTED portion; each new element from the unsorted portion is inserted directly into its correct position within that sorted portion, one element at a time.

> **Analogy: Sorting a Hand of Playing Cards**
> 
> Exactly like sorting a hand of playing cards as they are dealt to you, one at a time: each new card is slid into its correct position among the cards ALREADY sorted in your hand, shifting nothing else out of place. By the time every card has been placed, the entire hand is sorted, without ever needing to look at all the cards at once.

![](../images/insertion-sort-list/1785021876720-638510174.png)

*A sorted result list grows one node at a time; each new node from the unsorted portion is inserted directly into its correct spot*

---

## 4. Understand with Examples

### Example: head = [4,2,1,3]

| Step | Sorted so far | Why |
|---|---|---|
| Insert 4 (first node) | [4] | A single element is trivially "sorted" |
| Insert 2 | [2,4] | 2 belongs before 4 |
| Insert 1 | [1,2,4] | 1 belongs before both 2 and 4 |
| Insert 3 | [1,2,3,4] | 3 belongs between 2 and 4 |

### Example: head = [-1,5,3,4,0]

| Step | Sorted so far | Why |
|---|---|---|
| Insert -1, then 5, then 3, then 4, then 0 (each into its correct spot) | [-1,0,3,4,5] | Each element is placed correctly relative to everything already sorted |

---

## 5. How Should We Think?

Since the specific algorithm is named directly in the problem, the main task is adapting the classic insertion sort mechanics (grow a sorted portion, insert each new element into its correct spot) onto a linked list's node re-linking operations.

> 💡 **Building the Intuition**
> 
> Observation 1: A separate "sorted result" list needs to be built up, anchored by a dummy head, since the final sorted head might end up being a completely different node than the original head.  
>   
> Observation 2: For each node taken from the (still linked, original-order) unsorted portion, a walk through the CURRENT sorted result is needed to find exactly where it belongs (the first position whose value is not smaller than it).  
>   
> Observation 3: Crucially, before re-linking the current node into the sorted result, its ORIGINAL next pointer (into the remaining unsorted portion) must be saved, since that pointer is about to be overwritten by the insertion itself.  
>   
> Observation 4: Once inserted, continue processing the unsorted portion using that SAVED next pointer, not whatever the just-inserted node's next now points to (which is now part of the sorted result).  
>   
> Recognizing that "save next before re-linking" is essential here, exactly as in other in-place linked-list transformations, avoids losing track of the remaining unsorted portion.

This is a direct linked-list adaptation of the classic insertion sort algorithm: a growing sorted result, with each new node inserted into its correct position by walking from the sorted result's dummy head.

---

## 6. Brute Force Solution

Extract every value into an array, then perform a standard array-based insertion sort, shifting elements as needed to make room for each newly inserted value.

### Step by step algorithm

- Walk through the list, collecting every value into an array.
- For each value, walk backward through the already-sorted prefix of the result, shifting larger values right, and insert the current value into its correct spot.

**python**

```python
def insertion_sort_list(values):
    result = []
    for v in values:                                                       # take each value one at a time, exactly like card-sorting by hand
        i = len(result)
        while i > 0 and result[i - 1] > v:                                 # shift larger values right to make room
            i -= 1
        result.insert(i, v)
    return result


if __name__ == "__main__":
    print(insertion_sort_list([4, 2, 1, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> insertionSortList(List<Integer> values) {
        List<Integer> result = new ArrayList<>();
        for (int v : values) {                                                     // take each value one at a time, exactly like card-sorting by hand
            int i = result.size();
            while (i > 0 && result.get(i - 1) > v) i--;                                // shift larger values right to make room
            result.add(i, v);
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<Integer> values = Arrays.asList(4, 2, 1, 3);
        System.out.println(solution.insertionSortList(values));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> insertionSortList(vector<int>& values) {
    vector<int> result;
    for (int v : values) {                                                        // take each value one at a time, exactly like card-sorting by hand
        int i = result.size();
        while (i > 0 && result[i - 1] > v) i--;                                       // shift larger values right to make room
        result.insert(result.begin() + i, v);
    }
    return result;
}

int main() {
    vector<int> values = {4, 2, 1, 3};
    vector<int> result = insertionSortList(values);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- This directly implements the classic array-based insertion sort algorithm, matching the problem's explicit naming of the required technique.
- Working on a plain array sidesteps the linked-list-specific bookkeeping (saving the original next pointer) that the true linked-list version requires.

---

## 7. Analyze the Brute Force

Correctly sorts the values using the specified algorithm, though it does not directly produce the required re-linked linked-list structure.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case (a descending input), matching insertion sort's known complexity.  
> **Space:** O(n), for the intermediate array.

**Limitation:** extracting into an array does not produce the actual required linked-list structure; performing the insertion sort directly on the linked list's own nodes achieves the same result while reusing the existing nodes.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force sorts a separate array, not the actual linked list. Instead, build a sorted RESULT list (with a dummy head) directly from the original nodes. For each node taken from the unsorted portion (in its original order), save its next pointer, then walk the sorted result to find its correct insertion point, and re-link it there. Continue with the saved next pointer.

Initialize a dummy head for the sorted result. Walk curr through the original list: save next = curr.next; walk prev from the dummy head while prev.next exists and prev.next.val < curr.val; insert curr right after prev (curr.next = prev.next, prev.next = curr); continue with curr = next.

---

## 9. Optimized Solution

Build a sorted result list directly, walking it once per node from the unsorted portion to find each node's correct insertion point.

### Dry run for head = [4,2,1,3]

| Step | curr (from unsorted) | Sorted result after inserting |
|---|---|---|
| 1 | 4 | [4] |
| 2 | 2 | [2,4] |
| 3 | 1 | [1,2,4] |
| 4 | 3 | [1,2,3,4] |

> **Final answer**
> 
> The fully built sorted result is [1,2,3,4], matching the expected output.

**python**

```python
def insertion_sort_list(head):
    dummy = ListNode(0)                                                     # sorted result begins empty, anchored by a dummy head
    curr = head
    while curr:
        next_node = curr.next                                              # save curr's original next BEFORE it gets re-linked
        prev = dummy
        while prev.next and prev.next.val < curr.val:                       # walk the sorted portion to find curr's correct spot
            prev = prev.next
        curr.next = prev.next                                               # insert curr right there
        prev.next = curr
        curr = next_node                                                    # continue with the ORIGINAL next node from the unsorted portion
    return dummy.next


if __name__ == "__main__":
    head = ListNode(4, ListNode(2, ListNode(1, ListNode(3))))
    result = insertion_sort_list(head)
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
    ListNode insertionSortList(ListNode head) {
        ListNode dummy = new ListNode(0);                                           // sorted result begins empty, anchored by a dummy head
        ListNode curr = head;
        while (curr != null) {
            ListNode next = curr.next;                                                 // save curr's original next BEFORE it gets re-linked
            ListNode prev = dummy;
            while (prev.next != null && prev.next.val < curr.val) {                       // walk the sorted portion to find curr's correct spot
                prev = prev.next;
            }
            curr.next = prev.next;                                                        // insert curr right there
            prev.next = curr;
            curr = next;                                                                  // continue with the ORIGINAL next node from the unsorted portion
        }
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(4, new ListNode(2, new ListNode(1, new ListNode(3))));
        ListNode result = solution.insertionSortList(head);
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

ListNode* insertionSortList(ListNode* head) {
    ListNode dummy(0);                                                              // sorted result begins empty, anchored by a dummy head
    ListNode* curr = head;
    while (curr) {
        ListNode* next = curr->next;                                                   // save curr's original next BEFORE it gets re-linked
        ListNode* prev = &dummy;
        while (prev->next && prev->next->val < curr->val) {                               // walk the sorted portion to find curr's correct spot
            prev = prev->next;
        }
        curr->next = prev->next;                                                          // insert curr right there
        prev->next = curr;
        curr = next;                                                                      // continue with the ORIGINAL next node from the unsorted portion
    }
    return dummy.next;
}

int main() {
    ListNode* head = new ListNode(4, new ListNode(2, new ListNode(1, new ListNode(3))));
    ListNode* result = insertionSortList(head);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, matching classic insertion sort (each of the n insertions can require walking through up to n already-sorted nodes).  
> **Space:** O(1) extra, reusing the existing nodes.

### Why This Works

At every point during the process, the "sorted result" list is genuinely fully sorted, by insertion sort's core invariant: each new node is placed at the first position where it is not greater than what follows, which correctly maintains sortedness after every single insertion. Saving curr's original next pointer BEFORE the insertion is what allows the remaining unsorted portion to still be correctly walked afterward, since curr's own next pointer gets overwritten as part of the insertion itself.

| Case | What happens |
|---|---|
| curr belongs at the very front of the sorted result | prev stays at the dummy head (the while loop condition fails immediately), and curr is inserted right after it |
| curr belongs somewhere in the middle | prev walks forward until the correct insertion point is found |
| curr belongs at the very end | prev walks all the way to the sorted result's current tail |

### Code walkthrough

- The dummy head for the SORTED RESULT is separate and distinct from the original list being consumed, which is walked via curr.
- Saving next = curr.next before any re-linking is the critical detail that prevents losing track of the remaining unsorted portion.
- The inner while loop's condition (prev.next.val < curr.val, using strict less-than) ensures equal values are inserted AFTER existing equal values, keeping the sort stable.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (array-based insertion sort) | O(n^2) | O(n) | Correctly implements the specified algorithm, but on a separate array |
| Optimized (linked-list insertion sort) | O(n^2) | O(1) extra | Directly builds the sorted result using the existing nodes |

---

## 11. Key Takeaways

Insertion sort directly translates onto a linked list by maintaining a separate sorted result (with a dummy head) and inserting each node from the unsorted portion into its correct spot, carefully saving each node's original next pointer before it gets overwritten by the insertion.

### Common mistakes

- Forgetting to save curr's original next pointer before re-linking it into the sorted result, permanently losing track of the remaining unsorted nodes.
- Using a single shared list instead of a genuinely SEPARATE sorted result, causing confusion about which portion is sorted and which is not.
- Using a non-strict comparison (<=) in the insertion walk, which would break stability by inserting equal values BEFORE existing equal ones instead of after.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single node | Trivially "sorted"; the single insertion places it at the dummy head's front |
| Already sorted input | Each node is inserted at the very end of the sorted result, still correct though not any faster asymptotically |
| Reverse-sorted input (worst case) | Each node must walk through the ENTIRE current sorted result, producing the O(n^2) worst case |

### Interview tips

- Explicitly acknowledging insertion sort's O(n^2) worst-case time (rather than claiming this achieves the same efficiency as merge sort) demonstrates honest complexity awareness, since the problem specifically asks for THIS algorithm despite it being asymptotically slower.

> **If The Interviewer Says This, Think This**
> 
> "Sort using INSERTION SORT specifically" (as opposed to "sort efficiently") points toward directly simulating the classic insertion sort mechanics, not substituting a faster algorithm like merge sort.

### Interview Follow-up Questions

- Why not use merge sort here instead, since it is asymptotically faster? The problem specifically names insertion sort as the required algorithm; Sort List (elsewhere in this category) is the appropriate place for the more efficient merge sort approach.
- What is the best-case time complexity, and when does it occur? O(n), when the input is already sorted, since each node is inserted immediately at the sorted result's current tail without any backward walking.
- How would you make this insertion sort stable (preserving the relative order of equal values)? Using a strict less-than comparison (prev.next.val < curr.val, not <=) in the insertion walk, exactly as implemented, already achieves this.

### Pattern Connections

- A direct, algorithm-specific counterpart to Sort List (which uses the more efficient merge sort) elsewhere in this category, both building a result via re-linking existing nodes rather than creating new ones.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(n) space.  
> Optimized (linked-list insertion sort): O(n^2) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Linked-list insertion sort (growing a sorted result, inserting each node into its correct spot)
- **Core Idea:** Maintain a separate sorted result list with a dummy head; for each node from the unsorted portion, save its original next pointer, then walk the sorted result to find and perform its correct insertion
- **Time:** O(n^2) worst case
- **Space:** O(1) extra
- **Most Important Observation:** The node's original next pointer must be saved BEFORE it gets overwritten by the insertion, or the remaining unsorted portion is lost
- **Interview Difficulty:** Medium
- **One-line memory trick:** Save next, walk the sorted result to find curr's spot, insert it there, continue with the saved next

---

# Practice in the code editor

## Problem

Given the head of a singly linked list, sort the list using insertion sort, and return the sorted list's head.

The steps of the insertion sort algorithm:
- Insertion sort iterates, consuming one input element each repetition and growing a sorted output list.
- At each iteration, insertion sort removes one element from the input data, finds the location it belongs within the sorted list and inserts it there.
- It repeats until no input elements remain.

The list must end up in non-decreasing order. Equal values may appear, and negative values are allowed.

Input format: the first line contains an integer n, the number of nodes. The second line contains n space separated integers, the node values from head to tail.

Output format: print the values of the sorted list from head to tail, space separated on one line.

## Examples

**Example 1**

```
Input:  head = [4,2,1,3]
Output: [1,2,3,4]
```

Insert 4: [4]. Insert 2 before 4: [2,4]. Insert 1 at the front: [1,2,4]. Insert 3 between 2 and 4: [1,2,3,4].
**Example 2**

```
Input:  head = [-1,5,3,4,0]
Output: [-1,0,3,4,5]
```

Inserting -1, 5, 3, 4 and 0 one by one into their correct places gives [-1,0,3,4,5].

## Constraints

- `The number of nodes in the list is in the range [1, 5000]`
- `-5000 <= Node.val <= 5000`

## Hints

<details><summary>Hint 1</summary>

Build a separate sorted result list, anchored by a dummy head.

</details>

<details><summary>Hint 2</summary>

For each node from the unsorted portion, save its original next pointer BEFORE re-linking it.

</details>

<details><summary>Hint 3</summary>

Walk the sorted result from its dummy head to find the first position not smaller than the current node's value, and insert it there.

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
    // Build the linked list from values, sort it using insertion sort
    // (grow a sorted result list, inserting each node from the
    // unsorted portion into its correct position), and print the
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
        // Build the linked list from values, sort it using insertion sort
        // (grow a sorted result list, inserting each node from the
        // unsorted portion into its correct position), and print the
        // resulting list space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split()))

    # Write your solution here.
    # Build the linked list from values, sort it using insertion sort
    # (grow a sorted result list, inserting each node from the
    # unsorted portion into its correct position), and print the
    # resulting list space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const values = data[1].split(' ').map(Number);

// Write your solution here.
// Build the linked list from values, sort it using insertion sort
// (grow a sorted result list, inserting each node from the
// unsorted portion into its correct position), and print the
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

