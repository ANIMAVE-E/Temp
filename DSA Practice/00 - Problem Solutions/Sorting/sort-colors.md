# Sort Colors

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Sorting, Two Pointers, Array · Category: Sorting

> Sort an array of 0s, 1s, and 2s in place in one pass, using the Dutch National Flag three-pointer technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sort-colors  
Code editor: https://algorithmxlr8.io/solve-dsa/sort-colors

## 1. Problem Statement

Given an array nums containing only the values 0, 1, and 2, sort it in place so that all 0s come first, then all 1s, then all 2s, without using a library sort function.

![](../images/sort-colors/1785092259988-827665407.png)

*Three pointers partition the array into growing 0, 1, and 2 regions in a single pass.*

| Field | Details |
|---|---|
| Input | nums[] containing only 0, 1, 2 |
| Output | The same array sorted in place: all 0s, then all 1s, then all 2s |
| Constraint | Must sort in place; a one-pass solution is possible |

---

## 2. Pattern Detection

Sorting an array with only THREE distinct values is the classic Dutch National Flag problem: three pointers partition the array into a growing "0s" region on the left, a growing "2s" region on the right, and an unprocessed middle region that shrinks until it disappears.

> 💡 **Connection**
> 
> This three-way partition generalizes the two-pointer partition idea (seen in Sort Array By Parity) from two groups to three.

---

## 3. Understand the Problem

Picture a row of red, white, and blue flags in random order. Three markers track the boundary of the red region (growing from the left), the boundary of the blue region (growing from the right), and the current flag being examined. Each flag is swapped into its correct region as it is examined.

![](../images/sort-colors/1785092264027-181218476.png)

*Three growing regions partition the array in a single sweep.*

- low marks the boundary up to which everything is a confirmed 0.
- high marks the boundary from which everything is a confirmed 2.
- mid scans forward: a 0 swaps with low and both advance; a 1 just advances mid; a 2 swaps with high, and high shrinks WITHOUT advancing mid (since the newly swapped-in value at mid has not been examined yet).

---

## 4. Understand with Examples

nums = [2,0,2,1,1,0].

| Step | low, mid, high | nums[mid] | Action | Array after |
|---|---|---|---|---|
| 1 | 0, 0, 5 | 2 | swap mid and high, high-- | [0,0,2,1,1,2] |
| 2 | 0, 0, 4 | 0 | swap low and mid, low++, mid++ | [0,0,2,1,1,2] |
| 3 | 1, 1, 4 | 0 | swap low and mid, low++, mid++ | [0,0,2,1,1,2] |
| 4 | 2, 2, 4 | 2 | swap mid and high, high-- | [0,0,1,1,2,2] |
| 5 | 2, 2, 3 | 1 | mid++ | [0,0,1,1,2,2] |
| 6 | 2, 3, 3 | 1 | mid++ | [0,0,1,1,2,2] |
| 7 | 2, 4, 3 | mid > high, stop | - | [0,0,1,1,2,2] |

> **Answer**
> 
> The final array is [0,0,1,1,2,2], matching the expected output exactly.

---

## 5. How Should We Think?

A straightforward approach counts how many 0s, 1s, and 2s exist, then overwrites the array with that many 0s, followed by that many 1s, then that many 2s. This is correct and simple but requires two full passes over the array.

The Dutch National Flag technique achieves the same result in a SINGLE pass using three pointers, swapping each examined element directly into its correct region as the scan proceeds, without ever needing to count anything first.

---

## 6. Brute Force Solution

Count occurrences of each of the three values in one pass, then overwrite the array in a second pass using those counts.

**python**

```python
def sort_colors(nums):
    counts = [0, 0, 0]
    for n in nums:
        counts[n] += 1

    idx = 0
    for color in range(3):
        for _ in range(counts[color]):
            nums[idx] = color
            idx += 1


if __name__ == "__main__":
    nums1 = [2, 0, 2, 1, 1, 0]
    sort_colors(nums1)
    print(nums1)
    nums2 = [2, 0, 1]
    sort_colors(nums2)
    print(nums2)
```

