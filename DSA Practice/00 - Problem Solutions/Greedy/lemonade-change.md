# Lemonade Change

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: greedy, array, simulation · Category: Greedy

> Brute force to optimized: a general change search versus two simple counters ($5, $10) with a greedy preference rule.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/lemonade-change  
Code editor: https://algorithmxlr8.io/solve-dsa/lemonade-change

## 1. Problem Statement

**Problem Summary:** At a lemonade stand, each lemonade costs $5. Customers pay with a $5, $10, or $20 bill, one at a time, and must receive exact change for the amount over $5. You start with no change on hand. Determine if you can provide correct change to every customer, in the order they arrive.

![](../images/lemonade-change/1785421705859-482703675.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | bills, an array of 5, 10, or 20 in the order customers pay |
| Output | true if every customer can be given correct change, false otherwise |
| Goal | Track only the necessary change denominations efficiently, in a single pass |
| Constraints | 1 <= bills.length <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Provide exact change using only bills received so far" | Since only $5 and $10 bills are ever usable AS change, track just those two counts |
| A $20 bill can never be given back as change for anything | It never needs to be tracked at all, only $5 and $10 counts matter |

---

## 3. Understand the Problem

Since lemonade costs $5, a $5 bill needs no change, a $10 bill needs $5 change, and a $20 bill needs $15 change (either three $5 bills, or one $10 plus one $5). Because $20 bills are never usable as change themselves, only the running counts of $5 and $10 bills received matter, no need to track anything more complex.

> **Analogy: A Cash Register with Only Two Useful Coin Types**
> 
> Picture a cash register where only two denominations of change are ever handed back to customers; a large bill received is simply banked and never given as change itself. Tracking just how many of each USEFUL denomination you currently have on hand is all that is needed to know whether the next customer can be given correct change.

![](../images/lemonade-change/1785421707738-142161282.png)

*Only $5 and $10 bills are ever given as change; two simple counters capture everything needed*

---

## 4. Understand with Examples

### Example: bills = [5, 5, 5, 10, 20]

Result: true. Three $5 bills received first (no change needed), then a $10 (give one $5 as change), then a $20 (give the remaining $5 plus the $10 as change).

---

## 5. How Should We Think?

Before tracking every bill ever received in a general structure, notice that $20 bills are NEVER given back as change, so only the counts of $5 and $10 bills currently on hand matter, letting two simple counters fully capture the state needed.

> 💡 **Building the Intuition**
> 
> Observation 1: A $5 bill requires no change, so it simply increments the count of $5 bills on hand.  
>   
> Observation 2: A $10 bill requires $5 in change, so it needs at least one $5 bill available; if so, use one $5 bill and gain one $10 bill.  
>   
> Observation 3: A $20 bill requires $15 in change, preferably given as one $10 bill plus one $5 bill (preserving more $5 bills, which are more broadly useful for future change); if no $10 bill is available, three $5 bills must be used instead.  
>   
> Observation 4: Preferring the $10-plus-$5 combination over three $5 bills whenever possible is the greedy choice, since $5 bills are strictly more valuable to keep on hand (usable for BOTH future $10 and $20 changes, while $10 bills are only useful for $20 changes).

This leads to maintaining two counters (five, ten); for each bill, apply the appropriate change rule, preferring to use a $10 bill (if available) over three $5 bills when making change for a $20.

---

## 6. Brute Force Solution

Track every bill received in a general multiset (or list), and for each new bill requiring change, search for a valid combination of bills currently on hand summing to the needed change amount.

### Step by step algorithm

- Maintain a list (or multiset) of all bills currently on hand.
- For a $10 bill, search the list for a $5 bill to use as change.
- For a $20 bill, search the list for a valid combination summing to $15 (checking combinations rather than using a direct rule).

**python**

```python
def lemonade_change_brute(bills):
    on_hand = []
    for bill in bills:
        if bill == 5:
            on_hand.append(5)
            continue
        needed = bill - 5
        # search for ANY combination of bills on hand summing to `needed`
        found = False
        on_hand.sort(reverse=True)
        remaining = needed
        used = []
        for b in on_hand:
            if b <= remaining:
                remaining -= b
                used.append(b)
            if remaining == 0:
                found = True
                break
        if not found:
            return False
        for b in used:
            on_hand.remove(b)
        on_hand.append(bill)
    return True
```

**java**

```java
// Conceptually: maintain a general list of bills on hand, and for each
// bill requiring change, search (e.g., greedily by largest-first) for a
// combination summing to the needed amount. Correct, but does unnecessary
// searching when only two denominations (5 and 10) are ever relevant.
```

### Why the code is written this way

- Tracking a general list and searching for valid change combinations directly handles the problem without assuming which denominations matter.
- This does unnecessary work, since $20 bills are provably never useful as change, and the search itself is more complex than needed.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n) per bill in the worst case (due to sorting the on-hand list repeatedly), O(n squared log n) overall.  
> **Space:** O(n) for the on-hand list.

