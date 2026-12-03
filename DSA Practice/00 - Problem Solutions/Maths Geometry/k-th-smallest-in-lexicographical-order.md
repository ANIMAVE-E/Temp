# K-th Smallest in Lexicographical Order

Difficulty: **Advanced** · Level 2 · 13 min read · Tags: math, trie · Category: Maths Geometry

> Brute force to optimized: generating and sorting every number as a string versus navigating a 10-ary lexicographical tree using directly computed subtree sizes.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/k-th-smallest-in-lexicographical-order  
Code editor: https://algorithmxlr8.io/solve-dsa/k-th-smallest-in-lexicographical-order

## 1. Problem Statement

**Problem Summary:** Given two integers n and k, return the kth smallest integer in the range [1, n] when all the integers are arranged in lexicographical (dictionary/string) order rather than numeric order.

![](../images/k-th-smallest-in-lexicographical-order/1785407109014-447194933.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, k |
| Output | The kth number in [1, n], ordered lexicographically |
| Goal | Find this without generating and sorting all n numbers |
| Constraints | 1 <= k <= n <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Lexicographical order naturally forms a tree: 1 is followed by 10, 11, ..., 19, then 100, ... | Think of the numbers as nodes in a 10-ary tree (children formed by appending a digit) |
| n and k can be up to a billion | Count how many numbers lie within a subtree directly, to skip entire subtrees without visiting each number |

---

## 3. Understand the Problem

Sort the numbers 1 through n as if they were strings (so 10 comes right after 1, before 2), and return the number sitting at the kth position in that order.

> **Analogy: Navigating a Dictionary-Ordered Filing Tree**
> 
> Picture every number as a folder, where folder 1 contains subfolders 10, 11, ..., 19, and folder 10 contains 100, 101, and so on, exactly like a phone directory or dictionary. Walking through this tree in a specific depth-first order visits numbers in exact lexicographical order.

![](../images/k-th-smallest-in-lexicographical-order/1785407110901-928431965.png)

*Lexicographical order forms a 10-ary tree; counting a subtree's size lets you skip past it*

---

## 4. Understand with Examples

### Example: n = 13, k = 2

In lexicographical order, the numbers 1 through 13 read: 1, 10, 11, 12, 13, 2, 3, 4, 5, 6, 7, 8, 9. The 2nd number in that order is 10.

### Example: n = 1, k = 1

With only the number 1 available, the 1st (and only) number is 1.

---

## 5. How Should We Think?

Before generating and sorting all n numbers as strings, notice that lexicographical order corresponds exactly to a depth-first walk of a 10-ary tree, where a number's "subtree" is counted directly with arithmetic.

> 💡 **Building the Intuition**
> 
> Observation 1: In lexicographical order, a number is immediately followed by its "children," formed by appending each digit 0 through 9 (as long as the result stays at most n).  
>   
> Observation 2: The number of nodes in the subtree rooted at a given prefix can be counted directly, level by level, by counting how many numbers with that prefix exist at each digit length, without listing them.  
>   
> Observation 3: Starting at 1 and tracking how many steps (numbers visited) remain to reach the kth one, if a prefix's entire subtree size is smaller than the remaining steps, the whole subtree can be skipped at once by moving to the next sibling prefix; otherwise, descend into the first child.  
>   
> Observation 4: Repeating this skip-or-descend decision converges on the exact kth number, having only ever counted subtree sizes, never listed individual numbers.

This leads to walking the 10-ary lexicographical tree starting from 1, counting each candidate subtree's size directly, and either skipping past it (moving to the next sibling) or descending into it, until exactly k minus 1 steps have been taken.

---

## 6. Brute Force Solution

Generate every number from 1 to n, convert each to a string, sort them lexicographically, and pick the kth one.

### Step by step algorithm

- Generate the list of numbers from 1 to n.
- Convert each to a string and sort the list of strings.
- Return the number at position k minus 1 in that sorted order.

![](../images/k-th-smallest-in-lexicographical-order/1785407112627-654431846.png)

*Brute force flow: generate, stringify, and sort every number, then index in*

**python**

```python
def find_kth_number(n, k):
    nums = [str(i) for i in range(1, n + 1)]     # generate every number as a string
    nums.sort()                                    # sort lexicographically
    return int(nums[k - 1])
```

**java**

```java
import java.util.*;

public class Main {
    static int findKthNumber(int n, int k) {
        List<String> nums = new ArrayList<>();
        for (int i = 1; i <= n; i++) nums.add(String.valueOf(i));   // generate every number as a string
        Collections.sort(nums);                                          // sort lexicographically
        return Integer.parseInt(nums.get(k - 1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findKthNumber(int n, int k) {
    vector<string> nums;
    for (int i = 1; i <= n; i++) nums.push_back(to_string(i));    // generate every number as a string
    sort(nums.begin(), nums.end());                                    // sort lexicographically
    return stoi(nums[k - 1]);
}
```

### Why the code is written this way

- Every number from 1 to n is materialized as a string before sorting.
- With n up to a billion, both generating and sorting this many strings is completely impractical.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n), generating and sorting n strings.  
> **Space:** O(n), storing every number as a string.

