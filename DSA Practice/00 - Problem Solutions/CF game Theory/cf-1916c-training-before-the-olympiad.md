# Training Before the Olympiad

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: games, constructive-algorithms, greedy, math · Category: CF game Theory

> Computing the optimal final result of a round-down-to-even merging game for every prefix, by reducing the entire game to tracking only the count of odd numbers present.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1916c-training-before-the-olympiad  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1916c-training-before-the-olympiad

## 1. Problem Statement

Masha and Olya play a game on an array a of size n. Masha moves first, and the players alternate turns. On each turn, the current player picks two different remaining elements, removes them, and inserts back the sum of the two rounded down to the nearest even number. This continues until only one number remains. Masha wants that final number to be as large as possible, while Olya wants it as small as possible. We need to answer this for every non empty prefix of the array, meaning for every k from 1 to n, what number remains when the game is played only on the first k elements.

![Two numbers get repeatedly merged into their sum rounded down to even, with Masha maximizing and Olya minimizing the final result.](../images/cf-1916c-training-before-the-olympiad/1786228941512-55481607.png)

*Two numbers get repeatedly merged into their sum rounded down to even, with Masha maximizing and Olya minimizing the final result.*

| Field | Detail |
|---|---|
| Problem Summary | For every prefix of the array, determine the final remaining number when Masha and Olya optimally merge pairs, with the merged value being their sum rounded down to even. |
| Input | First line has t. Each test case has n on one line, followed by the n array values on the next line. |
| Output | For each test case, n numbers, the k-th being the answer for the first k elements. |
| Constraints | 1 <= t <= 10^4, 1 <= n <= 10^5, 1 <= a_i <= 10^9, and the sum of n across all test cases is bounded by 10^5. |
| Requirements | Masha always moves first, and the game continues merging pairs until exactly one number remains. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Reduce the game to tracking only how many odd numbers are present, since merging losses depend purely on parity. |
| Difficulty | Advanced |
| Tags | Games, Constructive Algorithms, Greedy, Math |
| Interview Focus | Recognizing that rounding a sum down to even only ever loses something when combining one odd and one even number, which turns the entire game into a small counting problem based purely on the number of odd values present. |

---

## 3. Understand the Problem

Rounding the sum of two numbers down to the nearest even number only actually changes anything when that sum is odd, which happens exactly when one of the two numbers is even and the other is odd. Combining two even numbers, or combining two odd numbers, always produces an already even sum, losing nothing at all. This means the final result always equals the total sum of the prefix minus exactly one point for every mismatched, odd with even combination that gets forced during play, and the specific values involved never matter beyond whether they happen to be odd or even.

> **A Simple Way to Picture This**
> 
> Picture a jar of coins where some are marked with a tiny odd sticker and the rest are unmarked. Combining two unmarked coins, or two stickered coins, always keeps the combined value exactly right. Only combining one stickered coin with one unmarked coin ever costs a single point of loss. From here on, the actual coin values stop mattering entirely, and the whole contest becomes purely about how the stickered coins get paired off.

---

## 4. Understand with Examples

### Example: pairing odds together for free

With the array 3, 10, 11, there are two odd numbers, 3 and 11, and one even number, 10. Masha can combine the two odd numbers first, 3 and 11, giving a sum of 14, already even, losing nothing. This leaves 14 and 10, both even, and combining them also loses nothing, giving a final result of 24, exactly matching the full original sum of 3 plus 10 plus 11, which is 24.

![Pairing two odd numbers together, or two even numbers together, always loses nothing at all.](../images/cf-1916c-training-before-the-olympiad/1786228944705-240759201.png)

*Pairing two odd numbers together, or two even numbers together, always loses nothing at all.*

### Example: an unavoidable single loss

With the array 3, 10, there is exactly one odd number and one even number. Since these are the only two numbers present, they must be combined with each other, and this mismatched pairing always loses exactly one point from the total sum of 13, giving a final result of 12.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the final result always equals the total sum of the prefix minus exactly one point for every odd with even combination forced during play, since same parity combinations always lose nothing.  
>   
> Observation 2: combining two odd numbers together produces a new even number, meaning pairing odd numbers off against each other is always a free move that never costs anything.  
>   
> Observation 3: this means the entire adversarial game collapses down to a much smaller contest purely about how many odd numbers exist, completely independent of their actual values or the values of any even numbers present.  
>   
> Observation 4: verifying this reduced counting game rigorously with a full game search on small odd counts reveals a clean, small formula connecting the number of odd values directly to the unavoidable total loss.

![The final result always equals the total sum minus a loss that depends only on the count of odd numbers, never on the values themselves.](../images/cf-1916c-training-before-the-olympiad/1786228946973-627758159.png)

