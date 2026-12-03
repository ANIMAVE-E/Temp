# Palindrome Linked List

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: copying values to an array versus finding the middle, reversing the second half, and comparing directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/palindrome-linked-list  
Code editor: https://algorithmxlr8.io/solve-dsa/palindrome-linked-list

## 1. Problem Statement

Given the head of a singly linked list, return true if it is a PALINDROME (reads the same forward and backward).

![](../images/palindrome-linked-list/1785017932140-916054521.png)

*Find the middle, reverse the second half, then compare both halves directly*

| Aspect | Detail |
|---|---|
| Input | The head of a singly linked list |
| Output | true if the list's values read the same forward and backward, false otherwise |
| Goal | Check this using O(1) extra space, ideally without copying the list's values into an array |
| Constraints | The number of nodes is in the range [1, 10^5]; 0 <= Node.val <= 9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A linked list can only be walked FORWARD, making backward comparison awkward directly | Reverse the SECOND HALF of the list in place, turning the backward comparison into a simple forward walk of two halves |
| Need to locate the middle of the list first | The classic slow/fast pointer technique (as in Middle of the Linked List) |
| An O(1) extra space solution is explicitly desired | Combine finding the middle, reversing the second half in place, and comparing, all using only a handful of pointer variables |

---

## 3. Understand the Problem

Given a linked list, determine whether its sequence of values reads the same forward and backward.

> **Analogy: Checking a Word for Being a Palindrome by Folding the Word in Half**
> 
> Like checking whether a word is a palindrome by physically folding a strip of paper with the word written on it exactly in half, then checking whether the letters on each half line up when read together. Finding the fold point (the middle), physically flipping the second half over (reversing it), and then comparing the two halves letter by letter achieves the check directly, without needing a mirror or a second copy of the word.

![](../images/palindrome-linked-list/1785017934896-216033690.png)

*After reversing the second half, both halves can be walked forward together and compared directly*

---

## 4. Understand with Examples

### Example: head = [1,2,2,1]

| Step | Result | Why |
|---|---|---|
| Middle found between the two 2s; second half [2,1] reversed becomes [1,2] | First half: [1,2], reversed second half: [1,2] | Both halves match exactly when compared position by position |
| Answer | true | The list reads the same forward and backward |

### Example: head = [1,2]

| Step | Result | Why |
|---|---|---|
| Middle found at the second node; second half [2] reversed is still [2] | First half: [1], reversed second half: [2] | The values 1 and 2 don't match |
| Answer | false | The list does not read the same forward and backward |

---

## 5. How Should We Think?

Before copying every value into an array to compare it against its own reverse, notice that the SECOND HALF of the list can be reversed in place, turning the whole problem into a simple forward comparison of two halves.

> 💡 **Building the Intuition**
> 
> Observation 1: A linked list only supports forward traversal, so directly comparing "the first node" against "the last node" (and working inward) isn't naturally possible without some transformation first.  
>   
> Observation 2: Using the classic slow/fast pointer technique locates the middle of the list in a single pass, exactly as in Middle of the Linked List.  
>   
> Observation 3: Reversing just the SECOND HALF of the list, starting from that middle point, turns what would be a "walk backward" comparison into a simple "walk forward from both halves' respective starts" comparison instead.  
>   
> Observation 4: Walking the original first half and the now-reversed second half together, node by node, comparing values at each step, directly checks the palindrome property; if every pair matches, the list is a palindrome.  
>   
> Recognizing that reversing just half of the list (rather than needing random or backward access) converts an awkward backward-comparison problem into a simple forward one is the key insight that enables an O(1) space solution.

This combines two already-familiar techniques: the slow/fast pointer middle-finding technique, and the iterative in-place list reversal technique, applied to just the second half.

---

## 6. Brute Force Solution

Copy every value into a plain array, then check whether the array reads the same forward and backward.

### Step by step algorithm

- Walk through the list once, collecting every node's value into an array.
- Use two pointers from both ends of the array, moving inward, comparing values at each step.

**python**