**Limitation:** with n and k both up to a billion, materializing and sorting every number is far too slow and memory-heavy; a way to count and skip entire groups of numbers without listing them is required.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why generating every number is unnecessary: lexicographical order has a predictable tree structure, and the SIZE of any prefix's subtree (how many numbers from 1 to n start with that prefix) can be computed directly with arithmetic.  
>   
> How to count a subtree's size: starting from the prefix itself, at each digit length, count how many numbers with that prefix (and one more digit, two more digits, and so on) fall within [1, n], summing across all lengths until the range no longer overlaps [1, n].  
>   
> How to use that count to navigate: starting at 1 with k minus 1 steps remaining, if the current prefix's subtree size is at most the remaining steps, skip the whole subtree (move to the next sibling, and subtract the subtree size from the remaining steps); otherwise, descend into the first child (append a 0) and use up exactly one step.  
>   
> The core idea: walk the lexicographical tree from 1, using subtree-size counts to skip or descend, converging on the kth number without ever listing individual numbers.

Start at curr equal to 1, with k decremented by 1 (since curr itself counts as the first step). While steps remain, count the subtree size rooted at curr (how many numbers from curr's prefix range fall within [1, n]). If that size is at most the remaining k, move to the next sibling (curr plus 1) and subtract the subtree size from k. Otherwise, descend into the first child (curr times 10) and subtract 1 from k. Return curr once k reaches 0.

---

## 9. Optimized Solution

### Dry run for n = 13, k = 2

| curr | Subtree size (curr to curr+1, bounded by n) | Remaining k | Action |
|---|---|---|---|
| 1 | 1, 10-19 (bounded by 13): 1,10,11,12,13 = 5 | k=1 (after -1 for curr=1 itself) | size 5 > k=1, descend: curr = 10 |
| 10 | just 10 itself (100-109 exceeds 13): 1 | k=1 | size 1 <= k=1, skip: curr = 11, k=0 |
| Result | - | - | curr = 10 |

![](../images/k-th-smallest-in-lexicographical-order/1785407114190-636890997.png)

*Optimized flow: count subtree sizes directly, skip or descend, converge on the kth number*

**python**

```python
def find_kth_number(n, k):
    def count_steps(first, last):
        steps = 0
        while first <= n:
            steps += min(n + 1, last) - first        # numbers in this level of the subtree
            first *= 10
            last *= 10
        return steps

    curr = 1
    k -= 1                                              # curr = 1 is itself the first step
    while k > 0:
        steps = count_steps(curr, curr + 1)
        if steps <= k:
            curr += 1                                     # skip the whole subtree, move to next sibling
            k -= steps
        else:
            curr *= 10                                     # descend into the first child
            k -= 1
    return curr
```

**java**

```java
public class Main {
    static long countSteps(long n, long first, long last) {
        long steps = 0;
        while (first <= n) {
            steps += Math.min(n + 1, last) - first;         // numbers in this level of the subtree
            first *= 10;
            last *= 10;
        }
        return steps;
    }

    static int findKthNumber(int n, int k) {
        long curr = 1;
        k -= 1;                                                 // curr = 1 is itself the first step
        while (k > 0) {
            long steps = countSteps(n, curr, curr + 1);
            if (steps <= k) {
                curr += 1;                                         // skip the whole subtree
                k -= steps;
            } else {
                curr *= 10;                                         // descend into the first child
                k -= 1;
            }
        }
        return (int) curr;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long countSteps(long long n, long long first, long long last) {
    long long steps = 0;
    while (first <= n) {
        steps += min(n + 1, last) - first;               // numbers in this level of the subtree
        first *= 10;
        last *= 10;
    }
    return steps;
}

int findKthNumber(int n, int k) {
    long long curr = 1;
    k -= 1;                                                    // curr = 1 is itself the first step
    while (k > 0) {
        long long steps = countSteps(n, curr, curr + 1);
        if (steps <= k) {
            curr += 1;                                            // skip the whole subtree
            k -= steps;
        } else {
            curr *= 10;                                            // descend into the first child
            k -= 1;
        }
    }
    return (int)curr;
}
```

### Why This Works

Counting how many numbers with a given prefix fall within [1, n], level by level, correctly computes the size of that prefix's entire subtree in lexicographical order. Comparing that size to the remaining step count determines whether the whole subtree can be skipped in one jump (moving to the next sibling and reducing k by the whole subtree size) or must be entered (moving to the first child and reducing k by exactly 1), converging on the kth number after using up exactly k minus 1 total steps.

> **Time and Space Complexity**
> 
> **Time:** O((log n) squared), since each subtree-size count takes O(log n), and the number of skip/descend steps is also O(log n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (generate and sort every number) | O(n log n) | O(n) | Correct, but completely impractical for n up to a billion. |
| Optimized (subtree counting, skip or descend) | O((log n) squared) | O(1) | The expected answer, a dramatic complexity improvement. |

---

## 11. Key Takeaways

This problem treats lexicographical order as a 10-ary tree traversal, where counting a subtree's size directly, rather than listing its contents, allows entire branches to be skipped in a single step, converging on the kth number in a handful of arithmetic operations.

### Common Mistakes

- Forgetting to bound the subtree size counting by n plus 1, which would overcount numbers beyond the allowed range.
- Mixing up when to subtract the whole subtree size (skipping) versus subtracting just 1 (descending).
- Off-by-one errors in the initial k minus 1 adjustment, since curr equal to 1 is itself the first visited number.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k = 1 | The answer is always 1, the lexicographically smallest number. |
| k = n | The answer is the lexicographically largest number, often ending in the highest possible trailing digits. |

### Interview Tips

Framing the problem explicitly as a 10-ary tree traversal, where subtree sizes are computed directly instead of listed, is the key insight that turns an O(n log n) brute force into a near-instant arithmetic walk.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"n and k can be up to a billion, how do you avoid generating every number"**, think: count subtree sizes directly in the lexicographical tree, and skip or descend accordingly.

### Interview Follow-up Questions

- How would you find the RANK of a given number, instead of finding the number at a given rank?
- How does this subtree-counting technique generalize to other lexicographically-ordered structures, like strings over a different alphabet?

### Pattern Connections

- Any "navigate a tree using subtree-size counts, skip or descend" problem, a broader technique beyond just numeric ordering.

> **Complexity Summary**
> 
> The brute force runs in O(n log n) time and O(n) space. The optimized subtree-counting approach runs in O((log n) squared) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** treating lexicographical order as a 10-ary tree, navigated using directly computed subtree sizes.
- **Core Idea:** count how many numbers fall within a prefix's subtree directly; skip the whole subtree if it is smaller than the remaining steps, otherwise descend into it, converging on the kth number.
- **Time:** O(n log n) for the brute force, O((log n) squared) for the optimized approach.
- **Space:** O(n) for the brute force, O(1) for the optimized approach.
- **Most Important Observation:** a prefix's subtree size in lexicographical order is directly computable, letting entire subtrees be skipped without ever listing their contents.
- **Interview Difficulty:** a well-known hard problem; correctly counting subtree sizes and navigating skip-versus-descend decisions are the trickiest details.
- **One line memory trick:** lexicographical order is a 10-ary tree; count subtree sizes to skip or descend.

---

# Practice in the code editor

## Problem

Given two integers n and k, return the kth lexicographically smallest integer in the range [1, n].

Lexicographical order compares numbers as strings of decimal digits, character by character from the left, the same way words are ordered in a dictionary. If one number is a prefix of another, the shorter one comes first. For example, when n = 13 the order is [1, 10, 11, 12, 13, 2, 3, 4, 5, 6, 7, 8, 9].

k is always between 1 and n, so the answer always exists. Note that n can be as large as 10^9, so listing and sorting all the numbers is far too slow.

Input format: A single line with two integers n and k separated by a space.

Output format: Print a single integer, the kth number in lexicographical order among 1 to n.

## Examples

**Example 1**

```
Input:  n = 13, k = 2
Output: 10
```

The lexicographical order is [1, 10, 11, 12, 13, 2, 3, 4, 5, 6, 7, 8, 9], so the second smallest number is 10.
**Example 2**

```
Input:  n = 1, k = 1
Output: 1
```

The range contains only the number 1.
**Example 3**

```
Input:  n = 20, k = 5
Output: 13
```

The order starts 1, 10, 11, 12, 13, 14, ..., so the fifth number is 13.

## Constraints

- `1 <= k <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Think of lexicographical order as a 10-ary tree, where a number's children are formed by appending a digit.

</details>

<details><summary>Hint 2</summary>

Count how many numbers fall within a prefix's subtree directly, using arithmetic, not enumeration.

</details>

<details><summary>Hint 3</summary>

Skip the whole subtree if it is smaller than the remaining steps to k; otherwise descend into it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, k;
    cin >> n >> k;

    // Write your solution here.
    // Print the kth smallest number in [1, n] in lexicographical order.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong(), k = sc.nextLong();

        // Write your solution here.
        // Print the kth smallest number in [1, n] in lexicographical order.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())

    # Write your solution here.
    # Print the kth smallest number in [1, n] in lexicographical order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, k] = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);

// Write your solution here.
// Print the kth smallest number in [1, n] in lexicographical order.

```

## Sample test cases

**Test 1**

Input:

```
13 2
```

Expected output:

```
10
```
**Test 2**

Input:

```
1 1
```

Expected output:

```
1
```

