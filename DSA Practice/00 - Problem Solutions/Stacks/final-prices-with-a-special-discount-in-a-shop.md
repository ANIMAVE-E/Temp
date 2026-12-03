# Final Prices With a Special Discount in a Shop

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: a forward scan per item versus a single monotonic non-decreasing stack pass that resolves every discount at once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/final-prices-with-a-special-discount-in-a-shop  
Code editor: https://algorithmxlr8.io/solve-dsa/final-prices-with-a-special-discount-in-a-shop

## 1. Problem Statement

You are given an integer array prices where prices[i] is the price of the i-th item in a shop. There is a special discount: for each item i, if there exists a LATER item j (j > i) such that prices[j] <= prices[i], the FIRST such item's price is subtracted from prices[i] as the discount. If no such item exists, no discount is applied. Return an array of the FINAL prices after applying every item's discount.

![](../images/final-prices-with-a-special-discount-in-a-shop/1785023445197-190290534.png)

*A monotonic non-decreasing stack of "waiting" indices directly resolves each item's discount in a single pass*

| Aspect | Detail |
|---|---|
| Input | An array of item prices |
| Output | An array of the same length, with each item's discount (if any) already applied |
| Goal | Find, for every item, the FIRST later item whose price is <= it, in a single linear pass |
| Constraints | 1 <= prices.length <= 500; 1 <= prices[i] <= 10^3 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "First later element that is =) the current one" for MANY positions at once | The classic monotonic stack technique, here using a non-decreasing stack (looking for the first SMALLER-OR-EQUAL element, the mirror image of "next greater element") |
| Only the discount subtraction (not the raw next-smaller value) is needed | Once found, directly compute and store prices[i] - prices[j] rather than just recording the found value |

---

## 3. Understand the Problem

This is a "next SMALLER-OR-EQUAL element" problem in disguise: for each item, its discount is defined as the price of the first later item that is not more expensive, and the final price is simply the original price minus that discount (or unchanged, if no such later item exists).

> **Analogy: A Store's Automatic Price-Match Promotion**
> 
> Imagine a store where each price tag has an automatic promotion: "if any LATER item on the shelf is priced the same or cheaper, subtract that later price from mine." Walking down the shelf while keeping track of items still "waiting" for such a match, the moment a cheap-enough item appears, it immediately resolves the promotion for every waiting item that it qualifies for.

![](../images/final-prices-with-a-special-discount-in-a-shop/1785023446887-743720156.png)

*The stack holds items still waiting for a later same-or-cheaper price; a new low price resolves the discount for everyone qualifying on top*

---

## 4. Understand with Examples

### Example: prices = [8,4,6,2,3]

| Item (price) | First later price <= | Final price | Why |
|---|---|---|---|
| 8 (index 0) | 4 (index 1) | 8 - 4 = 4 | The very next item, 4, already qualifies |
| 4 (index 1) | 2 (index 3) | 4 - 2 = 2 | 6 (index 2) is more expensive, so it is skipped; 2 qualifies |
| 6 (index 2) | 2 (index 3) | 6 - 2 = 4 | 2 is the first later price <= 6 |
| 2 (index 3) | none | 2 (unchanged) | Nothing after it is <= 2 |
| 3 (index 4) | none (last item) | 3 (unchanged) | No later items exist at all |

### Example: prices = [1,2,3,4,5]

| Observation | Result |
|---|---|
| Every later price is STRICTLY greater than the current one | [1,2,3,4,5] (no discounts apply anywhere) |

---

## 5. How Should We Think?

Before scanning forward from scratch for EACH item (redundant, repeated work), notice this is exactly the "next greater element" pattern, mirrored: a monotonic NON-DECREASING stack finds the first later same-or-cheaper price for every item simultaneously.

> 💡 **Building the Intuition**
> 
> Observation 1: "First later item with price = the new price correctly handles a single new arrival resolving MULTIPLE waiting items at once.  
>   
> Observation 4: Anything still left on the stack after the full scan never found a qualifying later price, so those items keep their original price unchanged.

This is the "next smaller-or-equal element" variant of the classic monotonic stack technique, resolving every item's discount simultaneously in a single linear pass.

---

## 6. Brute Force Solution

For each item, scan forward through every later item until the first one with a price less than or equal to it is found, then apply that discount.

### Step by step algorithm

