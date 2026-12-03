# Online Stock Span

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: walking backward day by day versus a monotonic stack of (price, span) pairs that absorbs whole prior runs in amortized O(1).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/online-stock-span  
Code editor: https://algorithmxlr8.io/solve-dsa/online-stock-span

## 1. Problem Statement

Design an algorithm that collects daily price quotes for a stock and returns the SPAN of the stock's price for the current day. The span of a stock's price today is the maximum number of consecutive days (starting from today and going backward) for which the price was less than or equal to today's price. Implement the StockSpanner class: the constructor initializes the object, and next(price) returns the span of that day's stock price.

![](../images/online-stock-span/1785050441461-536785199.png)

*A monotonic decreasing stack of (price, span) pairs computes each day's span in amortized O(1), absorbing every earlier day it dominates*

| Aspect | Detail |
|---|---|
| Input | A sequence of daily stock prices, one call to next(price) per day |
| Output | For each call, the span (consecutive days including today, looking backward, with price <= today's) |
| Goal | Compute each day's span efficiently as prices stream in one at a time |
| Constraints | 1 <= price <= 10^5; at most 10^4 calls will be made to next |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Consecutive days backward with price <= today's" (a monotonic run ending today) | A monotonic decreasing stack directly tracks exactly this kind of run |
| Prices stream in one at a time (an online/incremental problem) | Each day's span can be computed using only what has been seen SO FAR, absorbing (merging) previously resolved spans as needed |

---

## 3. Understand the Problem

Each day's span counts how far back (consecutively) the price stays less than or equal to today's price; crucially, if an earlier day ALREADY had a large span (because it, in turn, dominated several days before it), that entire span can be "absorbed" into today's span in one step, rather than re-counting day by day.

> **Analogy: A Growing Wave That Swallows Whatever It's Taller Than**
> 
> Imagine tracking daily high-water marks, where today's span is "how many consecutive prior days' water levels were at or below today's." If yesterday's water level ALREADY swallowed several days before it (because it too was higher than a whole streak), and today is even higher than yesterday, today doesn't need to re-check each of those older days individually: it can simply "absorb" yesterday's entire streak length in one step, since anything yesterday dominated, today (being even higher) also dominates.

![](../images/online-stock-span/1785050444587-680442976.png)

*Whenever a new price is >= the stack's top price, that top entry's ENTIRE span gets absorbed directly into the running total for today*

---

## 4. Understand with Examples

### Example: prices arrive in order 100, 80, 60, 70, 60, 75, 85

| Day (price) | Span | Why |
|---|---|---|
| 100 | 1 | First day, nothing before it |
| 80 | 1 | 80 is less than 100 (the only prior day), so no extension |
| 60 | 1 | 60 is less than 80, so no extension |
| 70 | 2 | 70 >= 60 (yesterday), absorbing that single day; 70 < 80, so it stops there |
| 60 | 1 | 60 < 70 (yesterday), so no extension |
| 75 | 4 | 75 >= 60 (span 1), absorb it; 75 >= 70 (span 2, which already absorbed the 60 before it), absorb that too; 75 < 80, stop. Total: 1(today)+1+2=4 |
| 85 | 6 | 85 >= 75 (span 4), absorb it; 85 >= 80 (span 1), absorb that too; nothing left. Total: 1+4+1=6 |

---

## 5. How Should We Think?

Before recomputing each day's span by walking backward day-by-day through EVERY previous price (redundant, since earlier spans already summarize entire chunks of history), notice that a monotonic decreasing stack of (price, span) pairs lets each new day absorb WHOLE previously-computed spans at once.

> 💡 **Building the Intuition**
> 
> Observation 1: If today's price is >= the price at the top of the stack, then EVERYTHING that top entry's span already covers is ALSO covered by today (since today is even higher), so that entire span can be absorbed in a single step, without individually re-checking each of those days.  
>   
> Observation 2: Repeating this absorption (popping and adding spans) while the stack's top price keeps qualifying correctly accumulates the FULL consecutive run backward from today.  
>   
> Observation 3: Once a price is found that is STRICTLY GREATER than today's (or the stack becomes empty), the run stops there, since that day breaks the "less than or equal" streak.  
>   
> Observation 4: Pushing today's own (price, span) pair onto the stack makes it available for FUTURE days to potentially absorb in the exact same way.  
>   
> Recognizing that a previously resolved span can be absorbed WHOLESALE (not re-walked day by day) is the key insight that makes this efficient even though prices stream in one at a time.

This is a monotonic decreasing stack of (price, span) pairs: each new day absorbs entire previously-computed spans in amortized O(1) time, rather than re-walking day by day.

---

## 6. Brute Force Solution

Remember every price seen so far in a simple list; for each new price, walk backward through that list, counting consecutive days whose price is <= today's, until a strictly greater price (or the beginning) is reached.

### Step by step algorithm

- Maintain a list of every price seen so far, in order.
- For each new price, walk backward from the most recent entry, counting how many consecutive entries have price <= today's, stopping at the first one that is strictly greater (or the very beginning).

**python**

```python
class StockSpanner:
    def __init__(self):
        self.prices = []                                                   # remember every price seen so far, in order

    def next(self, price):
        span = 1
        i = len(self.prices) - 1
        while i >= 0 and self.prices[i] <= price:                          # walk backward while prices are <= today's price
            span += 1
            i -= 1
        self.prices.append(price)
        return span


if __name__ == "__main__":
    spanner = StockSpanner()
    for p in [100, 80, 60, 70, 60, 75, 85]:
        print(spanner.next(p))
```

**java**

```java
import java.util.*;

public class Main {
    class StockSpanner {
        List<Integer> prices = new ArrayList<>();                                   // remember every price seen so far, in order

        int next(int price) {
            int span = 1;
            int i = prices.size() - 1;
            while (i >= 0 && prices.get(i) <= price) {                                  // walk backward while prices are <= today's price
                span++;
                i--;
            }
            prices.add(price);
            return span;
        }
    }

    public static void main(String[] args) {
        StockSpanner spanner = new StockSpanner();
        int[] prices = {100, 80, 60, 70, 60, 75, 85};
        for (int p : prices) System.out.println(spanner.next(p));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class StockSpanner {
public:
    vector<int> prices;                                                                // remember every price seen so far, in order

    int next(int price) {
        int span = 1;
        int i = (int)prices.size() - 1;
        while (i >= 0 && prices[i] <= price) {                                             // walk backward while prices are <= today's price
            span++;
            i--;
        }
        prices.push_back(price);
        return span;
    }
};

int main() {
    StockSpanner spanner;
    vector<int> prices = {100, 80, 60, 70, 60, 75, 85};
    for (int p : prices) cout << spanner.next(p) << endl;
    return 0;
}
```

### Why the code is written this way

- Remembering every price in order directly enables the backward walk required by the span's definition.
- This directly mirrors the definition, but re-checks every individual day in the worst case, even ones that a previous day's span had already "resolved."

---

## 7. Analyze the Brute Force

Correctly computes each day's span, since walking backward day by day directly matches the problem's definition.

> **Time and Space Complexity**
> 
> **Time:** O(n) per call in the worst case (a strictly increasing price sequence, where every new price extends all the way back to day 1), O(n^2) total across n calls.  
> **Space:** O(n), for the list of all prices seen so far.

**Limitation:** re-walking day by day ignores that earlier days' spans ALREADY summarize entire consecutive runs; absorbing those spans wholesale achieves the same result in amortized O(1) per call.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force re-walks individual days, even ones already "covered" by an earlier resolved span. Instead, maintain a monotonic decreasing stack of (price, span) pairs. For each new price, repeatedly pop and ADD the span of any stack-top entry whose price is <= today's price (absorbing that entire resolved run at once), until a strictly greater price remains (or the stack empties). Push today's own (price, accumulated span) pair for future days to potentially absorb.

Maintain a stack of (price, span) pairs. For next(price): initialize span = 1; while the stack is non-empty and its top price is <= price, pop it and add its span to the running total; push (price, span) onto the stack; return span.

---

## 9. Optimized Solution

Use a monotonic decreasing stack of (price, span) pairs, absorbing entire previously-resolved spans whenever today's price qualifies.

### Dry run for prices 100, 80, 60, 70, 60, 75, 85

| Price | Action | Stack after (price,span) | Returned span |
|---|---|---|---|
| 100 | Stack empty: push (100,1) | [(100,1)] | 1 |
| 80 | 100 > 80: just push (80,1) | [(100,1),(80,1)] | 1 |
| 60 | 80 > 60: just push (60,1) | [(100,1),(80,1),(60,1)] | 1 |
| 70 | 6070: stop. Push (70,2) | [(100,1),(80,1),(70,2)] | 2 |
| 60 | 70>60: just push (60,1) | [...,(70,2),(60,1)] | 1 |
| 75 | 6075: stop. Push (75,4) | [(100,1),(80,1),(75,4)] | 4 |
| 85 | 7585: stop. Push (85,6) | [(100,1),(85,6)] | 6 |

> **Final answer**
> 
> The returned spans are 1,1,1,2,1,4,6, matching the expected sequence.

**python**

```python
class StockSpanner:
    def __init__(self):
        self.stack = []                                                     # a monotonic DECREASING stack of (price, span) pairs

    def next(self, price):
        span = 1
        while self.stack and self.stack[-1][0] <= price:                   # everything <= today's price gets absorbed into today's span
            _, prev_span = self.stack.pop()
            span += prev_span
        self.stack.append((price, span))
        return span


if __name__ == "__main__":
    spanner = StockSpanner()
    for p in [100, 80, 60, 70, 60, 75, 85]:
        print(spanner.next(p))
```

**java**

```java
import java.util.*;

public class Main {
    class StockSpanner {
        Deque<int[]> stack = new ArrayDeque<>();                                        // a monotonic DECREASING stack of [price, span] pairs

        int next(int price) {
            int span = 1;
            while (!stack.isEmpty() && stack.peek()[0] <= price) {                          // everything <= today's price gets absorbed into today's span
                span += stack.pop()[1];
            }
            stack.push(new int[]{price, span});
            return span;
        }
    }

    public static void main(String[] args) {
        StockSpanner spanner = new StockSpanner();
        int[] prices = {100, 80, 60, 70, 60, 75, 85};
        for (int p : prices) System.out.println(spanner.next(p));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class StockSpanner {
public:
    vector<pair<int,int>> stack;                                                          // a monotonic DECREASING stack of {price, span} pairs

    int next(int price) {
        int span = 1;
        while (!stack.empty() && stack.back().first <= price) {                                // everything <= today's price gets absorbed into today's span
            span += stack.back().second;
            stack.pop_back();
        }
        stack.push_back({price, span});
        return span;
    }
};

int main() {
    StockSpanner spanner;
    vector<int> prices = {100, 80, 60, 70, 60, 75, 85};
    for (int p : prices) cout << spanner.next(p) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) amortized per call, O(n) total across n calls: each (price, span) pair is pushed exactly once and popped at most once.  
> **Space:** O(n), for the stack in the worst case (a strictly decreasing price sequence, where nothing ever gets absorbed).

### Why This Works

When today's price is >= a stack-top entry's price, EVERY day that entry's span already covers is, by transitivity, ALSO = everything in its own span). This means absorbing that entry's WHOLE span in one step is exactly as correct as re-checking each of those days individually, just far faster, since it skips directly past an entire already-resolved chunk of history.

| Case | What happens |
|---|---|
| Today's price is smaller than the stack's current top | No absorption happens; today gets span 1, and is pushed as a new, separate entry |
| Today's price is >= the stack's top | That top entry's ENTIRE span is absorbed in one step, and the check repeats against the new top |
| The stack becomes empty (today is a new all-time high) | The absorption stops; today's total span reflects every previous day, since all of history has now been absorbed |

### Code walkthrough

- Each stack entry stores BOTH the price AND its already-resolved span, which is exactly what makes wholesale absorption possible without re-walking individual days.
- The while loop's condition (top price <= today's price) directly matches the span definition's "<=" comparison.
- Pushing today's own (price, span) pair at the end makes it available for FUTURE calls to potentially absorb in the same manner.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (walk backward day by day) | O(n) per call, O(n^2) total | O(n) | Re-walks individual days, even ones already covered by an earlier span |
| Optimized (monotonic stack, absorb whole spans) | O(1) amortized per call, O(n) total | O(n) | Absorbs entire previously-resolved spans in one step |

---

## 11. Key Takeaways

When a "streaming"/"online" problem asks for something like "how far back does a monotonic run extend," storing PRECOMPUTED aggregate information (like a span) alongside each stack entry lets a new element absorb an entire prior resolved run in one step, rather than re-deriving it day by day.

### Common mistakes

- Storing only the price on the stack (not the span), forcing a recomputation from scratch that loses the amortized efficiency entirely.
- Using a strict > instead of >= in the absorption condition, which would incorrectly fail to extend the span when today's price exactly EQUALS a previous day's.
- Forgetting to push today's own (price, span) pair after resolving it, breaking the ability for FUTURE days to absorb today's span.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| The very first call to next | Always returns span 1, since there are no prior days to compare against |
| A strictly increasing sequence of prices | Each new price absorbs everything before it, so spans grow: 1, 2, 3, 4, ... |
| A strictly decreasing sequence of prices | Every price gets span exactly 1, since nothing before it ever qualifies for absorption |

### Interview tips

- Explicitly explaining the "absorb an entire prior resolved span in one step, via transitivity" insight is what distinguishes the optimal amortized O(1) solution from a naive O(n)-per-call implementation.

> **If The Interviewer Says This, Think This**
> 
> "Streaming/online: for each NEW value, find how far back a monotonic run extends" points toward a monotonic stack that stores PRECOMPUTED aggregate spans, not just raw values.

### Interview Follow-up Questions

- Why is the amortized complexity O(1) per call, despite the while loop appearing unbounded? Because each (price, span) pair is pushed exactly ONCE across the entire sequence of calls, and can only ever be popped once, bounding the TOTAL work across all calls to O(n).
- How would you adapt this if the span needed to be "strictly less than" instead of "less than or equal to"? Change the absorption condition from <= to <, so equal prices would no longer extend the span.
- How does this problem's technique compare to Next Greater Element I? Both use a monotonic stack, but this problem additionally stores an AGGREGATE value (the span) alongside each entry, enabling wholesale absorption rather than a simple one-to-one match.

### Pattern Connections

- A monotonic stack pattern augmented with aggregate data per entry (the span), a technique that generalizes to other "streaming, monotonic-run" problems beyond the simpler one-to-one matching seen in Next Greater Element I.

> **Complexity Summary**
> 
> Brute force: O(n) per call, O(n^2) total time; O(n) space.  
> Optimized (monotonic stack, absorb whole spans): O(1) amortized per call, O(n) total time; O(n) space.

---

## 12. Final Summary

- **Pattern:** Monotonic decreasing stack storing aggregate (price, span) pairs
- **Core Idea:** When today's price is >= a stack entry's price, that entry's ENTIRE previously-resolved span can be absorbed in one step (by transitivity), rather than re-walking individual days
- **Time:** O(1) amortized per call
- **Space:** O(n)
- **Most Important Observation:** Storing the span alongside each stack entry is what enables wholesale absorption of an entire prior run, instead of a naive day-by-day recount
- **Interview Difficulty:** Medium
- **One-line memory trick:** Monotonic stack of (price, span); while top price <= today, pop and ADD its span; push (today, accumulated span)

---

# Practice in the code editor

## Problem

Design an algorithm that collects daily price quotes for some stock and returns the span of that stock's price for the current day.

The span of the stock's price in one day is the maximum number of consecutive days (starting from that day and going backward) for which the stock price was less than or equal to the price of that day. The current day is always included, so the span is at least 1.

- For example, if the prices of the stock in the last four days is [7,2,1,2] and the price of the stock today is 2, then the span of today is 4 because starting from today, the price of the stock was less than or equal 2 for 4 consecutive days.
- Also, if the prices of the stock in the last four days is [7,34,1,2] and the price of the stock today is 8, then the span of today is 3 because starting from today, the price of the stock was less than or equal 8 for 3 consecutive days.

Implement the StockSpanner class:
- StockSpanner() Initializes the object of the class.
- int next(int price) Returns the span of the stock's price given that today's price is price.

Input format: The first line contains an integer n, the number of calls to next. The second line contains n space-separated integers, the prices passed to next in order, one per day. A new StockSpanner is created before the first call.

Output format: Print n lines. Line i contains the span returned by the i-th call to next.

## Examples

**Example 1**

```
Input:  prices = [100,80,60,70,60,75,85]
Output: [1,1,1,2,1,4,6]
```

next(100) returns 1. next(80) returns 1. next(60) returns 1. next(70) returns 2 (60 and 70). next(60) returns 1. next(75) returns 4, because the last 4 prices (including today's price of 75) were less than or equal to today's price: 60, 70, 60, 75. next(85) returns 6: 80, 60, 70, 60, 75, 85.
**Example 2**

```
Input:  prices = [31,41,48,59,79]
Output: [1,2,3,4,5]
```

The prices are strictly increasing, so each day's price is at least every earlier price and the span covers all days so far: 1, 2, 3, 4, 5.

## Constraints

- `1 <= price <= 10^5`
- `At most 10^4 calls will be made to next`

## Hints

<details><summary>Hint 1</summary>

Maintain a monotonic decreasing stack of (price, span) pairs.

</details>

<details><summary>Hint 2</summary>

For each new price, while the stack's top price is <= today's price, pop it and ADD its span to a running total (absorbing that entire resolved run).

</details>

<details><summary>Hint 3</summary>

Push (today's price, accumulated span) onto the stack, and that accumulated span is the answer for today.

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
    // For each price (in order), compute its span: the number of
    // consecutive days ending today (going backward) whose price is
    // <= today's price. A monotonic decreasing stack of (price, span)
    // pairs computes this in amortized O(1) per day, absorbing whole
    // prior spans at once. Print one span per line.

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
        // For each price (in order), compute its span: the number of
        // consecutive days ending today (going backward) whose price is
        // <= today's price. A monotonic decreasing stack of (price, span)
        // pairs computes this in amortized O(1) per day, absorbing whole
        // prior spans at once. Print one span per line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    prices = list(map(int, input().split()))

    # Write your solution here.
    # For each price (in order), compute its span: the number of
    # consecutive days ending today (going backward) whose price is
    # <= today's price. A monotonic decreasing stack of (price, span)
    # pairs computes this in amortized O(1) per day, absorbing whole
    # prior spans at once. Print one span per line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const prices = data[1].split(' ').map(Number);

// Write your solution here.
// For each price (in order), compute its span: the number of
// consecutive days ending today (going backward) whose price is
// <= today's price. A monotonic decreasing stack of (price, span)
// pairs computes this in amortized O(1) per day, absorbing whole
// prior spans at once. Print one span per line.

```

## Sample test cases

**Test 1**

Input:

```
7
100 80 60 70 60 75 85
```

Expected output:

```
1
1
1
2
1
4
6
```
**Test 2**

Input:

```
5
31 41 48 59 79
```

Expected output:

```
1
2
3
4
5
```

