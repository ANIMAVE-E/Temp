# Find the Most Competitive Subsequence

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Deque, Stack, Greedy, Monotonic Stack · Category: Deque

> Find the lexicographically smallest length-k subsequence, using a monotonic increasing stack with a remaining-elements budget check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-the-most-competitive-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/find-the-most-competitive-subsequence

## 1. Problem Statement

Given an integer array nums and a positive integer k, return the most competitive subsequence of nums of length k. Subsequence a is more competitive than subsequence b of the same length if, at the first index where they differ, a has the smaller value.

![](../images/find-the-most-competitive-subsequence/1785061348391-243406081.png)

*A monotonic increasing stack, sized down to at most k, pops a worse recent choice when a strictly better one arrives and enough elements remain to still fill the target length.*

| Field | Details |
|---|---|
| Input | nums[] (order must be preserved, it is a subsequence), k (target length) |
| Competitiveness rule | Lexicographically smaller at the first differing position wins |
| Output | The single most competitive length-k subsequence |

---

## 2. Pattern Detection

"Most competitive" (lexicographically smallest) subsequence of a fixed length is a classic monotonic stack problem: greedily prefer smaller values early, but only discard a previously chosen larger value if there are still enough REMAINING elements in the array to reach the target length k after discarding it.

> 💡 **Connection**
> 
> The same "greedy monotonic stack with a remaining-elements budget check" idea as Remove K Digits, just building UP to exactly k elements instead of removing down to a target count.

---

## 3. Understand the Problem

Picture assembling a lineup of exactly k contestants, one at a time, in the order they appear. Whenever a new contestant would clearly beat the current LAST person in the lineup, that weaker last person should be swapped out, but only if there are still enough contestants left to come to still fill the lineup back up to k after the swap.

![](../images/find-the-most-competitive-subsequence/1785061350527-92309724.png)

*A weaker recent pick is replaced only if enough contestants remain to still reach size k.*

- A monotonic increasing stack (smallest values kept toward the bottom whenever possible) naturally builds the lexicographically smallest sequence.
- The pop condition needs a "budget check": popping is only allowed if (current stack size - 1) + (remaining elements including the current one) is still at least k, otherwise popping would make it impossible to ever reach length k.
- Once the stack has size k, no more pushes happen, since only exactly k elements are needed.

---

## 4. Understand with Examples

nums = [2,4,3,3,5,4,9,6], k = 4 (n = 8).

| i | num | Popped | Pushed? | Stack after |
|---|---|---|---|---|
| 0 | 2 | - | yes | [2] |
| 1 | 4 | - | yes | [2, 4] |
| 2 | 3 | 4 (3 =4 ok) | yes | [2, 3] |
| 3 | 3 | - | yes | [2, 3, 3] |
| 4 | 5 | - | yes | [2, 3, 3, 5] |
| 5 | 4 | 5 (4 =4 ok) | yes | [2, 3, 3, 4] |
| 6 | 9 | no pop (9 not smaller) | no (stack full) | [2, 3, 3, 4] |
| 7 | 6 | no pop (6 not smaller) | no (stack full) | [2, 3, 3, 4] |

> **Answer**
> 
> The final stack is [2, 3, 3, 4], matching the expected output. At i=6 and i=7, no popping happens even though 9 and 6 are irrelevant since they are larger than the stack top, and no room remains to push them anyway.

---

## 5. How Should We Think?

A brute-force approach could enumerate every possible length-k subsequence and compare them lexicographically, which is combinatorially infeasible for anything but tiny arrays.

The greedy monotonic-stack insight: to make the sequence lexicographically smallest, prefer a smaller value as early as possible, popping a larger recent choice whenever a smaller one arrives, AS LONG AS there are still enough elements remaining (including the current one) to eventually fill the stack back up to size k. This budget check is exactly what prevents over-popping.

---

## 6. Brute Force Solution

Enumerate every combination of k indices (preserving order), and keep the lexicographically smallest resulting subsequence.

**python**

