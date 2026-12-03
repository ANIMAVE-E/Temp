# Sliding Window Median

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Deque, Sliding Window, Binary Search, Sorting · Category: Deque

> Compute the median of every sliding window, maintaining an always-sorted window with binary-search insertion and removal.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sliding-window-median  
Code editor: https://algorithmxlr8.io/solve-dsa/sliding-window-median

## 1. Problem Statement

Given an integer array nums and a window size k, return the median of every contiguous window of size k as it slides from the start to the end of the array. For an odd-sized window, the median is the single middle value; for an even-sized window, it is the average of the two middle values.

![](../images/sliding-window-median/1785061745797-356125430.png)

*Keeping the window sorted lets both insertion, removal, and median lookup avoid a full re-sort.*

| Field | Details |
|---|---|
| Input | nums[] (can contain duplicates and negatives), k (window size) |
| Output | One median value per window, in order, as the window slides right by one each time |
| Median rule | Odd k: the single middle sorted value. Even k: average of the two middle sorted values |

---

## 2. Pattern Detection

A sliding window that needs the MEDIAN (not just a sum or count) at every position needs the window's contents in SORTED order to answer quickly. Since only one element enters and one leaves per step, maintaining a sorted structure incrementally (rather than re-sorting the whole window every time) is the key optimization.

> 💡 **Connection**
> 
> This extends the sliding window family (Sliding Window Maximum, Maximum Number of Robots Within Budget) to a query that a simple running aggregate or monotonic deque cannot answer directly, since the median depends on the full sorted order, not just the extreme values.

---

## 3. Understand the Problem

Picture a shelf of books kept sorted by height, representing the current window. As the window slides, one book (the newest element) slides onto the shelf in its correct sorted position, and another book (the oldest element leaving the window) is removed from wherever it sits. The book (or pair of books) exactly in the middle of the shelf is always the median.

![](../images/sliding-window-median/1785061747941-741308553.png)

*Binary search finds the exact sorted slot for both insertion and removal.*

- Keeping the window sorted at all times means the median is always readable directly from the middle index (or two middle indices), in O(1).
- Binary search finds the correct insertion position for a new element, and the exact position of the element leaving the window, in O(log k) each.
- Actually inserting into or removing from a sorted ARRAY still costs O(k) to shift elements, but this avoids the more expensive full re-sort of the whole window on every step.

---

## 4. Understand with Examples

nums = [1,3,-1,-3,5,3,6,7], k = 3.

| Step | Sorted window | Median |
|---|---|---|
| Initial [1,3,-1] | [-1, 1, 3] | 1 |
| Insert -3, remove 1 | [-3, -1, 3] | -1 |
| Insert 5, remove 3 | [-3, -1, 5] | -1 |
| Insert 3, remove -1 | [-3, 3, 5] | 3 |
| Insert 6, remove -3 | [3, 5, 6] | 5 |
| Insert 7, remove 5 | [3, 6, 7] | 6 |

> **Answer**
> 
> The medians produced are [1, -1, -1, 3, 5, 6], matching the expected output exactly. Since k = 3 is odd, every median is simply the middle element of the 3-element sorted window.

---

## 5. How Should We Think?

The most direct approach re-sorts the entire window from scratch at every position, which correctly gives the median but repeats a lot of work, since most of the window is unchanged between consecutive positions.

Since only one element changes at a time, maintaining the window as an always-sorted array lets binary search locate both the new element's insertion point and the departing element's position in O(log k), rather than paying for a full O(k log k) re-sort every step.

---

## 6. Brute Force Solution

Re-sort each window from scratch and read off the median directly.

**python**

