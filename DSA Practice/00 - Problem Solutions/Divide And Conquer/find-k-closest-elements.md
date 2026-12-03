# Find K Closest Elements

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: binary-search, array, divide-and-conquer, sliding-window · Category: Divide And Conquer

> Brute force to optimized: sorting all elements by distance versus binary searching for the contiguous answer window's starting index.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-k-closest-elements  
Code editor: https://algorithmxlr8.io/solve-dsa/find-k-closest-elements

## 1. Problem Statement

**Problem Summary:** Given a sorted integer array arr, two integers k and x, return the k closest integers to x in the array, sorted in ascending order. An integer a is closer to x than b if abs(a-x) < abs(b-x), or abs(a-x) equals abs(b-x) and a is smaller than b.

![](../images/find-k-closest-elements/1785416930178-380298721.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | arr (sorted ascending), k (count needed), x (target value) |
| Output | The k closest values to x, sorted ascending |
| Goal | Find the closest k values efficiently, exploiting the sorted input |
| Constraints | 1 <= k <= arr.length <= 10^4, arr sorted ascending |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "k closest values in a SORTED array" | The answer is always a contiguous window of length k within the sorted array; binary search for the window's start |
| A tie-breaking rule favoring smaller values | Bias the binary search comparison to prefer the left side on ties |

---

## 3. Understand the Problem

Since arr is sorted, the k closest values to x always form a CONTIGUOUS block within the array (never a scattered subset), because the elements immediately outside any candidate window are always at least as far from x as the elements at the window's edges. This means the whole problem reduces to finding where that window of length k should start.

> **Analogy: Choosing the k Closest Houses on a Street**
> 
> Picture houses numbered in increasing order along a street, and wanting the k houses closest to a particular address. Because the street is ordered, the closest k houses always form one unbroken stretch, so the real question is just: where does that stretch begin?

![](../images/find-k-closest-elements/1785416932895-766391853.png)

*Because arr is sorted, the k closest values always form one contiguous window, reducing the problem to finding its start*

---

## 4. Understand with Examples

### Example: arr = [1, 2, 3, 4, 5], k = 4, x = 3

Result: [1, 2, 3, 4], the window of 4 consecutive values closest to 3.

---

## 5. How Should We Think?

Before comparing every element's distance to x individually, notice that because the array is sorted and the answer must be a contiguous window, a binary search can directly locate the window's starting index by comparing the distances at its two edges.

> 💡 **Building the Intuition**
> 
> Observation 1: If the window [lo, lo+k-1] is being considered, extending it left (making lo smaller) trades away arr[lo+k] (the value just past the current window's right edge) for arr[lo-1] (the value just before its left edge).  
>   
> Observation 2: The window should shift left only if arr[lo-1] is CLOSER (or equal, favoring the smaller value) to x than arr[lo+k] is; otherwise, it should shift right (or stay).  
>   
> Observation 3: This can be framed as a binary search over the window's start lo, in the range [0, n-k]: at each candidate lo, compare (x - arr[mid]) to (arr[mid+k] - x); if the left edge is farther (meaning x - arr[mid] is larger), the window should move right (lo = mid+1); otherwise, it should move left or stay (hi = mid).  
>   
> Observation 4: The tie-breaking rule (prefer the smaller value when distances are equal) is naturally satisfied by using a strict ">" comparison, which favors keeping (not discarding) the left/smaller candidate on ties.

This leads to binary searching the window's starting index lo in [0, n-k], comparing (x - arr[mid]) to (arr[mid+k] - x) at each step to decide which direction to shift, converging on the correct window in O(log(n-k)) time.

---

## 6. Brute Force Solution

Sort ALL elements by their distance to x (breaking ties by value), take the first k, then sort those k values back into ascending order.

### Step by step algorithm

- Create a list of (value, distance to x) pairs for every element in arr.
- Sort this list by distance, breaking ties by value.
- Take the first k elements from this sorted list.
- Sort those k values back into ascending order for the final answer.

**python**

```python
def find_closest_elements_brute(arr, k, x):
    sorted_by_distance = sorted(arr, key=lambda v: (abs(v - x), v))  # sort ALL elements by distance
    closest_k = sorted_by_distance[:k]
    return sorted(closest_k)                                          # re-sort by value
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> findClosestElementsBrute(int[] arr, int k, int x) {
        List<Integer> all = new ArrayList<>();
        for (int v : arr) all.add(v);
        all.sort((a, b) -> Math.abs(a - x) != Math.abs(b - x) ?
            Integer.compare(Math.abs(a - x), Math.abs(b - x)) : Integer.compare(a, b));  // sort by distance
        List<Integer> closestK = new ArrayList<>(all.subList(0, k));
        Collections.sort(closestK);                                                        // re-sort by value
        return closestK;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> findClosestElementsBrute(vector<int>& arr, int k, int x) {
    vector<int> all = arr;
    sort(all.begin(), all.end(), [&](int a, int b) {
        int da = abs(a - x), db = abs(b - x);
        return da != db ? da < db : a < b;                             // sort by distance
    });
    vector<int> closestK(all.begin(), all.begin() + k);
    sort(closestK.begin(), closestK.end());                             // re-sort by value
    return closestK;
}
```

### Why the code is written this way

- Sorting by distance directly implements the problem's comparison rule, correctly identifying the k closest values.
- This ignores the fact that arr is ALREADY sorted, and pays an extra O(n log n) sorting cost that a binary search on the window could avoid.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n), sorting by distance plus re-sorting the k results.  
> **Space:** O(n) for the distance-sorted copy.

**Limitation:** this discards the fact that arr is already sorted; recognizing that the answer is always a contiguous window allows a binary search for the window's start in O(log(n-k)) instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-sorting from scratch wastes the given structure: arr being already sorted guarantees the k closest values form one contiguous block, so there is no need to consider scattered subsets at all.  
>   
> Framing it as a binary search: instead of searching for x directly, binary search over the WINDOW'S STARTING INDEX lo, using the comparison between the window's two candidate edges (arr[mid], the potential left edge if extended, versus arr[mid+k], the value that would be dropped) to decide whether to shift the window left or right.  
>   
> The comparison rule: if x - arr[mid] (distance to the potential new left edge) is GREATER than arr[mid+k] - x (distance to the value that would be dropped from the right), extending left is not beneficial, so shift lo right; otherwise, shift (or keep) lo left.  
>   
> The core idea: binary search directly for the window's start, using an edge-distance comparison instead of comparing every element to x individually.

Binary search lo in [0, n-k]. At each step, compare x - arr[mid] to arr[mid+k] - x; if the former is strictly greater, move lo to mid+1 (shift right); otherwise, move hi to mid (shift left or stay). Return the k elements starting at the final lo.

---

## 9. Optimized Solution

### Dry run for arr = [1, 2, 3, 4, 5], k = 4, x = 3

| lo | hi | mid | x-arr[mid] vs arr[mid+k]-x | Action |
|---|---|---|---|---|
| 0 | 1 | 0 | x-arr[0]=2 vs arr[4]-x=2, 2 not > 2 | hi = 0 |
| 0 | 0 | - | lo == hi | return arr[0..3] = [1,2,3,4] |

![](../images/find-k-closest-elements/1785416936357-641311401.png)

*Binary search the window start using edge-distance comparisons, converging in O(log(n-k))*

**python**

```python
def find_closest_elements(arr, k, x):
    lo, hi = 0, len(arr) - k
    while lo < hi:
        mid = (lo + hi) // 2
        if x - arr[mid] > arr[mid + k] - x:
            lo = mid + 1                     # right edge is closer, shift window right
        else:
            hi = mid                          # left edge is at least as close, shift/keep left
    return arr[lo:lo + k]
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> findClosestElements(int[] arr, int k, int x) {
        int lo = 0, hi = arr.length - k;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (x - arr[mid] > arr[mid + k] - x) lo = mid + 1;   // shift window right
            else hi = mid;                                          // shift/keep left
        }
        List<Integer> result = new ArrayList<>();
        for (int i = lo; i < lo + k; i++) result.add(arr[i]);
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> findClosestElements(vector<int>& arr, int k, int x) {
    int lo = 0, hi = (int)arr.size() - k;
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        if (x - arr[mid] > arr[mid + k] - x) lo = mid + 1;      // shift window right
        else hi = mid;                                            // shift/keep left
    }
    return vector<int>(arr.begin() + lo, arr.begin() + lo + k);
}
```

### Why This Works

Because arr is sorted, the k closest values always form one contiguous window, and the comparison between the window's potential new left edge and the value it would drop from the right correctly determines whether shifting left improves (or ties, favoring the smaller value) the total closeness. This lets binary search converge directly on the optimal window start in O(log(n-k)) time, without ever needing to compare every element to x individually.

> **Time and Space Complexity**
> 
> **Time:** O(log(n-k) + k), the binary search plus copying the final k-length window.  
> **Space:** O(k) for the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sort by distance, take first k, re-sort | O(n log n) | O(n) | Correct, but ignores that arr is already sorted. |
| Binary search the window start | O(log(n-k) + k) | O(k) | The expected, efficient solution, exploiting sortedness. |

---

## 11. Key Takeaways

Find K Closest Elements is a strong example of recognizing that "closest k values in a sorted array" reduces to "find the correct contiguous window," turning what looks like a distance-comparison problem into a binary search problem.

### Common Mistakes

- Using ">=" instead of ">" in the comparison, which would break the required tie-breaking rule favoring smaller values.
- Forgetting that the search range for lo is [0, n-k], not [0, n-1], since the window must have exactly k elements.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| x is smaller than every element in arr | The window naturally settles at the very start of arr. |
| x is larger than every element in arr | The window naturally settles at the very end of arr. |

### Interview Tips

Explicitly stating "since arr is sorted, the answer is always a contiguous window, so this becomes a binary search for the window's start" up front demonstrates the key insight clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"k closest values in a SORTED array"**, think: the answer is a contiguous window; binary search for its start using edge-distance comparisons.

### Interview Follow-up Questions

- How would you solve this if arr were NOT sorted (requiring a different approach, like a heap)?
- How would you adapt the tie-breaking rule if it favored the LARGER value instead?

### Pattern Connections

- Any "closest k in a sorted structure" problem, reducible to a sliding-window or binary-search-on-window-start technique.
- Binary search on the answer, a recurring theme across many array problems with a monotonic underlying structure.

> **Complexity Summary**
> 
> The distance-sort approach runs in O(n log n) time and O(n) space; the binary-search-on-window-start approach runs in O(log(n-k) + k) time and O(k) space, directly exploiting the sorted input.

---

## 12. Final Summary

- **Pattern:** binary search on the starting index of a contiguous answer window, exploiting sorted input.
- **Core Idea:** compare the distance of a candidate window's new left edge to the distance of the value it would drop from the right, shifting the window accordingly.
- **Time:** O(n log n) for the distance-sort approach, O(log(n-k) + k) for the optimized binary search.
- **Space:** O(n) versus O(k).
- **Most Important Observation:** in a sorted array, the k closest values to any target always form one contiguous window.
- **Interview Difficulty:** a great example of binary search generalizing beyond direct value lookup, to window-boundary search.
- **One line memory trick:** binary search the window start; shift right only if the left edge is strictly farther than the dropped right edge.

---

# Practice in the code editor

## Problem

Given a sorted integer array arr, two integers k and x, return the k closest integers to x in the array. The result should also be sorted in ascending order.

An integer a is closer to x than an integer b if:
- |a - x| < |b - x|, or
- |a - x| == |b - x| and a < b

So when two values are equally far from x, the smaller one is preferred. The chosen values always form a contiguous block of the sorted array. x does not have to be an element of arr and may lie outside the range of its values.

Input format: the first line has three integers n, k and x. The second line has the n values of arr in ascending order, separated by spaces.

Output format: print the k chosen values in ascending order on one line, separated by spaces.

## Examples

**Example 1**

```
Input:  arr = [1,2,3,4,5], k = 4, x = 3
Output: [1,2,3,4]
```

The distances to 3 are 2, 1, 0, 1, 2. The four smallest are 3, 2, 4 and then a tie between 1 and 5 at distance 2; 1 wins because it is smaller. Sorted, the answer is 1 2 3 4.
**Example 2**

```
Input:  arr = [1,2,3,4,5], k = 4, x = -1
Output: [1,2,3,4]
```

x is smaller than every element, so the closest values are the four smallest ones.

## Constraints

- `1 <= k <= arr.length`
- `1 <= arr.length <= 10^4`
- `arr is sorted in ascending order`
- `-10^4 <= arr[i], x <= 10^4`

## Hints

<details><summary>Hint 1</summary>

The answer is always a contiguous window of length k within arr.

</details>

<details><summary>Hint 2</summary>

Binary search the window's starting index lo in [0, n-k].

</details>

<details><summary>Hint 3</summary>

Compare x-arr[mid] to arr[mid+k]-x to decide whether to shift the window.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k, x;
    cin >> n >> k >> x;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the k closest values, space-separated, ascending.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt(), x = sc.nextInt();
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print the k closest values, space-separated, ascending.
    }
}

```

**python**

```python
def main():
    n, k, x = map(int, input().split())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the k closest values, space-separated, ascending.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k, x] = data[0].split(' ').map(Number);
const arr = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the k closest values, space-separated, ascending.

```

## Sample test cases

**Test 1**

Input:

```
5 4 3
1 2 3 4 5
```

Expected output:

```
1 2 3 4
```

