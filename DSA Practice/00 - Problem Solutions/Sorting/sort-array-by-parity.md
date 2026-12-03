# Sort Array By Parity

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Sorting, Two Pointers, Array · Category: Sorting

> Rearrange an array so all even elements come before odd elements, using an in-place two-pointer partition.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sort-array-by-parity  
Code editor: https://algorithmxlr8.io/solve-dsa/sort-array-by-parity

## 1. Problem Statement

Given an integer array nums, rearrange it so that all even elements appear before all odd elements. Any arrangement satisfying this condition is accepted; this document uses one specific two-pointer algorithm and shows its exact deterministic output.

![](../images/sort-array-by-parity/1785061944292-418721411.png)

*Two pointers converge inward, swapping only when both are stuck on the wrong parity.*

| Field | Details |
|---|---|
| Input | nums[] (arbitrary order) |
| Output | Same elements, evens before odds, any valid relative order accepted |
| Constraint | In-place rearrangement is possible and preferred for O(1) extra space |

---

## 2. Pattern Detection

Partitioning an array into two groups based on a boolean condition (even versus odd) from both ends inward is the classic two-pointer partition pattern, the same idea behind partitioning a Quicksort pivot or the Dutch National Flag problem.

> 💡 **Connection**
> 
> A left pointer looking for a value in the "wrong" group and a right pointer looking for a value in the other "wrong" group, swapping when both are stuck, is a reusable partition technique across many array rearrangement problems.

---

## 3. Understand the Problem

Picture a sorter standing at both ends of a row of numbered cards, working inward. The left hand skips over any card that is already even (it is already in the right place). The right hand skips over any card that is already odd (also already in place). When both hands are stuck on a card in the wrong group, they swap those two cards and both step one position inward.

![](../images/sort-array-by-parity/1785061946449-272312111.png)

*Both pointers skip correctly-placed values and swap only when both are stuck.*

- left advances past any already-even value; right retreats past any already-odd value.
- A swap only happens when left points to an odd value AND right points to an even value, both simultaneously "stuck."
- The process is done when left meets or passes right, at which point every even value is to the left of every odd value.

---

## 4. Understand with Examples

nums = [3,1,2,4]. left=0, right=3.

| Step | left | right | Action | Array after |
|---|---|---|---|---|
| 1 | 0 | 3 | arr[0]=3 is odd, arr[3]=4 is even, both stuck: swap | [4, 1, 2, 3] |
| 2 | 1 | 2 | arr[1]=1 is odd, arr[2]=2 is even, both stuck: swap | [4, 2, 1, 3] |
| 3 | 2 | 1 | left >= right, stop | [4, 2, 1, 3] |

> **Answer**
> 
> The final array is [4, 2, 1, 3]. Both evens (4, 2) appear before both odds (1, 3), satisfying the condition, and this is exactly the deterministic result of this specific two-pointer algorithm on this input.

---

## 5. How Should We Think?

A simple approach separates the array into two new lists, one for evens and one for odds, then concatenates them. This is correct and easy to reason about, but uses O(n) extra space.

Since the goal only cares about the RELATIVE grouping (not a specific order within each group), an in-place two-pointer partition achieves the same result using no extra array: converge from both ends, and swap only when a value is found on the wrong side.

---

## 6. Brute Force Solution

Build two separate lists (evens and odds) in a single pass, then concatenate them.

**python**

```python
def sort_array_by_parity(nums):
    evens = [x for x in nums if x % 2 == 0]
    odds = [x for x in nums if x % 2 == 1]
    return evens + odds


if __name__ == "__main__":
    print(sort_array_by_parity([3, 1, 2, 4]))
    print(sort_array_by_parity([0]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] sortArrayByParity(int[] nums) {
        List<Integer> evens = new ArrayList<>();
        List<Integer> odds = new ArrayList<>();
        for (int n : nums) {
            if (n % 2 == 0) evens.add(n); else odds.add(n);
        }
        int[] result = new int[nums.length];
        int idx = 0;
        for (int n : evens) result[idx++] = n;
        for (int n : odds) result[idx++] = n;
        return result;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(sortArrayByParity(new int[]{3, 1, 2, 4})));
        System.out.println(Arrays.toString(sortArrayByParity(new int[]{0})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> sortArrayByParity(vector<int>& nums) {
    vector<int> evens, odds;
    for (int n : nums) {
        if (n % 2 == 0) evens.push_back(n); else odds.push_back(n);
    }
    evens.insert(evens.end(), odds.begin(), odds.end());
    return evens;
}

int main() {
    vector<int> nums1 = {3, 1, 2, 4};
    for (int x : sortArrayByParity(nums1)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {0};
    for (int x : sortArrayByParity(nums2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n) | Single pass to classify, single pass to concatenate |
| Space | O(n) | Two new lists holding all n elements combined |

> **Bottleneck**
> 
> The extra O(n) space for the two new lists is unnecessary, since the array can be rearranged in place.

---

## 8. Optimize the Solution

Use two pointers starting at both ends, converging inward. Advance left past already-even values, retreat right past already-odd values, and swap the two "stuck" values whenever left points to odd and right points to even, then move both pointers inward. This achieves the same grouping in place, with no extra array.

- left moves right while arr[left] is even.
- right moves left while arr[right] is odd.
- When both are stuck (left is odd, right is even), swap them and advance both pointers.

---

## 9. Optimized Solution

**python**

```python
def sort_array_by_parity(nums):
    arr = nums[:]
    left, right = 0, len(arr) - 1

    while left < right:
        if arr[left] % 2 == 0:
            left += 1
        elif arr[right] % 2 == 1:
            right -= 1
        else:
            arr[left], arr[right] = arr[right], arr[left]
            left += 1
            right -= 1

    return arr