**Limitation:** recognizing that only $5 and $10 counts ever matter (since $20 bills are never given as change) reduces this to two simple counters and O(1) work per bill.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why general tracking is unnecessary: a $20 bill received is NEVER given back as change to any future customer, so it never needs to be tracked at all beyond the moment it is received.  
>   
> The two-counter simplification: only the counts of $5 and $10 bills currently on hand ever matter, reducing the entire state to two integers.  
>   
> The greedy change rule for $20 bills: prefer using a $10 bill plus a $5 bill (if available) over three $5 bills, since $5 bills are more broadly useful (needed for BOTH $10 and $20 change), so preserving them is strictly better.  
>   
> The core idea: two counters, updated with simple O(1) rules per bill, replace any general search entirely.

Maintain five and ten counters. For a $5 bill, increment five. For a $10 bill, require five > 0, decrement five, increment ten. For a $20 bill, prefer ten > 0 and five > 0 (decrement both); otherwise require five >= 3 (decrement by 3); otherwise fail.

---

## 9. Optimized Solution

### Dry run for bills = [5, 5, 5, 10, 20]

| Bill | Action | five, ten after |
|---|---|---|
| 5 | no change needed | 1, 0 |
| 5 | no change needed | 2, 0 |
| 5 | no change needed | 3, 0 |
| 10 | use one $5 as change | 2, 1 |
| 20 | use one $10 + one $5 (preferred) | 1, 0 |

![](../images/lemonade-change/1785421710677-866067733.png)

*Two counters and simple O(1) rules per bill fully solve the problem*

**python**

```python
def lemonade_change(bills):
    five = ten = 0
    for bill in bills:
        if bill == 5:
            five += 1
        elif bill == 10:
            if five == 0:
                return False
            five -= 1
            ten += 1
        else:                                          # bill == 20
            if ten > 0 and five > 0:
                ten -= 1
                five -= 1                                # prefer $10 + $5
            elif five >= 3:
                five -= 3                                 # fall back to three $5s
            else:
                return False
    return True
```

**java**

```java
public class Main {
    static boolean lemonadeChange(int[] bills) {
        int five = 0, ten = 0;
        for (int bill : bills) {
            if (bill == 5) five++;
            else if (bill == 10) {
                if (five == 0) return false;
                five--; ten++;
            } else {                                            // bill == 20
                if (ten > 0 && five > 0) { ten--; five--; }         // prefer $10 + $5
                else if (five >= 3) five -= 3;                       // fall back to three $5s
                else return false;
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool lemonadeChange(vector<int>& bills) {
    int five = 0, ten = 0;
    for (int bill : bills) {
        if (bill == 5) five++;
        else if (bill == 10) {
            if (five == 0) return false;
            five--; ten++;
        } else {                                                   // bill == 20
            if (ten > 0 && five > 0) { ten--; five--; }                // prefer $10 + $5
            else if (five >= 3) five -= 3;                              // fall back to three $5s
            else return false;
        }
    }
    return true;
}
```

### Why This Works

