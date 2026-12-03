# Remove K Digits

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: k separate greedy scans versus a single monotonic non-decreasing stack pass applying the same greedy rule.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-k-digits  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-k-digits

## 1. Problem Statement

Given a non-negative integer num represented as a string, and an integer k, remove k digits from num so that the resulting number is the SMALLEST possible. Return the result as a string, with no leading zeros (unless the result is exactly "0").

![](../images/remove-k-digits/1785051121483-418647156.png)

*A monotonic non-decreasing stack greedily removes a "bigger digit before a smaller one," since that is always the digit safest to remove for minimizing the result*

| Aspect | Detail |
|---|---|
| Input | A string num of digits, and an integer k (the number of digits to remove) |
| Output | The smallest possible number (as a string) after removing exactly k digits, no leading zeros |
| Goal | Achieve the greedy digit removal in a single linear pass, not k separate passes |
| Constraints | 1 <= k <= num.length <= 10^5; num consists only of digits; num does not have leading zeros, unless it is "0" itself |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| To minimize a number, digits EARLIER (more significant) should be as SMALL as possible | A greedy rule: whenever a digit is bigger than the one right after it, removing the bigger (earlier) digit always helps or does not hurt |
| "Remove k digits" combined with a greedy removal rule applied repeatedly | A monotonic non-decreasing stack directly implements this greedy rule in a single linear pass, rather than k separate scans |

---

## 3. Understand the Problem

To make the resulting number as small as possible, more significant (earlier) digit positions matter more than less significant ones; whenever a digit is bigger than the digit immediately following it, removing that bigger, earlier digit always produces a result that is at least as small, making this greedy choice always safe.

> **Analogy: Editing a Multi-Digit Combination Lock to Be as Small as Possible**
> 
> Imagine a combination lock with several dials, and being allowed to remove k dials entirely (shifting the remaining ones together) to make the resulting combination number as small as possible. Since earlier (more significant) dial positions matter far more than later ones, whenever a dial shows a BIGGER number than the dial right after it, removing that bigger, earlier dial is always the best choice, since it lets a smaller digit slide into that more significant position.

![](../images/remove-k-digits/1785051123602-448022013.png)

*Whenever the stack's top (most recently kept digit) is bigger than the incoming digit, and removals remain, popping it is always the greedy-optimal choice*

---

## 4. Understand with Examples

### Example: num = "1432219", k = 3

| Step | Result | Why |
|---|---|---|
| Digit 4 is bigger than the next digit 3: remove 4 | "132219" (k: 3->2) | A bigger digit right before a smaller one is always safe to remove |
| Digit 3 is bigger than the next digit 2: remove 3 | "12219" (k: 2->1) | Same greedy rule applied again |
| Digit 2 is bigger than the next digit... but that next 2 is EQUAL, not smaller; continue scanning; eventually digit at position 2 (the second "2") is bigger than 1: remove it | "1219" (k: 1->0) | Continuing the same rule until k removals are used up |
| Answer | "1219" | The smallest possible result after removing exactly 3 digits |

### Example: num = "10", k = 2

| Step | Result | Why |
|---|---|---|
| Remove both digits (1 and 0) | "" | k equals the full length, so everything is removed |
| Strip leading zeros from an empty result | "0" | The special case: an empty result must default to "0" |

---

## 5. How Should We Think?

Before removing one digit at a time using k SEPARATE scans (each looking for the single best digit to remove), notice that the SAME greedy rule (remove a bigger digit right before a smaller one) can be applied in a single continuous pass using a monotonic stack.

> 💡 **Building the Intuition**
> 
> Observation 1: To minimize the resulting number, the MOST significant digits matter the most, so whenever an earlier digit is bigger than a LATER one, removing the earlier (bigger) digit is always at least as good as keeping it.  
>   
> Observation 2: This greedy rule can be applied REPEATEDLY as digits are processed left to right, using a stack of "kept so far" digits: each new digit gets a chance to "kick out" any bigger digits currently on top of the stack, as long as removals remain.  
>   
> Observation 3: If the ENTIRE number turns out to already be non-decreasing (no digit is ever bigger than the one after it), the greedy rule never triggers, so any leftover removals must be taken from the very END of the number instead (removing the LEAST significant remaining digits does the least damage).  
>   
> Observation 4: After the k removals are fully accounted for, any leading zeros in the result must be stripped (since numbers do not have leading zeros), with the special case that a fully-empty result defaults to "0".

