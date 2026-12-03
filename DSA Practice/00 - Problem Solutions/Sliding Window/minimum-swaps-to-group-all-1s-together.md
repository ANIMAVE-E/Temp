# Minimum Swaps to Group All 1's Together

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: sliding-window, array · Category: Sliding Window

> Brute force to optimized: recounting zeros from scratch for every candidate window versus a fixed-size sliding window that adjusts the zero count incrementally.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-swaps-to-group-all-1s-together  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-swaps-to-group-all-1s-together

## 1. Problem Statement

**Problem Summary:** Given a binary array data, return the minimum number of swaps required to group all 1s present in the array together, in any one contiguous block, using swaps between any two elements.

![](../images/minimum-swaps-to-group-all-1s-together/1785400388014-994072566.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | data, a binary array |
| Output | The minimum number of swaps needed to group every 1 into one contiguous block |
| Goal | Find this without simulating actual swaps |
| Constraints | 1 <= data.length <= 100000; data[i] is 0 or 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The final block of 1s has a FIXED size, the total count of 1s in the array | A fixed-size sliding window, sized exactly to the number of 1s |
| A swap is needed for every 0 sitting inside the eventual block | Minimizing the zero count inside a sliding window of that fixed size |

---

## 3. Understand the Problem

Count the total number of 1s in data, call it k. The 1s will eventually occupy some contiguous block of k positions. Any 0 currently sitting inside that block needs one swap (with a 1 currently outside it) to be moved out. Find the block of size k with the fewest 0s, since that block needs the fewest swaps.

> **Analogy: Consolidating Scattered Coins Into One Pile of a Known Size**
> 
> Picture coins scattered among empty spaces in a row, and knowing in advance exactly how large the final coin pile must be (the total number of coins). Sliding a window of exactly that size across the row and counting the empty spaces inside it reveals how many coins from outside would need to be swapped in to fill it.

![](../images/minimum-swaps-to-group-all-1s-together/1785400389707-125420556.png)

*A window sized to the total count of 1s; every zero inside it costs one swap*

---

## 4. Understand with Examples

### Example: data = [1,0,1,0,1]

There are 3 ones total. The windows of size 3 are [1,0,1] (1 zero), [0,1,0] (2 zeros), and [1,0,1] (1 zero); the minimum is 1 swap.

### Example: data = [0,0,0,1,0]

There is only 1 one total. A window of size 1 can be placed directly on that single 1, containing 0 zeros, so 0 swaps are needed.

### Edge case: data contains no 1s, or is entirely 1s

When there are no 1s to group, or every element is already a 1, 0 swaps are needed.

---

## 5. How Should We Think?

Before trying to simulate swaps directly, notice that grouping the 1s together is equivalent to choosing where a fixed-size block should sit.

> 💡 **Building the Intuition**
> 
> Observation 1: However the 1s end up grouped, that final block occupies exactly k contiguous positions, where k is the total count of 1s, since no 1s are created or destroyed.  
>   
> Observation 2: For any candidate block of size k, every 0 currently inside it must be swapped out for a 1 currently outside it, one swap per zero, and this is exactly achievable (a 1 outside always exists to trade with a 0 inside, since the total 1 count matches the block size).  
>   
> Observation 3: So the number of swaps needed for a given block position exactly equals the number of zeros currently sitting inside it.  
>   
> Observation 4: Trying every possible block position and taking the one with the fewest zeros gives the true minimum swap count.

This reduces the problem to: slide a window of size k (the total count of 1s) across the array, and find the position with the fewest zeros inside it.

---

## 6. Brute Force Solution

Count the total ones k, then for every possible window of size k, count the zeros inside it directly, and track the minimum.

### Step by step algorithm

- Count k, the total number of 1s in data.
- For every starting index i from 0 to data.length minus k, count the zeros in data[i .. i+k-1] directly.
- Track the minimum zero count seen across every window.

![](../images/minimum-swaps-to-group-all-1s-together/1785400391158-434450351.png)

*Brute force flow: recount zeros from scratch for every window*

**python**

```python
def min_swaps(data):
    k = sum(data)
    if k == 0 or k == len(data):
        return 0
    best = float('inf')
    for i in range(len(data) - k + 1):
        zeros = sum(1 for x in data[i:i + k] if x == 0)   # recount every single window
        best = min(best, zeros)
    return best
```

**java**

```java
public class Main {
    static int minSwaps(int[] data) {
        int n = data.length, k = 0;
        for (int x : data) k += x;
        if (k == 0 || k == n) return 0;
        int best = Integer.MAX_VALUE;
        for (int i = 0; i + k <= n; i++) {
            int zeros = 0;
            for (int j = i; j < i + k; j++) if (data[j] == 0) zeros++;  // recount every single window
            best = Math.min(best, zeros);
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSwaps(vector<int>& data) {
    int n = data.size(), k = 0;
    for (int x : data) k += x;
    if (k == 0 || k == n) return 0;
    int best = INT_MAX;
    for (int i = 0; i + k <= n; i++) {
        int zeros = 0;
        for (int j = i; j < i + k; j++) if (data[j] == 0) zeros++;   // recount every single window
        best = min(best, zeros);
    }
    return best;
}
```

### Why the code is written this way

- k is computed once, up front, since it fixes the required window size for every candidate block.
- Every candidate window is scanned independently, with no memory carried from the previous window.

---

## 7. Analyze the Brute Force

### Dry run for data = [1,0,1,0,1] (k = 3)

| Window | Zeros |
|---|---|
| [1,0,1] | 1 |
| [0,1,0] | 2 |
| [1,0,1] | 1 |

> **Time and Space Complexity**
> 
> **Time:** O(n times k), recounting k elements for each of roughly n windows.  
> **Space:** O(1).

**Limitation:** neighboring windows overlap in all but one element, so recounting every window from scratch repeats almost all of the previous window's work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why recounting is wasteful: sliding the window by one position only changes one element on each end, the rest of the window is identical.  
>   
> What update is actually needed: add 1 to the zero count if the newly entering element is a 0, subtract 1 if the element just leaving the window was a 0.  
>   
> The core idea: count zeros in the first window once, then slide and adjust in O(1) per step, tracking the minimum seen.

Count the zeros in the first window of size k directly. Then slide the window forward one position at a time, adding 1 to the zero count if the entering element is a 0, and subtracting 1 if the leaving element was a 0, tracking the minimum zero count seen.

---

## 9. Optimized Solution

### Dry run for data = [1,0,1,0,1] (k = 3)

| Step | Entering | Leaving | Zero count |
|---|---|---|---|
| Initial window [1,0,1] | - | - | 1 |
| Slide to [0,1,0] | data[3]=0 (+1) | data[0]=1 (no change) | 2 |
| Slide to [1,0,1] | data[4]=1 (no change) | data[1]=0 (-1) | 1 |

![](../images/minimum-swaps-to-group-all-1s-together/1785400392739-316631093.png)

*Optimized flow: adjust the zero count by exactly the entering and leaving elements*

**python**

```python
def min_swaps(data):
    n = len(data)
    k = sum(data)
    if k == 0 or k == n:
        return 0
    zeros = data[:k].count(0)          # first window, counted once
    best = zeros
    for i in range(k, n):
        if data[i] == 0:
            zeros += 1                   # entering element
        if data[i - k] == 0:
            zeros -= 1                   # leaving element
        best = min(best, zeros)
    return best
```

**java**

```java
public class Main {
    static int minSwaps(int[] data) {
        int n = data.length, k = 0;
        for (int x : data) k += x;
        if (k == 0 || k == n) return 0;
        int zeros = 0;
        for (int i = 0; i < k; i++) if (data[i] == 0) zeros++;   // first window, counted once
        int best = zeros;
        for (int i = k; i < n; i++) {
            if (data[i] == 0) zeros++;         // entering element
            if (data[i - k] == 0) zeros--;     // leaving element
            best = Math.min(best, zeros);
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minSwaps(vector<int>& data) {
    int n = data.size(), k = 0;
    for (int x : data) k += x;
    if (k == 0 || k == n) return 0;
    int zeros = 0;
    for (int i = 0; i < k; i++) if (data[i] == 0) zeros++;   // first window, counted once
    int best = zeros;
    for (int i = k; i < n; i++) {
        if (data[i] == 0) zeros++;              // entering element
        if (data[i - k] == 0) zeros--;          // leaving element
        best = min(best, zeros);
    }
    return best;
}
```

### Why This Works

Since sliding the window by one position always changes exactly one element on each end, adjusting the zero count by just those two elements always produces the exact zero count for the new window, matching a full recount without ever repeating the shared work.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass across the array.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recount every window) | O(n times k) | O(1) | Correct, but repeats shared work across overlapping windows. |
| Optimized (fixed-size sliding window) | O(n) | O(1) | The expected answer. |

