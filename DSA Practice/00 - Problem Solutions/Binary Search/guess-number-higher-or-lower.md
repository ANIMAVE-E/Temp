# Guess Number Higher or Lower

Difficulty: **Beginner** · Level 4 · 7 min read · Tags: binary-search · Category: Binary Search

> Brute force to optimized: sequential guessing versus binary search using the guess() API as the three-way comparison.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/guess-number-higher-or-lower  
Code editor: https://algorithmxlr8.io/solve-dsa/guess-number-higher-or-lower

## 1. Problem Statement

**Problem Summary:** A number is picked between 1 and n (inclusive). You must guess it using an API guess(num) that returns -1 if num is higher than the picked number, 1 if num is lower, or 0 if num is exactly the picked number. Return the picked number.

![](../images/guess-number-higher-or-lower/1785419232246-363027397.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n (the range 1 to n), a guess(num) API |
| Output | The picked number |
| Goal | Find the picked number in O(log n) calls to guess() |
| Constraints | 1 <= n <= 2^31 - 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Higher/lower/correct feedback about a hidden target" | This is exactly binary search over [1,n], with guess() playing the role of the comparison |
| A number-guessing game structure | A classic, direct application of the binary search template |

---

## 3. Understand the Problem

The guess() API gives exactly the same information a direct comparison to a sorted array element would: whether your guess is too high, too low, or exactly right. This makes the problem structurally identical to standard binary search, just phrased as a guessing game.

> **Analogy: The Classic "Guess My Number" Game**
> 
> Picture the familiar game where a friend picks a number in a range and tells you "higher" or "lower" after each guess. The optimal strategy is always to guess the middle of the remaining possible range, exactly halving the possibilities every time.

![](../images/guess-number-higher-or-lower/1785419233912-70437882.png)

*guess() gives direction feedback, exactly mirroring a sorted-array comparison*

---

## 4. Understand with Examples

### Example: n = 10, picked number = 6

Result: 6. Binary search converges on 6 by repeatedly halving the range [1,10].

---

## 5. How Should We Think?

Before guessing numbers in any arbitrary order, notice that guess() gives exactly a three-way comparison (too high, too low, correct), the same information binary search uses when comparing to a sorted array's middle element, so the identical halving strategy applies directly.

> 💡 **Building the Intuition**
> 
> Observation 1: guess(mid) returning -1 means mid is too high, so the picked number must be smaller, narrowing the search to [lo, mid-1].  
>   
> Observation 2: guess(mid) returning 1 means mid is too low, narrowing the search to [mid+1, hi].  
>   
> Observation 3: guess(mid) returning 0 means mid IS the picked number, and the search ends immediately.  
>   
> Observation 4: This is functionally identical to the standard Binary Search template, with guess() replacing the direct nums[mid] versus target comparison.

This leads to standard binary search over [1, n], using guess(mid) as the three-way comparison to narrow the range each step.

---

## 6. Brute Force Solution

Try numbers 1, 2, 3, ... in increasing order, calling guess() on each, until it returns 0.

### Step by step algorithm

- Starting from 1, call guess(num) for each num in increasing order.
- Return the first num for which guess(num) returns 0.

**python**

```python
def guess_number_brute(n, guess):
    for num in range(1, n + 1):                 # try every number in order
        if guess(num) == 0:
            return num
    return -1
```

**java**

```java
public class Main {
    static int guessNumberBrute(int n) {
        for (int num = 1; num <= n; num++) {           // try every number in order
            if (guess(num) == 0) return num;
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int guessNumberBrute(int n) {
    for (int num = 1; num <= n; num++) {              // try every number in order
        if (guess(num) == 0) return num;
    }
    return -1;
}
```

### Why the code is written this way

- Trying every number in order is simple and guaranteed correct.
- This ignores the DIRECTION information guess() provides (too high/too low), wasting most calls.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) calls to guess() in the worst case.  
> **Space:** O(1).

