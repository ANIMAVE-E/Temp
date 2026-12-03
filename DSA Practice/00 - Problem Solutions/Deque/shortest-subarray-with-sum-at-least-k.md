# Shortest Subarray with Sum at Least K

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Deque, Prefix Sum, Monotonic Deque · Category: Deque

> Find the shortest subarray with sum at least k, allowing negative numbers, using a monotonic deque of prefix-sum indices.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shortest-subarray-with-sum-at-least-k  
Code editor: https://algorithmxlr8.io/solve-dsa/shortest-subarray-with-sum-at-least-k

## 1. Problem Statement

Given an integer array nums (which may contain negative numbers) and an integer k, return the length of the shortest non-empty contiguous subarray whose sum is at least k. Return -1 if no such subarray exists.

![](../images/shortest-subarray-with-sum-at-least-k/1785061525441-171608928.png)

*A monotonic deque of prefix-sum indices finds, for every right endpoint, the closest valid left endpoint in O(1) amortized.*

| Field | Details |
|---|---|
| Input | nums[] (can contain negative numbers), k (target minimum sum) |
| Subarray | Contiguous, non-empty |
| Goal | Minimize length while sum >= k |
| Note | Negative numbers rule out a simple two-pointer sliding window, since the window sum is not monotonic as it grows |

---

## 2. Pattern Detection

"Shortest subarray with sum at least k" over an array with negatives is a prefix-sum problem: subarray sum from j+1 to i equals prefix[i] - prefix[j]. Finding the shortest such subarray means, for each i, finding the LARGEST j = k. A monotonic increasing deque of prefix indices maintains exactly the useful candidates for this search.

> 💡 **Connection**
> 
> This extends the "prefix sum plus monotonic structure" idea from Jump Game VI and Constrained Subsequence Sum, but here the deque holds prefix INDICES ordered by prefix VALUE, not dp values, and both ends of the deque are actively used.

---

## 3. Understand the Problem

Picture a hiker tracking cumulative distance traveled (which can occasionally decrease if walking backward, hence negative array values). The hiker wants the shortest stretch of the walk covering at least k units of net forward distance. A checkpoint from earlier in the walk is only useful if its cumulative distance is smaller than a LATER checkpoint's, since a later, smaller cumulative distance would always give a shorter, equally valid or better stretch.

![](../images/shortest-subarray-with-sum-at-least-k/1785061527412-414721058.png)

*Only checkpoints with strictly increasing cumulative distance are worth remembering.*

- prefix[i] - prefix[j] >= k (for j < i) means the subarray from index j to i-1 has sum at least k.
- For a fixed i, the best (largest, closest) valid j is found among indices with the SMALLEST prefix values, since a smaller prefix[j] makes the difference bigger (easier to satisfy the sum condition) and, once found, using the LARGEST such j minimizes length.
- A monotonic increasing deque of indices by prefix value keeps only "still useful" candidates: any index whose prefix value is not smaller than a later index's prefix value can never be the best choice again.

---

## 4. Understand with Examples

nums = [2,-1,2], k = 3. prefix = [0, 2, 1, 3].

| i | prefix[i] | Front check (pop + record) | Back check (pop dominated) | Deque after |
|---|---|---|---|---|
| 0 | 0 | - | - | [0] |
| 1 | 2 | 2-0=2 < 3, no pop | - | [0, 1] |
| 2 | 1 | 1-0=1 < 3, no pop | prefix[1]=2 >= prefix[2]=1, pop index 1 | [0, 2] |
| 3 | 3 | 3-0=3 >= 3, pop index 0, record length 3-0=3 | - | [2, 3] |

> **Answer**
> 
> The shortest valid subarray has length 3, matching the expected output. It corresponds to the entire array [2,-1,2], whose sum is exactly 3.

---

## 5. How Should We Think?

A direct approach checks every pair (j, i) with j < i, computing prefix[i] - prefix[j] and tracking the minimum i - j among valid pairs. This is correct but quadratic.

The key structural insight for the speedup: for a fixed i, only indices j with a SMALLER prefix value than any later candidate can ever be useful, since a larger prefix[j] value makes the sum condition harder to satisfy without ever being closer (smaller i - j) either. This lets a monotonic increasing deque discard dominated indices from the back immediately, while the front is checked (and popped) whenever the current prefix minus the front is already big enough, since once satisfied, popping the front cannot help future i values find a SHORTER length either.

---

## 6. Brute Force Solution

Compute prefix sums, then check every pair (j, i) with j < i directly for the sum condition, tracking the minimum valid length.

**python**