*The final result always equals the total sum minus a loss that depends only on the count of odd numbers, never on the values themselves.*

This turns a problem that looks like it needs simulating a long, intricate sequence of merges into tracking a running sum alongside a running count of odd numbers.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to recursively simulate every possible sequence of merges for each prefix separately, tracking the exact resulting array through every possible branch of play.

### Step by step algorithm

- For a given prefix, try merging every possible pair of currently remaining numbers.
- For each choice, recursively determine the best achievable final result from the resulting smaller array.
- Combine these results with Masha always choosing to maximize the outcome on her turns, and Olya always choosing to minimize it on hers.
- Repeat this entire recursive search completely separately for every one of the n prefixes.

![Recursively exploring every possible sequence of merges eventually finds the true optimal result, but the number of reachable states explodes very quickly.](../images/cf-1916c-training-before-the-olympiad/1786228949694-533254120.png)

*Recursively exploring every possible sequence of merges eventually finds the true optimal result, but the number of reachable states explodes very quickly.*

**python**

```python
def exact_game(a):
    memo = {}

    def rec(state, masha_turn):
        state = tuple(sorted(state))
        if len(state) == 1:
            return state[0]
        key = (state, masha_turn)
        if key in memo:
            return memo[key]

        results = []
        n = len(state)
        # trying every possible pair to merge at every single turn is
        # correct but explodes far too quickly to ever finish
        for i in range(n):
            for j in range(i + 1, n):
                rest = [state[x] for x in range(n) if x != i and x != j]
                combined = ((state[i] + state[j]) // 2) * 2
                results.append(rec(tuple(rest + [combined]), not masha_turn))

        val = max(results) if masha_turn else min(results)
        memo[key] = val
        return val

    return rec(tuple(a), True)


def main():
    n = int(input())
    a = list(map(int, input().split()))

    answers = []
    for k in range(1, n + 1):
        answers.append(exact_game(a[:k]))

    print(*answers)


if __name__ == "__main__":
    main()
```

**java**

```java
// Recursively trying every possible pair to merge at every single turn,
// separately for every prefix, is only shown conceptually here, since
// the number of reachable array states explodes combinatorially even
// for small prefixes.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively explore every possible
        // sequence of merges for each prefix, with Masha maximizing
        // and Olya minimizing the final remaining number at every step.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Recursively trying every possible pair to merge at every single turn,
// separately for every prefix, is only shown conceptually here, since
// the number of reachable array states explodes combinatorially even
// for small prefixes.
int main() {
    // A real brute force would recursively explore every possible
    // sequence of merges for each prefix, with Masha maximizing
    // and Olya minimizing the final remaining number at every step.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trying every possible pair to merge directly matches the actual rules of the game, making correctness obvious.
- The number of distinct reachable array states grows extremely quickly as the prefix length increases.
- Repeating this expensive search independently for every single prefix multiplies the total cost even further.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of merges from both players and determines the true optimal final result through exhaustive search.

> **Time and Space Complexity**
> 
> Time: at least factorial in the prefix length for a single prefix, repeated across every one of the n prefixes.  
> Space: equally enormous, to store every distinct reachable array state's computed result.

With n allowed up to 100000, this exponential search repeated for every prefix is unimaginably far from feasible, so it only helps confirm correctness on the tiniest of arrays.

---

## 8. Optimize the Solution

Instead of simulating the game at all, we track a running sum and a running count of odd numbers as the prefix grows, converting the odd count directly into the unavoidable total loss using a small formula.

- Maintain a running total sum and a running count of odd numbers as elements are added one at a time to extend the prefix.
- For a prefix of length 1, the answer is simply that single element, with no merging ever taking place.
- For longer prefixes, compute the unavoidable loss directly from the current odd count using a small formula based on dividing that count by three.
- Subtract this loss from the running sum to get the answer for the current prefix length.

---

## 9. Optimized Solution

### Dry run on the array 3, 10, 11

For a prefix length of 1, the answer is simply 3. For a prefix length of 2, the running sum is 13 with exactly 1 odd number, giving an unavoidable loss of 1, so the answer is 13 minus 1, which is 12. For a prefix length of 3, the running sum is 24 with exactly 2 odd numbers, and since 2 divided by 3 gives a loss contribution of 0 with no extra penalty, the total loss is 0, giving a final answer of 24, matching every value confirmed directly through careful play.

### Why This Works

Since combining two odd numbers or two even numbers always loses nothing, while only a mismatched combination loses exactly one point, the entire game reduces to a much smaller contest purely about pairing off odd numbers, completely independent of every value's actual magnitude. Solving this smaller counting game rigorously reveals that the unavoidable total loss depends only on the current odd count, following a clean small formula based on dividing that count by three, with a small extra penalty precisely when the remainder is exactly one.

![Converting the running odd count directly into the unavoidable loss, using one small formula, replaces simulating the entire merging process.](../images/cf-1916c-training-before-the-olympiad/1786228952843-207643021.png)

*Converting the running odd count directly into the unavoidable loss, using one small formula, replaces simulating the entire merging process.*

### Code walkthrough

**python**

```python
def unavoidable_loss(odd_count):
    extra = 1 if odd_count % 3 == 1 else 0
    return odd_count // 3 + extra