- For each index i, scan every index j > i in order.
- The first j found with prices[j] <= prices[i] determines the discount; apply it and stop scanning for that i.

**python**

```python
def final_prices(prices):
    result = prices[:]
    for i in range(len(prices)):
        for j in range(i + 1, len(prices)):                                # scan forward for the FIRST price <= prices[i]
            if prices[j] <= prices[i]:
                result[i] = prices[i] - prices[j]
                break
    return result


if __name__ == "__main__":
    print(final_prices([8, 4, 6, 2, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] finalPrices(int[] prices) {
        int[] result = prices.clone();
        for (int i = 0; i < prices.length; i++) {
            for (int j = i + 1; j < prices.length; j++) {                              // scan forward for the FIRST price <= prices[i]
                if (prices[j] <= prices[i]) {
                    result[i] = prices[i] - prices[j];
                    break;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] prices = {8, 4, 6, 2, 3};
        System.out.println(Arrays.toString(solution.finalPrices(prices)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> finalPrices(vector<int>& prices) {
    vector<int> result = prices;
    for (int i = 0; i < (int)prices.size(); i++) {
        for (int j = i + 1; j < (int)prices.size(); j++) {                            // scan forward for the FIRST price <= prices[i]
            if (prices[j] <= prices[i]) {
                result[i] = prices[i] - prices[j];
                break;
            }
        }
    }
    return result;
}

int main() {
    vector<int> prices = {8, 4, 6, 2, 3};
    vector<int> result = finalPrices(prices);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The inner loop directly implements the definition: the FIRST later item satisfying the price condition, stopping the scan as soon as it is found.
- This correctly handles items with no qualifying discount, since the inner loop simply completes without applying any change.

---

## 7. Analyze the Brute Force

Correctly finds each item's discount, since it directly scans exactly as the problem's definition requires.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case (for example, a strictly decreasing price array, where every scan goes all the way to the very next item).  
> **Space:** O(1) extra (excluding the output).

**Limitation:** repeating a forward scan for every single item is wasteful; a single monotonic stack pass resolves ALL items' discounts simultaneously.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans forward for every item independently. Instead, walk through prices ONCE, maintaining a monotonic non-decreasing stack of indices still waiting for their discount. Whenever a new price is = the new price.

Walk through prices with a stack of indices. For each index i: while the stack is non-empty and prices[stack top] >= prices[i], pop that index and set its result to prices[popped index] - prices[i]. Push i. Indices remaining on the stack at the end keep their original, unchanged price.

---

## 9. Optimized Solution

Use a monotonic non-decreasing stack of indices to resolve every item's discount in a single linear pass.

### Dry run for prices = [8,4,6,2,3]

| Index (price) | Action | Stack after (indices) | Resolved this step |
|---|---|---|---|
| 0 (8) | Push (stack empty) | [0] | - |
| 1 (4) | prices[0]=8 >= 4: pop 0, result[0]=8-4=4. Push 1 | [1] | index 0 -> 4 |
| 2 (6) | prices[1]=4 < 6: just push | [1,2] | - |
| 3 (2) | prices[2]=6 >= 2: pop 2, result[2]=6-2=4. prices[1]=4 >= 2: pop 1, result[1]=4-2=2. Push 3 | [3] | index 2 -> 4, index 1 -> 2 |
| 4 (3) | prices[3]=2 < 3: just push | [3,4] | - |
| End | Indices 3 and 4 remain: unchanged | - | index 3 -> 2 (unchanged), index 4 -> 3 (unchanged) |

> **Final answer**
> 
> The results are [4,2,4,2,3], matching the expected output.

**python**

```python
def final_prices(prices):
    result = prices[:]
    stack = []                                                              # a monotonic NON-DECREASING stack of indices still awaiting their discount
    for i, price in enumerate(prices):
        while stack and prices[stack[-1]] >= price:                        # price is the FIRST later price <= everything waiting on top
            idx = stack.pop()
            result[idx] = prices[idx] - price
        stack.append(i)
    return result                                                           # anything left on the stack never found a discount (unchanged)


