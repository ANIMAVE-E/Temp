# Defuse the Bomb

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: separate positive/negative-k logic versus a single normalized direction-and-step loop for circular neighbor summing.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/defuse-the-bomb  
Code editor: https://algorithmxlr8.io/solve-dsa/defuse-the-bomb

## 1. Problem Statement

You have a bomb to defuse, represented by a circular array of integers **code** and a key **k**. Replace every element of code with a new value: if k is positive, the sum of the next k elements (wrapping around); if k is negative, the sum of the previous k elements, using the absolute value of k (also wrapping around); if k is 0, replace every element with 0. Return the decrypted array.

![](../images/defuse-the-bomb/1785004331508-990455206.png)

*Each position sums its k circular neighbors, in the direction k indicates*

| Aspect | Detail |
|---|---|
| Input | A circular array code and an integer key k |
| Output | A new array where each position holds the sum of its k neighbors (ahead if k > 0, behind if k < 0), or all zeros if k == 0 |
| Goal | Compute this for every position, correctly handling the circular wraparound |
| Constraints | n == code.length; 1 <= n <= 100; 1 <= code[i] <= 100; -(n-1) <= k <= n-1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The array is explicitly CIRCULAR | Use modulo arithmetic to wrap indices back to the start once they run past the end (or before the beginning) |
| Every position needs a sum of some fixed number of neighbors | A sliding-window-style neighbor sum, just computed independently per position here rather than incrementally |
| The direction (ahead vs behind) depends on the sign of k | Normalize the direction and step count once, then reuse identical logic for both cases |

---

## 3. Understand the Problem

Given a circular array code and a key k, replace every element with the sum of its k neighbors in the direction indicated by the sign of k, or with 0 everywhere if k is 0.

> **Analogy: Reading Values Off a Circular Dial**
> 
> Like standing at each mark of a circular dial and reading off the sum of the next few marks clockwise (or the previous few, counter-clockwise), wrapping back to the start once you pass the top of the dial.

![](../images/defuse-the-bomb/1785004333358-150378400.png)

*Look ahead or behind by k positions on a circle, wrapping around as needed*

---

## 4. Understand with Examples

### Example: code = [5, 7, 1, 4], k = 3

| Step | Result | Why |
|---|---|---|
| Position 0 sums the next 3 values: 7, 1, 4 | 12 | Since k is positive, look ahead by k positions |
| Position 3 sums the next 3 values, wrapping: 5, 7, 1 (positions 0, 1, 2) | 13 | Position 3 plus 1 wraps around past the end back to position 0 |
| Answer | [12, 10, 16, 13] | Every position's new value is the sum of its next 3 neighbors, wrapping around the circle |

### Example: code = [1, 2, 3, 4], k = 0

Since k is exactly 0, every position is simply replaced with 0, regardless of the original values.

### Example: code = [2, 4, 9, 3], k = -2

Since k is negative, each position sums the previous 2 values instead, wrapping backward around the circle when needed, giving [12, 5, 6, 13].

---

## 5. How Should We Think?

Before writing separate logic for positive and negative k, notice that both cases are really the same operation, just looking in opposite directions.

> 💡 **Building the Intuition**
> 
> Observation 1: A positive k means "sum the next k elements", and a negative k means "sum the previous |k| elements" -- these are mirror images of the same task, just with the direction of travel flipped.  
>   
> Observation 2: Rather than writing two separate code paths, normalize k into a direction (+1 or -1) and a step count (the absolute value of k), then use one shared loop for both cases.  
>   
> Observation 3: Since the array is circular, any index that runs past the end or before the beginning needs to wrap back around; this is exactly what the modulo operator does, as long as negative results are also corrected back into range.  
>   
> Observation 4: For each position i, sum the k neighbors found by repeatedly stepping in the chosen direction, wrapping the index with modulo at every step.  
>   
> Whenever a problem involves a circular array and "looking ahead" or "looking behind" by some fixed count, normalizing the direction once and handling the wraparound with modulo arithmetic keeps the logic simple and shared between cases.

This "normalize the direction, then reuse one shared loop" idea avoids duplicating nearly identical logic for the positive-k and negative-k cases.

---

## 6. Brute Force Solution

For every position, directly sum its k neighbors in the appropriate direction, using modulo arithmetic to wrap the index around the circle.

### Step by step algorithm

- If k is 0, immediately return an array of all zeros, since no summing is needed at all.
- Otherwise, for each position, sum either the next k elements (if k is positive) or the previous |k| elements (if k is negative), wrapping indices around the circle with modulo.

**python**

