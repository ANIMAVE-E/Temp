# Find in Mountain Array

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: binary-search, array · Category: Binary Search

> Brute force to optimized: scanning every index versus a three-phase binary search (find the peak, then search each monotonic side).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-in-mountain-array  
Code editor: https://algorithmxlr8.io/solve-dsa/find-in-mountain-array

## 1. Problem Statement

**Problem Summary:** Given a mountain array (strictly increasing then strictly decreasing) accessible only through a get(index) API (and a length() API), and a target value, return the minimum index such that the array at that index equals target, or -1 if target does not exist, using as few calls to get() as possible.

![](../images/find-in-mountain-array/1785419884767-566335442.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A mountain array accessible via get(i), target |
| Output | The minimum index where the array equals target, or -1 |
| Goal | Minimize get() calls, ideally O(log n) |
| Constraints | 3 <= array length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Mountain shape (increasing then decreasing)" plus "minimize expensive API calls" | A three-step binary search: find the peak, then binary search each monotonic half |
| Two DIFFERENT sorted directions in one array | Search each half with the correct comparison direction (ascending vs descending) |

---

## 3. Understand the Problem

The mountain array has exactly one peak; everything before it strictly increases, everything after strictly decreases. Since target could appear on either side of the peak (or not at all), the search must first locate the peak, then search each side with its own appropriate binary search direction.

> **Analogy: Searching a Hiking Trail's Elevation Log for a Specific Height**
> 
> Picture a trail log recording elevation as you hike up to a summit and back down. To find where a specific elevation occurred, you would first figure out roughly where the summit is, then search the uphill portion (elevations increasing) or the downhill portion (elevations decreasing) using the appropriate search direction for each.

![](../images/find-in-mountain-array/1785419886668-460290662.png)

*Three binary searches: find the peak, then search the increasing side, then the decreasing side*

---

## 4. Understand with Examples

### Example: arr = [1, 2, 3, 4, 5, 3, 1], target = 3

Result: index 2, the minimum index (found on the increasing side, before the peak at index 4).

---

## 5. How Should We Think?

Before scanning linearly, notice the mountain shape lets binary search locate the peak first (using the same slope-comparison trick as Peak Index in a Mountain Array), and then each side of the peak is individually sorted (one ascending, one descending), letting a direction-appropriate binary search find target on either side.

> 💡 **Building the Intuition**
> 
> Observation 1: Finding the peak index first uses the same technique as Peak Index in a Mountain Array: compare arr[mid] to arr[mid+1], moving right if still climbing, left (inclusive) if already descending.  
>   
> Observation 2: Once the peak is known, the range [0, peak] is strictly increasing, so a standard ascending binary search applies there.  
>   
> Observation 3: The range [peak, n-1] is strictly decreasing, so a binary search with the COMPARISON DIRECTION REVERSED (since larger values are to the LEFT here) applies there.  
>   
> Observation 4: Searching the increasing side first (and returning immediately if found) guarantees the MINIMUM valid index is returned, since the increasing side's indices are all smaller than the peak and beyond.

This leads to a three-phase binary search: first find the peak index, then binary search the increasing left side (ascending direction), then if not found, binary search the decreasing right side (descending direction).

---

## 6. Brute Force Solution

Call get(i) for every index from 0 to length-1, comparing each to target directly.

### Step by step algorithm

- Iterate i from 0 to length-1, calling get(i).
- If get(i) equals target, return i immediately (guaranteeing the minimum index).
- If the loop completes without a match, return -1.

**python**

```python
def find_in_mountain_array_brute(target, mountain_arr):
    n = mountain_arr.length()
    for i in range(n):                          # call get() on every index
        if mountain_arr.get(i) == target:
            return i
    return -1
```

**java**

```java
public class Main {
    static int findInMountainArrayBrute(int target, MountainArray mountainArr) {
        int n = mountainArr.length();
        for (int i = 0; i < n; i++) {                // call get() on every index
            if (mountainArr.get(i) == target) return i;
        }
        return -1;
    }
}
```

**cpp**

```cpp
int findInMountainArrayBrute(int target, MountainArray& mountainArr) {
    int n = mountainArr.length();
    for (int i = 0; i < n; i++) {                       // call get() on every index
        if (mountainArr.get(i) == target) return i;
    }
    return -1;
}
```

### Why the code is written this way

- Checking every index directly finds the minimum matching index, guaranteed correct.
- This could call get() up to n times, far more than necessary given the mountain structure.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) calls to get().  
> **Space:** O(1).