**java**

```java
import java.util.*;

public class Main {
    static void sortColors(int[] nums) {
        int[] counts = new int[3];
        for (int n : nums) counts[n]++;

        int idx = 0;
        for (int color = 0; color < 3; color++) {
            for (int i = 0; i < counts[color]; i++) {
                nums[idx++] = color;
            }
        }
    }

    public static void main(String[] args) {
        int[] nums1 = {2, 0, 2, 1, 1, 0};
        sortColors(nums1);
        System.out.println(Arrays.toString(nums1));
        int[] nums2 = {2, 0, 1};
        sortColors(nums2);
        System.out.println(Arrays.toString(nums2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void sortColors(vector<int>& nums) {
    int counts[3] = {0, 0, 0};
    for (int n : nums) counts[n]++;

    int idx = 0;
    for (int color = 0; color < 3; color++) {
        for (int i = 0; i < counts[color]; i++) {
            nums[idx++] = color;
        }
    }
}

int main() {
    vector<int> nums1 = {2, 0, 2, 1, 1, 0};
    sortColors(nums1);
    for (int x : nums1) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {2, 0, 1};
    sortColors(nums2);
    for (int x : nums2) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n) | One pass to count, one pass to overwrite |
| Space | O(1) | Just the fixed-size counts array |

> **Note**
> 
> This is already O(n) time and O(1) space; the one-pass Dutch flag version below removes the need for a second full pass, useful when the array can only be scanned once (a true streaming constraint) or simply as a cleaner single-pass idiom.

---

## 8. Optimize the Solution

Use three pointers: low and mid start at the beginning, high starts at the end. Scan with mid: a 0 swaps with low (both advance), a 1 just advances mid, and a 2 swaps with high (only high moves, since the newly swapped element at mid still needs to be examined). The scan ends when mid passes high.

- nums[mid] == 0: swap(low, mid), low++, mid++.
- nums[mid] == 1: mid++.
- nums[mid] == 2: swap(mid, high), high-- (mid stays, re-examining the new value there).

---

## 9. Optimized Solution

**python**

```python
def sort_colors(nums):
    low, mid, high = 0, 0, len(nums) - 1

    while mid <= high:
        if nums[mid] == 0:
            nums[low], nums[mid] = nums[mid], nums[low]
            low += 1
            mid += 1
        elif nums[mid] == 1:
            mid += 1
        else:
            nums[mid], nums[high] = nums[high], nums[mid]
            high -= 1


if __name__ == "__main__":
    nums1 = [2, 0, 2, 1, 1, 0]
    sort_colors(nums1)
    print(nums1)
    nums2 = [2, 0, 1]
    sort_colors(nums2)
    print(nums2)
```

**java**

```java
import java.util.*;

public class Main {
    static void sortColors(int[] nums) {
        int low = 0, mid = 0, high = nums.length - 1;

        while (mid <= high) {
            if (nums[mid] == 0) {
                int tmp = nums[low]; nums[low] = nums[mid]; nums[mid] = tmp;
                low++;
                mid++;
            } else if (nums[mid] == 1) {
                mid++;
            } else {
                int tmp = nums[mid]; nums[mid] = nums[high]; nums[high] = tmp;
                high--;
            }
        }
    }