```python
from itertools import combinations


def most_competitive(nums, k):
    best = None
    n = len(nums)
    for combo_indices in combinations(range(n), k):
        candidate = [nums[i] for i in combo_indices]
        if best is None or candidate < best:
            best = candidate
    return best


if __name__ == "__main__":
    print(most_competitive([3, 5, 2, 6], 2))
    print(most_competitive([2, 4, 3, 3, 5, 4, 9, 6], 4))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] mostCompetitive(int[] nums, int k) {
        List<Integer> combo = new ArrayList<>();
        return combine(nums, 0, k, combo, null);
    }

    static int[] combine(int[] nums, int start, int k, List<Integer> combo, int[] best) {
        int n = nums.length;
        if (combo.size() == k) {
            int[] candidate = new int[k];
            for (int i = 0; i < k; i++) candidate[i] = combo.get(i);
            if (best == null || isSmaller(candidate, best)) return candidate;
            return best;
        }
        for (int i = start; i <= n - (k - combo.size()); i++) {
            combo.add(nums[i]);
            best = combine(nums, i + 1, k, combo, best);
            combo.remove(combo.size() - 1);
        }
        return best;
    }

    static boolean isSmaller(int[] a, int[] b) {
        for (int i = 0; i < a.length; i++) {
            if (a[i] != b[i]) return a[i] < b[i];
        }
        return false;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(mostCompetitive(new int[]{3, 5, 2, 6}, 2)));
        System.out.println(Arrays.toString(mostCompetitive(new int[]{2, 4, 3, 3, 5, 4, 9, 6}, 4)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isSmaller(vector<int>& a, vector<int>& b) {
    for (int i = 0; i < (int)a.size(); i++) {
        if (a[i] != b[i]) return a[i] < b[i];
    }
    return false;
}

void combine(vector<int>& nums, int start, int k, vector<int>& combo, vector<int>& best) {
    int n = nums.size();
    if ((int)combo.size() == k) {
        if (best.empty() || isSmaller(combo, best)) best = combo;
        return;
    }
    for (int i = start; i <= n - (k - (int)combo.size()); i++) {
        combo.push_back(nums[i]);
        combine(nums, i + 1, k, combo, best);
        combo.pop_back();
    }
}

vector<int> mostCompetitive(vector<int>& nums, int k) {
    vector<int> combo, best;
    combine(nums, 0, k, combo, best);
    return best;
}

int main() {
    vector<int> nums1 = {3, 5, 2, 6};
    for (int x : mostCompetitive(nums1, 2)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {2, 4, 3, 3, 5, 4, 9, 6};
    for (int x : mostCompetitive(nums2, 4)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(C(n, k) * k) | Enumerates every length-k combination, each compared in O(k) |
| Space | O(k) | The current combination and best-so-far |

> **Bottleneck**
> 
> The number of combinations grows combinatorially, making this infeasible for n up to 10^5 as in the actual constraints.

---

## 8. Optimize the Solution

Use a monotonic increasing stack, capped at size k. For each number, pop the stack top while it is larger than the current number AND enough elements remain (stack size after popping, plus remaining array elements including the current one, is still at least k). Push the current number if the stack has fewer than k elements.

- Iterate nums once, maintaining a stack.
- Pop condition: stack not empty, top > current, and (stack.size() - 1 + remaining count) >= k.
- Push condition: stack.size() < k.

---

## 9. Optimized Solution

**python**

```python
def most_competitive(nums, k):
    stack = []
    n = len(nums)

    for i, num in enumerate(nums):
        while stack and stack[-1] > num and (len(stack) - 1 + n - i) >= k:
            stack.pop()
        if len(stack) < k:
            stack.append(num)

    return stack