**Limitation:** the too-high/too-low feedback is exactly the signal binary search needs to eliminate half the remaining range per call, reducing calls to O(log n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why sequential guessing wastes information: guess() tells you the DIRECTION of the picked number relative to your guess, information a sequential scan completely ignores.  
>   
> Applying binary search directly: treat guess(mid) exactly like comparing mid to a hidden sorted value, narrowing [lo, hi] based on the returned direction.  
>   
> Handling the three return values: -1 (too high) moves hi to mid-1; 1 (too low) moves lo to mid+1; 0 ends the search immediately.  
>   
> The core idea: standard binary search, with guess() as the comparison function instead of a direct array lookup.

Binary search with lo=1, hi=n. At each step, call guess(mid); if 0, return mid; if -1 (too high), move hi to mid-1; if 1 (too low), move lo to mid+1.

---

## 9. Optimized Solution

### Dry run for n = 10, picked = 6

| lo | hi | mid | guess(mid) | Action |
|---|---|---|---|---|
| 1 | 10 | 5 | 1 (too low) | lo = 6 |
| 6 | 10 | 8 | -1 (too high) | hi = 7 |
| 6 | 7 | 6 | 0 (correct) | return 6 |

![](../images/guess-number-higher-or-lower/1785419236767-337076072.png)

*Binary search using guess() as the three-way comparison, halving the range each step*

**python**

```python
def guess_number(n, guess):
    lo, hi = 1, n
    while lo <= hi:
        mid = lo + (hi - lo) // 2
        result = guess(mid)
        if result == 0:
            return mid
        elif result < 0:
            hi = mid - 1                # too high, search lower
        else:
            lo = mid + 1                 # too low, search higher
    return -1
```

**java**

```java
public class Main {
    static int guessNumber(int n) {
        int lo = 1, hi = n;
        while (lo <= hi) {
            int mid = lo + (hi - lo) / 2;
            int result = guess(mid);
            if (result == 0) return mid;
            else if (result < 0) hi = mid - 1;      // too high, search lower
            else lo = mid + 1;                          // too low, search higher
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int guessNumber(int n) {
    int lo = 1, hi = n;
    while (lo <= hi) {
        int mid = lo + (hi - lo) / 2;
        int result = guess(mid);
        if (result == 0) return mid;
        else if (result < 0) hi = mid - 1;             // too high, search lower
        else lo = mid + 1;                                // too low, search higher
    }
    return -1;
}
```

### Why This Works

The guess() API provides exactly the same three-way comparison a sorted array lookup would (less than, equal, greater than), so the standard binary search invariant holds identically: the picked number is always within [lo, hi], and each call correctly halves the remaining range based on the returned direction.

> **Time and Space Complexity**
> 
> **Time:** O(log n) calls to guess().  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sequential guessing from 1 | O(n) | O(1) | Correct, but ignores the direction feedback entirely. |
| Binary search using guess() as comparison | O(log n) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Guess Number Higher or Lower is a direct, game-themed application of the binary search template, recognizing that any three-way comparison API (not just direct array access) supports the same halving strategy.

### Common Mistakes

- Confusing the sign convention of guess() (-1 means too high, not too low), inverting the range update logic.
- Not using lo + (hi-lo)/2 for the midpoint in languages prone to overflow with very large n.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The picked number is 1 or n (an extreme) | Still found correctly in O(log n) steps. |
| n = 1 | The only possible number is immediately confirmed correct. |

### Interview Tips

Recognizing quickly that "this is just binary search with guess() as the comparison" and stating so explicitly demonstrates comfort applying the pattern beyond literal sorted arrays.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"an API gives higher/lower/correct feedback about a hidden value"**, think: binary search, using that API call as the comparison.

### Interview Follow-up Questions

- How would you adapt this if the picked number could also be validated with some probability of a wrong answer (noisy feedback)?
- How would you minimize the worst-case number of calls if guess() had an associated cost that varied?

### Pattern Connections

- Binary Search itself, the direct template this problem applies unchanged.
- Any problem where an external oracle/API provides comparison feedback instead of a directly indexable array.

> **Complexity Summary**
> 
> Sequential guessing costs O(n) calls; binary search costs O(log n) calls, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** standard binary search, using an external comparison API instead of direct array access.
- **Core Idea:** call guess(mid); narrow the range based on the too-high/too-low/correct result exactly as with a sorted array comparison.
- **Time:** O(n) for sequential guessing, O(log n) for binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** any three-way comparison source, not just a literal array, supports binary search's halving strategy.
- **Interview Difficulty:** a straightforward, direct application of the binary search template.
- **One line memory trick:** guess() replaces nums[mid]; halve the range using its direction feedback.

---

# Practice in the code editor

## Problem

We are playing the Guess Game. The game is as follows: I pick a number from 1 to n. You have to guess which number I picked. Every time you guess wrong, I will tell you whether the number I picked is higher or lower than your guess.

You call a pre-defined API int guess(int num), which returns three possible results:
- -1: Your guess is higher than the number I picked (i.e. num > pick).
- 1: Your guess is lower than the number I picked (i.e. num < pick).
- 0: Your guess is equal to the number I picked (i.e. num == pick).

Return the number that I picked.

On this page the API is simulated from the input: you are given n and pick, and guess(num) behaves as described above. Use binary search over [1, n] so that only O(log n) guesses are needed, and compute the middle as lo + (hi - lo) / 2 to avoid overflow when n is close to 2^31 - 1.

Input format: a single line with two integers n and pick separated by a space.

Output format: print a single integer, the picked number.

## Examples

**Example 1**

```
Input:  n = 10, pick = 6
Output: 6
```

Binary search over [1,10]: guess(5) returns 1 (the pick is higher), so search [6,10]; guess(8) returns -1 (the pick is lower), so search [6,7]; guess(6) returns 0. The picked number is 6.
**Example 2**

```
Input:  n = 1, pick = 1
Output: 1
```

The only possible number is 1.

## Constraints

- `1 <= n <= 2^31 - 1`
- `1 <= pick <= n`

## Hints

<details><summary>Hint 1</summary>

Binary search lo=1, hi=n.

</details>

<details><summary>Hint 2</summary>

guess(mid)  0 means too low.

</details>

<details><summary>Hint 3</summary>

Narrow the range accordingly until guess(mid) equals 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, pick;
    cin >> n >> pick;

    // Write your solution here.
    // Print the picked number.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong(), pick = sc.nextLong();

        // Write your solution here.
        // Print the picked number.
    }
}

```

**python**

```python
def main():
    n, pick = map(int, input().split())

    # Write your solution here.
    # Print the picked number.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, pick] = data[0].split(' ').map(Number);

// Write your solution here.
// Print the picked number.

```

## Sample test cases

**Test 1**

Input:

```
10 6
```

Expected output:

```
6
```