    public static void main(String[] args) {
        int[] nums1 = {2, 0, 2, 1, 1, 0};
        sortColors(nums1);
        System.out.println(Arrays.toString(nums1));
        int[] nums2 = {2, 0, 1};
        sortColors(nums2);
        System.out.println(Arrays.toString(nums2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void sortColors(vector<int>& nums) {
    int low = 0, mid = 0, high = nums.size() - 1;

    while (mid <= high) {
        if (nums[mid] == 0) {
            swap(nums[low], nums[mid]);
            low++;
            mid++;
        } else if (nums[mid] == 1) {
            mid++;
        } else {
            swap(nums[mid], nums[high]);
            high--;
        }
    }
}

int main() {
    vector<int> nums1 = {2, 0, 2, 1, 1, 0};
    sortColors(nums1);
    for (int x : nums1) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {2, 0, 1};
    sortColors(nums2);
    for (int x : nums2) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space | Passes |
|---|---|---|---|
| Brute Force, count then overwrite | O(n) | O(1) | 2 |
| Optimized, Dutch flag three pointers | O(n) | O(1) | 1 |

---

## 11. Key Takeaways

- Sorting an array with exactly three distinct values is the Dutch National Flag problem, solvable in one pass with three pointers.
- The 2-swap case is the subtle one: mid must NOT advance, since the newly placed value still needs to be classified.
- This three-way partition generalizes the two-pointer partition pattern to any fixed small number of categories.

---

## 12. Final Summary

Sort Colors is solved with the Dutch National Flag three-pointer technique: low and high track the boundaries of the confirmed 0 and 2 regions, and mid scans through, swapping each value into place. Crucially, mid does not advance after a swap with high, since the newly placed value still needs to be examined, giving a single-pass O(n) time, O(1) space solution.

---

# Practice in the code editor

## Problem

Given an array nums with n objects colored red, white, or blue, sort them in-place so that objects of the same color are adjacent, with the colors in the order red, white, and blue.

We will use the integers 0, 1, and 2 to represent the color red, white, and blue, respectively.

You must solve this problem without using the library's sort function.

After sorting, all 0s come first, then all 1s, then all 2s, and the number of each value stays the same. A color may be missing from the array.

Follow up: Could you come up with a one-pass algorithm using only constant extra space?

Input format: The first line contains an integer n, the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print the sorted array on one line, with the elements separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [2,0,2,1,1,0]
Output: [0,0,1,1,2,2]
```

There are two 0s, two 1s and two 2s, placed in that order.
**Example 2**

```
Input:  nums = [2,0,1]
Output: [0,1,2]
```

One object of each color, ordered red, white, blue.

## Constraints

- `n == nums.length`
- `1 <= n <= 300`
- `nums[i] is either 0, 1, or 2`

## Hints

<details><summary>Hint 1</summary>

Use three pointers: low and mid starting at the beginning, high starting at the end.

</details>

<details><summary>Hint 2</summary>

If nums[mid] is 0, swap it with nums[low] and advance both low and mid.

</details>

<details><summary>Hint 3</summary>

If nums[mid] is 2, swap it with nums[high] and shrink high, but do NOT advance mid, since the newly swapped-in value still needs to be examined.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Dutch National Flag: three pointers low, mid, high. If nums[mid]
    // is 0, swap with low, advance both. If 1, advance mid only. If 2,
    // swap with high, shrink high (do NOT advance mid). Print the
    // sorted array, space separated.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Dutch National Flag: three pointers low, mid, high. If nums[mid]
        // is 0, swap with low, advance both. If 1, advance mid only. If 2,
        // swap with high, shrink high (do NOT advance mid). Print the
        // sorted array, space separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Dutch National Flag: three pointers low, mid, high. If nums[mid]
    # is 0, swap with low, advance both. If 1, advance mid only. If 2,
    # swap with high, shrink high (do NOT advance mid). Print the
    # sorted array, space separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Dutch National Flag: three pointers low, mid, high. If nums[mid]
// is 0, swap with low, advance both. If 1, advance mid only. If 2,
// swap with high, shrink high (do NOT advance mid). Print the
// sorted array, space separated.

```

## Sample test cases

**Test 1**

Input:

```
6
2 0 2 1 1 0
```

Expected output:

```
0 0 1 1 2 2
```
**Test 2**

Input:

```
3
2 0 1
```

Expected output:

```
0 1 2
```