if __name__ == "__main__":
    print(most_competitive([3, 5, 2, 6], 2))
    print(most_competitive([2, 4, 3, 3, 5, 4, 9, 6], 4))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] mostCompetitive(int[] nums, int k) {
        int n = nums.length;
        int[] stack = new int[k];
        int size = 0;

        for (int i = 0; i < n; i++) {
            while (size > 0 && stack[size - 1] > nums[i] && (size - 1 + n - i) >= k) {
                size--;
            }
            if (size < k) {
                stack[size++] = nums[i];
            }
        }
        return stack;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(mostCompetitive(new int[]{3, 5, 2, 6}, 2)));
        System.out.println(Arrays.toString(mostCompetitive(new int[]{2, 4, 3, 3, 5, 4, 9, 6}, 4)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> mostCompetitive(vector<int>& nums, int k) {
    int n = nums.size();
    vector<int> stack;

    for (int i = 0; i < n; i++) {
        while (!stack.empty() && stack.back() > nums[i] && ((int)stack.size() - 1 + n - i) >= k) {
            stack.pop_back();
        }
        if ((int)stack.size() < k) {
            stack.push_back(nums[i]);
        }
    }
    return stack;
}

int main() {
    vector<int> nums1 = {3, 5, 2, 6};
    for (int x : mostCompetitive(nums1, 2)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {2, 4, 3, 3, 5, 4, 9, 6};
    for (int x : mostCompetitive(nums2, 4)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, combination enumeration | O(C(n, k) * k) | O(k) |
| Optimized, monotonic stack with budget check | O(n) | O(k) |

---

## 11. Key Takeaways

- A "lexicographically smallest subsequence of fixed length" problem is a monotonic stack with a remaining-elements budget check on the pop condition.
- The budget check, (stack size - 1) + remaining elements >= k, is what prevents greedily popping too aggressively and running out of elements to reach the target length.
- This is the mirror image of Remove K Digits, which builds down to n-k elements instead of up to exactly k.

---

## 12. Final Summary

Find the Most Competitive Subsequence is solved with a monotonic increasing stack capped at size k, greedily popping a larger recent choice for a smaller new value whenever enough elements remain to still reach length k. This budget-checked greedy approach finds the lexicographically smallest length-k subsequence in a single O(n) pass.

---

# Practice in the code editor

## Problem

Given an integer array nums and a positive integer k, return the most competitive subsequence of nums of size k.

An array's subsequence is a resulting sequence obtained by erasing some (possibly zero) elements from the array, keeping the remaining elements in their original order.

We define that a subsequence a is more competitive than a subsequence b (of the same length) if in the first position where a and b differ, subsequence a has a number less than the corresponding number in b. For example, [1,3,4] is more competitive than [1,3,5] because the first position they differ is at the final number, and 4 is less than 5.

In other words, among all subsequences of length k, return the lexicographically smallest one. The answer is always unique as a sequence of values.

Input format: the first line contains two integers n and k separated by a space. The second line contains the n integers of nums separated by spaces.

Output format: print the k numbers of the most competitive subsequence on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [3,5,2,6], k = 2
Output: [2,6]
```

Among the set of every possible subsequence of length 2: {[3,5], [3,2], [3,6], [5,2], [5,6], [2,6]}, [2,6] is the most competitive.
**Example 2**

```
Input:  nums = [2,4,3,3,5,4,9,6], k = 4
Output: [2,3,3,4]
```

Pick greedily while leaving enough elements for the rest. The first pick must be among indices 0 to 4 and the smallest there is 2. The second pick is among indices 1 to 5, the smallest is 3 at index 2. The third pick is among indices 3 to 6, the smallest is 3 at index 3. The last pick is among indices 4 to 7, the smallest is 4. The result is [2,3,3,4].

## Constraints

- `1 <= nums.length <= 10^5`
- `0 <= nums[i] <= 10^9`
- `1 <= k <= nums.length`

## Hints

<details><summary>Hint 1</summary>

Use a monotonic increasing stack, capped at size k.

</details>

<details><summary>Hint 2</summary>

Pop the stack's top while it is greater than the current number AND enough elements remain (stack size after popping, plus remaining elements including the current one, is still at least k).

</details>

<details><summary>Hint 3</summary>

Push the current number only if the stack currently has fewer than k elements.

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
    // Maintain a monotonic increasing stack capped at size k. Pop the
    // top while it is larger than the current number AND enough
    // elements remain to still reach size k. Push if the stack has
    // room. Print the final stack, space separated.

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
        // Maintain a monotonic increasing stack capped at size k. Pop the
        // top while it is larger than the current number AND enough
        // elements remain to still reach size k. Push if the stack has
        // room. Print the final stack, space separated.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Maintain a monotonic increasing stack capped at size k. Pop the
    # top while it is larger than the current number AND enough
    # elements remain to still reach size k. Push if the stack has
    # room. Print the final stack, space separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Maintain a monotonic increasing stack capped at size k. Pop the
// top while it is larger than the current number AND enough
// elements remain to still reach size k. Push if the stack has
// room. Print the final stack, space separated.

```

## Sample test cases

**Test 1**

Input:

```
4 2
3 5 2 6
```

Expected output:

```
2 6
```
**Test 2**

Input:

```
8 4
2 4 3 3 5 4 9 6
```

Expected output:

```
2 3 3 4
```