```python
def median_sliding_window(nums, k):
    result = []
    for i in range(len(nums) - k + 1):
        window = sorted(nums[i:i + k])
        mid = k // 2
        if k % 2 == 1:
            result.append(float(window[mid]))
        else:
            result.append((window[mid - 1] + window[mid]) / 2.0)
    return result


if __name__ == "__main__":
    print(median_sliding_window([1, 3, -1, -3, 5, 3, 6, 7], 3))
    print(median_sliding_window([1, 2, 3, 4, 2, 3, 1, 4, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static double[] medianSlidingWindow(int[] nums, int k) {
        int n = nums.length;
        double[] result = new double[n - k + 1];
        for (int i = 0; i + k <= n; i++) {
            int[] window = Arrays.copyOfRange(nums, i, i + k);
            Arrays.sort(window);
            int mid = k / 2;
            if (k % 2 == 1) {
                result[i] = window[mid];
            } else {
                result[i] = ((long) window[mid - 1] + window[mid]) / 2.0;
            }
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(medianSlidingWindow(new int[]{1, 3, -1, -3, 5, 3, 6, 7}, 3)));
        System.out.println(Arrays.toString(medianSlidingWindow(new int[]{1, 2, 3, 4, 2, 3, 1, 4, 2}, 3)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<double> medianSlidingWindow(vector<int>& nums, int k) {
    int n = nums.size();
    vector<double> result;
    for (int i = 0; i + k <= n; i++) {
        vector<int> window(nums.begin() + i, nums.begin() + i + k);
        sort(window.begin(), window.end());
        int mid = k / 2;
        if (k % 2 == 1) {
            result.push_back(window[mid]);
        } else {
            result.push_back(((long long)window[mid - 1] + window[mid]) / 2.0);
        }
    }
    return result;
}

int main() {
    vector<int> nums1 = {1, 3, -1, -3, 5, 3, 6, 7};
    for (double x : medianSlidingWindow(nums1, 3)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {1, 2, 3, 4, 2, 3, 1, 4, 2};
    for (double x : medianSlidingWindow(nums2, 3)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n * k log k) | Each of the n-k+1 windows is sorted from scratch |
| Space | O(k) | The temporary window copy per position |

> **Bottleneck**
> 
> Re-sorting the whole window ignores that only one element changes per step; the sorted order of the other k-1 elements is already known from the previous window.

---

## 8. Optimize the Solution

Maintain the window as an always-sorted array. On each slide, binary search for the insertion position of the entering element and insert it there, then binary search for the exact position of the departing element and remove it. Read the median directly from the middle index (or average the two middle indices for even k).

- Initialize the sorted window once from the first k elements, O(k log k).
- Each subsequent step: binary search insert (O(log k) search, O(k) shift) and binary search remove (O(log k) search, O(k) shift).
- Median lookup is O(1), reading the middle index or indices directly.

---

## 9. Optimized Solution

**python**

```python
import bisect


def median_sliding_window(nums, k):
    window = sorted(nums[:k])
    result = []

    def median():
        mid = k // 2
        if k % 2 == 1:
            return float(window[mid])
        return (window[mid - 1] + window[mid]) / 2.0

    result.append(median())
    for i in range(k, len(nums)):
        bisect.insort(window, nums[i])
        window.pop(bisect.bisect_left(window, nums[i - k]))
        result.append(median())

    return result