**Limitation:** the mountain structure allows the peak to be found in O(log n), and each monotonic side searched in O(log n), for O(log n) total calls instead of O(n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why scanning every index is wasteful: the mountain shape means the array is really just two sorted sequences glued together at the peak, and both can be binary searched independently once the peak is located.  
>   
> Finding the peak: use the same slope-comparison binary search as Peak Index in a Mountain Array, comparing arr[mid] to arr[mid+1] to decide direction.  
>   
> Searching each side correctly: the left side [0, peak] is ascending (standard binary search direction); the right side [peak, n-1] is descending (reversed comparison direction).  
>   
> Guaranteeing the MINIMUM index: searching the increasing left side FIRST, and only searching the right side if not found there, ensures the smallest valid index is returned, since any match on the left side has a strictly smaller index than the peak and everything after it.

First binary search for the peak index using the slope comparison. Then binary search the increasing range [0, peak] for target; if not found, binary search the decreasing range [peak, n-1] with the comparison direction reversed.

---

## 9. Optimized Solution

### Dry run for arr = [1, 2, 3, 4, 5, 3, 1], target = 3

| Phase | Result |
|---|---|
| Find peak | index 4 (value 5) |
| Search increasing side [0,4] | target 3 found at index 2, return immediately |

![](../images/find-in-mountain-array/1785419889621-23243068.png)

*Find the peak first, then search each monotonic side with the appropriate direction*

**python**

```python
def find_in_mountain_array(target, mountain_arr):
    n = mountain_arr.length()
    lo, hi = 0, n - 1
    while lo < hi:                                  # phase 1: find the peak
        mid = (lo + hi) // 2
        if mountain_arr.get(mid) < mountain_arr.get(mid + 1):
            lo = mid + 1
        else:
            hi = mid
    peak = lo

    lo, hi = 0, peak                                  # phase 2: search increasing side
    while lo <= hi:
        mid = (lo + hi) // 2
        val = mountain_arr.get(mid)
        if val == target:
            return mid
        if val < target:
            lo = mid + 1
        else:
            hi = mid - 1

    lo, hi = peak, n - 1                               # phase 3: search decreasing side
    while lo <= hi:
        mid = (lo + hi) // 2
        val = mountain_arr.get(mid)
        if val == target:
            return mid
        if val > target:                                  # reversed comparison direction
            lo = mid + 1
        else:
            hi = mid - 1
    return -1
```

**java**

```java
public class Main {
    static int findInMountainArray(int target, MountainArray mountainArr) {
        int n = mountainArr.length();
        int lo = 0, hi = n - 1;
        while (lo < hi) {                                    // phase 1: find the peak
            int mid = (lo + hi) / 2;
            if (mountainArr.get(mid) < mountainArr.get(mid + 1)) lo = mid + 1;
            else hi = mid;
        }
        int peak = lo;

        lo = 0; hi = peak;                                     // phase 2: search increasing side
        while (lo <= hi) {
            int mid = (lo + hi) / 2;
            int val = mountainArr.get(mid);
            if (val == target) return mid;
            if (val < target) lo = mid + 1; else hi = mid - 1;
        }

        lo = peak; hi = n - 1;                                  // phase 3: search decreasing side
        while (lo <= hi) {
            int mid = (lo + hi) / 2;
            int val = mountainArr.get(mid);
            if (val == target) return mid;
            if (val > target) lo = mid + 1; else hi = mid - 1;    // reversed comparison
        }
        return -1;
    }
}
```

**cpp**

```cpp
int findInMountainArray(int target, MountainArray& mountainArr) {
    int n = mountainArr.length();
    int lo = 0, hi = n - 1;
    while (lo < hi) {                                          // phase 1: find the peak
        int mid = (lo + hi) / 2;
        if (mountainArr.get(mid) < mountainArr.get(mid + 1)) lo = mid + 1;
        else hi = mid;
    }
    int peak = lo;

    lo = 0; hi = peak;                                            // phase 2: search increasing side
    while (lo <= hi) {
        int mid = (lo + hi) / 2;
        int val = mountainArr.get(mid);
        if (val == target) return mid;
        if (val < target) lo = mid + 1; else hi = mid - 1;
    }

    lo = peak; hi = n - 1;                                         // phase 3: search decreasing side
    while (lo <= hi) {
        int mid = (lo + hi) / 2;
        int val = mountainArr.get(mid);
        if (val == target) return mid;
        if (val > target) lo = mid + 1; else hi = mid - 1;           // reversed comparison
    }
    return -1;
}
```

### Why This Works

The peak-finding phase correctly locates the single highest point using the same slope-comparison logic as the simpler Peak Index problem. Once known, the two sides are genuinely, independently sorted (one ascending, one descending), so a direction-appropriate binary search correctly finds target on either side. Searching the increasing side first guarantees that if target appears on both sides (impossible here since values are related to a single peak, but in general searching left first) or only on the left, the minimum index is returned.

> **Time and Space Complexity**
> 
> **Time:** O(log n) calls to get() (three separate binary searches, each O(log n)).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear scan calling get() on every index | O(n) | O(1) | Correct, but far more API calls than necessary. |
| Three-phase binary search (peak, then each side) | O(log n) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Find in Mountain Array combines two binary search techniques (peak-finding and direction-aware search) into a three-phase solution, minimizing calls to an expensive API.

### Common Mistakes

- Forgetting to reverse the comparison direction when searching the decreasing (right) side.
- Searching the decreasing side FIRST, which could return a valid but non-minimal index if target also appears (or would appear) on the increasing side.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| target equals the peak value itself | Found during the increasing-side search (since peak is included in that range). |
| target does not exist anywhere in the array | Both side searches fail, and -1 is correctly returned. |

### Interview Tips

Explicitly breaking this into "first find the peak, then two direction-aware binary searches" clarifies the solution structure and demonstrates comfort composing multiple binary search variants.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"search a mountain-shaped array, minimizing API calls"**, think: find the peak first, then binary search each monotonic side with the correct direction.

### Interview Follow-up Questions

- How would you handle a "valley" array (decreasing then increasing) with the same technique?
- How would you minimize calls further if get() had a variable cost depending on the index?

### Pattern Connections

- Peak Index in a Mountain Array, the peak-finding subroutine reused here directly.
- Search in Rotated Sorted Array, another problem combining structural analysis with direction-aware binary search.

> **Complexity Summary**
> 
> The linear scan costs O(n) API calls; the three-phase binary search costs O(log n) calls, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** a three-phase binary search: find the peak, then search each monotonic side with the correct comparison direction.
- **Core Idea:** locate the peak via slope comparison; binary search the increasing side normally; if not found, binary search the decreasing side with reversed comparisons.
- **Time:** O(n) for the linear scan, O(log n) for the three-phase binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** a mountain array is really two independently sorted sequences glued at the peak.
- **Interview Difficulty:** a solid combination problem, testing composition of multiple binary search variants.
- **One line memory trick:** find the peak, search up normally, search down with flipped comparisons.

---

# Practice in the code editor

## Problem

You may recall that an array arr is a mountain array if and only if:
- arr.length >= 3
- There exists some i with 0  arr[i + 1] > ... > arr[arr.length - 1]

Given a mountain array mountainArr, return the minimum index such that mountainArr.get(index) == target. If such an index does not exist, return -1.

A value can appear at most twice in a mountain array, once on the strictly increasing side and once on the strictly decreasing side. When it appears twice, the answer is the index on the increasing side.

Note: on LeetCode the array is hidden behind a MountainArray interface and you may call get at most 100 times, which forces a solution with binary searches (find the peak, search the increasing side, then the decreasing side). In this version the whole array is given on standard input, but the intended solution is the same O(log n) approach.

Input format: the first line has two integers n and target. The second line has the n values of the mountain array separated by spaces.

Output format: print a single integer, the minimum index holding target, or -1.

## Examples

**Example 1**

```
Input:  arr = [1,2,3,4,5,3,1], target = 3
Output: 2
```

3 exists in the array at index 2 and at index 5. Return the minimum index, which is 2.
**Example 2**

```
Input:  arr = [0,1,2,4,2,1], target = 0
Output: 0
```

0 appears only at index 0, the start of the increasing side.

## Constraints

- `3 <= mountainArr.length() <= 10^4`
- `0 <= target <= 10^9`
- `0 <= mountainArr.get(index) <= 10^9`

## Hints

<details><summary>Hint 1</summary>

First binary search for the peak index using slope comparison.

</details>

<details><summary>Hint 2</summary>

Binary search the increasing side [0, peak] normally.

</details>

<details><summary>Hint 3</summary>

If not found, binary search the decreasing side [peak, n-1] with reversed comparisons.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, target;
    cin >> n >> target;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the index, or -1.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), target = sc.nextInt();
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print the index, or -1.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the index, or -1.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(' ').map(Number);
const arr = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the index, or -1.

```

## Sample test cases

**Test 1**

Input:

```
7 3
1 2 3 4 5 3 1
```

Expected output:

```
2
```