if __name__ == "__main__":
    print(sort_array_by_parity([3, 1, 2, 4]))
    print(sort_array_by_parity([0]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] sortArrayByParity(int[] nums) {
        int[] arr = nums.clone();
        int left = 0, right = arr.length - 1;

        while (left < right) {
            if (arr[left] % 2 == 0) {
                left++;
            } else if (arr[right] % 2 == 1) {
                right--;
            } else {
                int tmp = arr[left];
                arr[left] = arr[right];
                arr[right] = tmp;
                left++;
                right--;
            }
        }
        return arr;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(sortArrayByParity(new int[]{3, 1, 2, 4})));
        System.out.println(Arrays.toString(sortArrayByParity(new int[]{0})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> sortArrayByParity(vector<int>& nums) {
    vector<int> arr = nums;
    int left = 0, right = arr.size() - 1;

    while (left < right) {
        if (arr[left] % 2 == 0) {
            left++;
        } else if (arr[right] % 2 == 1) {
            right--;
        } else {
            swap(arr[left], arr[right]);
            left++;
            right--;
        }
    }
    return arr;
}

int main() {
    vector<int> nums1 = {3, 1, 2, 4};
    for (int x : sortArrayByParity(nums1)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {0};
    for (int x : sortArrayByParity(nums2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, two new lists | O(n) | O(n) |
| Optimized, two-pointer in-place partition | O(n) | O(1) |

---

## 11. Key Takeaways

- Grouping elements by a boolean condition, without caring about order within each group, is solvable in-place with a two-pointer partition.
- Advancing each pointer past already-correctly-placed values, and swapping only when both are stuck, is the general Dutch-flag-style partition pattern.
- This technique reapplies to any "rearrange so all X come before all not-X" problem, regardless of what X represents.

---

## 12. Final Summary

Sort Array By Parity is solved with an in-place two-pointer partition: a left pointer skips already-even values, a right pointer skips already-odd values, and a swap resolves the two "stuck" positions when found, converging to a fully grouped array in O(n) time and O(1) extra space.

---

# Practice in the code editor

## Problem

Given an integer array nums, move all the even integers at the beginning of the array followed by all the odd integers.

Return any array that satisfies this condition. On LeetCode any such arrangement is accepted. This judge compares the output exactly, so it expects the arrangement produced by the following in-place two-pointer partition.

Use an index i starting at 0 and an index j starting at n - 1. While i < j:
- If nums[i] is even, increase i.
- Otherwise, if nums[j] is odd, decrease j.
- Otherwise nums[i] is odd and nums[j] is even: swap nums[i] and nums[j], then increase i and decrease j.

In other words, the leftmost odd value that is still out of place is swapped with the rightmost even value that is still out of place, until the two meet. Elements that are already in the correct part are never moved. 0 counts as even.

Input format: The first line contains an integer n, the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print the rearranged array on one line, with the elements separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [3,1,2,4]
Output: [4,2,1,3]
```

i = 0 points to 3 (odd) and j = 3 points to 4 (even), so they are swapped: [4,1,2,3]. Now i = 1 points to 1 (odd) and j = 2 points to 2 (even), so they are swapped: [4,2,1,3]. Then i > j and the process stops. LeetCode would also accept [2,4,3,1], but this judge expects [4,2,1,3].
**Example 2**

```
Input:  nums = [0]
Output: [0]
```

A single element needs no swaps.

## Constraints

- `1 <= nums.length <= 5000`
- `0 <= nums[i] <= 5000`

## Hints

<details><summary>Hint 1</summary>

Use two pointers, left starting at index 0 and right at the last index.

</details>

<details><summary>Hint 2</summary>

Advance left while it already points to an even value; retreat right while it already points to an odd value.

</details>

<details><summary>Hint 3</summary>

When left points to an odd value and right points to an even value simultaneously, swap them and move both pointers inward.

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
    // Two pointers from both ends: advance left past already-even
    // values, retreat right past already-odd values, swap the two
    // "stuck" values and step both inward. Print the resulting array,
    // space separated.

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
        // Two pointers from both ends: advance left past already-even
        // values, retreat right past already-odd values, swap the two
        // "stuck" values and step both inward. Print the resulting array,
        // space separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Two pointers from both ends: advance left past already-even
    # values, retreat right past already-odd values, swap the two
    # "stuck" values and step both inward. Print the resulting array,
    # space separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Two pointers from both ends: advance left past already-even
// values, retreat right past already-odd values, swap the two
// "stuck" values and step both inward. Print the resulting array,
// space separated.

```

## Sample test cases

**Test 1**

Input:

```
4
3 1 2 4
```

Expected output:

```
4 2 1 3
```
**Test 2**

Input:

```
1
0
```

Expected output:

```
0
```