if __name__ == "__main__":
    print(median_sliding_window([1, 3, -1, -3, 5, 3, 6, 7], 3))
    print(median_sliding_window([1, 2, 3, 4, 2, 3, 1, 4, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static double[] medianSlidingWindow(int[] nums, int k) {
        int n = nums.length;
        List<Integer> window = new ArrayList<>();
        for (int i = 0; i < k; i++) insertSorted(window, nums[i]);

        double[] result = new double[n - k + 1];
        result[0] = median(window, k);

        for (int i = k; i < n; i++) {
            insertSorted(window, nums[i]);
            removeSorted(window, nums[i - k]);
            result[i - k + 1] = median(window, k);
        }
        return result;
    }

    static void insertSorted(List<Integer> window, int val) {
        int pos = Collections.binarySearch(window, val);
        if (pos < 0) pos = -(pos + 1);
        window.add(pos, val);
    }

    static void removeSorted(List<Integer> window, int val) {
        int pos = Collections.binarySearch(window, val);
        window.remove(pos);
    }

    static double median(List<Integer> window, int k) {
        int mid = k / 2;
        if (k % 2 == 1) return window.get(mid);
        return ((long) window.get(mid - 1) + window.get(mid)) / 2.0;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(medianSlidingWindow(new int[]{1, 3, -1, -3, 5, 3, 6, 7}, 3)));
        System.out.println(Arrays.toString(medianSlidingWindow(new int[]{1, 2, 3, 4, 2, 3, 1, 4, 2}, 3)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double median(vector<int>& window, int k) {
    int mid = k / 2;
    if (k % 2 == 1) return window[mid];
    return ((long long)window[mid - 1] + window[mid]) / 2.0;
}

vector<double> medianSlidingWindow(vector<int>& nums, int k) {
    int n = nums.size();
    vector<int> window(nums.begin(), nums.begin() + k);
    sort(window.begin(), window.end());

    vector<double> result;
    result.push_back(median(window, k));

    for (int i = k; i < n; i++) {
        auto insertPos = lower_bound(window.begin(), window.end(), nums[i]);
        window.insert(insertPos, nums[i]);
        auto removePos = lower_bound(window.begin(), window.end(), nums[i - k]);
        window.erase(removePos);
        result.push_back(median(window, k));
    }
    return result;
}

int main() {
    vector<int> nums1 = {1, 3, -1, -3, 5, 3, 6, 7};
    for (double x : medianSlidingWindow(nums1, 3)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {1, 2, 3, 4, 2, 3, 1, 4, 2};
    for (double x : medianSlidingWindow(nums2, 3)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, re-sort each window | O(n * k log k) | O(k) |
| Optimized, sorted array with binary search insert/remove | O(n * k) | O(k) |

> **Note**
> 
> A balanced BST or two-heap structure can push this further to O(n log k), but the sorted-array-with-binary-search approach is simpler to implement correctly and already removes the log k re-sort factor from every window.

---

## 11. Key Takeaways

- A sliding window query needing full sorted order (like the median) cannot be answered by a simple running sum or monotonic deque; it needs an actual maintained sorted structure.
- Since only one element enters and one leaves per step, incrementally updating a sorted structure avoids the cost of a full re-sort.
- Binary search finds the correct position for both insertion and removal in a sorted array, even though the array shift itself remains O(k).

---

## 12. Final Summary

Sliding Window Median is solved by maintaining the current window as an always-sorted array, using binary search to find the correct insertion and removal positions as the window slides, and reading the median directly from the middle of the sorted array. This avoids re-sorting the whole window at every step, reducing the total work from O(n * k log k) to O(n * k).

---

# Practice in the code editor

## Problem

The median is the middle value in an ordered integer list. If the size of the list is even, there is no middle value. So the median is the mean of the two middle values.

- For example, if arr = [2,3,4], the median is 3.
- For example, if arr = [1,2,3,4], the median is (2 + 3) / 2 = 2.5.

You are given an integer array nums and an integer k. There is a sliding window of size k which is moving from the very left of the array to the very right. You can only see the k numbers in the window. Each time the sliding window moves right by one position.

Return the median array for each window in the original array.

There are n - k + 1 windows, and the medians are reported in window order. The window must be ordered by value before taking its middle, and duplicates count separately. For an odd k the median is a whole number; for an even k it is a whole number or ends in .5. The values can be as large as the 32-bit limits, so adding the two middle values needs a wider type than a 32-bit integer.

Input format: The first line contains two integers n and k separated by a space, where n is the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print the n - k + 1 medians on one line, in order, separated by single spaces. Each median is printed as a decimal number with one digit after the decimal point, for example 1.0, -1.0 or 2.5.

## Examples

**Example 1**

```
Input:  nums = [1,3,-1,-3,5,3,6,7], k = 3
Output: [1.0,-1.0,-1.0,3.0,5.0,6.0]
```

The sorted windows are [-1,1,3] with median 1, [-3,-1,3] with median -1, [-3,-1,5] with median -1, [-3,3,5] with median 3, [3,5,6] with median 5 and [3,6,7] with median 6.
**Example 2**

```
Input:  nums = [1,2,3,4,2,3,1,4,2], k = 3
Output: [2.0,3.0,3.0,3.0,2.0,3.0,2.0]
```

The windows are [1,2,3], [2,3,4], [3,4,2], [4,2,3], [2,3,1], [3,1,4] and [1,4,2]. Sorting each one and taking its middle value gives 2, 3, 3, 3, 2, 3 and 2.

## Constraints

- `1 <= k <= nums.length <= 10^5`
- `-2^31 <= nums[i] <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Maintain the current window as an always-sorted array instead of re-sorting from scratch every step.

</details>

<details><summary>Hint 2</summary>

Binary search finds the correct insertion position for the entering element, and the exact position of the departing element for removal.

</details>

<details><summary>Hint 3</summary>

The median is read directly from the middle index (odd k) or the average of the two middle indices (even k) of the sorted window.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Keep the current window as an always-sorted vector. On each
    // slide, binary search to insert the entering value and to find
    // and remove the departing value. Print n-k+1 medians, space
    // separated (as decimals, e.g. "1.0" or "1.5").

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
        int k = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Keep the current window as an always-sorted list. On each
        // slide, binary search to insert the entering value and to find
        // and remove the departing value. Print n-k+1 medians, space
        // separated (as decimals, e.g. "1.0" or "1.5").
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Keep the current window as an always-sorted list. On each
    # slide, binary search (bisect) to insert the entering value and
    # to find and remove the departing value. Print n-k+1 medians,
    # space separated (as decimals, e.g. "1.0" or "1.5").


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Keep the current window as an always-sorted array. On each
// slide, binary search to insert the entering value and to find
// and remove the departing value. Print n-k+1 medians, space
// separated (as decimals, e.g. "1.0" or "1.5").

```

## Sample test cases

**Test 1**

Input:

```
8 3
1 3 -1 -3 5 3 6 7
```

Expected output:

```
1.0 -1.0 -1.0 3.0 5.0 6.0
```
**Test 2**

Input:

```
9 3
1 2 3 4 2 3 1 4 2
```

Expected output:

```
2.0 3.0 3.0 3.0 2.0 3.0 2.0
```

