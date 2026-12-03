# Peak Index in a Mountain Array

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: binary-search, array, divide-and-conquer · Category: Divide And Conquer

> Brute force to optimized: linear scan versus binary search on the local slope direction to find the mountain peak in O(log n).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/peak-index-in-a-mountain-array  
Code editor: https://algorithmxlr8.io/solve-dsa/peak-index-in-a-mountain-array

## 1. Problem Statement

**Problem Summary:** An array arr is a "mountain array" if it strictly increases up to some peak index, then strictly decreases afterward. Given such an array, return the index of the peak element.

![](../images/peak-index-in-a-mountain-array/1785416531820-814223586.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | arr, a mountain array (strictly increasing, then strictly decreasing) |
| Output | The index of the peak (maximum) element |
| Goal | Find the peak in O(log n) time using binary search on the slope direction |
| Constraints | 3 <= arr.length <= 10^5, guaranteed to be a valid mountain array |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A sorted-then-reversed-sorted ("mountain") shape | Binary search on the local slope direction rather than the value itself |
| "Find the peak/turning point" in a unimodal array | Compare arr[mid] to arr[mid+1] to decide which half still contains the peak |

---

## 3. Understand the Problem

The array rises strictly to a single peak, then falls strictly. At any index mid (except the very last), comparing arr[mid] to arr[mid+1] reveals which side of the peak mid is on: if arr[mid] is smaller, the array is still climbing and the peak lies to the right; otherwise, the peak is at mid or to its left.

> **Analogy: Hiking Up and Down a Single Mountain**
> 
> Picture hiking a trail that goes up to one summit and then down the other side, with no smaller bumps along the way. Standing at any point and looking at the very next step tells you immediately whether you are still climbing (summit ahead) or already past it (summit behind or right here).

![](../images/peak-index-in-a-mountain-array/1785416533708-883943560.png)

*Comparing arr[mid] to arr[mid+1] reveals which half still contains the peak*

---

## 4. Understand with Examples

### Example: arr = [0, 1, 0]

Result: index 1 (value 1), the single peak of this mountain array.

---

## 5. How Should We Think?

Before scanning linearly, notice the "strictly increasing then strictly decreasing" shape means the slope direction at any midpoint is a clean binary signal, which is exactly what makes binary search on the slope (not the value) applicable here.

> 💡 **Building the Intuition**
> 
> Observation 1: The array has exactly one peak, and everything to its left is strictly increasing, everything to its right is strictly decreasing.  
>   
> Observation 2: At any index mid, checking whether arr[mid] < arr[mid+1] tells you unambiguously whether mid is still on the increasing side (peak is strictly to the right) or already on the decreasing side or at the peak itself (peak is at mid or to the left).  
>   
> Observation 3: This lets a binary search narrow the search range by half at each step, converging on the peak index in O(log n) instead of scanning linearly.  
>   
> Observation 4: The search invariant "the peak is always within [lo, hi]" is maintained by setting lo = mid+1 when still climbing, and hi = mid when already descending (or at the peak), continuing until lo equals hi.

This leads to a binary search comparing arr[mid] and arr[mid+1] at each step, narrowing the range toward the peak in O(log n) time.

---

## 6. Brute Force Solution

Scan the array from left to right, stopping at the first index where the next element is no longer larger, which is the peak.

### Step by step algorithm

- Start at index 0.
- While the next element is strictly larger than the current one, move forward.
- Stop and return the current index once the array stops increasing.

**python**

```python
def peak_index_in_mountain_array_brute(arr):
    i = 0
    while i + 1 < len(arr) and arr[i] < arr[i + 1]:      # scan while still climbing
        i += 1
    return i
```

**java**

```java
public class Main {
    static int peakIndexInMountainArrayBrute(int[] arr) {
        int i = 0;
        while (i + 1 < arr.length && arr[i] < arr[i + 1]) i++;  // scan while still climbing
        return i;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int peakIndexInMountainArrayBrute(vector<int>& arr) {
    int i = 0;
    while (i + 1 < (int)arr.size() && arr[i] < arr[i + 1]) i++;  // scan while still climbing
    return i;
}
```

### Why the code is written this way

- A simple linear scan directly follows the "climb until you cannot climb anymore" definition of the peak.
- It is correct, but examines up to n elements even though the mountain shape allows a much faster search.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), scanning until the peak is found.  
> **Space:** O(1).