```python
def shortest_subarray(nums, k):
    n = len(nums)
    prefix = [0] * (n + 1)
    for i in range(n):
        prefix[i + 1] = prefix[i] + nums[i]

    best = float('inf')
    for i in range(n + 1):
        for j in range(i):
            if prefix[i] - prefix[j] >= k:
                best = min(best, i - j)

    return best if best != float('inf') else -1


if __name__ == "__main__":
    print(shortest_subarray([1], 1))
    print(shortest_subarray([1, 2], 4))
    print(shortest_subarray([2, -1, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static int shortestSubarray(int[] nums, int k) {
        int n = nums.length;
        long[] prefix = new long[n + 1];
        for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

        int best = Integer.MAX_VALUE;
        for (int i = 0; i <= n; i++) {
            for (int j = 0; j < i; j++) {
                if (prefix[i] - prefix[j] >= k) {
                    best = Math.min(best, i - j);
                }
            }
        }
        return best == Integer.MAX_VALUE ? -1 : best;
    }

    public static void main(String[] args) {
        System.out.println(shortestSubarray(new int[]{1}, 1));
        System.out.println(shortestSubarray(new int[]{1, 2}, 4));
        System.out.println(shortestSubarray(new int[]{2, -1, 2}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int shortestSubarray(vector<int>& nums, int k) {
    int n = nums.size();
    vector<long long> prefix(n + 1, 0);
    for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

    int best = INT_MAX;
    for (int i = 0; i <= n; i++) {
        for (int j = 0; j < i; j++) {
            if (prefix[i] - prefix[j] >= k) {
                best = min(best, i - j);
            }
        }
    }
    return best == INT_MAX ? -1 : best;
}

int main() {
    vector<int> nums1 = {1};
    cout << shortestSubarray(nums1, 1) << endl;
    vector<int> nums2 = {1, 2};
    cout << shortestSubarray(nums2, 4) << endl;
    vector<int> nums3 = {2, -1, 2};
    cout << shortestSubarray(nums3, 3) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | Every pair (j, i) is checked directly |
| Space | O(n) | The prefix sum array |

> **Bottleneck**
> 
> Most pairs are irrelevant, since a j with a larger prefix value than some later j' can never be the useful choice once j' is available, but the brute force still checks them all.

---

## 8. Optimize the Solution

Maintain a monotonic increasing deque of prefix-sum indices. For each i, first pop from the FRONT while the current prefix minus the front prefix satisfies the sum condition, recording the length each time (the front is always the best/closest valid j once found, so popping it is safe and correct). Then pop from the BACK any indices whose prefix value is greater than or equal to the current one, since they can never be a better choice than the current index going forward. Finally push the current index.

- Build the prefix sum array, O(n).
- For each i, pop front while prefix[i] - prefix[front] >= k, recording i - front each time.
- Pop back while prefix[back] >= prefix[i] (dominated), then push i.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


def shortest_subarray(nums, k):
    n = len(nums)
    prefix = [0] * (n + 1)
    for i in range(n):
        prefix[i + 1] = prefix[i] + nums[i]

    dq = deque()
    best = float('inf')

    for i in range(n + 1):
        while dq and prefix[i] - prefix[dq[0]] >= k:
            best = min(best, i - dq.popleft())
        while dq and prefix[dq[-1]] >= prefix[i]:
            dq.pop()
        dq.append(i)

    return best if best != float('inf') else -1


if __name__ == "__main__":
    print(shortest_subarray([1], 1))
    print(shortest_subarray([1, 2], 4))
    print(shortest_subarray([2, -1, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static int shortestSubarray(int[] nums, int k) {
        int n = nums.length;
        long[] prefix = new long[n + 1];
        for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

        Deque<Integer> dq = new ArrayDeque<>();
        int best = Integer.MAX_VALUE;

        for (int i = 0; i <= n; i++) {
            while (!dq.isEmpty() && prefix[i] - prefix[dq.peekFirst()] >= k) {
                best = Math.min(best, i - dq.pollFirst());
            }
            while (!dq.isEmpty() && prefix[dq.peekLast()] >= prefix[i]) {
                dq.pollLast();
            }
            dq.addLast(i);
        }
        return best == Integer.MAX_VALUE ? -1 : best;
    }

    public static void main(String[] args) {
        System.out.println(shortestSubarray(new int[]{1}, 1));
        System.out.println(shortestSubarray(new int[]{1, 2}, 4));
        System.out.println(shortestSubarray(new int[]{2, -1, 2}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int shortestSubarray(vector<int>& nums, int k) {
    int n = nums.size();
    vector<long long> prefix(n + 1, 0);
    for (int i = 0; i < n; i++) prefix[i + 1] = prefix[i] + nums[i];

    deque<int> dq;
    int best = INT_MAX;

    for (int i = 0; i <= n; i++) {
        while (!dq.empty() && prefix[i] - prefix[dq.front()] >= k) {
            best = min(best, i - dq.front());
            dq.pop_front();
        }
        while (!dq.empty() && prefix[dq.back()] >= prefix[i]) {
            dq.pop_back();
        }
        dq.push_back(i);
    }
    return best == INT_MAX ? -1 : best;
}

int main() {
    vector<int> nums1 = {1};
    cout << shortestSubarray(nums1, 1) << endl;
    vector<int> nums2 = {1, 2};
    cout << shortestSubarray(nums2, 4) << endl;
    vector<int> nums3 = {2, -1, 2};
    cout << shortestSubarray(nums3, 3) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, all-pairs check | O(n^2) | O(n) |
| Optimized, monotonic deque | O(n) | O(n) |

---

## 11. Key Takeaways

- Subarray sum problems, especially with negative numbers, are naturally rephrased in terms of prefix sum differences.
- When the array can contain negatives, a two-pointer sliding window is unsound (window sum is not monotonic); a monotonic deque of prefix indices is the correct generalization.
- Popping from both ends of the deque serves different purposes: the front pop finds and records valid answers, while the back pop discards indices that can never be useful again.

---

## 12. Final Summary

Shortest Subarray with Sum at Least K is solved by rephrasing the sum condition as a prefix-sum difference, then using a monotonic increasing deque of prefix indices: front pops find and record valid shortest lengths, and back pops discard indices dominated by a smaller, later prefix value, giving an O(n) solution that correctly handles negative numbers.

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return the length of the shortest non-empty subarray of nums with a sum of at least k. If there is no such subarray, return -1.

A subarray is a contiguous part of an array.

nums may contain negative numbers, so making a subarray longer can make its sum smaller, and a subarray of length 1 counts if that single element is at least k. Only the length of the shortest qualifying subarray is returned, not the subarray itself.

Input format: The first line contains two integers n and k separated by a space, where n is the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print a single integer, the length of the shortest non-empty subarray whose sum is at least k, or -1 if there is none.

## Examples

**Example 1**

```
Input:  nums = [1], k = 1
Output: 1
```

The subarray [1] has sum 1, which is at least 1, so the answer is 1.
**Example 2**

```
Input:  nums = [1,2], k = 4
Output: -1
```

The largest possible sum is 1 + 2 = 3, which is less than 4, so no subarray qualifies.
**Example 3**

```
Input:  nums = [2,-1,2], k = 3
Output: 3
```

No single element and no pair of adjacent elements reaches 3 (the pairs sum to 1). The whole array has sum 3, so the answer is 3.

## Constraints

- `1 <= nums.length <= 10^5`
- `-10^5 <= nums[i] <= 10^5`
- `1 <= k <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Rephrase the sum of a subarray from index j to i-1 as prefix[i] - prefix[j].