---

## 11. Key Takeaways

The key insight is realizing the final grouped block has a fixed, known size (the total count of 1s), which turns "minimum swaps" into "minimum zeros in a fixed-size window," a direct fixed-size sliding window problem.

### Common Mistakes

- Trying to simulate actual swaps instead of recognizing the problem reduces to counting zeros in a window.
- Forgetting the early exit when there are no 1s, or the array is entirely 1s, both need 0 swaps.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All zeros | 0 swaps, there are no 1s to group. |
| All ones | 0 swaps, already one contiguous block. |

### Interview Tips

Explaining why the swap count for a candidate block equals exactly its zero count, since a 1 outside the block is always available to trade for each zero inside it, is the key justification to state clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do swaps relate to a window"**, think: the final block has a fixed size, the total count of 1s, and each zero inside a candidate block costs one swap.

### Interview Follow-up Questions

- How would this change if the array were circular, allowing the block to wrap around the end?
- Why is one swap always sufficient to move a 1 into a zero's position inside the window?

### Pattern Connections

- Fixed-size sliding window problems in general, where a running count is maintained incrementally rather than recomputed.
- The circular variant of this same problem, which extends the window to wrap around the array.

> **Complexity Summary**
> 
> The brute force runs in O(n times k) time; the optimized sliding window runs in O(n) time. Both use O(1) space.

