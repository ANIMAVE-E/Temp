# Add Two Numbers

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: reconstructing full numeric values (risking overflow) versus digit-by-digit column addition with a running carry.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/add-two-numbers  
Code editor: https://algorithmxlr8.io/solve-dsa/add-two-numbers

## 1. Problem Statement

You are given two non-empty linked lists, **l1** and **l2**, representing two non-negative integers. Each node contains a single digit, and the digits are stored in REVERSE ORDER (least significant digit first). Add the two numbers and return the sum as a linked list, in the same reverse-order format.

![](../images/add-two-numbers/1785019045242-203248467.png)

*Add digit by digit, exactly like manual column addition, carrying over any overflow past 9*

| Aspect | Detail |
|---|---|
| Input | Two linked lists l1 and l2, each digit a single node, stored least-significant-digit first |
| Output | The sum of the two numbers, as a linked list in the same reverse-digit format |
| Goal | Add the numbers directly via the linked lists, without ever converting them to native (possibly overflowing) integers |
| Constraints | The number of nodes in each list is in the range [1, 100]; 0 <= Node.val <= 9; no list has a leading zero, except the number 0 itself |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Digits are stored LEAST SIGNIFICANT FIRST | This is exactly the natural order for manual column addition (rightmost/smallest digit first, carrying leftward) |
| Two numbers of potentially DIFFERENT lengths need to be added together | Treat a run-out list as simply contributing 0 for any remaining digit positions, rather than special-casing based on length |
| A sum in any single column could exceed 9 | Track a running carry value, exactly like manual addition, propagated into the next column |

---

## 3. Understand the Problem

Given two numbers represented as linked lists of digits (least significant first), add them together and return the result in the same format.

> **Analogy: Adding Two Numbers by Hand, Column by Column**
> 
> Like adding two numbers by hand on paper, starting from the rightmost (ones) column and working leftward, writing down each column's result digit and carrying over any extra amount into the next column to the left. Since the digits here are conveniently already stored in that exact right-to-left order, no reversing or extra bookkeeping about digit positions is needed at all.

![](../images/add-two-numbers/1785019047310-897580216.png)

*Each column's sum splits into a kept digit and a carry passed to the next column*

---

## 4. Understand with Examples

### Example: l1 = [2,4,3] (representing 342), l2 = [5,6,4] (representing 465)

| Step | Result | Why |
|---|---|---|
| Column 1: 2+5=7, no carry. Column 2: 4+6=10, write 0, carry 1. Column 3: 3+4+1(carry)=8, no carry | Result digits: 7, 0, 8 | 342 + 465 = 807, matching digit by digit |
| Answer | [7,0,8] | Representing 807 in the same reverse-digit format |

### Example: l1 = [9,9,9,9,9,9,9], l2 = [9,9,9,9]

| Step | Result | Why |
|---|---|---|
| 9999999 + 9999 = 10009998, requiring the result to have MORE digits than either input | Result digits: 8,9,9,9,0,0,0,1 | A final leftover carry after both lists are exhausted creates one additional digit |
| Answer | [8,9,9,9,0,0,0,1] | Representing 10009998 in reverse-digit format |

---

## 5. How Should We Think?

Before converting both linked lists into actual integers (which risks overflow for very large numbers) and converting the sum back, notice that the digits can be added directly, column by column, exactly like manual addition.