</details>

<details><summary>Hint 2</summary>

Maintain a monotonic increasing deque of prefix indices; the front holds the smallest, oldest useful prefix value.

</details>

<details><summary>Hint 3</summary>

For each i, pop the front while the sum condition is met (recording the length), then pop the back while it is dominated by the current, smaller-or-equal prefix value.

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
    // Build prefix sums. Maintain a monotonic increasing deque of
    // prefix indices. For each i, pop the front while prefix[i] -
    // prefix[front] >= k, recording i - front each time; then pop the
    // back while prefix[back] >= prefix[i]. Print the shortest length
    // found, or -1.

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
        // Build prefix sums. Maintain a monotonic increasing deque of
        // prefix indices. For each i, pop the front while prefix[i] -
        // prefix[front] >= k, recording i - front each time; then pop the
        // back while prefix[back] >= prefix[i]. Print the shortest length
        // found, or -1.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Build prefix sums. Maintain a monotonic increasing deque of
    # prefix indices. For each i, pop the front while prefix[i] -
    # prefix[front] >= k, recording i - front each time; then pop the
    # back while prefix[back] >= prefix[i]. Print the shortest length
    # found, or -1.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Build prefix sums. Maintain a monotonic increasing deque of
// prefix indices. For each i, pop the front while prefix[i] -
// prefix[front] >= k, recording i - front each time; then pop the
// back while prefix[back] >= prefix[i]. Print the shortest length
// found, or -1.

```

## Sample test cases

**Test 1**

Input:

```
1 1
1
```

Expected output:

```
1
```
**Test 2**

Input:

```
2 4
1 2
```

Expected output:

```
-1
```
**Test 3**

Input:

```
3 3
2 -1 2
```

Expected output:

```
3
```