This is a greedy monotonic stack technique: process digits left to right, popping a bigger "kept" digit whenever a smaller one arrives (as long as removals remain), then trimming any leftover removals from the end.

---

## 6. Brute Force Solution

Remove exactly ONE digit at a time, k times: each time, find the first position where a digit is bigger than the one right after it (removing it), or if the number is fully non-decreasing, remove the very last digit.

### Step by step algorithm

- Repeat k times: scan for the first digit that is bigger than its immediate next neighbor, and remove it; if no such digit exists, remove the very last digit instead.
- After k removals, strip any leading zeros, defaulting to "0" if the result is empty.

**python**

```python
def remove_k_digits(num, k):
    for _ in range(k):                                                     # remove ONE digit at a time, k times
        best_i = 0
        for i in range(1, len(num)):                                       # find the first digit that is bigger than its NEXT neighbor
            if num[i - 1] > num[i]:
                best_i = i - 1
                break
        else:
            best_i = len(num) - 1                                          # no such digit: num is non-decreasing, remove the LAST digit
        num = num[:best_i] + num[best_i + 1:]
    num = num.lstrip('0')
    return num if num else '0'


if __name__ == "__main__":
    print(remove_k_digits("1432219", 3))
```

**java**

```java
import java.util.*;

public class Main {
    String removeKdigits(String num, int k) {
        for (int iter = 0; iter < k; iter++) {                                      // remove ONE digit at a time, k times
            int bestI = num.length() - 1;                                             // default: non-decreasing, remove the LAST digit
            for (int i = 1; i < num.length(); i++) {                                  // find the first digit that is bigger than its NEXT neighbor
                if (num.charAt(i - 1) > num.charAt(i)) {
                    bestI = i - 1;
                    break;
                }
            }
            num = num.substring(0, bestI) + num.substring(bestI + 1);
        }
        int i = 0;
        while (i < num.length() - 1 && num.charAt(i) == '0') i++;
        return num.substring(i);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.removeKdigits("1432219", 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string removeKdigits(string num, int k) {
    for (int iter = 0; iter < k; iter++) {                                            // remove ONE digit at a time, k times
        int bestI = (int)num.size() - 1;                                                 // default: non-decreasing, remove the LAST digit
        for (int i = 1; i < (int)num.size(); i++) {                                      // find the first digit that is bigger than its NEXT neighbor
            if (num[i - 1] > num[i]) {
                bestI = i - 1;
                break;
            }
        }
        num.erase(bestI, 1);
    }
    int i = 0;
    while (i < (int)num.size() - 1 && num[i] == '0') i++;
    return num.substr(i);
}

int main() {
    cout << removeKdigits("1432219", 3) << endl;
    return 0;
}
```

### Why the code is written this way

- Each iteration directly applies the greedy rule (remove a bigger digit before a smaller one) exactly once, correctly finding the SINGLE best digit to remove at that step.
- The fallback (remove the last digit) correctly handles a fully non-decreasing number, where no "bigger before smaller" pair exists.

---

## 7. Analyze the Brute Force

Correctly applies the greedy removal rule k times, producing the smallest possible result, since each individual removal is provably optimal given the remaining digits.

> **Time and Space Complexity**
> 
> **Time:** O(k*n), since each of the k removals requires an O(n) scan (plus an O(n) string rebuild).  
> **Space:** O(n), for the string being repeatedly modified.