```python
def decrypt(code, k):
    n = len(code)
    result = [0] * n
    if k == 0:
        return result
    for i in range(n):
        total = 0
        if k > 0:
            for j in range(1, k + 1):
                total += code[(i + j) % n]                                # look ahead, wrapping around the circle
        else:
            for j in range(1, -k + 1):
                total += code[(i - j) % n]                                # look behind, wrapping around the circle
        result[i] = total
    return result


if __name__ == "__main__":
    print(decrypt([5, 7, 1, 4], 3))
```

**java**

```java
import java.util.*;

public class Main {
    int[] decrypt(int[] code, int k) {
        int n = code.length;
        int[] result = new int[n];
        if (k == 0) return result;
        for (int i = 0; i < n; i++) {
            int total = 0;
            if (k > 0) {
                for (int j = 1; j <= k; j++) {
                    total += code[(i + j) % n];                                  // look ahead, wrapping around the circle
                }
            } else {
                for (int j = 1; j <= -k; j++) {
                    total += code[((i - j) % n + n) % n];                        // look behind, wrapping around the circle
                }
            }
            result[i] = total;
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(java.util.Arrays.toString(solution.decrypt(new int[]{5, 7, 1, 4}, 3)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> decrypt(vector<int>& code, int k) {
    int n = (int)code.size();
    vector<int> result(n, 0);
    if (k == 0) return result;
    for (int i = 0; i < n; i++) {
        int total = 0;
        if (k > 0) {
            for (int j = 1; j <= k; j++) {
                total += code[(i + j) % n];                                    // look ahead, wrapping around the circle
            }
        } else {
            for (int j = 1; j <= -k; j++) {
                total += code[((i - j) % n + n) % n];                          // look behind, wrapping around the circle
            }
        }
        result[i] = total;
    }
    return result;
}

int main() {
    vector<int> codeArr = {5, 7, 1, 4};
    vector<int> res = decrypt(codeArr, 3);
    for (int i = 0; i < (int)res.size(); i++) cout << res[i] << (i + 1 < (int)res.size() ? ' ' : '\n');
    return 0;
}
```

### Why the code is written this way

- The k == 0 case is handled as an immediate early return, since no looping or summing logic applies to it at all.
- The positive and negative cases are written as two separate loops here, since the direction of the modulo arithmetic differs slightly between them, even though the ideas are mirror images of each other.
- The negative case explicitly adds n before taking modulo, since a raw negative index modulo n in some languages does not automatically wrap into the valid positive range.

---

## 7. Analyze the Brute Force

Every position's true neighbor sum is computed directly, so the correct decrypted array is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n * k), since each of the n positions sums up to k neighbors.  
> **Space:** O(n) for the result array (required regardless of approach, since a new array must be returned).

**Limitation:** with n and k both small (n <= 100), this direct approach is already fast enough in practice, but writing separate logic for the positive and negative cases duplicates nearly identical work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force works correctly but repeats almost the same logic twice, once for looking ahead and once for looking behind. Since both cases are really "step in some direction, k times, summing as you go", normalizing k into a direction (+1 or -1) and a step count (the absolute value of k) lets a single shared loop handle both cases identically, removing the duplicated logic without changing the overall time complexity.

Determine the direction (+1 if k is positive, -1 if k is negative) and the number of steps (the absolute value of k) once. Then, for every position, sum the values found by repeatedly stepping in that direction, wrapping each index around the circle with modulo.

---

## 9. Optimized Solution

Normalize the direction and step count once, then reuse a single shared loop for every position, regardless of whether k was originally positive or negative.

### Dry run for code = [5, 7, 1, 4], k = 3

| Position i | Neighbors summed (wrapping) | Result | Why |
|---|---|---|---|
| 0 | positions 1, 2, 3: 7, 1, 4 | 12 | Direction is +1 (ahead), 3 steps, none of which wrap past the end |
| 1 | positions 2, 3, 0: 1, 4, 5 | 10 | The third step (position 4) wraps back around to position 0 |
| 2 | positions 3, 0, 1: 4, 5, 7 | 16 | The second and third steps wrap back around to positions 0 and 1 |
| 3 | positions 0, 1, 2: 5, 7, 1 | 13 | All three steps wrap back around, since position 3 is the last one |

**python**

```python
def decrypt(code, k):
    n = len(code)
    result = [0] * n
    if k == 0:
        return result
    direction = 1 if k > 0 else -1
    steps = abs(k)
    for i in range(n):
        total = 0
        for j in range(1, steps + 1):
            total += code[(i + direction * j) % n]                       # accumulate the same k neighbors regardless of direction
        result[i] = total
    return result


if __name__ == "__main__":
    print(decrypt([5, 7, 1, 4], 3))
```

