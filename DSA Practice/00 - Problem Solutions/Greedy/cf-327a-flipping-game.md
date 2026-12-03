# Flipping Game

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: greedy, dynamic-programming, arrays · Category: Greedy

> Choose exactly one contiguous range to flip in a binary sequence to maximize the resulting number of 1s, using a greedy maximum subarray sum transformation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-327a-flipping-game  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-327a-flipping-game

## Problem Statement

Given a sequence of 0s and 1s, exactly 1 move must be made, choosing a contiguous range and flipping every value within it, meaning every 0 in that range becomes a 1 and every 1 becomes a 0. Determine the maximum possible number of 1s achievable after performing exactly 1 such flip.

![Choosing exactly 1 contiguous range to flip, aiming to maximize the total number of 1s remaining afterward.](../images/cf-327a-flipping-game/1786358205485-908024302.png)

*Choosing exactly 1 contiguous range to flip, aiming to maximize the total number of 1s remaining afterward.*

| Field | Detail |
|---|---|
| Problem Summary | Choose exactly 1 contiguous range to flip within a binary sequence, maximizing the resulting total number of 1s. |
| Input | The sequence length and the sequence of 0s and 1s itself. |
| Output | The maximum possible number of 1s achievable after exactly 1 flip. |
| Constraints | The sequence length stays small enough for a direct linear scan based approach. |
| Requirements | Exactly 1 contiguous, non-empty range must be flipped, no more and no fewer moves are allowed. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy maximum subarray sum, transforming each element into a gain or loss value depending on whether flipping it would help or hurt, then finding the best possible contiguous range using Kadane's classic technique. |
| Difficulty | Beginner |
| Tags | Greedy, Dynamic Programming, Arrays |
| Interview Focus | Recognizing that flipping a 0 into a 1 gains exactly 1, while flipping a 1 into a 0 loses exactly 1, transforming the problem into finding the contiguous range with the maximum possible net gain, solvable directly using the maximum subarray sum technique. |

---

## Understand the Problem

Every position in the sequence either helps or hurts the final count depending on whether it currently holds a 0 or a 1. Flipping a position holding 0 turns it into a 1, gaining exactly 1 toward the final count. Flipping a position holding 1 turns it into a 0, losing exactly 1 from the final count. Choosing which contiguous range to flip is therefore equivalent to choosing which contiguous range of these individual gains and losses to apply, and the final total count of 1s equals the original count of 1s plus whatever net gain that chosen range provides.

> **A Simple Way to Picture This**
> 
> Picture assigning a plus 1 score to every 0 and a minus 1 score to every 1. Choosing the best possible contiguous range to flip becomes exactly the same as finding the contiguous range with the highest possible total score.

---

## Understand with Examples

### Example: sequence 1, 0, 0, 1, 0

Assigning scores gives minus 1, plus 1, plus 1, minus 1, plus 1. The contiguous range from the 2nd position through the 5th position has a total score of plus 1 plus 1 minus 1 plus 1, equal to 2, which is the best possible contiguous score in this sequence. Since the original count of 1s is 2, adding this best possible gain of 2 gives a final total of 4, matching flipping positions 2 through 5 to produce the sequence 1, 1, 1, 0, 1.

![Assigning a score of plus 1 to every 0 and minus 1 to every 1 transforms the flipping problem into a maximum contiguous subarray sum problem.](../images/cf-327a-flipping-game/1786358207395-54892964.png)

*Assigning a score of plus 1 to every 0 and minus 1 to every 1 transforms the flipping problem into a maximum contiguous subarray sum problem.*

### Example: a sequence consisting entirely of 1s

Assigning scores gives minus 1 at every single position, meaning every possible contiguous range has a negative or at best a single minus 1 total score. Since exactly 1 flip is mandatory, the best available choice is to flip the smallest possible range, a single position, incurring the smallest possible loss of exactly 1 from the original count.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: flipping a single position holding 0 always gains exactly 1 toward the final count, while flipping a single position holding 1 always loses exactly 1.  
>   
> Observation 2: the total effect of flipping an entire contiguous range equals the sum of these individual gains and losses across every position within that range.  
>   
> Observation 3: maximizing the final count of 1s is therefore equivalent to finding the contiguous range with the maximum possible total gain.  
>   
> Observation 4: since exactly 1 move is mandatory, the chosen range must be non-empty, meaning at least 1 position must always be included.  
>   
> Observation 5: finding the maximum sum over all non-empty contiguous ranges is a classic problem solvable in a single linear pass, directly giving the best possible net gain to add to the original count of 1s.