if __name__ == "__main__":
    print(final_prices([8, 4, 6, 2, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] finalPrices(int[] prices) {
        int[] result = prices.clone();
        Deque<Integer> stack = new ArrayDeque<>();                                    // a monotonic NON-DECREASING stack of indices still awaiting their discount
        for (int i = 0; i < prices.length; i++) {
            while (!stack.isEmpty() && prices[stack.peek()] >= prices[i]) {              // prices[i] is the FIRST later price <= everything waiting on top
                int idx = stack.pop();
                result[idx] = prices[idx] - prices[i];
            }
            stack.push(i);
        }
        return result;                                                                   // anything left on the stack never found a discount (unchanged)
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] prices = {8, 4, 6, 2, 3};
        System.out.println(Arrays.toString(solution.finalPrices(prices)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> finalPrices(vector<int>& prices) {
    vector<int> result = prices;
    vector<int> stack;                                                                  // a monotonic NON-DECREASING stack of indices still awaiting their discount
    for (int i = 0; i < (int)prices.size(); i++) {
        while (!stack.empty() && prices[stack.back()] >= prices[i]) {                       // prices[i] is the FIRST later price <= everything waiting on top
            int idx = stack.back();
            stack.pop_back();
            result[idx] = prices[idx] - prices[i];
        }
        stack.push_back(i);
    }
    return result;                                                                          // anything left on the stack never found a discount (unchanged)
}

int main() {
    vector<int> prices = {8, 4, 6, 2, 3};
    vector<int> result = finalPrices(prices);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n): each index is pushed and popped at most once.  
> **Space:** O(n), for the stack in the worst case.

### Why This Works

Each index pushed onto the stack represents "an item still waiting for a same-or-cheaper price further ahead." The moment such a price arrives, it is guaranteed to be the FIRST (nearest) qualifying price for every waiting index still sitting on top of the stack, since anything even cheaper appearing earlier would have already resolved them. Popping and resolving repeatedly correctly handles one new arrival resolving multiple waiting items at once.

| Case | What happens |
|---|---|
| A new price is <= the stack's top price | Pop and apply the discount, possibly repeating for multiple items below it |
| A new price is strictly greater than the stack's top | Simply pushed, joining the "waiting" indices |
| Indices remain on the stack after the full scan | Those items never found a qualifying discount, keeping their original price |

### Code walkthrough

- Storing INDICES (not prices) on the stack allows directly updating the correct position in the result array once a discount is resolved.
- The while loop's condition (prices[stack top] >= prices[i], using >=, not >) correctly matches the problem's "same or cheaper" (<=) discount condition.
- The result array starts as a copy of the original prices, so indices never resolved simply keep their unchanged value automatically.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (forward scan per item) | O(n^2) | O(1) extra | Repeats scanning work across every item |
| Optimized (monotonic non-decreasing stack) | O(n) | O(n) | Resolves every item's discount simultaneously in one pass |

---

## 11. Key Takeaways

"First later element that is =) the current one," asked for every position in an array, is the mirror-image signal of the classic monotonic stack "next greater element" pattern, solvable identically with a non-decreasing (rather than decreasing) stack.

### Common mistakes

- Using a strict > instead of >= in the stack's pop condition, which would miss cases where a later price is EXACTLY equal (the problem explicitly allows equal prices to qualify for the discount).
- Storing prices directly on the stack instead of indices, losing the ability to update the correct position in the result array.
- Rescanning forward for each item individually, missing the opportunity to resolve all items in a single combined pass.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Strictly increasing prices | No item ever finds a qualifying discount, so the result equals the original array |
| Strictly decreasing prices | Every item (except the last) finds its discount immediately (the very next item) |
| Multiple equal prices in a row | Each earlier equal price is discounted down to 0 by the very next equal price, since <= includes equality |

### Interview tips

- Explicitly framing this as "next smaller-or-equal element" and connecting it to the more commonly known "next greater element" pattern demonstrates strong pattern transfer.

> **If The Interviewer Says This, Think This**
> 
> "Find the first LATER element that is smaller than (or equal to) the current one, for many positions" points directly to a monotonic non-decreasing stack.

### Interview Follow-up Questions

- How would this change if the discount used the STRICTLY smaller condition instead of smaller-or-equal? Simply change the stack's pop condition from >= to > (a strict inequality), and equal prices would no longer trigger a discount against each other.
- How is this related to Daily Temperatures elsewhere in this category? Daily Temperatures finds the next STRICTLY GREATER element (a decreasing stack); this problem finds the next SMALLER-OR-EQUAL element (a non-decreasing stack), the natural mirror image.
- What is the maximum possible stack size during the algorithm, and when does it occur? Up to n, when prices are in strictly increasing order (every item keeps waiting, since nothing ever qualifies to resolve it).

### Pattern Connections

- A "next smaller-or-equal element" mirror of the classic monotonic stack pattern used in Next Greater Element I and Daily Temperatures elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(1) extra space.  
> Optimized (monotonic non-decreasing stack): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Monotonic non-decreasing stack for "next smaller-or-equal element"
- **Core Idea:** Resolve every item's discount simultaneously using a single stack pass; a new same-or-cheaper price resolves the discount for every waiting item still on top of the stack
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** This is the mirror image of "next greater element": use >= instead of > when popping, since equal prices also qualify for the discount
- **Interview Difficulty:** Easy
- **One-line memory trick:** Monotonic non-decreasing stack; a same-or-cheaper arrival resolves every waiting item's discount

---

# Practice in the code editor

## Problem

You are given an integer array prices where prices[i] is the price of the i-th item in a shop.

There is a special discount for items in the shop. If you buy the i-th item, then you will receive a discount equivalent to prices[j] where j is the minimum index such that j > i and prices[j] <= prices[i]. Otherwise, you will not receive any discount at all.

In other words, the discount of an item is the price of the first item to its right that costs the same or less. Items with no such item to their right keep their full price.

Return an integer array answer where answer[i] is the final price you will pay for the i-th item of the shop, considering the special discount.

Input format: the first line is n, the number of items. The second line has the n prices separated by spaces.

Output format: print the n final prices on one line, separated by spaces.

## Examples

**Example 1**

```
Input:  prices = [8,4,6,2,3]
Output: [4,2,4,2,3]
```

For item 0 with price 8 the first later price <= 8 is 4, so it costs 8 - 4 = 4. For item 1 with price 4 the first later price <= 4 is 2 (6 is too high), so it costs 2. For item 2 with price 6 the discount is 2, so it costs 4. Items 3 and 4 have no later price that is low enough, so they cost 2 and 3.
**Example 2**

```
Input:  prices = [1,2,3,4,5]
Output: [1,2,3,4,5]
```

Every later price is higher, so no item gets a discount.
**Example 3**

```
Input:  prices = [10,1,1,6]
Output: [9,0,1,6]
```

10 gets a discount of 1 and costs 9. The first 1 is followed by another 1, which is <= 1, so it costs 0. The second 1 and the 6 have no qualifying item after them.

## Constraints

- `1 <= prices.length <= 500`
- `1 <= prices[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

This is the 'next smaller-or-equal element' pattern: a mirror image of the classic 'next greater element' monotonic stack technique.

</details>

<details><summary>Hint 2</summary>

Walk through prices once, maintaining a monotonic non-decreasing stack of indices still waiting for their discount.

</details>

<details><summary>Hint 3</summary>

Whenever a new price is <= the stack's top price, pop and apply that new price as the discount, repeating while the top keeps qualifying.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> prices(n);
    for (int i = 0; i < n; i++) cin >> prices[i];

    // Write your solution here.
    // For each item, if a LATER item has a price <= it, subtract that
    // first qualifying later price as a discount. A monotonic
    // non-decreasing stack of indices resolves all discounts in one
    // pass. Print the final prices space-separated.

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
        int[] prices = new int[n];
        for (int i = 0; i < n; i++) prices[i] = sc.nextInt();

        // Write your solution here.
        // For each item, if a LATER item has a price <= it, subtract that
        // first qualifying later price as a discount. A monotonic
        // non-decreasing stack of indices resolves all discounts in one
        // pass. Print the final prices space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    prices = list(map(int, input().split()))

    # Write your solution here.
    # For each item, if a LATER item has a price <= it, subtract that
    # first qualifying later price as a discount. A monotonic
    # non-decreasing stack of indices resolves all discounts in one
    # pass. Print the final prices space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const prices = data[1].split(' ').map(Number);

// Write your solution here.
// For each item, if a LATER item has a price <= it, subtract that
// first qualifying later price as a discount. A monotonic
// non-decreasing stack of indices resolves all discounts in one
// pass. Print the final prices space-separated.

```

## Sample test cases

**Test 1**

Input:

```
5
8 4 6 2 3
```

Expected output:

```
4 2 4 2 3
```
**Test 2**

Input:

```
5
1 2 3 4 5
```

Expected output:

```
1 2 3 4 5
```
**Test 3**

Input:

```
4
10 1 1 6
```

Expected output:

```
9 0 1 6
```