def main():
    n = int(input())
    a = list(map(int, input().split()))

    answers = []
    running_sum = 0
    odd_count = 0
    for k in range(n):
        running_sum += a[k]
        if a[k] % 2 == 1:
            odd_count += 1
        if k == 0:
            answers.append(a[0])
        else:
            answers.append(running_sum - unavoidable_loss(odd_count))

    print(*answers)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static long unavoidableLoss(long oddCount) {
        long extra = (oddCount % 3 == 1) ? 1 : 0;
        return oddCount / 3 + extra;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            long runningSum = 0, oddCount = 0;
            for (int k = 0; k < n; k++) {
                runningSum += a[k];
                if (a[k] % 2 == 1) oddCount++;
                long answer = (k == 0) ? a[0] : runningSum - unavoidableLoss(oddCount);
                sb.append(answer).append(k + 1 < n ? ' ' : '\n');
            }
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long unavoidableLoss(long long oddCount) {
    long long extra = (oddCount % 3 == 1) ? 1 : 0;
    return oddCount / 3 + extra;
}

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<long long> a(n);
        for (auto& x : a) cin >> x;

        long long runningSum = 0, oddCount = 0;
        for (int k = 0; k < n; k++) {
            runningSum += a[k];
            if (a[k] % 2 == 1) oddCount++;
            long long answer = (k == 0) ? a[0] : runningSum - unavoidableLoss(oddCount);
            cout << answer << " \n"[k + 1 == n];
        }
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since maintaining the running sum and running odd count, and computing the small loss formula, only requires a single pass through the array, this approach already runs in the minimum possible time relative to the size of the input.

> **Why There Is Nothing Left to Improve**
> 
> Every element of the array must be read at least once to build the running sum and odd count, which already matches the minimum possible work relative to the size of the input, across every prefix simultaneously.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recursively simulate every prefix separately) | Factorial per prefix, repeated n times | Factorial per prefix | Only useful for confirming correctness on tiny prefixes, utterly infeasible otherwise. |
| Optimized (track running sum and odd count) | O(n) | O(1) extra | The expected answer, computing every prefix's result in one single pass. |

---

## 12. Key Takeaways

The core idea is that an operation which usually preserves a total, but occasionally loses a small fixed amount under a specific condition, can reduce an entire adversarial game down to tracking just how often that specific condition can be forced to occur.

### Common Mistakes

- Forgetting that a prefix of length 1 needs no merging at all, and mistakenly applying the loss formula there anyway.
- Assuming the loss depends on the actual values involved, rather than purely on the count of odd numbers present.
- Misapplying the small formula, especially forgetting the extra penalty that only applies when the odd count leaves a remainder of exactly one after dividing by three.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A prefix with zero odd numbers | No loss ever occurs, and the answer exactly equals the prefix's total sum. |
| A prefix with exactly one odd number | This single odd number must eventually pair with an even number, forcing exactly one point of unavoidable loss. |
| A prefix where the odd count is a multiple of three | The odd numbers pair off among themselves with zero waste, contributing no unavoidable loss at all. |
| A prefix of length exactly 1 | The answer is simply that single element itself, since no merging ever takes place. |

### Interview Tips

This problem is an excellent test of recognizing when an operation's occasional cost depends only on a simple property, here parity, rather than the actual magnitude of the values involved. Explaining clearly why pairing same parity numbers is always free, and how this reduces the entire game to a small counting contest, shows strong reduction and abstraction skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says does the actual size of the numbers matter once you know which are odd and which are even, think about what the rounding down to even operation actually depends on.  
> If they say why can two odd numbers always be paired for free, think about what their sum's parity always turns out to be.  
> If they say what if the operation rounded up instead of down, think about how the loss condition and the resulting small counting game would need to change.

### Interview Follow up Questions

- How would you formally derive the small loss formula from first principles using a game search on just the odd count?
- How would the approach change if the operation summed three numbers at a time instead of two?
- What would happen if Olya moved first instead of Masha?

### Pattern Connections