**Limitation:** repeating a full scan for EACH of the k removals is wasteful; a single monotonic stack pass applies the identical greedy rule to ALL digits at once, needing only one linear scan total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans the entire string for every single removal. Instead, process digits left to right using a stack of "kept" digits: for each new digit, while removals remain AND the stack's top digit is bigger than the new digit, pop it (removing that bigger digit). Push the new digit. If removals still remain after processing the whole string (a fully non-decreasing number), trim them from the END of the stack.

Walk through num with a stack. For each digit c: while k > 0 and the stack is non-empty and its top is > c, pop and decrement k. Push c. After the full walk, if k > 0, pop k more digits from the end. Join the stack, strip leading zeros, defaulting to "0" if empty.

---

## 9. Optimized Solution

Use a monotonic non-decreasing stack, greedily popping a bigger "kept" digit whenever a smaller one arrives, in a single linear pass.

### Dry run for num = "1432219", k = 3

| Digit | Action | Stack after | k remaining |
|---|---|---|---|
| 1 | Push (stack empty) | [1] | 3 |
| 4 | Top(1) not > 4: push | [1,4] | 3 |
| 3 | Top(4) > 3, k>0: pop 4 (k=2). Top(1) not > 3: push | [1,3] | 2 |
| 2 | Top(3) > 2, k>0: pop 3 (k=1). Top(1) not > 2: push | [1,2] | 1 |
| 2 | Top(2) not > 2: push | [1,2,2] | 1 |
| 1 | Top(2) > 1, k>0: pop 2 (k=0). Top(2) > 1, but k=0: stop. Push | [1,2,1] | 0 |
| 9 | k=0: no more popping. Push | [1,2,1,9] | 0 |

> **Final answer**
> 
> The stack is "1219" (k already fully used, no trailing removal needed), matching the expected result.

**python**

```python
def remove_k_digits(num, k):
    stack = []                                                              # a monotonic NON-DECREASING stack of "kept" digits
    for c in num:
        while k > 0 and stack and stack[-1] > c:                           # a bigger digit right before a smaller one: always safe to remove
            stack.pop()
            k -= 1
        stack.append(c)

    while k > 0:                                                            # if removals remain (num was fully non-decreasing), trim from the END
        stack.pop()
        k -= 1

    result = ''.join(stack).lstrip('0')                                    # strip any leading zeros
    return result if result else '0'


if __name__ == "__main__":
    print(remove_k_digits("1432219", 3))
```

**java**

