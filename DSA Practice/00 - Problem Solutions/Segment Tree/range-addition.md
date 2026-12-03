# Range Addition

Difficulty: **Beginner** · Level 1 · 10 min read · Tags: prefix-sum, array · Category: Segment Tree

> Brute force to optimized: touching every position in a range for every update versus a difference array that marks only the two endpoints, reconstructed with one prefix-sum sweep.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/range-addition  
Code editor: https://algorithmxlr8.io/solve-dsa/range-addition

## 1. Problem Statement

**Problem Summary:** Given an integer length and a list of update operations, each of the form [start, end, inc], build an array of size length, initialized to all zeros, and for each update, add inc to every element from index start to index end, inclusive. Return the final array after applying every update.

![](../images/range-addition/1785401566621-389793809.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | length, updates (a list of [start, end, inc] triples) |
| Output | The final array after applying every range increment |
| Goal | Apply every update without touching every position in its range individually |
| Constraints | 1 <= length <= 100000; 0 <= start <= end < length; updates.length <= 10000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every update affects an entire contiguous RANGE by the same amount | A difference array, marking only the two endpoints of each range instead of every position in it |
| The final array is only needed once, after all updates are applied | One final prefix-sum pass reconstructs every individual value from the difference marks |

---

## 3. Understand the Problem

Starting from an all-zero array of the given length, apply every [start, end, inc] update by adding inc to each position from start to end, and return the resulting array once every update has been applied.

> **Analogy: Recording Deposits and Withdrawals Instead of Updating Every Day's Balance**
> 
> Picture a bank balance that changes by a fixed amount over a range of days. Instead of walking through every day in the range and updating its balance individually, it is far faster to just note "add this amount starting on this day" and "undo it right after the range ends," then sweep through once at the very end to compute every day's actual balance.

![](../images/range-addition/1785401568505-784233993.png)

*Mark the start and just-past-the-end; a running sum reconstructs every increment*

---

## 4. Understand with Examples

### Example: length = 5, updates = [[1,3,2],[2,4,3],[0,2,-2]]

Applying [1,3,2] adds 2 to indices 1-3; applying [2,4,3] adds 3 to indices 2-4; applying [0,2,-2] adds -2 to indices 0-2. The final array is [-2, 0, 3, 5, 3].

---

## 5. How Should We Think?

Before applying each update by walking through its entire range, notice that a range update can be represented by just two marks, at its start and just past its end.

> 💡 **Building the Intuition**
> 
> Observation 1: Adding inc to every position from start to end is the same as saying "the running total increases by inc starting at start, and decreases back by inc starting right after end."  
>   
> Observation 2: Recording just those two marks, +inc at start and -inc at end plus 1, for every update, takes O(1) per update instead of O(range length).  
>   
> Observation 3: After every update has been recorded as marks, a single left-to-right running sum over those marks reconstructs the exact final value at every position.  
>   
> Observation 4: This is the classic difference array technique: represent range updates as point marks, then recover the actual array with one final prefix-sum pass.

This leads directly to marking only the two endpoints of each update in a difference array, then reconstructing the final array with a single prefix-sum sweep.

---

## 6. Brute Force Solution

For every update, walk through its entire range directly, adding inc to each position.

### Step by step algorithm

- Initialize an array of the given length to all zeros.
- For every update [start, end, inc], add inc to every position from start to end.
- Return the array after every update has been applied.

![](../images/range-addition/1785401569939-333938836.png)

*Brute force flow: touch every position in a range, for every update*

**python**

```python
def get_modified_array(length, updates):
    result = [0] * length
    for start, end, inc in updates:
        for i in range(start, end + 1):        # touch every position in the range
            result[i] += inc
    return result
```

**java**

```java
public class Main {
    static int[] getModifiedArray(int length, int[][] updates) {
        int[] result = new int[length];
        for (int[] u : updates) {
            for (int i = u[0]; i <= u[1]; i++) {     // touch every position in the range
                result[i] += u[2];
            }
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> getModifiedArray(int length, vector<vector<int>>& updates) {
    vector<int> result(length, 0);
    for (auto& u : updates) {
        for (int i = u[0]; i <= u[1]; i++) {        // touch every position in the range
            result[i] += u[2];
        }
    }
    return result;
}
```

### Why the code is written this way

- Every update is applied fully and immediately, touching every position in its range one at a time.
- The array is always in its fully up-to-date state after each update, at the cost of repeated work across overlapping ranges.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(length times updates.length) in the worst case, each update potentially touching the entire array.  
> **Space:** O(length) for the result array.

**Limitation:** touching every single position in a range is unnecessary work, since only the START and END of each update actually change the "rate" of accumulation, everything strictly between behaves identically until the next boundary.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why touching every position is wasteful: a range update only changes behavior at exactly two points, where it starts, and right after where it ends; every position strictly inside the range experiences the exact same net effect.  
>   
> What can represent that instead: a difference array, where diff[start] += inc records "the running total goes up by inc from here," and diff[end plus 1] -= inc records "and back down, right after the range ends."  
>   
> How is the true array recovered: a single left-to-right running sum over the difference array reconstructs the exact value at every position, since the running sum naturally reflects however many active increments are "in effect" at that point.  
>   
> The core idea: record each update as two O(1) marks in a difference array, then recover the final array with one prefix-sum pass at the very end.

For every update [start, end, inc], add inc to diff[start] and subtract inc from diff[end plus 1] in a difference array one longer than the result. Then sweep left to right, maintaining a running sum, and assign that running sum as the value at each position, in one single pass.

---

## 9. Optimized Solution

### Dry run for length = 5, updates = [[1,3,2],[2,4,3],[0,2,-2]]

| Update | Marks recorded |
|---|---|
| [1,3,2] | diff[1] += 2, diff[4] -= 2 |
| [2,4,3] | diff[2] += 3, diff[5] -= 3 (out of bounds, harmlessly ignored or sized for) |
| [0,2,-2] | diff[0] += -2, diff[3] -= -2 |

![](../images/range-addition/1785401571365-947676114.png)

*Optimized flow: mark endpoints in O(1), reconstruct with one prefix-sum pass*

**python**

```python
def get_modified_array(length, updates):
    diff = [0] * (length + 1)
    for start, end, inc in updates:
        diff[start] += inc                 # increment begins here
        diff[end + 1] -= inc                # and is cancelled right after the range

    result = [0] * length
    running = 0
    for i in range(length):
        running += diff[i]                  # one sweep reconstructs the true value
        result[i] = running
    return result
```

**java**

```java
public class Main {
    static int[] getModifiedArray(int length, int[][] updates) {
        int[] diff = new int[length + 1];
        for (int[] u : updates) {
            diff[u[0]] += u[2];                  // increment begins here
            diff[u[1] + 1] -= u[2];              // and is cancelled right after the range
        }
        int[] result = new int[length];
        int running = 0;
        for (int i = 0; i < length; i++) {
            running += diff[i];                   // one sweep reconstructs the true value
            result[i] = running;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> getModifiedArray(int length, vector<vector<int>>& updates) {
    vector<int> diff(length + 1, 0);
    for (auto& u : updates) {
        diff[u[0]] += u[2];                       // increment begins here
        diff[u[1] + 1] -= u[2];                   // and is cancelled right after the range
    }
    vector<int> result(length, 0);
    int running = 0;
    for (int i = 0; i < length; i++) {
        running += diff[i];                        // one sweep reconstructs the true value
        result[i] = running;
    }
    return result;
}
```

### Why This Works

Recording +inc at start and -inc at end plus 1 means that a running sum swept left to right will include inc at every position from start to end, and stop including it exactly at end plus 1, precisely matching what the range update was meant to do. Since this holds for every update independently, and their effects simply add together, one running sum over the combined difference array reconstructs the true final array in a single pass.

> **Time and Space Complexity**
> 
> **Time:** O(length plus updates.length), O(1) per update to record its marks, plus one linear sweep to build the result.  
> **Space:** O(length) for the difference array and result.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (touch every position per update) | O(length times updates.length) | O(length) | Correct, but slow when ranges are large or numerous. |
| Optimized (difference array plus one prefix-sum sweep) | O(length plus updates.length) | O(length) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Range Addition is the textbook use case for the difference array technique: representing a range update with two O(1) marks, then recovering every actual value with a single final prefix-sum sweep, instead of touching every position for every update.

### Common Mistakes

- Forgetting to place the cancelling mark at end PLUS ONE, not at end itself, which would cut the range one position short.
- Sizing the difference array too small to hold the end-plus-one mark when end is the last valid index.
- Applying updates directly to the result array instead of recording them as marks first.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No updates at all | The result is all zeros. |
| Overlapping updates on the same range | Their effects simply add together in the running sum. |

### Interview Tips

Explaining the difference array as "the running total changes rate exactly at a range's boundaries" is the clearest way to justify why only two marks per update are needed.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid touching every position in a range"**, think: a difference array, marking only where an update starts and where it ends.

### Interview Follow-up Questions

- How would you support QUERYING an individual position's value between updates, without recomputing the whole array?
- How does this same technique extend to Corporate Flight Bookings, a nearly identical range-update problem?

### Pattern Connections

- Corporate Flight Bookings, which uses the exact same difference array technique.
- Any "apply many range updates, read the final array once" problem, the difference array's natural use case.

> **Complexity Summary**
> 
> The brute force runs in O(length times updates.length) time; the optimized difference array approach runs in O(length plus updates.length) time. Both use O(length) space.

---

## 12. Final Summary

- **Pattern:** the difference array technique, marking range update boundaries in O(1) and reconstructing the final array with one prefix-sum sweep.
- **Core Idea:** a range update only changes behavior at its two boundaries; marking +inc at the start and -inc just after the end lets a single running sum reproduce every individual value.
- **Time:** O(length times updates.length) for the brute force, O(length plus updates.length) for the optimized approach.
- **Space:** O(length) for both.
- **Most Important Observation:** range updates only need to be recorded at their boundaries; everything in between is reconstructed automatically by a running sum.
- **Interview Difficulty:** the difference array technique is simple once seen, and reused across many range-update problems.
- **One line memory trick:** mark the start and just-past-the-end, then one prefix sum sweep rebuilds everything.

---

# Practice in the code editor

## Problem

You are given an integer length and an array updates where updates[i] = [startIdx_i, endIdx_i, inc_i].

You have an array arr of length length with all zeros, and you have some operation to apply on arr. In the ith operation, you should increment all the elements arr[startIdx_i], arr[startIdx_i + 1], ..., arr[endIdx_i] by inc_i.

Return arr after applying all the updates.

Notes:
- Indices start at 0 and both ends of every range are inclusive.
- inc_i can be negative, so values in arr can become negative.
- updates can be empty, in which case arr stays all zeros.
- Applying each update element by element can take O(length * updates.length) time. A difference array (add inc at startIdx and subtract it at endIdx + 1, then take prefix sums) does the whole job in O(length + updates.length).

Input format: the first line contains two integers: length and u, the number of updates. Each of the next u lines contains three integers startIdx, endIdx and inc for one update. When u is 0 there are no update lines.

Output format: print the final array arr on one line, its length values separated by single spaces.

## Examples

**Example 1**

```
Input:  length = 5, updates = [[1,3,2],[2,4,3],[0,2,-2]]
Output: [-2,0,3,5,3]
```

arr starts as [0,0,0,0,0]. After [1,3,2] it is [0,2,2,2,0]. After [2,4,3] it is [0,2,5,5,3]. After [0,2,-2] it is [-2,0,3,5,3].
**Example 2**

```
Input:  length = 3, updates = []
Output: [0,0,0]
```

There are no updates, so the array of length 3 stays all zeros.

## Constraints

- `1 <= length <= 10^5`
- `0 <= updates.length <= 10^4`
- `0 <= startIdx_i <= endIdx_i < length`
- `-1000 <= inc_i <= 1000`

## Hints

<details><summary>Hint 1</summary>

Represent each update with two marks in a difference array: +inc at start, -inc at end + 1.

</details>

<details><summary>Hint 2</summary>

A single left-to-right running sum over the difference array reconstructs the true value at every position.

</details>

<details><summary>Hint 3</summary>

No position needs to be touched more than once per update.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int length, q;
    cin >> length >> q;
    vector<array<int,3>> updates(q);
    for (auto& u : updates) cin >> u[0] >> u[1] >> u[2];

    // Write your solution here.
    // Print the final array, space-separated.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int length = sc.nextInt(), q = sc.nextInt();
        int[][] updates = new int[q][3];
        for (int i = 0; i < q; i++) {
            updates[i][0] = sc.nextInt();
            updates[i][1] = sc.nextInt();
            updates[i][2] = sc.nextInt();
        }

        // Write your solution here.
        // Print the final array, space-separated.
    }
}

```

**python**

```python
def main():
    length, q = map(int, input().split())
    updates = [list(map(int, input().split())) for _ in range(q)]

    # Write your solution here.
    # Print the final array, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [length, q] = data[0].split(/\s+/).map(Number);
const updates = [];
for (let i = 1; i <= q; i++) updates.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print the final array, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
5 3
1 3 2
2 4 3
0 2 -2
```

Expected output:

```
-2 0 3 5 3
```