![Finding the maximum sum over all non-empty contiguous ranges of the transformed gain and loss scores directly solves the entire problem.](../images/cf-327a-flipping-game/1786358209019-556360206.png)

*Finding the maximum sum over all non-empty contiguous ranges of the transformed gain and loss scores directly solves the entire problem.*

This turns the problem into a direct application of the classic maximum contiguous subarray sum technique, applied to a simple transformed version of the original sequence.

---

## Brute Force Solution

A brute force approach might try every possible contiguous range directly, actually performing the flip for each one and counting the resulting number of 1s, keeping track of the best count found across every possible range.

### Step by step algorithm

- Try every possible starting position for the range to be flipped.
- For each starting position, try every possible ending position, forming every possible contiguous range.
- For each such range, simulate the flip and count the resulting total number of 1s.
- Keep track of the best count of 1s found across every possible range tried.

![Trying every possible contiguous range and simulating the flip directly involves far more work than necessary given the underlying additive structure.](../images/cf-327a-flipping-game/1786358210757-99321043.png)

*Trying every possible contiguous range and simulating the flip directly involves far more work than necessary given the underlying additive structure.*

**python**

```python
def brute_force(a):
    n = len(a)
    best = None

    for i in range(n):
        for j in range(i, n):
            flipped = a[:]
            for k in range(i, j + 1):
                flipped[k] = 1 - flipped[k]
            total_ones = sum(flipped)
            best = total_ones if best is None else max(best, total_ones)

    return best
```

**java**

```java
static int bruteForce(int[] a) {
    // Try every possible contiguous range, simulate the flip
    // directly, and count the resulting number of 1s.
    // Omitted here for brevity, examines every range directly.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a) {
    // Try every possible contiguous range, simulate the flip
    // directly, and count the resulting number of 1s.
    // Omitted here for brevity, examines every range directly.
    return 0;
}
```

### Why the code is written this way

- Every possible contiguous range is tried directly, guaranteeing the correct answer is eventually checked.
- Actually simulating the flip and recounting confirms the exact resulting count for each candidate range.
- This approach works correctly but repeats a full recount for every single candidate range, growing too slow at larger input sizes.

---

## Analyze the Brute Force

Trying every possible contiguous range, and fully recounting the number of 1s for each one, requires time proportional to the sequence length squared or worse, which becomes noticeably slower than necessary as the sequence grows, even though this problem's actual constraints keep it manageable.

> **Time and Space Complexity**
> 
> Time: O(sequence length squared) or worse, from trying every range and recounting for each one.  
> Space: O(sequence length) for the temporary flipped copy.

This motivates transforming the problem into a maximum subarray sum computation, which finds the best possible range in a single linear pass instead of recomputing from scratch for every candidate.

---

## Optimize the Solution

Transform each position into a gain of plus 1 if it holds 0 or a loss of minus 1 if it holds 1, then find the maximum sum over all non-empty contiguous ranges of this transformed sequence using a single linear pass, and add this best possible gain to the original count of 1s.

- Count the original number of 1s in the sequence.
- Transform the sequence into a score sequence, assigning plus 1 for every 0 and minus 1 for every 1.
- Apply a single linear pass tracking the best contiguous sum ending at each position, always choosing between starting fresh at the current position or extending the previous best ending sum.
- Track the overall best contiguous sum found across the entire pass.
- Add this best possible gain to the original count of 1s to obtain the final answer.

---

## Optimized Solution

### Dry run for sequence 1, 0, 0, 1, 0

The transformed score sequence is minus 1, plus 1, plus 1, minus 1, plus 1. Starting the running sum at the 1st position gives minus 1. At the 2nd position, starting fresh gives plus 1, better than extending, so the running sum becomes plus 1. At the 3rd position, extending gives plus 2, better than starting fresh, so the running sum becomes plus 2, also becoming the best seen so far. At the 4th position, extending gives plus 1, still better than starting fresh. At the 5th position, extending gives plus 2 again, matching the best seen so far. With a best possible gain of 2, and an original count of 2 ones, the final answer is 4, exactly matching the expected result.