**java**

```java
import java.util.*;

public class Main {
    int[] decrypt(int[] code, int k) {
        int n = code.length;
        int[] result = new int[n];
        if (k == 0) return result;
        int direction = k > 0 ? 1 : -1;
        int steps = Math.abs(k);
        for (int i = 0; i < n; i++) {
            int total = 0;
            for (int j = 1; j <= steps; j++) {
                int idx = ((i + direction * j) % n + n) % n;                     // accumulate the same k neighbors regardless of direction
                total += code[idx];
            }
            result[i] = total;
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(java.util.Arrays.toString(solution.decrypt(new int[]{5, 7, 1, 4}, 3)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> decrypt(vector<int>& code, int k) {
    int n = (int)code.size();
    vector<int> result(n, 0);
    if (k == 0) return result;
    int direction = k > 0 ? 1 : -1;
    int steps = abs(k);
    for (int i = 0; i < n; i++) {
        int total = 0;
        for (int j = 1; j <= steps; j++) {
            int idx = ((i + direction * j) % n + n) % n;                       // accumulate the same k neighbors regardless of direction
            total += code[idx];
        }
        result[i] = total;
    }
    return result;
}

int main() {
    vector<int> codeArr = {5, 7, 1, 4};
    vector<int> res = decrypt(codeArr, 3);
    for (int i = 0; i < (int)res.size(); i++) cout << res[i] << (i + 1 < (int)res.size() ? ' ' : '\n');
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n * k), the same as the brute force, since the direct nature of the summing doesn't change.  
> **Space:** O(n) for the result array.

### Why This Works

Normalizing k into a single direction and step count means the exact same loop body correctly handles both the "look ahead" and "look behind" cases, since stepping by -1 repeatedly is identical in structure to stepping by +1 repeatedly, just moving the other way around the circle. The modulo arithmetic, corrected to always land in the valid range [0, n-1], is what makes the wraparound behave correctly regardless of which direction is being used.

| Case | Direction | Steps |
|---|---|---|
| k > 0 (look ahead) | +1 | k |
| k < 0 (look behind) | -1 | absolute value of k |
| k == 0 | Not applicable | Immediately return all zeros |

### Code walkthrough

- The direction and step count are computed once, outside the main loop, rather than being re-derived for every position.
- The index wraparound formula adds n before taking modulo, guaranteeing a valid non-negative index even when direction is -1 and the raw index would otherwise be negative.
- The same inner loop structure is reused for every position, regardless of whether the original k was positive or negative.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (separate positive/negative logic) | O(n * k) | O(n) | Correct, but duplicates nearly identical logic across two branches |
| Optimized (normalized direction and steps) | O(n * k) | O(n) | Same time complexity, but a single shared loop replaces the duplicated logic |

---

## 11. Key Takeaways

When a problem's behavior mirrors itself depending on the sign of some parameter, normalizing that parameter into a direction and a magnitude once often removes a lot of duplicated logic, even without changing the overall time complexity.

### Common mistakes

- Forgetting the k == 0 special case, which has no neighbors to sum at all and should immediately return an array of zeros.
- Using a raw modulo on a negative index without first adding n, which produces an incorrect negative result in several languages.
- Mixing up whether "ahead" means increasing or decreasing index, which flips the direction of the wraparound incorrectly.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k == 0 | Every position becomes 0, regardless of the original array |
| k such that the neighbor range wraps all the way around more than once | Not possible here, since the constraints guarantee the absolute value of k is always less than n |

### Interview tips

- Mention explicitly that normalizing direction and step count is a general technique for collapsing "mirror image" cases (like positive vs negative offsets) into one shared code path.

> **If The Interviewer Says This, Think This**
> 
> "Every position in a CIRCULAR array needs a sum of its neighbors ahead or behind, depending on a signed parameter" points toward normalizing that parameter into a direction and magnitude, then using modulo arithmetic (corrected for negative values) to handle the wraparound.

### Interview Follow-up Questions

- How would you make this faster for very large k? A sliding-window-style prefix sum over the doubled (or tripled) circular array could answer every position's neighbor sum in O(1) after O(n) preprocessing.
- What if the array were not circular, and out-of-range neighbors should simply be ignored? Removing the modulo wraparound and instead clamping the range to the array's real bounds would handle that case directly.
- How would you handle multiple different keys k applied to the same array in different queries? Precomputing prefix sums over the doubled array once would let each query be answered in O(1) instead of O(n * k) every time.

### Pattern Connections

- The circular wraparound technique (index modulo n, corrected for negative values) reappears in any problem involving a circular array or circular buffer.
- The "normalize a signed parameter into a direction and magnitude" idea is a general simplification technique, useful whenever a problem's behavior depends symmetrically on the sign of some input.

> **Complexity Summary**
> 
> Brute force: O(n * k) time, O(n) space.  
> Optimized (normalized direction and steps): O(n * k) time, O(n) space (same complexity, simpler shared logic).

---

## 12. Final Summary

- **Pattern:** Circular array neighbor summing, with direction and magnitude normalized from a signed key
- **Core Idea:** Positive and negative k are mirror-image versions of the same "sum k neighbors" operation, so normalizing them into one direction and one step count avoids duplicated logic
- **Time:** O(n * k)
- **Space:** O(n)
- **Most Important Observation:** Modulo arithmetic, corrected for negative values, is what makes indices correctly wrap around a circular array in either direction
- **Interview Difficulty:** Easy
- **One-line memory trick:** Normalize the sign into a direction, then step and wrap the same way every time

---

# Practice in the code editor

## Problem

You have a bomb to defuse, and your time is running out! Your informer will provide you with a circular array code of length n and a key k.

To decrypt the code, you must replace every number. All the numbers are replaced simultaneously.
- If k > 0, replace the ith number with the sum of the next k numbers.
- If k < 0, replace the ith number with the sum of the previous |k| numbers.
- If k == 0, replace the ith number with 0.

As code is circular, the next element of code[n - 1] is code[0], and the previous element of code[0] is code[n - 1]. Simultaneously means every sum is computed from the original values, never from numbers that were already replaced.

Given the circular array code and an integer key k, return the decrypted code to defuse the bomb!

Input format: the first line contains two integers n and k. The second line contains the n numbers of code separated by spaces.

Output format: print the n numbers of the decrypted code on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  code = [5,7,1,4], k = 3
Output: [12,10,16,13]
```