```python
def is_palindrome(head):
    values = []
    node = head
    while node:
        values.append(node.val)                                            # collect every value into a plain array
        node = node.next
    return values == values[::-1]                                         # compare the array against its own reverse


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(2, ListNode(1))))
    print(is_palindrome(head))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isPalindrome(ListNode head) {
        List<Integer> values = new ArrayList<>();
        for (ListNode node = head; node != null; node = node.next) values.add(node.val);   // collect every value into a plain list
        int left = 0, right = values.size() - 1;
        while (left < right) {
            if (!values.get(left).equals(values.get(right))) return false;                    // compare the array against its own reverse using two pointers
            left++;
            right--;
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(2, new ListNode(1))));
        System.out.println(solution.isPalindrome(head));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPalindrome(ListNode* head) {
    vector<int> values;
    for (ListNode* node = head; node; node = node->next) values.push_back(node->val);     // collect every value into a plain vector
    int left = 0, right = (int)values.size() - 1;
    while (left < right) {
        if (values[left] != values[right]) return false;                                    // compare the array against its own reverse using two pointers
        left++;
        right--;
    }
    return true;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(2, new ListNode(1))));
    cout << (isPalindrome(head) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- Values are collected first, since the two-pointer palindrome check needs random access to compare positions from both ends, which a linked list alone doesn't support.
- Two pointers move inward from both ends of the array, the standard palindrome-checking technique for a random-access sequence.
- The function returns false immediately upon the first mismatch, avoiding unnecessary further comparisons.

---

## 7. Analyze the Brute Force

Every value is collected and compared correctly, so the palindrome check is always accurate.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to collect values plus one pass to compare.  
> **Space:** O(n), for the intermediate array holding every value.

**Limitation:** copying every value into an array to gain random access ignores that the second half of the list can instead be reversed in place, achieving the same comparison using only O(1) extra space.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force copies every value into an array. Instead, first find the middle of the list using slow/fast pointers. Then reverse the second half of the list in place (the same technique as Reverse Linked List, just starting partway through). Finally, walk the original first half and the newly-reversed second half together from their respective starts, comparing values at each step; if every pair matches, the list is a palindrome.

Use slow/fast pointers to find the middle of the list. Reverse the list starting from the middle node, using the standard iterative reversal technique. Then compare the original head (first half) and the new reversed-half head, walking both forward together and checking that every corresponding value matches.

---

## 9. Optimized Solution

Find the middle, reverse the second half in place, then walk both halves forward together comparing values.

### Dry run for head = [1,2,2,1]

| Phase | Detail | Result |
|---|---|---|
| Find the middle | slow/fast pointers land slow at the first '2' (index 1, the start of the second half in a 4-node list) | Second half to reverse: [2,1] |
| Reverse the second half | The sublist [2,1] becomes [1,2] | Reversed second half: [1,2] |
| Compare both halves | first=[1,2] (original head), second=[1,2] (reversed half): compare 1 vs 1 (match), 2 vs 2 (match) | Every pair matches |

> **Final answer**
> 
> Since every compared pair matched, the answer is true, confirming the list is a palindrome.

**python**

```python
def is_palindrome(head):
    slow = head
    fast = head
    while fast and fast.next:
        slow = slow.next                                                   # find the middle using the classic slow/fast technique
        fast = fast.next.next

    prev = None
    curr = slow
    while curr:
        next_node = curr.next
        curr.next = prev                                                  # reverse the second half of the list in place
        prev = curr
        curr = next_node

    first, second = head, prev
    while second:                                                          # walk both halves together, comparing values
        if first.val != second.val:
            return False
        first = first.next
        second = second.next
    return True