**Limitation:** the strictly-increasing-then-strictly-decreasing shape allows binary search on the slope direction, finding the peak in O(log n) instead of O(n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why linear scanning is unnecessary: at any midpoint, a single comparison (arr[mid] vs arr[mid+1]) definitively tells you which half of the array still contains the peak, discarding the other half entirely.  
>   
> How the search narrows: if arr[mid] < arr[mid+1], the peak must be at some index greater than mid (still climbing), so set lo = mid+1; otherwise, the peak is at mid or to its left, so set hi = mid.  
>   
> Why this converges correctly: the invariant "the peak lies within [lo, hi]" is preserved at every step, and the range strictly shrinks, so when lo equals hi, that shared index is the peak.  
>   
> The core idea: binary search using the LOCAL SLOPE at each midpoint as the deciding signal, rather than comparing against a target value.

Binary search with lo=0, hi=n-1. At each step, compare arr[mid] to arr[mid+1]; move lo to mid+1 if still climbing, otherwise move hi to mid. Stop when lo equals hi.

---

## 9. Optimized Solution

### Dry run for arr = [0, 1, 0]

| lo | hi | mid | arr[mid] vs arr[mid+1] | Action |
|---|---|---|---|---|
| 0 | 2 | 1 | arr[1]=1, arr[2]=0, 1 not < 0 | hi = 1 |
| 0 | 1 | 0 | arr[0]=0, arr[1]=1, 0 < 1 | lo = 1 |
| 1 | 1 | - | lo == hi | return 1 |

![](../images/peak-index-in-a-mountain-array/1785416536931-793681951.png)

*Binary search on the slope direction halves the range every step*

**python**

```python
def peak_index_in_mountain_array(arr):
    lo, hi = 0, len(arr) - 1
    while lo < hi:
        mid = (lo + hi) // 2
        if arr[mid] < arr[mid + 1]:
            lo = mid + 1                 # still climbing, peak is to the right
        else:
            hi = mid                      # already descending (or at peak)
    return lo
```

**java**

```java
public class Main {
    static int peakIndexInMountainArray(int[] arr) {
        int lo = 0, hi = arr.length - 1;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (arr[mid] < arr[mid + 1]) lo = mid + 1;   // still climbing
            else hi = mid;                                 // descending or at peak
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int peakIndexInMountainArray(vector<int>& arr) {
    int lo = 0, hi = arr.size() - 1;
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        if (arr[mid] < arr[mid + 1]) lo = mid + 1;   // still climbing
        else hi = mid;                                 // descending or at peak
    }
    return lo;
}
```

### Why This Works

Because the array strictly increases then strictly decreases with exactly one peak, the comparison arr[mid] < arr[mid+1] is a perfectly reliable signal for which half contains the peak: true means the peak is strictly ahead, false means it is at or before mid. This halves the search space every iteration, converging on the exact peak index in O(log n) steps.

> **Time and Space Complexity**
> 
> **Time:** O(log n), halving the search range each step.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear scan | O(n) | O(1) | Correct, but does not exploit the mountain shape. |
| Binary search on slope direction | O(log n) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Peak Index in a Mountain Array shows how binary search generalizes beyond searching for an exact value: comparing local slope direction at a midpoint can just as validly halve the search space.

### Common Mistakes

- Setting hi = mid - 1 instead of hi = mid when descending, which could skip over the actual peak.
- Comparing arr[mid] to arr[mid-1] instead of arr[mid+1], flipping the direction logic incorrectly.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Peak at the very first or last valid position (arr.length = 3) | Still found correctly by the same binary search logic. |
| A very long mountain array | Still resolved in O(log n) steps, unlike the O(n) linear scan. |

### Interview Tips

Explicitly stating "binary search does not require searching for a specific value, comparing local slope direction works just as well here" demonstrates a deeper understanding of the binary search pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the turning point in a strictly increasing-then-decreasing array"**, think: binary search on the slope direction at each midpoint.

### Interview Follow-up Questions

- How would you adapt this to find the peak in a 2D grid (Find Peak Element II style problems)?
- How would you handle an array that might have multiple local peaks (not a true single-peak mountain)?

### Pattern Connections

- Find Peak Element, the more general version without the strict mountain-array guarantee.
- Any unimodal-function optimization problem, solvable via binary search on the derivative/slope sign.

> **Complexity Summary**
> 
> The linear scan runs in O(n) time; the binary search on slope direction runs in O(log n) time, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search on the local slope direction, rather than on a target value.
- **Core Idea:** compare arr[mid] to arr[mid+1]; move right if still climbing, move to mid if already descending; converge to the peak.
- **Time:** O(n) for the linear scan, O(log n) for the optimized binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** binary search works on any monotonic-signal midpoint check, not just direct value comparisons.
- **Interview Difficulty:** an accessible introduction to "binary search on a condition" beyond classic value search.
- **One line memory trick:** still climbing means go right; already descending means go left (inclusive of mid).

---

# Practice in the code editor

## Problem

You are given an integer mountain array arr of length n where the values increase to a peak element and then decrease.

Return the index of the peak element.

Formally, there is an index i with 0  arr[i + 1] > ... > arr[n - 1]. The peak is this index i, which holds the largest value of the array. Because both the increase and the decrease are strict, the peak is unique and is never the first or the last index.

Your task is to solve it in O(log(n)) time complexity.

Input format: The first line contains an integer n, the length of arr. The second line contains n space-separated integers, the elements of arr.

Output format: Print a single integer, the 0-based index of the peak element.

## Examples

**Example 1**

```
Input:  arr = [0,1,0]
Output: 1
```

The values rise from 0 to 1 and fall back to 0, so the peak is at index 1.
**Example 2**

```
Input:  arr = [0,10,5,2]
Output: 1
```

10 at index 1 is larger than both neighbours, and the values strictly decrease after it.

## Constraints

- `3 <= arr.length <= 10^5`
- `0 <= arr[i] <= 10^6`
- `arr is guaranteed to be a mountain array`

## Hints

<details><summary>Hint 1</summary>

Binary search: compare arr[mid] to arr[mid+1].

</details>

<details><summary>Hint 2</summary>

If arr[mid] < arr[mid+1], the peak is strictly to the right.

</details>

<details><summary>Hint 3</summary>

Otherwise, the peak is at mid or to the left.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the peak index.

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
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print the peak index.
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the peak index.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const arr = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the peak index.

```

## Sample test cases

**Test 1**

Input:

```
3
0 1 0
```

Expected output:

```
1
```