> 💡 **Building the Intuition**
> 
> Observation 1: Since digits are stored least-significant-first, walking both lists simultaneously from their heads processes columns in exactly the right order for manual addition (rightmost first).  
>   
> Observation 2: At each column, the digit contributed by each list (or 0, if that list has already run out) plus any carry from the previous column gives the column's total.  
>   
> Observation 3: That total splits into a kept digit (total % 10) and a carry passed to the next column (total // 10), exactly matching how manual column addition works.  
>   
> Observation 4: The process continues as long as EITHER list still has digits remaining, OR there's a leftover carry to account for, correctly handling lists of different lengths and a possible extra final digit.  
>   
> Recognizing that walking both lists in lockstep, treating a shorter list as contributing 0 once exhausted, directly mirrors manual column addition and avoids any risk of numeric overflow from converting to native integers.

This is a direct simulation of manual column addition, digit by digit, using a running carry variable, entirely avoiding any conversion to native integer types.

---

## 6. Brute Force Solution

Convert both linked lists into actual numeric values, add them using native arithmetic, then convert the sum back into a linked list of digits.

### Step by step algorithm

- Walk each list, reconstructing its represented number using increasing place values (since digits are stored least-significant-first).
- Add the two reconstructed numbers using native arithmetic, then peel off digits from the sum (least-significant-first) to build the result list.

**python**

```python
def add_two_numbers(l1, l2):
    def to_number(node):
        digits = []
        while node:
            digits.append(str(node.val))                                   # collect digits, least significant first
            node = node.next
        return int("".join(reversed(digits)))                              # reverse to read most-significant-first, then parse

    total = to_number(l1) + to_number(l2)
    digits = [int(d) for d in str(total)][::-1]                            # convert back to a list of digits, least significant first
    dummy = ListNode(0)
    cur = dummy
    for d in digits:
        cur.next = ListNode(d)
        cur = cur.next
    return dummy.next


if __name__ == "__main__":
    l1 = ListNode(2, ListNode(4, ListNode(3)))
    l2 = ListNode(5, ListNode(6, ListNode(4)))
    result = add_two_numbers(l1, l2)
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
    long toNumber(ListNode node) {
        long result = 0, place = 1;
        while (node != null) {
            result += node.val * place;                                            // each node contributes to an increasingly significant place value
            place *= 10;
            node = node.next;
        }
        return result;
    }

    ListNode addTwoNumbers(ListNode l1, ListNode l2) {
        long total = toNumber(l1) + toNumber(l2);
        ListNode dummy = new ListNode(0);
        ListNode cur = dummy;
        if (total == 0) {
            cur.next = new ListNode(0);
            return dummy.next;
        }
        while (total > 0) {
            cur.next = new ListNode((int) (total % 10));                              // peel off digits least-significant-first directly
            cur = cur.next;
            total /= 10;
        }
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode l1 = new ListNode(2, new ListNode(4, new ListNode(3)));
        ListNode l2 = new ListNode(5, new ListNode(6, new ListNode(4)));
        ListNode result = solution.addTwoNumbers(l1, l2);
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

long long toNumber(ListNode* node) {
    long long result = 0, place = 1;
    while (node) {
        result += node->val * place;                                              // each node contributes to an increasingly significant place value
        place *= 10;
        node = node->next;
    }
    return result;
}

ListNode* addTwoNumbers(ListNode* l1, ListNode* l2) {
    long long total = toNumber(l1) + toNumber(l2);
    ListNode* dummy = new ListNode(0);
    ListNode* cur = dummy;
    if (total == 0) {
        cur->next = new ListNode(0);
        return dummy->next;
    }
    while (total > 0) {
        cur->next = new ListNode((int)(total % 10));                                // peel off digits least-significant-first directly
        cur = cur->next;
        total /= 10;
    }
    return dummy->next;
}

int main() {
    ListNode* l1 = new ListNode(2, new ListNode(4, new ListNode(3)));
    ListNode* l2 = new ListNode(5, new ListNode(6, new ListNode(4)));
    ListNode* result = addTwoNumbers(l1, l2);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Reconstructing each number uses an increasing place-value multiplier, correctly matching the least-significant-first storage order.
- Native addition handles the actual summing, though this risks overflow for very large inputs (up to 100 digits each, far exceeding standard integer types' safe range).
- The sum is peeled apart digit by digit using modulo and integer division, naturally producing digits in the correct least-significant-first order for the result list.

---

## 7. Analyze the Brute Force

The numbers are correctly reconstructed and added, so the result is accurate for inputs within the numeric type's safe range.

> **Time and Space Complexity**
> 
> **Time:** O(m + n), where m and n are the lengths of the two lists.  
> **Space:** O(max(m, n)) for the resulting list.

**Limitation:** reconstructing full numeric values risks OVERFLOW for large inputs (up to 100 digits each, far beyond what standard integer or even long types can safely represent), a correctness risk that digit-by-digit addition avoids entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force risks overflow by reconstructing full numeric values. Instead, simulate manual column addition directly: walk both lists simultaneously, treating a run-out list as contributing 0. At each step, sum both current digits plus any carry, split the total into a kept digit (total % 10) and a new carry (total // 10), and append the kept digit to the result. Continue as long as either list has remaining digits or a carry still needs propagating.

Use a dummy head and a cur pointer for the result. Maintain a carry variable, starting at 0. While l1, l2, or carry remain non-empty/non-zero: compute each list's current digit (or 0, if exhausted), sum them with the carry, update carry to the new overflow, and append the kept digit to the result. Advance whichever lists still have remaining nodes. Return dummy.next.

---

## 9. Optimized Solution

Simulate manual column addition directly on the linked lists, digit by digit, with a running carry.

### Dry run for l1 = [2,4,3], l2 = [5,6,4]

| l1 digit | l2 digit | carry in | total | digit kept (total % 10) | carry out (total / 10) |
|---|---|---|---|---|---|
| 2 | 5 | 0 | 7 | 7 | 0 |
| 4 | 6 | 0 | 10 | 0 | 1 |
| 3 | 4 | 1 | 8 | 8 | 0 |

> **Final answer**
> 
> The result digits, in order, are [7,0,8], matching the expected sum (807).

**python**

```python
def add_two_numbers(l1, l2):
    dummy = ListNode(0)
    cur = dummy
    carry = 0
    while l1 or l2 or carry:
        digit1 = l1.val if l1 else 0                                       # treat a run-out list as contributing 0 from here on
        digit2 = l2.val if l2 else 0
        total = digit1 + digit2 + carry
        carry = total // 10                                                # anything beyond a single digit becomes the next column's carry
        cur.next = ListNode(total % 10)
        cur = cur.next
        if l1:
            l1 = l1.next
        if l2:
            l2 = l2.next
    return dummy.next


if __name__ == "__main__":
    l1 = ListNode(2, ListNode(4, ListNode(3)))
    l2 = ListNode(5, ListNode(6, ListNode(4)))
    result = add_two_numbers(l1, l2)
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
    ListNode addTwoNumbers(ListNode l1, ListNode l2) {
        ListNode dummy = new ListNode(0);
        ListNode cur = dummy;
        int carry = 0;
        while (l1 != null || l2 != null || carry != 0) {
            int digit1 = (l1 != null) ? l1.val : 0;                                // treat a run-out list as contributing 0 from here on
            int digit2 = (l2 != null) ? l2.val : 0;
            int total = digit1 + digit2 + carry;
            carry = total / 10;                                                      // anything beyond a single digit becomes the next column's carry
            cur.next = new ListNode(total % 10);
            cur = cur.next;
            if (l1 != null) l1 = l1.next;
            if (l2 != null) l2 = l2.next;
        }
        return dummy.next;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode l1 = new ListNode(2, new ListNode(4, new ListNode(3)));
        ListNode l2 = new ListNode(5, new ListNode(6, new ListNode(4)));
        ListNode result = solution.addTwoNumbers(l1, l2);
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

ListNode* addTwoNumbers(ListNode* l1, ListNode* l2) {
    ListNode* dummy = new ListNode(0);
    ListNode* cur = dummy;
    int carry = 0;
    while (l1 || l2 || carry) {
        int digit1 = l1 ? l1->val : 0;                                            // treat a run-out list as contributing 0 from here on
        int digit2 = l2 ? l2->val : 0;
        int total = digit1 + digit2 + carry;
        carry = total / 10;                                                        // anything beyond a single digit becomes the next column's carry
        cur->next = new ListNode(total % 10);
        cur = cur->next;
        if (l1) l1 = l1->next;
        if (l2) l2 = l2->next;
    }
    return dummy->next;
}

int main() {
    ListNode* l1 = new ListNode(2, new ListNode(4, new ListNode(3)));
    ListNode* l2 = new ListNode(5, new ListNode(6, new ListNode(4)));
    ListNode* result = addTwoNumbers(l1, l2);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(max(m, n)), a single combined pass through both lists.  
> **Space:** O(max(m, n)) for the resulting list (O(1) extra beyond the output itself).

### Why This Works

This directly mirrors manual column addition: at every position, the two input digits (or 0, for an exhausted list) plus the incoming carry form that column's total; splitting this total into a units digit and a tens-place carry is exactly how addition naturally handles overflow past 9, at every scale, without ever needing to represent the full numbers as single native values.

| Case | What happens |
|---|---|
| Both l1 and l2 have remaining digits | Both contribute their current digit to the column total |
| One list has run out, but the other (or a carry) remains | The exhausted list contributes 0 for that column, but the loop continues |
| Both lists are exhausted but a carry remains | One final extra digit (the carry itself) is appended to the result |

### Code walkthrough

- The loop condition (l1 || l2 || carry) correctly continues as long as ANY of the three sources of remaining work still exist.
- digit1 and digit2 default to 0 via the ternary/conditional check, cleanly handling lists of different lengths without special-casing.
- carry is recomputed fresh every iteration (total / 10), correctly representing exactly what needs to propagate into the next column.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (reconstruct full numbers, add, re-split) | O(m + n) | O(max(m, n)) | Risks overflow for very large inputs (up to 100 digits each) |
| Optimized (digit-by-digit column addition) | O(max(m, n)) | O(max(m, n)) | Mirrors manual addition directly; never represents the full numbers as single native values |

---

## 11. Key Takeaways

Simulating manual column addition directly, digit by digit with a running carry, is both correct and overflow-safe for arbitrarily large numbers, unlike converting to native integer types first.

### Common mistakes

- Converting to actual integers first, which can silently overflow (or require special big-integer handling) for inputs with many digits.
- Forgetting the final leftover carry, which can produce a result missing its final (most significant) digit when the sum has one more digit than either input.
- Not handling lists of different lengths correctly, forgetting to treat an exhausted list as simply contributing 0 rather than stopping the loop early.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Both lists represent 0 (a single [0] node each) | The result is a single [0] node, correctly representing 0 + 0 |
| The two lists have very different lengths | The shorter list simply contributes 0 for its missing higher-order digits, correctly handled by the loop's design |
| The sum requires an extra digit beyond either input's length | A final carry-only iteration appends that extra leading digit correctly |

### Interview tips

- Explicitly connect the algorithm to manual column addition (carrying digits, right to left), since framing it this way makes the carry-handling logic feel natural and easy to verify, rather than an arbitrary set of arithmetic rules.

> **If The Interviewer Says This, Think This**
> 
> "Add two numbers represented as linked lists (digit by digit, least-significant-first)" points toward simulating manual column addition directly with a running carry, avoiding any native-integer conversion.

### Interview Follow-up Questions

- How would this change if the digits were stored MOST-significant-first instead? The lists would need to be reversed first (or processed via recursion using the call stack to reach the end first), since manual addition still needs to start from the least significant end.
- How would you add more than 2 numbers at once? The same technique generalizes directly: sum every list's current digit plus the carry at each step, though tracking multiple list pointers simultaneously.
- What if negative numbers needed to be supported? This would require tracking a sign separately and implementing subtraction logic (borrowing instead of carrying) when the signs differ, a substantially more involved extension.

### Pattern Connections

- The classic digit-by-digit column addition simulation, a technique broadly reusable for any problem requiring arbitrary-precision arithmetic without relying on native integer types.

> **Complexity Summary**
> 
> Brute force: O(m + n) time, O(max(m, n)) space (with overflow risk for large inputs).  
> Optimized (digit-by-digit column addition): O(max(m, n)) time, O(max(m, n)) space.

---

## 12. Final Summary

- **Pattern:** Digit-by-digit column addition simulation, with a running carry, directly on the linked lists
- **Core Idea:** At each column, sum both digits plus the carry, keep the units digit, and pass the tens-place overflow forward as the new carry
- **Time:** O(max(m, n))
- **Space:** O(max(m, n))
- **Most Important Observation:** Since digits are stored least-significant-first, walking both lists in lockstep processes columns in exactly the right order for manual addition
- **Interview Difficulty:** Medium
- **One-line memory trick:** total = digit1 + digit2 + carry; keep total % 10, carry forward total / 10

---

# Practice in the code editor

## Problem

You are given two non-empty linked lists representing two non-negative integers. The digits are stored in reverse order, and each of their nodes contains a single digit. Add the two numbers and return the sum as a linked list.

You may assume the two numbers do not contain any leading zero, except the number 0 itself.

Reverse order means the first node holds the ones digit, the second node holds the tens digit, and so on. For example, the list 2 -> 4 -> 3 represents the number 342. The two lists can have different lengths. Each list can hold up to 100 digits, so the numbers can be far larger than any built-in integer type: add the digits position by position and keep a carry. When a carry is left after the last digit of the longer list, the sum gets one extra digit.

Input format: the first line contains n1, the number of digits of the first list l1. The second line contains the n1 digits of l1 separated by spaces, least significant digit first. The third line contains n2, and the fourth line contains the n2 digits of l2 in the same way.

Output format: print the digits of the sum on one line, separated by spaces, least significant digit first (the same order as the input lists).

## Examples

**Example 1**

```
Input:  l1 = [2,4,3], l2 = [5,6,4]
Output: [7,0,8]
```

l1 represents 342 and l2 represents 465. 342 + 465 = 807, which is stored in reverse order as [7,0,8].
**Example 2**

```
Input:  l1 = [0], l2 = [0]
Output: [0]
```

0 + 0 = 0.
**Example 3**

```
Input:  l1 = [9,9,9,9,9,9,9], l2 = [9,9,9,9]
Output: [8,9,9,9,0,0,0,1]
```

9999999 + 9999 = 10009998. Stored in reverse order this is [8,9,9,9,0,0,0,1], one digit longer than either input because of the final carry.

## Constraints

- `The number of nodes in each linked list is in the range [1, 100]`
- `0 <= Node.val <= 9`
- `It is guaranteed that the list represents a number that does not have leading zeros`

## Hints

<details><summary>Hint 1</summary>

Simulate manual column addition: walk both lists simultaneously, treating an exhausted list as contributing 0.

</details>

<details><summary>Hint 2</summary>

At each step, sum both current digits plus a running carry; keep (sum % 10) and carry forward (sum / 10).

</details>

<details><summary>Hint 3</summary>

Continue as long as either list has remaining digits, or a carry still needs to be appended as one final extra digit.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n1;
    cin >> n1;
    vector<int> l1(n1);
    for (int i = 0; i < n1; i++) cin >> l1[i];
    int n2;
    cin >> n2;
    vector<int> l2(n2);
    for (int i = 0; i < n2; i++) cin >> l2[i];

    // Write your solution here.
    // Build the two linked lists from l1 and l2 (digits, least
    // significant first). Add them and print the resulting list's
    // digits, space-separated, in the same least-significant-first order.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n1 = sc.nextInt();
        int[] l1 = new int[n1];
        for (int i = 0; i < n1; i++) l1[i] = sc.nextInt();
        int n2 = sc.nextInt();
        int[] l2 = new int[n2];
        for (int i = 0; i < n2; i++) l2[i] = sc.nextInt();

        // Write your solution here.
        // Build the two linked lists from l1 and l2 (digits, least
        // significant first). Add them and print the resulting list's
        // digits, space-separated, in the same least-significant-first order.
    }
}

```

**python**

```python
def main():
    n1 = int(input())
    l1 = list(map(int, input().split()))
    n2 = int(input())
    l2 = list(map(int, input().split()))

    # Write your solution here.
    # Build the two linked lists from l1 and l2 (digits, least
    # significant first). Add them and print the resulting list's
    # digits, space-separated, in the same least-significant-first order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n1 = parseInt(data[0]);
const l1 = data[1].split(' ').map(Number);
const n2 = parseInt(data[2]);
const l2 = data[3].split(' ').map(Number);

// Write your solution here.
// Build the two linked lists from l1 and l2 (digits, least
// significant first). Add them and print the resulting list's
// digits, space-separated, in the same least-significant-first order.

```

## Sample test cases

**Test 1**

Input:

```
3
2 4 3
3
5 6 4
```

Expected output:

```
7 0 8
```
**Test 2**

Input:

```
1
0
1
0
```

Expected output:

```
0
```
**Test 3**

Input:

```
7
9 9 9 9 9 9 9
4
9 9 9 9
```

Expected output:

```
8 9 9 9 0 0 0 1
```