if __name__ == "__main__":
    head = ListNode(1, ListNode(2, ListNode(2, ListNode(1))))
    print(is_palindrome(head))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isPalindrome(ListNode head) {
        ListNode slow = head;
        ListNode fast = head;
        while (fast != null && fast.next != null) {
            slow = slow.next;                                                     // find the middle using the classic slow/fast technique
            fast = fast.next.next;
        }

        ListNode prev = null;
        ListNode curr = slow;
        while (curr != null) {
            ListNode next = curr.next;
            curr.next = prev;                                                       // reverse the second half of the list in place
            prev = curr;
            curr = next;
        }

        ListNode first = head, second = prev;
        while (second != null) {                                                    // walk both halves together, comparing values
            if (first.val != second.val) return false;
            first = first.next;
            second = second.next;
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(2, new ListNode(2, new ListNode(1))));
        System.out.println(solution.isPalindrome(head));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPalindrome(ListNode* head) {
    ListNode* slow = head;
    ListNode* fast = head;
    while (fast && fast->next) {
        slow = slow->next;                                                        // find the middle using the classic slow/fast technique
        fast = fast->next->next;
    }

    ListNode* prev = nullptr;
    ListNode* curr = slow;
    while (curr) {
        ListNode* next = curr->next;
        curr->next = prev;                                                          // reverse the second half of the list in place
        prev = curr;
        curr = next;
    }

    ListNode* first = head;
    ListNode* second = prev;
    while (second) {                                                                 // walk both halves together, comparing values
        if (first->val != second->val) return false;
        first = first->next;
        second = second->next;
    }
    return true;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(2, new ListNode(2, new ListNode(1))));
    cout << (isPalindrome(head) ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), across finding the middle, reversing the second half, and comparing, each an O(n) pass.  
> **Space:** O(1) extra, reusing the existing nodes and only a handful of pointer variables.

### Why This Works

Finding the middle via slow/fast pointers correctly splits the list into two halves (with the exact split point handled consistently for both even and odd lengths). Reversing the second half turns it into a sequence that, if the original list were a palindrome, would read IDENTICALLY to the first half when walked forward from each half's own start. Comparing the two halves node by node then directly verifies (or refutes) the palindrome property.

| Case | What happens |
|---|---|
| Every corresponding pair of values matches | The function completes the full comparison and returns true |
| Any pair of values differs | The function returns false immediately upon that mismatch |

### Code walkthrough

- The middle-finding step is identical to Middle of the Linked List's slow/fast pointer technique.
- The reversal step is identical to Reverse Linked List's iterative prev/curr/next technique, just applied starting from the middle node instead of the head.
- The comparison loop is bounded by second (the shorter or equal-length reversed half), correctly handling both even- and odd-length original lists without needing separate cases.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (copy to array, two-pointer compare) | O(n) | O(n) | Requires random access, gained by copying every value into an array |
| Optimized (find middle, reverse second half, compare) | O(n) | O(1) extra | Combines two already-familiar linked list techniques to avoid any extra storage |

---

## 11. Key Takeaways

This problem is a direct combination of two previously-seen techniques (finding the middle, and in-place reversal), demonstrating how simpler, already-mastered building blocks can be composed to solve a more elaborate problem.

### Common mistakes

- Modifying (reversing) the FIRST half instead of the second, which would require extra bookkeeping to still access the original forward order for comparison.
- Forgetting that after finding the middle with the standard slow/fast technique, the exact split point differs for even versus odd-length lists, and the comparison loop must correctly handle both without an off-by-one error.
- Not restoring the list to its original structure afterward, if the interviewer specifically asks for the list to be left unmodified (an optional but sometimes requested follow-up).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| List has exactly 1 node | Trivially a palindrome, since there's nothing to compare against |
| List has exactly 2 nodes with different values | Correctly identified as NOT a palindrome |
| List has an odd number of nodes | The exact middle node doesn't need comparing against anything (it pairs with itself), and the technique naturally handles this since it only compares as far as the shorter reversed half extends |

### Interview tips

- Explicitly name both sub-techniques (find the middle, reverse a portion) being combined here, since recognizing and composing previously-solved sub-problems is exactly the skill this problem is designed to test.

> **If The Interviewer Says This, Think This**
> 
> "Check if a linked list is a palindrome, using O(1) space" points toward finding the middle, reversing the second half in place, then comparing both halves via forward traversal.

### Interview Follow-up Questions

- How would you restore the list to its original order afterward? Reverse the second half back again (using the same reversal technique) once the comparison is complete, undoing the temporary modification.
- How would you solve this using recursion instead? A recursive approach can implicitly use the call stack to "walk backward" while a separate forward pointer advances, though this uses O(n) space via the recursion stack instead of O(1).
- What if the list were doubly linked instead of singly linked? A doubly linked list supports backward traversal directly, letting two pointers start from each end and move inward without any reversal step needed at all.

### Pattern Connections

- Directly combines the slow/fast pointer technique from Middle of the Linked List with the iterative reversal technique from Reverse Linked List, both elsewhere in this category, demonstrating how foundational techniques compose into harder problems.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (find middle + reverse second half + compare): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Combines slow/fast pointer middle-finding with in-place reversal of the second half
- **Core Idea:** Reversing the second half of the list turns an awkward backward comparison into a simple forward walk of two halves
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Reversing just the second half of the list avoids needing random or backward access, enabling an O(1) space solution
- **Interview Difficulty:** Medium
- **One-line memory trick:** Find the middle, reverse the second half, walk both halves forward comparing values

---

# Practice in the code editor

## Problem

Given the head of a singly linked list, return true if it is a palindrome or false otherwise.

A palindrome is a sequence that reads the same forward and backward. The list is a palindrome when, for every k, the value of the k-th node from the head equals the value of the k-th node from the tail. A list with a single node is always a palindrome.

Follow up: Could you do it in O(n) time and O(1) space?

Input format: The first line contains an integer n, the number of nodes. The second line contains n space-separated integers, the node values from head to tail.

Output format: Print true if the list is a palindrome, otherwise print false.

## Examples

**Example 1**

```
Input:  head = [1,2,2,1]
Output: true
```

Read forward the values are 1, 2, 2, 1 and read backward they are 1, 2, 2, 1, which is the same sequence.
**Example 2**

```
Input:  head = [1,2]
Output: false
```

Read backward the list is 2, 1, which differs from 1, 2.

## Constraints

- `The number of nodes in the list is in the range [1, 10^5]`
- `0 <= Node.val <= 9`

## Hints

<details><summary>Hint 1</summary>

Find the middle of the list using slow/fast pointers, as in Middle of the Linked List.

</details>

<details><summary>Hint 2</summary>

Reverse the second half of the list in place, using the same technique as Reverse Linked List.

</details>

<details><summary>Hint 3</summary>

Walk the original first half and the newly-reversed second half together, comparing values; if every pair matches, the list is a palindrome.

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
    // Build the linked list from values. Print "true" if it is a
    // palindrome, otherwise print "false".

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
        // Build the linked list from values. Print "true" if it is a
        // palindrome, otherwise print "false".
    }
}

```

**python**

```python
def main():
    n = int(input())
    values = list(map(int, input().split()))

    # Write your solution here.
    # Build the linked list from values. Print "true" if it is a
    # palindrome, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const values = data[1].split(' ').map(Number);

// Write your solution here.
// Build the linked list from values. Print "true" if it is a
// palindrome, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
4
1 2 2 1
```

Expected output:

```
true
```
**Test 2**

Input:

```
2
1 2
```

Expected output:

```
false
```