```java
import java.util.*;

public class Main {
    String removeKdigits(String num, int k) {
        Deque<Character> stack = new ArrayDeque<>();                                 // a monotonic NON-DECREASING stack of "kept" digits (front = bottom)
        for (char c : num.toCharArray()) {
            while (k > 0 && !stack.isEmpty() && stack.peekLast() > c) {                  // a bigger digit right before a smaller one: always safe to remove
                stack.pollLast();
                k--;
            }
            stack.addLast(c);
        }

        while (k > 0 && !stack.isEmpty()) {                                              // if removals remain (num was fully non-decreasing), trim from the END
            stack.pollLast();
            k--;
        }

        StringBuilder sb = new StringBuilder();
        for (char c : stack) sb.append(c);
        int i = 0;
        while (i < sb.length() - 1 && sb.charAt(i) == '0') i++;                             // strip any leading zeros
        String result = sb.substring(i);
        return result.isEmpty() ? "0" : result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.removeKdigits("1432219", 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string removeKdigits(string num, int k) {
    string stack;                                                                        // using the string itself as a monotonic non-decreasing stack
    for (char c : num) {
        while (k > 0 && !stack.empty() && stack.back() > c) {                                // a bigger digit right before a smaller one: always safe to remove
            stack.pop_back();
            k--;
        }
        stack.push_back(c);
    }

    while (k > 0 && !stack.empty()) {                                                        // if removals remain (num was fully non-decreasing), trim from the END
        stack.pop_back();
        k--;
    }

    int i = 0;
    while (i < (int)stack.size() - 1 && stack[i] == '0') i++;                                   // strip any leading zeros
    string result = stack.substr(i);
    return result.empty() ? "0" : result;
}

int main() {
    cout << removeKdigits("1432219", 3) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass (each digit is pushed once and popped at most once).  
> **Space:** O(n), for the stack.

### Why This Works

The greedy rule (remove a bigger digit right before a smaller one) is provably optimal for minimizing the resulting number: swapping a bigger EARLIER digit for a smaller LATER one at the same position always produces a smaller or equal result, since more significant digit positions dominate the comparison. Applying this rule continuously via a stack (instead of repeatedly rescanning) achieves the identical optimal result in a single pass, since each pop represents exactly one greedy removal, and the loop naturally stops once k removals are used up.

| Case | What happens |
|---|---|
| A bigger "kept" digit is on top when a smaller one arrives (removals remain) | Pop it, applying one greedy removal, then check again against the new top |
| k reaches 0 before the string is fully processed | No more popping occurs; remaining digits are simply pushed as-is |
| The string is fully non-decreasing (or k removals remain after the full pass) | The leftover removals are trimmed from the very END of the stack |

### Code walkthrough

- The while loop's three conditions (k > 0, stack non-empty, top > current digit) must ALL hold for a pop to be safe and meaningful.
- The final "trim from the end if k remains" step correctly handles a fully (or partially) non-decreasing number, where the greedy rule never fully exhausts k during the main pass.
- Stripping leading zeros AFTER all removals are applied correctly handles cases like num = "10200", k = 1, which would otherwise leave a leading zero in the raw stack result.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (remove one digit at a time, k scans) | O(k*n) | O(n) | Correct, but rescans the whole string for every single removal |
| Optimized (monotonic non-decreasing stack, one pass) | O(n) | O(n) | Applies the identical greedy rule to all digits in a single linear pass |

---

## 11. Key Takeaways

Minimizing a number by removing digits is a greedy monotonic-stack problem: a bigger digit immediately before a smaller one is always safe to remove, and applying this rule via a stack in a single pass (rather than repeatedly rescanning) achieves the optimal result efficiently.

### Common mistakes

- Forgetting the "removals remain" (k > 0) check in the popping condition, which could remove more digits than allowed.
- Forgetting to trim leftover removals from the END when the number turns out to be fully (or partially) non-decreasing.
- Forgetting to strip leading zeros from the final result, or mishandling the special case where the result is completely empty (defaulting to "0").

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k equals the full length of num | Every digit gets removed, resulting in an empty string that defaults to "0" |
| num is already non-decreasing (e.g., "12345") | The greedy rule never triggers during the main pass; all k removals happen at the very end instead |
| The result would have leading zeros (e.g., num="10200", k=1) | Leading zeros are stripped after the removal, correctly giving "200" instead of "0200" |

### Interview tips

- Explicitly proving (or at least clearly stating) WHY "remove a bigger digit before a smaller one" is always safe (more significant positions dominate the comparison) demonstrates a rigorous understanding of the greedy choice, not just a memorized rule.

> **If The Interviewer Says This, Think This**
> 
> "Remove k digits/characters to make the result the SMALLEST (or LARGEST) possible" points toward a greedy monotonic stack, removing digits that violate the desired monotonic order.

### Interview Follow-up Questions

- How would this change if the goal were to make the resulting number the LARGEST possible instead? Use a monotonic DECREASING stack instead (pop a SMALLER digit before a bigger one), the mirror-image greedy rule.
- Why is the trailing removal step (after the main pass) needed, and when does it actually trigger? It handles the case where num is fully (or partially) non-decreasing, meaning the greedy rule never finds enough "bigger before smaller" pairs to use up all k removals during the main scan.
- How would you formally prove the greedy choice is optimal? An exchange argument: for any two candidate results that differ at their first differing position, whichever one has the smaller digit AT that position is unconditionally smaller overall, regardless of what follows.

### Pattern Connections

- A greedy variant of the monotonic stack pattern, related to Next Greater Element I and Daily Temperatures elsewhere in this category, but here driven by a REMOVAL-COUNT-LIMITED greedy choice rather than a simple next-match search.

> **Complexity Summary**
> 
> Brute force: O(k*n) time, O(n) space.  
> Optimized (monotonic non-decreasing stack, one pass): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Greedy monotonic non-decreasing stack
- **Core Idea:** A bigger "kept" digit right before a smaller incoming digit is always safe to remove (more significant positions dominate); apply this via a stack in one pass, then trim any leftover removals from the end
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** If the number is fully non-decreasing, the greedy rule never triggers, so leftover removals must come from the very END instead
- **Interview Difficulty:** Medium
- **One-line memory trick:** Pop a bigger top while k>0 and top>current; push current; trim k more from the end if needed; strip leading zeros

---

# Practice in the code editor

## Problem

Given a string num representing a non-negative integer, and an integer k, return the smallest possible integer after removing exactly k digits from num.

The remaining digits keep their original relative order; you only choose which k digits to delete. The result is read as a number, so leading zeros are not written: after removal, strip any zeros at the front. If no digits remain, or only zeros remain, the answer is "0".

A greedy idea works well: scanning from left to right, whenever the current digit is smaller than the last kept digit and deletions are still available, deleting that larger kept digit makes the number smaller. Any deletions left over at the end are taken from the right end.

Input format: a single line containing the string num and the integer k, separated by a space.

Output format: print the smallest possible number as a string without leading zeros (print 0 if the result is zero or empty).

## Examples

**Example 1**

```
Input:  num = "1432219", k = 3
Output: 1219
```

Remove the three digits 4, 3 and 2 (the first 2) to form the new number 1219, which is the smallest possible.
**Example 2**

```
Input:  num = "10200", k = 1
Output: 200
```

Remove the leading 1 and the number becomes 0200. Leading zeros are dropped, so the answer is 200.
**Example 3**

```
Input:  num = "10", k = 2
Output: 0
```

Both digits are removed and nothing is left, which counts as 0.

## Constraints

- `1 <= k <= num.length <= 10^5`
- `num consists of only digits`
- `num does not have any leading zeros except for the zero itself`

## Hints

<details><summary>Hint 1</summary>

A bigger digit right before a smaller one is always safe to remove, since more significant digit positions dominate the comparison.

</details>

<details><summary>Hint 2</summary>

Use a monotonic non-decreasing stack: while removals remain and the stack's top digit is bigger than the incoming one, pop it.

</details>

<details><summary>Hint 3</summary>

If removals still remain after the full pass (the number was fully non-decreasing), trim them from the very end; then strip any leading zeros.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string num;
    int k;
    cin >> num >> k;

    // Write your solution here.
    // Remove k digits from num so the result is the smallest possible
    // number (no leading zeros, "0" if fully removed). A monotonic
    // non-decreasing stack, popping a bigger digit before a smaller
    // one (while removals remain), solves this in one pass. Print the
    // result.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String num = sc.next();
        int k = sc.nextInt();

        // Write your solution here.
        // Remove k digits from num so the result is the smallest possible
        // number (no leading zeros, "0" if fully removed). A monotonic
        // non-decreasing stack, popping a bigger digit before a smaller
        // one (while removals remain), solves this in one pass. Print the
        // result.
    }
}

```

**python**

```python
def main():
    num, k = input().split()
    k = int(k)

    # Write your solution here.
    # Remove k digits from num so the result is the smallest possible
    # number (no leading zeros, "0" if fully removed). A monotonic
    # non-decreasing stack, popping a bigger digit before a smaller
    # one (while removals remain), solves this in one pass. Print the
    # result.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [num, kStr] = data[0].split(' ');
const k = parseInt(kStr);

// Write your solution here.
// Remove k digits from num so the result is the smallest possible
// number (no leading zeros, "0" if fully removed). A monotonic
// non-decreasing stack, popping a bigger digit before a smaller
// one (while removals remain), solves this in one pass. Print the
// result.

```

## Sample test cases

**Test 1**

Input:

```
1432219 3
```

Expected output:

```
1219
```
**Test 2**

Input:

```
10200 1
```

Expected output:

```
200
```
**Test 3**

Input:

```
10 2
```

Expected output:

```
0
```