---

## 12. Final Summary

- **Pattern:** fixed-size sliding window, sized to the total count of 1s, minimizing the zeros inside it.
- **Core Idea:** the minimum swap count for a candidate block equals its zero count, so slide a window of that fixed size and find the minimum.
- **Time:** O(n times k) for the brute force, O(n) for the optimized sliding window.
- **Space:** O(1) for both.
- **Most Important Observation:** the eventual block of grouped 1s always has a fixed, known size, the total count of 1s.
- **Interview Difficulty:** straightforward once the swap-to-window reduction is recognized.
- **One line memory trick:** slide a window sized to the ones count, minimize the zeros inside it.

---

# Practice in the code editor

## Problem

Given a binary array data, return the minimum number of swaps required to group all 1's present in the array together in any place in the array.

A swap exchanges the values at any two positions of the array; the two positions do not need to be adjacent. After the swaps, all the 1's must occupy one contiguous block of positions, and that block may start at any index.

If the array contains k ones in total, the final block has length exactly k. Every 0 that lies inside the chosen block must be swapped with a 1 from outside it, so the answer equals the smallest number of 0's in any window of length k. If the array contains no 1's or only a single 1, they are already grouped and the answer is 0.

Input format: The first line contains an integer n, the length of data. The second line contains n space-separated values, each 0 or 1.

Output format: Print a single integer: the minimum number of swaps needed to group all the 1's together.

## Examples

**Example 1**

```
Input:  data = [1,0,1,0,1]
Output: 1
```

There are 3 ways to group all 1's together: [1,1,1,0,0] using 1 swap, [0,1,1,1,0] using 2 swaps, and [0,0,1,1,1] using 1 swap. The minimum is 1.
**Example 2**

```
Input:  data = [0,0,0,1,0]
Output: 0
```

Since there is only one 1 in the array, it is already grouped and no swaps are needed.
**Example 3**

```
Input:  data = [1,0,1,0,1,0,0,1,1,0,1]
Output: 3
```

There are 6 ones, so the block has length 6. The best window of length 6 contains three 0's, so 3 swaps are needed. One possible result is [0,0,0,0,0,1,1,1,1,1,1].

## Constraints

- `1 <= data.length <= 10^5`
- `data[i] is either 0 or 1`

## Hints

<details><summary>Hint 1</summary>

The final grouped state is always some fixed-size contiguous window, sized to the total count of 1s.

</details>

<details><summary>Hint 2</summary>

For any candidate window of that size, every zero inside it needs exactly one swap with a 1 from outside; the swap count equals the window's zero count.

</details>

<details><summary>Hint 3</summary>

Slide a fixed-size window of that size across the array, tracking the maximum count of 1s captured, and subtract it from the total to get the minimum swaps.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> data(n);
    for (int i = 0; i < n; i++) cin >> data[i];

    // Write your solution here.
    // Print the minimum number of swaps needed to group all the 1s in
    // data together into one contiguous stretch.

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
        int[] data = new int[n];
        for (int i = 0; i < n; i++) data[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum number of swaps needed to group all the 1s in
        // data together into one contiguous stretch.
    }
}

```

**python**

```python
def main():
    n = int(input())
    data = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum number of swaps needed to group all the 1s in
    # data together into one contiguous stretch.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data_ = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data_[0]);
const data = data_[1].split(' ').map(Number);

// Write your solution here.
// Print the minimum number of swaps needed to group all the 1s in
// data together into one contiguous stretch.

```

## Sample test cases

**Test 1**

Input:

```
5
1 0 1 0 1
```

Expected output:

```
1
```
**Test 2**

Input:

```
5
0 0 0 1 0
```

Expected output:

```
0
```
**Test 3**

Input:

```
11
1 0 1 0 1 0 0 1 1 0 1
```

Expected output:

```
3
```