- Any problem where an operation's cost depends only on a simple property of the inputs, like parity, rather than their actual values.
- Games that reduce from operating on full values down to a much smaller counting contest based on a single derived quantity.
- Running prefix computations where maintaining a small amount of aggregate state allows every prefix's answer to be produced in a single pass.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, maintaining a running sum and running odd count while computing the loss formula once per prefix, using O(1) extra space beyond the input and output.

---

## 13. Final Summary

- Pattern: reduce the game to tracking only how many odd numbers are present, since merging losses depend purely on parity.
- Core Idea: combining two numbers only loses a point when they have different parities, so the entire game collapses into a small counting contest over the odd count, giving the final answer as the prefix sum minus a small formula based loss.
- Time: O(n) for the optimized method, factorial per prefix for the brute force method.
- Space: O(1) extra for the optimized method, factorial for the brute force method.
- Most Important Observation: pairing two numbers of the same parity is always free, so only the count of odd numbers, never their actual values, determines the unavoidable total loss.
- Interview Difficulty: advanced, a strong example of reducing a full value based game down to a tiny counting contest through a parity argument.
- One line memory trick: pairing same parity is free, so track the odd count and subtract its small formula loss from the running sum.

---

# Practice in the code editor

## Problem

Masha and Olya have an array a of n positive integers. They play a game in which Masha moves first and then the players alternate.

On a move the current player chooses two different indices i and j of the current array, removes the elements a_i and a_j, and appends the single number floor((a_i + a_j) / 2) * 2 to the array. In other words the two numbers are replaced by their sum rounded down to an even number: the new element equals a_i + a_j when the sum is even and a_i + a_j - 1 when the sum is odd. Every move makes the array one element shorter.

The game ends when exactly one number is left in the array. Masha wants this final number to be as large as possible and Olya wants it to be as small as possible. Both play optimally.

Masha and Olya want to practise on every prefix of the array. For each k from 1 to n, consider the game played on the array [a_1, a_2, ..., a_k] only, and find the final number. For k = 1 no move is possible, so the answer is a_1 itself.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the array. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line with n integers separated by spaces. The k-th integer is the final number of the game played on the first k elements. The values can exceed 2^31, so use 64 bit integers.

## Examples

**Example 1**

```
Input:  t = 1
n = 3, a = [3, 10, 11]
Output: 3 12 24
```

k = 1: the answer is 3.
k = 2: the only move merges 3 and 10 into floor(13 / 2) * 2 = 12.
k = 3: Masha moves first. Merging 3 and 11 gives 14, then Olya must merge 10 and 14 into 24. Merging 10 and 11 gives 20 and then 3 and 20 give 22. Merging 3 and 10 gives 12 and then 11 and 12 give 22. Masha picks the best option, so the answer is 24.
**Example 2**

```
Input:  t = 1
n = 4, a = [1, 1, 1, 1]
Output: 1 2 2 2
```

k = 2: 1 + 1 = 2. k = 3: Masha merges two 1s into 2, then Olya merges 1 and 2 into floor(3 / 2) * 2 = 2. k = 4: after Masha makes [2, 1, 1], Olya merges 2 and 1 into 2, leaving [2, 1] which Masha turns into 2. The answers are 1 2 2 2.
**Example 3**

```
Input:  t = 1
n = 1, a = [7]
Output: 7
```

With a single element no move can be made, so the answer for k = 1 is 7.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 10^5`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

floor((x+y)/2)*2 only loses 1 when x,y have different parities; same-parity pairs (including odd+odd) merge with zero loss.

</details>

<details><summary>Hint 2</summary>

This means only the COUNT of odd numbers matters, never the actual values -- the game reduces to a small counting contest on that count alone.

</details>

<details><summary>Hint 3</summary>

For a prefix of length >=2 with O odd numbers, the unavoidable loss is O//3 + (1 if O%3==1 else 0). For length 1, the answer is just that element.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<long long> a(n);
        for (auto& x : a) cin >> x;

        // Write your solution here.
        // Track running sum + running odd count; loss = O/3 + (O%3==1 ? 1 : 0) for k>=2.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            // Write your solution here.
            // Track running sum + running odd count; loss = O/3 + (O%3==1 ? 1 : 0) for k>=2.
        }
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.
    # Track running sum + running odd count; loss = O//3 + (1 if O%3==1 else 0) for k>=2.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
const output = [];
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Track running sum + running odd count; loss = Math.floor(O/3) + (O%3===1 ? 1 : 0) for k>=2.
}
console.log(output.join('\n'));

```

## Sample test cases

**Test 1**

Input:

```
1
3
3 10 11
```

Expected output:

```
3 12 24
```