### Why This Works

Since flipping any contiguous range changes the total count of 1s by exactly the sum of the individual gains and losses at every position within that range, finding the maximum possible such sum directly identifies the single best range to flip. The classic linear pass technique correctly finds this maximum sum by always tracking, at each position, whether extending the previous best running range or restarting fresh at the current position yields a higher total, guaranteeing the true overall maximum is found by the end of the pass.

![A single linear pass tracking the best running contiguous sum correctly finds the maximum possible net gain achievable from exactly 1 flip.](../images/cf-327a-flipping-game/1786358212439-293364027.png)

*A single linear pass tracking the best running contiguous sum correctly finds the maximum possible net gain achievable from exactly 1 flip.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    ones = sum(a)
    gain = [1 if x == 0 else -1 for x in a]

    current = best = gain[0]
    for i in range(1, n):
        current = max(gain[i], current + gain[i])
        best = max(best, current)

    return ones + best
```

**java**

```java
static int solve(int[] a) {
    int n = a.length;
    int ones = 0;
    for (int x : a) ones += x;

    int[] gain = new int[n];
    for (int i = 0; i < n; i++) gain[i] = a[i] == 0 ? 1 : -1;

    int current = gain[0], best = gain[0];
    for (int i = 1; i < n; i++) {
        current = Math.max(gain[i], current + gain[i]);
        best = Math.max(best, current);
    }

    return ones + best;
}
```

**cpp**

```cpp
int solve(vector<int>& a) {
    int n = a.size();
    int ones = 0;
    for (int x : a) ones += x;

    vector<int> gain(n);
    for (int i = 0; i < n; i++) gain[i] = a[i] == 0 ? 1 : -1;

    int current = gain[0], best = gain[0];
    for (int i = 1; i < n; i++) {
        current = max(gain[i], current + gain[i]);
        best = max(best, current);
    }

    return ones + best;
}
```

---

## Further Optimization (If Possible)

Since the linear pass already examines each position exactly once and maintains only a small constant amount of running state, this approach is already optimal, with no further meaningful improvement possible given that every position must be examined at least once to determine the correct answer.

> **Why There Is Only One Real Rule Here**
> 
> Since finding the maximum contiguous sum inherently requires examining every position at least once, and this single linear pass already does exactly that, no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every possible range) | O(sequence length squared) or worse | O(sequence length) | Correct but noticeably slower than necessary, unlikely to be preferred in an interview setting. |
| Greedy maximum subarray sum transform | O(sequence length) | O(1) additional space beyond the transformed values | The expected and correct approach, directly exploiting the additive nature of the flip operation. |

---

## Key Takeaways

The core idea is that flipping any contiguous range changes the total count of 1s by exactly the sum of individual gains and losses within that range, transforming the problem into a direct application of the classic maximum contiguous subarray sum technique.

### Common Mistakes

- Forgetting that the flip is mandatory, incorrectly allowing an empty range with 0 net change as a valid option.
- Assigning the gain and loss values backward, confusing which original value should map to a positive score.
- Forgetting to add the best possible gain back to the original count of 1s, instead reporting the raw maximum subarray sum alone.
- Not handling a sequence consisting entirely of 1s correctly, where every possible flip necessarily decreases the total count.

### Edge Cases

| Case | Detail |
|---|---|
| A sequence consisting entirely of 1s | Correctly results in the original count minus 1, since the least damaging mandatory flip is a single position. |
| A sequence consisting entirely of 0s | Correctly results in the full sequence length, since flipping the entire sequence turns every 0 into a 1. |
| A single element sequence | Correctly handled by flipping that lone element, either gaining or losing exactly 1. |
| A sequence with an ideal mix of 0s and 1s | Correctly identifies and flips the specific segment yielding the highest possible net gain. |

### Interview Tips

This problem rewards recognizing that a mandatory range flip operation can be reframed as a simple additive gain and loss transformation, reducing directly to the extremely well known maximum subarray sum technique. Clearly explaining why this transformation preserves the exact structure of the original problem demonstrates strong pattern recognition skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if multiple flips were allowed instead of exactly 1, think about how the same transformation would need to consider multiple non overlapping maximum subarray sums instead of just 1.  
>   
> If they say what if the sequence contained other values besides just 0 and 1, think about how the gain and loss transformation would need to generalize to whatever specific flipping rule applies to those other values.  
>   
> If they say can you also report which specific range should be flipped, not just the resulting count, think about how the standard maximum subarray sum technique can be extended to also track the exact starting and ending positions of the best range found.

### Interview Follow up Questions

- How would this approach change if multiple non overlapping flips were allowed instead of exactly 1?
- How would you adapt this approach to also report the specific range that should be flipped, not just the resulting count?
- How would the approach generalize if the sequence contained values other than just 0 and 1?
- Why does the mandatory nature of the flip matter specifically for a sequence consisting entirely of 1s?

### Pattern Connections

- Greedy maximum contiguous subarray sum, one of the most widely applicable techniques whenever a problem reduces to finding the best possible contiguous range of gains and losses.
- Problem transformation through simple value remapping, a broadly useful technique for reframing an unfamiliar problem into a well known, previously solved pattern.
- Careful handling of mandatory operations, a recurring consideration whenever a problem requires exactly 1 action rather than allowing 0 as a valid option.

> **Complexity Summary**
> 
> The greedy maximum subarray sum transform runs in O(sequence length) time, examining each position exactly once, using O(1) additional space beyond the transformed sequence.

---

## Final Summary

- Pattern: greedy maximum contiguous subarray sum, applied to a transformed gain and loss sequence.
- Core Idea: flipping any contiguous range changes the total count of 1s by exactly the sum of individual gains and losses within that range.
- Time: O(sequence length) for a single linear pass.
- Space: O(1) additional space beyond the transformed sequence.
- Most Important Observation: the flip is mandatory, so a sequence of all 1s must still lose exactly 1 through the least damaging possible flip.
- Interview Difficulty: beginner, a clean introduction to problem transformation combined with the classic maximum subarray sum technique.
- One line memory trick: score each 0 as plus 1 and each 1 as minus 1, then find the best contiguous score and add it to the original count.

---

# Practice in the code editor

## Problem

Iahub invented a game played on paper. He writes n integers a_1, a_2, ..., a_n, each equal to 0 or 1.

He must make exactly one move: he chooses two indices i and j with 1 <= i <= j <= n and flips every value a_k with i <= k <= j. Flipping a value x means replacing it with 1 - x, so 0 becomes 1 and 1 becomes 0.

The goal is to have as many ones as possible after exactly one move. Find that maximum number of ones.

Notes:
- The move is mandatory and must flip at least one element. If every value is already 1, at least one of them turns into 0, so the answer is n - 1.
- Flipping a segment gains one for every 0 inside it and loses one for every 1 inside it, so the best segment is the one where (number of zeros minus number of ones) is largest.

Input format: the first line contains an integer n. The second line contains n integers a_1, a_2, ..., a_n separated by spaces, each 0 or 1.

Output format: print one integer, the maximum number of ones that can be obtained after exactly one move.

## Examples

**Example 1**

```
Input:  n = 5, a = [1,0,0,1,0]
Output: 4
```

Flip the segment from index 2 to index 5: the array becomes [1,1,1,0,1] with four ones. Flipping only indices 2 and 3 also gives [1,1,1,1,0]. No move gives five ones.
**Example 2**

```
Input:  n = 4, a = [1,0,0,1]
Output: 4
```

Flip the segment from index 2 to index 3 to turn both zeros into ones: [1,1,1,1].

## Constraints

- `1 <= n <= 100`
- `each a_i is 0 or 1`

## Hints

<details><summary>Hint 1</summary>

Score each 0 as +1 (gain if flipped) and each 1 as -1 (loss if flipped).

</details>

<details><summary>Hint 2</summary>

Find the maximum sum over all non-empty contiguous ranges of this score sequence.

</details>

<details><summary>Hint 3</summary>

Add this maximum gain to the original count of 1s.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &x : a) cin >> x;

    // Write your solution here.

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
1 0 0 1 0
```

Expected output:

```
4
```
**Test 2**

Input:

```
4
1 0 0 1
```

Expected output:

```
4
```