Each number is replaced by the sum of the next 3 numbers. The decrypted code is [7+1+4, 1+4+5, 4+5+7, 5+7+1]. Notice that the numbers wrap around.
**Example 2**

```
Input:  code = [1,2,3,4], k = 0
Output: [0,0,0,0]
```

When k is zero, the numbers are replaced by 0.
**Example 3**

```
Input:  code = [2,4,9,3], k = -2
Output: [12,5,6,13]
```

The decrypted code is [3+9, 2+3, 4+2, 9+4]. Notice that the numbers wrap around again. If k is negative, the sum is of the previous numbers.

## Constraints

- `n == code.length`
- `1 <= n <= 100`
- `1 <= code[i] <= 100`
- `-(n - 1) <= k <= n - 1`

## Hints

<details><summary>Hint 1</summary>

Handle k == 0 as an immediate special case: every position becomes 0.

</details>

<details><summary>Hint 2</summary>

Normalize k into a direction (+1 if positive, -1 if negative) and a step count (the absolute value of k), so the same loop logic works for both cases.

</details>

<details><summary>Hint 3</summary>

Use modulo arithmetic to wrap indices around the circle, adding n before taking the modulo to keep the result non-negative when stepping backward.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<long long> code(n);
    for (int i = 0; i < n; i++) cin >> code[i];

    // Write your solution here.
    // Print the decrypted circular array, space-separated: each position
    // becomes the sum of its next k neighbors (if k > 0) or previous |k|
    // neighbors (if k < 0), wrapping around the circle, or all zeros if k == 0.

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
        long[] code = new long[n];
        for (int i = 0; i < n; i++) code[i] = sc.nextLong();

        // Write your solution here.
        // Print the decrypted circular array, space-separated: each position
        // becomes the sum of its next k neighbors (if k > 0) or previous |k|
        // neighbors (if k < 0), wrapping around the circle, or all zeros if k == 0.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    code = list(map(int, input().split()))

    # Write your solution here.
    # Print the decrypted circular array, space-separated: each position
    # becomes the sum of its next k neighbors (if k > 0) or previous |k|
    # neighbors (if k < 0), wrapping around the circle, or all zeros if k == 0.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const code = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the decrypted circular array, space-separated: each position
// becomes the sum of its next k neighbors (if k > 0) or previous |k|
// neighbors (if k < 0), wrapping around the circle, or all zeros if k == 0.

```

## Sample test cases

**Test 1**

Input:

```
4 3
5 7 1 4
```

Expected output:

```
12 10 16 13
```
**Test 2**

Input:

```
4 0
1 2 3 4
```

Expected output:

```
0 0 0 0
```
**Test 3**

Input:

```
4 -2
2 4 9 3
```

Expected output:

```
12 5 6 13
```

