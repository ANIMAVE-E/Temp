# Grumpy Bookstore Owner

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: rescanning the whole day per placement versus a precomputed base total plus a single fixed-size sliding window pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/grumpy-bookstore-owner  
Code editor: https://algorithmxlr8.io/solve-dsa/grumpy-bookstore-owner

## 1. Problem Statement

A bookstore owner has **customers[i]** customers entering during the i-th minute of the day, and is grumpy during that minute if **grumpy[i] = 1** (satisfying no one that minute), or not grumpy if grumpy[i] = 0 (satisfying everyone that minute). The owner knows a secret technique that keeps them from being grumpy for **minutes** consecutive minutes, usable only once per day. Return the maximum number of customers that can be satisfied throughout the day.

![](../images/grumpy-bookstore-owner/1785008035325-185519452.png)

*Count already-happy customers, then find the best fixed-size window of grumpy minutes to rescue*

| Aspect | Detail |
|---|---|
| Input | Arrays customers and grumpy of the same length, and an integer minutes (the technique's fixed duration) |
| Output | The maximum total number of satisfied customers achievable using the technique at most once |
| Goal | Find the best minutes-long stretch to apply the technique to, in a single efficient pass |
| Constraints | n == customers.length == grumpy.length; 1 <= minutes <= n <= 2 * 10^4; grumpy[i] is 0 or 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A technique that lasts a FIXED number of consecutive minutes | A fixed-size sliding window over the minutes it could be applied to |
| Customers already satisfied when not grumpy count regardless of the technique | Split the answer into a fixed base total plus a variable "extra gain" found by the window |
| Looking for the single best fixed-length stretch to place the window over | Slide the window across every possible position and track the maximum extra gain |

---

## 3. Understand the Problem

Given customers[i] entering during minute i and grumpy[i] marking whether the owner is grumpy that minute, and a one-time technique lasting exactly minutes consecutive minutes that removes grumpiness during that stretch, find the maximum total number of customers satisfiable across the whole day.

> **Analogy: One Free Pass to Rescue a Rough Patch**
> 
> Like a customer service rep who is having a bad day during certain hours, but gets one free "always polite" pass that must be used for a fixed-length continuous stretch. The best use of that pass is over whichever fixed-length stretch of bad hours would otherwise turn away the most customers.

![](../images/grumpy-bookstore-owner/1785008037439-746503964.png)

*The technique always covers exactly "minutes" minutes; aim it at the costliest grumpy stretch of that length*

---

## 4. Understand with Examples

### Example: customers = [1,0,1,2,1,1,7,5], grumpy = [0,1,0,1,0,1,0,1], minutes = 3

| Step | Result | Why |
|---|---|---|
| Already-happy customers (grumpy=0 minutes: indices 0,2,4,6): 1+1+1+7 = 10 | Base satisfied total: 10 | These customers are satisfied regardless of where the technique is used |
| Applying the technique over the last 3 minutes (indices 5,6,7): rescues indices 5 and 7 (grumpy=1 there), gaining customers[5]+customers[7] = 1+5 = 6 | Best extra gain: 6 | This is the highest-gain 3-minute stretch of grumpy minutes in the array |
| Answer | 16 | 10 (base) + 6 (best extra gain) = 16 |

### Example: customers = [1], grumpy = [0], minutes = 1

| Step | Result | Why |
|---|---|---|
| Already-happy customers (grumpy=0 at index 0): 1 | Base satisfied total: 1 | The only customer is already satisfied without any technique |
| Answer | 1 | No grumpy minutes exist to rescue, so the technique adds nothing |

### Edge case: grumpy is all zeros

When the owner is never grumpy, every customer is already satisfied, and the technique has nothing left to rescue, adding zero extra gain.

---

## 5. How Should We Think?

Before checking every possible day-total for every technique placement from scratch, notice the total splits cleanly into a part that never changes and a part that depends only on where the technique is placed.

> 💡 **Building the Intuition**
> 
> Observation 1: Every minute where grumpy[i] = 0 already satisfies its customers regardless of the technique, so these can be summed once upfront as a fixed base total.  
>   
> Observation 2: The technique only ever matters during grumpy minutes, since it has no effect where the owner is already not grumpy.  
>   
> Observation 3: The technique covers a FIXED length of minutes consecutive minutes, so the best placement is exactly the fixed-size window of length minutes that captures the most customers[i] among grumpy minutes.  
>   
> Observation 4: Slide a fixed-size window of length minutes across the array, tracking the sum of customers[i] where grumpy[i] = 1 within it, and record the maximum such sum seen.  
>   
> Recognizing that the answer is "base total" plus "best fixed-window rescue gain" turns an apparently combinatorial placement search into a single linear fixed-size sliding window pass.

This is the classic fixed-size sliding window pattern (grow to size minutes, then slide by removing the leaving element and adding the entering one), applied to a "gain" value rather than to customers directly.

---

## 6. Brute Force Solution

For every possible starting position of the technique, recompute the entire day's satisfied total from scratch.

### Step by step algorithm

- For every possible starting minute of the technique window, walk through the entire array, adding a customer count whenever that minute falls inside the technique window, or whenever the owner is already not grumpy there.
- Track the maximum total found across all starting positions.

**python**

```python
def max_satisfied(customers, grumpy, minutes):
    n = len(customers)
    best = 0
    for start in range(n - minutes + 1):
        total = 0
        for i in range(n):
            if start <= i < start + minutes:
                total += customers[i]                                       # secret technique active, every customer here is satisfied
            elif grumpy[i] == 0:
                total += customers[i]                                       # owner is already not grumpy here
        best = max(best, total)
    return best


if __name__ == "__main__":
    print(max_satisfied([1, 0, 1, 2, 1, 1, 7, 5], [0, 1, 0, 1, 0, 1, 0, 1], 3))
```

**java**

```java
import java.util.*;

public class Main {
    int maxSatisfied(int[] customers, int[] grumpy, int minutes) {
        int n = customers.length;
        int best = 0;
        for (int start = 0; start <= n - minutes; start++) {
            int total = 0;
            for (int i = 0; i < n; i++) {
                if (i >= start && i < start + minutes) {
                    total += customers[i];                                        // secret technique active, every customer here is satisfied
                } else if (grumpy[i] == 0) {
                    total += customers[i];                                        // owner is already not grumpy here
                }
            }
            best = Math.max(best, total);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxSatisfied(new int[]{1, 0, 1, 2, 1, 1, 7, 5}, new int[]{0, 1, 0, 1, 0, 1, 0, 1}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxSatisfied(vector<int>& customers, vector<int>& grumpy, int minutes) {
    int n = (int)customers.size();
    int best = 0;
    for (int start = 0; start <= n - minutes; start++) {
        int total = 0;
        for (int i = 0; i < n; i++) {
            if (i >= start && i < start + minutes) {
                total += customers[i];                                          // secret technique active, every customer here is satisfied
            } else if (grumpy[i] == 0) {
                total += customers[i];                                          // owner is already not grumpy here
            }
        }
        best = max(best, total);
    }
    return best;
}

int main() {
    vector<int> customers = {1, 0, 1, 2, 1, 1, 7, 5};
    vector<int> grumpy = {0, 1, 0, 1, 0, 1, 0, 1};
    cout << maxSatisfied(customers, grumpy, 3) << endl;
    return 0;
}
```

### Why the code is written this way

- The entire array is rescanned for every starting position, since this version tracks the whole day's total directly rather than separating a fixed base from a variable gain.
- The condition explicitly checks whether the current minute falls inside the active technique window before falling back to the not-grumpy check.
- best only ever increases, tracking the single highest total found across every technique placement.

---

## 7. Analyze the Brute Force

Every possible technique placement is checked directly by rescanning the whole array, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since each of the roughly n possible starting positions rescans the full array of length n.  
> **Space:** O(1) extra.

**Limitation:** the already-happy customers are recounted identically on every single rescan, and the technique window's gain is recomputed from scratch each time, ignoring that both quantities can be tracked incrementally.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force treats the base total and the technique's gain as one combined recomputation. Instead, compute the base total (sum of customers where grumpy = 0) exactly once. Then slide a fixed-size window of length minutes across the array, tracking only the sum of customers where grumpy = 1 within it (the "extra gain" this window placement would rescue). Sliding this window costs O(1) per shift, since only one element leaves and one enters at a time.

Compute the base total once. Build an initial window of size minutes, summing customers[i] where grumpy[i] = 1. Then slide the window one position at a time: add the entering minute's gain if grumpy there is 1, subtract the leaving minute's gain if grumpy there was 1, and track the maximum gain seen. The final answer is the base total plus this maximum gain.

---

## 9. Optimized Solution

Compute the fixed base total once, then slide a fixed-size window of length minutes, tracking only the rescuable gain from grumpy minutes inside it.

### Dry run for customers = [1,0,1,2,1,1,7,5], grumpy = [0,1,0,1,0,1,0,1], minutes = 3

| Step | windowGain | Detail | Best gain so far |
|---|---|---|---|
| Base total (grumpy=0 minutes: indices 0,2,4,6) | - | 1+1+1+7 = 10 | (fixed, added at the end) |
| Initial window [0,2]: customers 1,0,1 with grumpy 0,1,0 | 0 | Only index 1 is grumpy, but customers[1]=0, so gain is 0 | 0 |
| Slide to [1,3]: enter index 3 (grumpy=1, customers=2); leave index 0 (grumpy=0, no change) | 2 | windowGain = 0 + 2 = 2 | 2 |
| Slide to [2,4]: enter index 4 (grumpy=0, no change); leave index 1 (grumpy=1, customers=0) | 2 | windowGain = 2 + 0 - 0 = 2 | 2 |
| Slide to [3,5]: enter index 5 (grumpy=1, customers=1); leave index 2 (grumpy=0, no change) | 3 | windowGain = 2 + 1 = 3 | 3 |
| Slide to [4,6]: enter index 6 (grumpy=0, no change); leave index 3 (grumpy=1, customers=2) | 1 | windowGain = 3 - 2 = 1 | 3 |
| Slide to [5,7]: enter index 7 (grumpy=1, customers=5); leave index 4 (grumpy=0, no change) | 6 | windowGain = 1 + 5 = 6 | 6 |

> **Final answer**
> 
> base total (10) + best gain (6) = 16, matching the expected answer.

**python**

```python
def max_satisfied(customers, grumpy, minutes):
    base = sum(c for c, g in zip(customers, grumpy) if g == 0)              # customers already satisfied without any technique
    window_gain = sum(customers[i] for i in range(minutes) if grumpy[i] == 1)
    best_gain = window_gain
    for right in range(minutes, len(customers)):
        if grumpy[right] == 1:
            window_gain += customers[right]                                 # this grumpy minute enters the technique window
        leave = right - minutes
        if grumpy[leave] == 1:
            window_gain -= customers[leave]                                 # this grumpy minute leaves the technique window
        best_gain = max(best_gain, window_gain)
    return base + best_gain


if __name__ == "__main__":
    print(max_satisfied([1, 0, 1, 2, 1, 1, 7, 5], [0, 1, 0, 1, 0, 1, 0, 1], 3))
```

**java**

```java
import java.util.*;

public class Main {
    int maxSatisfied(int[] customers, int[] grumpy, int minutes) {
        int base = 0;
        for (int i = 0; i < customers.length; i++) if (grumpy[i] == 0) base += customers[i];   // already satisfied without any technique
        int windowGain = 0;
        for (int i = 0; i < minutes; i++) if (grumpy[i] == 1) windowGain += customers[i];
        int bestGain = windowGain;
        for (int right = minutes; right < customers.length; right++) {
            if (grumpy[right] == 1) windowGain += customers[right];                             // this grumpy minute enters the technique window
            int leave = right - minutes;
            if (grumpy[leave] == 1) windowGain -= customers[leave];                             // this grumpy minute leaves the technique window
            bestGain = Math.max(bestGain, windowGain);
        }
        return base + bestGain;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxSatisfied(new int[]{1, 0, 1, 2, 1, 1, 7, 5}, new int[]{0, 1, 0, 1, 0, 1, 0, 1}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxSatisfied(vector<int>& customers, vector<int>& grumpy, int minutes) {
    int base = 0;
    for (int i = 0; i < (int)customers.size(); i++) if (grumpy[i] == 0) base += customers[i];   // already satisfied without any technique
    int windowGain = 0;
    for (int i = 0; i < minutes; i++) if (grumpy[i] == 1) windowGain += customers[i];
    int bestGain = windowGain;
    for (int right = minutes; right < (int)customers.size(); right++) {
        if (grumpy[right] == 1) windowGain += customers[right];                                   // this grumpy minute enters the technique window
        int leave = right - minutes;
        if (grumpy[leave] == 1) windowGain -= customers[leave];                                   // this grumpy minute leaves the technique window
        bestGain = max(bestGain, windowGain);
    }
    return base + bestGain;
}

int main() {
    vector<int> customers = {1, 0, 1, 2, 1, 1, 7, 5};
    vector<int> grumpy = {0, 1, 0, 1, 0, 1, 0, 1};
    cout << maxSatisfied(customers, grumpy, 3) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to compute the base total plus one pass to slide the fixed-size window.  
> **Space:** O(1) extra.

### Why This Works

The base total counts every customer who is satisfied no matter where the technique is placed, so it can be computed once and set aside. The technique can only ever add value during grumpy minutes, and since it covers a fixed length, sliding a fixed-size window and tracking the sum of rescuable customers within it directly finds the single best placement.

| Case | What happens |
|---|---|
| Minute is not grumpy | Already counted in the base total; ignored by the window |
| Minute is grumpy | Counted only if it falls inside the current technique window position |

### Code walkthrough

- base is computed independently of the window, in a single pass over the whole array.
- The initial window is built explicitly over the first minutes elements before the sliding loop begins.
- Each slide step adds exactly one entering element's gain and removes exactly one leaving element's gain, keeping the update O(1) per shift.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rescan whole day per placement) | O(n squared) | O(1) extra | Both the base total and the window gain are recomputed from scratch for every placement |
| Optimized (base total + fixed-size sliding window) | O(n) | O(1) extra | The base total is computed once; the window slides in O(1) per shift |

---

## 11. Key Takeaways

Splitting the total into an unconditionally-fixed base and a placement-dependent "extra gain" turns this into a standard fixed-size sliding window problem.

### Common mistakes

- Recomputing the entire day's total for every technique placement instead of separating the fixed base total out first.
- Forgetting that a minute already counted in the base total (grumpy = 0) must not also be added again by the window.
- Off-by-one errors in the window's leaving index, since it must be exactly minutes positions behind the entering index.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| grumpy is all zeros | The answer equals the base total alone, since there's nothing left for the technique to rescue |
| minutes equals the full array length | The entire day becomes the technique window, and the answer is the sum of all of customers |
| grumpy is all ones | The base total is 0, and the answer is exactly the best minutes-length window sum of customers |

### Interview tips

- Explicitly state the base-plus-gain decomposition before writing any code, since it's the key structural insight the interviewer is checking for.

> **If The Interviewer Says This, Think This**
> 
> "A one-time technique/upgrade/boost lasting a fixed number of consecutive units, applied to maximize a total" points toward separating a fixed base total from a fixed-size sliding window search for the best placement.

### Interview Follow-up Questions

- How would you also report which minute the technique should start at? Track the starting index at the moment bestGain is updated, alongside the gain value itself.
- What if the technique could be used more than once, non-overlapping? This becomes a more general DP over "best k non-overlapping fixed windows", extending well beyond a single sliding window pass.
- What if the technique's duration were itself variable, up to some maximum? This would shift the problem back toward a variable-size sliding window, similar to Minimum Size Subarray Sum.

### Pattern Connections

- A fixed-size sliding window problem, sharing its grow-once-then-slide shape with Maximum Average Subarray I and Maximum Sum of Distinct Subarrays With Length K, but tracking a conditional "gain" rather than a raw sum.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (base total + fixed-size sliding window): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window applied to a derived "gain" value, alongside a precomputed fixed base total
- **Core Idea:** Already-happy customers count regardless of the technique; slide a fixed-size window to find the best grumpy stretch to rescue
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** The answer decomposes into an unconditional base total plus the best fixed-length window of rescuable customers
- **Interview Difficulty:** Medium
- **One-line memory trick:** Base total plus the best fixed-size window of grumpy-minute gains

---

# Practice in the code editor

## Problem

There is a bookstore owner that has a store open for n minutes. You are given an integer array customers of length n where customers[i] is the number of the customers that enter the store at the start of the ith minute and all those customers leave after the end of that minute.

During certain minutes, the bookstore owner is grumpy. You are given a binary array grumpy where grumpy[i] is 1 if the bookstore owner is grumpy during the ith minute, and is 0 otherwise.

When the bookstore owner is grumpy, the customers entering during that minute are not satisfied. Otherwise, they are satisfied.

The bookstore owner knows a secret technique to remain not grumpy for minutes consecutive minutes, but this technique can only be used once.

Return the maximum number of customers that can be satisfied throughout the day.

Input format: the first line contains two integers n and minutes separated by a space. The second line contains the n values of customers. The third line contains the n values of grumpy (each 0 or 1).

Output format: print a single integer, the maximum number of satisfied customers.

## Examples

**Example 1**

```
Input:  customers = [1,0,1,2,1,1,7,5], grumpy = [0,1,0,1,0,1,0,1], minutes = 3
Output: 16
```

The bookstore owner keeps themselves not grumpy for the last 3 minutes. The maximum number of customers that can be satisfied = 1 + 1 + 1 + 1 + 7 + 5 = 16.
**Example 2**

```
Input:  customers = [1], grumpy = [0], minutes = 1
Output: 1
```

The owner is never grumpy, so the single customer is satisfied.

## Constraints

- `n == customers.length == grumpy.length`
- `1 <= minutes <= n <= 2 * 10^4`
- `0 <= customers[i] <= 1000`
- `grumpy[i] is either 0 or 1`

## Hints

<details><summary>Hint 1</summary>

Customers arriving when grumpy[i] = 0 are already satisfied regardless of the technique; sum these once as a fixed base total.

</details>

<details><summary>Hint 2</summary>

The technique only ever helps during grumpy minutes, and it covers a fixed length of exactly `minutes` minutes.

</details>

<details><summary>Hint 3</summary>

Slide a fixed-size window of length minutes across the array, tracking the sum of customers where grumpy = 1 inside it, and add the best such sum to the base total.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, minutes;
    cin >> n >> minutes;
    vector<int> customers(n), grumpy(n);
    for (int i = 0; i < n; i++) cin >> customers[i];
    for (int i = 0; i < n; i++) cin >> grumpy[i];

    // Write your solution here.
    // Print the maximum number of customers satisfiable using the
    // technique at most once, for exactly "minutes" consecutive minutes.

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
        int minutes = sc.nextInt();
        int[] customers = new int[n];
        int[] grumpy = new int[n];
        for (int i = 0; i < n; i++) customers[i] = sc.nextInt();
        for (int i = 0; i < n; i++) grumpy[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum number of customers satisfiable using the
        // technique at most once, for exactly "minutes" consecutive minutes.
    }
}

```

**python**

```python
def main():
    n, minutes = map(int, input().split())
    customers = list(map(int, input().split()))
    grumpy = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum number of customers satisfiable using the
    # technique at most once, for exactly "minutes" consecutive minutes.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, minutes] = data[0].split(' ').map(Number);
const customers = data[1].split(' ').map(Number);
const grumpy = data[2].split(' ').map(Number);

// Write your solution here.
// Print the maximum number of customers satisfiable using the
// technique at most once, for exactly "minutes" consecutive minutes.

```

## Sample test cases

**Test 1**

Input:

```
8 3
1 0 1 2 1 1 7 5
0 1 0 1 0 1 0 1
```

Expected output:

```
16
```
**Test 2**

Input:

```
1 1
1
0
```

Expected output:

```
1
```