Since a $20 bill is never given back as change, tracking it is unnecessary the moment it is received; only the counts of $5 and $10 bills on hand ever influence future ability to make change. Preferring one $10 plus one $5 over three $5 bills when change for a $20 is possible either way is provably optimal: it conserves $5 bills, which are strictly more flexible (usable for both future $10 and $20 change), so this greedy preference never leaves the solver worse off than any alternative choice.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with O(1) work per bill.  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| General change search | O(n squared log n) | O(n) | Correct, but does far more work than necessary. |
| Two-counter greedy rule | O(n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Lemonade Change demonstrates recognizing that only a SUBSET of possible state (here, just $5 and $10 counts, never $20) actually matters, collapsing what could look like a general search problem into simple counters and O(1) rules.

### Common Mistakes

- Preferring three $5 bills over one $10 plus one $5 when both are possible, wasting $5 bills that could be needed later.
- Forgetting that a $20 bill itself is never usable as change and does not need to be tracked at all.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The very first customer pays with a $10 or $20 | No change is available yet, correctly returns false. |
| All customers pay with exactly $5 | Always succeeds trivially, since no change is ever needed. |

### Interview Tips

Explicitly stating "a $20 bill is never given as change, so only $5 and $10 counts matter" simplifies the entire problem and should be the very first observation stated.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"provide change using only bills received so far"**, think: identify which denominations are ever actually reusable as change, and track only those.

### Interview Follow-up Questions

- How would this change if lemonade could cost a different, non-round amount?
- How would you adapt this if bills could also be denominations like $1 or $2?

### Pattern Connections

- Any "greedy resource management with a preference for preserving more flexible resources" problem.
- Coin Change style problems, though this one is simpler due to the very limited set of relevant denominations.

> **Complexity Summary**
> 
> A general change-search approach costs far more than necessary; the two-counter greedy approach runs in O(n) time and O(1) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** track only the state that actually matters (here, $5 and $10 counts), applying simple greedy rules per input.
- **Core Idea:** for a $20 bill, prefer using a $10 plus a $5 over three $5s, since $5 bills are more broadly useful to preserve.
- **Time:** O(n squared log n) for a general change search, O(n) for the two-counter approach.
- **Space:** O(n) versus O(1) extra.
- **Most Important Observation:** a $20 bill is never itself usable as change, so it never needs to be tracked.
- **Interview Difficulty:** an accessible greedy problem rewarding recognizing which state actually matters.
- **One line memory trick:** track only $5 and $10 counts; prefer $10+$5 over three $5s for $20 change.

---

# Practice in the code editor

## Problem

At a lemonade stand, each lemonade costs $5. Customers are standing in a queue to buy from you and order one at a time, in the order specified by bills. Each customer will only buy one lemonade and pay with either a $5, $10, or $20 bill.

You must provide the correct change to each customer so that the net transaction is that the customer pays $5. A $10 bill needs $5 back, and a $20 bill needs $15 back, which can be one $10 and one $5 or three $5 bills.

Note that you do not have any change in hand at first. You can only give back bills you have received from earlier customers.

Given an integer array bills where bills[i] is the bill the ith customer pays, return true if you can provide every customer with the correct change, or false otherwise.

Input format: The first line contains n, the number of customers. The second line contains the n integers of bills separated by spaces.

Output format: Print true if every customer can get correct change, otherwise print false.

## Examples

**Example 1**

```
Input:  bills = [5,5,5,10,20]
Output: true
```

From the first 3 customers, we collect three $5 bills in order. From the fourth customer, we collect a $10 bill and give back a $5. From the fifth customer, we give a $10 bill and a $5 bill. Since all customers got correct change, the answer is true.
**Example 2**

```
Input:  bills = [5,5,10,10,20]
Output: false
```

From the first two customers, we collect two $5 bills. For the next two customers, we collect a $10 bill and give back a $5 bill each time. For the last customer, we cannot give $15 back because we only have two $10 bills. Since not every customer received correct change, the answer is false.

## Constraints

- `1 <= bills.length <= 10^5`
- `bills[i] is either 5, 10, or 20`

## Hints

<details><summary>Hint 1</summary>

Track only two counters: count of $5 bills, count of $10 bills.

</details>

<details><summary>Hint 2</summary>

A $20 bill needs $15 change: prefer one $10 + one $5, else three $5s.

</details>

<details><summary>Hint 3</summary>

A $10 bill needs one $5; fail if none available.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> bills(n);
    for (int i = 0; i < n; i++) cin >> bills[i];

    // Write your solution here.
    // Print "true" or "false".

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
        int[] bills = new int[n];
        for (int i = 0; i < n; i++) bills[i] = sc.nextInt();

        // Write your solution here.
        // Print "true" or "false".
    }
}

```

**python**

```python
def main():
    n = int(input())
    bills = list(map(int, input().split()))

    # Write your solution here.
    # Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const bills = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "true" or "false".

```

## Sample test cases

**Test 1**

Input:

```
5
5 5 5 10 20
```

Expected output:

```
true
```

