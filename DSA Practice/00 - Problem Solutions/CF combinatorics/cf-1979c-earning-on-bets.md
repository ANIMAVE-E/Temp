# Earning on Bets

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: combinatorics, number-theory, math · Category: CF combinatorics

> Distributing bets across outcomes so every payout beats the total bet, using the least common multiple as a shared target payout.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1979c-earning-on-bets  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1979c-earning-on-bets

## 1. Problem Statement

There are n possible outcomes, and we place an integer bet on each one. If the i-th outcome wins, we receive our bet on that outcome multiplied by its given multiplier k sub i. Exactly one outcome will win, and we do not know which one in advance. We need to distribute our bets so that no matter which outcome wins, the amount received back is strictly greater than the total amount bet across every outcome. If this is impossible, we report so instead.

![We want every possible winning outcome to pay back more than the total amount bet across all outcomes.](../images/cf-1979c-earning-on-bets/1786228856446-56834761.png)

*We want every possible winning outcome to pay back more than the total amount bet across all outcomes.*

| Field | Detail |
|---|---|
| Problem Summary | Distribute integer bets across n outcomes so that every outcome's payout strictly exceeds the total amount bet, or report it is impossible. |
| Input | An integer t for the number of test cases, then for each test case an integer n, followed by n integers, the multipliers. |
| Output | For each test case, print n valid bet amounts, or -1 if no valid distribution exists. |
| Constraints | n is up to 50, each multiplier is between 2 and 20, and the sum of n across test cases is at most 200000. |
| Requirements | Every bet must be a positive integer between 1 and one billion. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Least common multiple based construction. |
| Difficulty | Intermediate |
| Tags | Combinatorics, Number Theory, Math |
| Interview Focus | Recognizing that making every outcome pay back the exact same fixed amount, using the least common multiple, turns the problem into a single feasibility check. |

---

## 3. Understand the Problem

If we choose a shared target payout value that every multiplier divides evenly, we can bet exactly that target divided by each outcome's multiplier. This guarantees every outcome pays back precisely the same shared target value, since the multiplier and the bet cancel out perfectly. The only remaining question is whether the total amount bet, summed across every outcome, stays strictly below this shared target. If it does, we have found a valid distribution. If not, no distribution can ever work, since this particular target is the smallest possible value that keeps every bet a whole number, and any other valid target would only make the total bet grow, never shrink.

> **A Simple Way to Picture This**
> 
> Picture aiming for the exact same prize amount no matter which outcome wins, and calculating exactly how much to bet on each outcome to hit that shared prize precisely. If your total spending across every outcome still comes in under that shared prize, you win no matter what happens. If it does not, no amount of adjusting the individual bets can save you, since this shared prize approach already uses the smallest possible whole number bets.

---

## 4. Understand with Examples

### Example: multipliers 9, 4, 6, 8, 3

The least common multiple of these multipliers is 72. Betting 72 divided by each multiplier gives 8, 18, 12, 9, and 24. Every outcome then pays back exactly 72, since each bet times its own multiplier equals 72. The total bet across all outcomes is 8 plus 18 plus 12 plus 9 plus 24, which is 71, strictly less than 72, so this distribution works.

![Betting the shared target divided by each multiplier makes every outcome pay back the exact same amount.](../images/cf-1979c-earning-on-bets/1786228863998-24908635.png)

*Betting the shared target divided by each multiplier makes every outcome pay back the exact same amount.*

### Example: multipliers 6, 3, 2

The least common multiple of these multipliers is 6. Betting 6 divided by each multiplier gives 1, 2, and 3. Every outcome pays back exactly 6, but the total bet is 1 plus 2 plus 3, which is also 6, not strictly less than the payout. Since this smallest possible target already fails, no valid distribution exists, and the answer is -1.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Choosing a shared target payout value that every multiplier divides evenly lets every outcome pay back exactly that same fixed amount.  
>   
> Observation 2: The least common multiple of all the multipliers is the smallest such shared target, which also minimizes the resulting total bet, since each individual bet is that target divided by its multiplier.  
>   
> Observation 3: If even this smallest possible total bet fails to stay below the shared target, no larger target could ever help, since scaling the target up scales the total bet up by the exact same factor.  
>   
> Observation 4: This reduces the entire problem to computing one least common multiple, deriving the bets directly from it, and checking a single inequality.

![Using the least common multiple as the shared target minimizes the total bet, making it the definitive feasibility check.](../images/cf-1979c-earning-on-bets/1786228870005-683583526.png)

*Using the least common multiple as the shared target minimizes the total bet, making it the definitive feasibility check.*

This means the whole problem reduces to a single least common multiple computation followed by one comparison.

---

## 6. Brute Force Solution

A much slower way to think about this is to try a range of candidate shared target payout values directly, checking for each one whether every multiplier divides it evenly and whether the resulting total bet stays below it.

### Step by step algorithm

- Try candidate shared target payout values one at a time, starting from small values.
- For each candidate, check whether every multiplier divides it evenly.
- If so, compute the resulting bet for every outcome and sum them up.
- Stop as soon as a candidate is found where the total bet is strictly less than the candidate itself.

![Searching through candidate target values one at a time wastes effort compared to computing the correct one directly.](../images/cf-1979c-earning-on-bets/1786228877354-627096400.png)

*Searching through candidate target values one at a time wastes effort compared to computing the correct one directly.*

**python**

```python
def solve_small(k):
    n = len(k)
    # try a range of small shared target payout values directly,
    # only feasible when the multipliers are small and few
    for target in range(1, 5000):
        if any(target % v != 0 for v in k):
            continue
        bets = [target // v for v in k]
        if sum(bets) < target:
            return bets
    return None


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n = int(input())
        k = list(map(int, input().split()))
        result = solve_small(k)
        if result is None:
            out.append("-1")
        else:
            out.append(" ".join(map(str, result)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Searching through candidate shared payout values directly is only
// shown conceptually here, since it wastes effort compared to using
// the least common multiple directly.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try candidate shared payout values
        // one at a time until a valid one is found. See the optimized
        // solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Searching through candidate shared payout values directly is only
// shown conceptually here, since it wastes effort compared to using
// the least common multiple directly.
int main() {
    // A real brute force would try candidate shared payout values
    // one at a time until a valid one is found. See the optimized
    // solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying candidate values directly matches the intuitive idea of searching for a working shared target, making it easy to understand.
- This wastes a lot of effort checking candidates that are not even multiples of every multiplier, or that are unnecessarily large.
- Without directly computing the least common multiple, there is no guarantee of quickly finding the smallest valid candidate, or even reliably identifying the smallest possible one.

---

## 7. Analyze the Brute Force

This method can be correct if it searches far enough, since it eventually finds the same shared target the least common multiple would have given directly.

> **Time and Space Complexity**
> 
> Time: depends heavily on how far the search needs to go before finding the true least common multiple, potentially very slow without a direct computation.  
> Space: O(n), for storing the bets for each candidate checked.

Without directly computing the least common multiple, this approach risks being extremely slow or even missing the smallest valid target, especially as the multipliers grow more varied.

---

## 8. Optimize the Solution

Instead of searching for a shared target, we compute the least common multiple of every multiplier directly, derive each bet from it, and check the single resulting inequality.

- Compute the least common multiple of every multiplier, one at a time, using the standard greatest common divisor based formula.
- For each outcome, compute its bet as the least common multiple divided by its own multiplier.
- Sum up every computed bet to get the total amount bet.
- If this total is strictly less than the least common multiple, output the bets, otherwise report that no valid distribution exists.

---

## 9. Optimized Solution

### Dry run for multipliers 9, 4, 6, 8, 3

Computing the least common multiple step by step gives 36 after combining 9 and 4, still 36 after combining with 6, 72 after combining with 8, and still 72 after combining with 3. Dividing 72 by each multiplier gives the bets 8, 18, 12, 9, and 24, summing to 71, which is strictly less than 72, confirming this distribution is valid.

### Why This Works

Since every multiplier divides the least common multiple evenly by definition, every derived bet is guaranteed to be a positive whole number, and every outcome pays back exactly the least common multiple by construction. Because this is the smallest possible shared target achievable with whole number bets, it also produces the smallest possible total bet among all such shared target choices, making the single resulting comparison a definitive feasibility check for the entire problem.

![Computing the least common multiple directly gives both the bets and a definitive feasibility check in one step.](../images/cf-1979c-earning-on-bets/1786228882610-941239385.png)

*Computing the least common multiple directly gives both the bets and a definitive feasibility check in one step.*

### Code walkthrough

**python**

```python
from math import gcd


def lcm(a, b):
    return a * b // gcd(a, b)


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n = int(input())
        k = list(map(int, input().split()))

        target = 1
        for v in k:
            target = lcm(target, v)

        bets = [target // v for v in k]
        total = sum(bets)

        if total < target:
            out.append(" ".join(map(str, bets)))
        else:
            out.append("-1")

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static long gcd(long a, long b) {
        return b == 0 ? a : gcd(b, a % b);
    }

    static long lcm(long a, long b) {
        return a / gcd(a, b) * b;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            int n = sc.nextInt();
            long[] k = new long[n];
            for (int i = 0; i < n; i++) k[i] = sc.nextLong();

            long target = 1;
            for (long v : k) target = lcm(target, v);

            long[] bets = new long[n];
            long total = 0;
            for (int i = 0; i < n; i++) {
                bets[i] = target / k[i];
                total += bets[i];
            }

            if (total < target) {
                StringBuilder line = new StringBuilder();
                for (int i = 0; i < n; i++) {
                    if (i > 0) line.append(' ');
                    line.append(bets[i]);
                }
                sb.append(line).append('\n');
            } else {
                sb.append(-1).append('\n');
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

long long lcm2(long long a, long long b) {
    return a / __gcd(a, b) * b;
}

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        int n;
        cin >> n;
        vector<long long> k(n);
        for (auto &v : k) cin >> v;

        long long target = 1;
        for (long long v : k) target = lcm2(target, v);

        vector<long long> bets(n);
        long long total = 0;
        for (int i = 0; i < n; i++) {
            bets[i] = target / k[i];
            total += bets[i];
        }

        if (total < target) {
            for (int i = 0; i < n; i++) {
                out += to_string(bets[i]);
                out += (i + 1 < n) ? " " : "\n";
            }
        } else {
            out += "-1\n";
        }
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already computes the least common multiple in a single pass through the multipliers, followed by one more pass to derive the bets and sum them, which is already the minimum work needed, since every multiplier must be examined at least once. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every multiplier must be incorporated into the least common multiple computation at least once, and the optimized method already achieves this with a single linear pass, followed by one more linear pass to derive and sum the bets.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search candidate shared targets) | Unbounded without directly computing the least common multiple | O(n) | Unreliable and potentially very slow without a direct computation. |
| Optimized (direct least common multiple construction) | O(n log of the maximum multiplier) | O(n) | The expected answer, computing the definitive shared target directly. |

---

## 12. Key Takeaways

The core idea is recognizing that making every outcome pay back the exact same amount, using the least common multiple as that shared amount, turns an open ended distribution problem into a single, definitive feasibility check.

### Common Mistakes

- Trying to search for a shared target manually instead of computing the least common multiple directly, risking missing the smallest, most favorable target.
- Forgetting that the least common multiple approach gives the smallest possible total bet, and mistakenly believing a different target might still work if this one fails.
- Using a fixed size integer type that overflows when computing the least common multiple of several multipliers close to their maximum value.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | Only one outcome exists, and betting any positive amount always satisfies the requirement trivially. |
| All multipliers are identical | The least common multiple equals that shared multiplier, and every bet becomes exactly 1. |
| Multipliers chosen so the total bet exactly equals the least common multiple | This case fails the strict inequality, and the correct answer is -1. |
| Multipliers with many different prime factors | The least common multiple can grow significantly larger, though it remains well within the required bet limits given the constraints. |

### Interview Tips

This problem rewards recognizing that equalizing every outcome's payout, using the least common multiple, is both a valid construction and a proof of optimality at the same time. Explaining clearly why no other shared target could produce a smaller total bet shows a solid grasp of the underlying number theory.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid searching for a valid distribution, think about whether making every outcome pay back the exact same amount simplifies the construction.  
> If they say why is the least common multiple specifically the right choice, think about why any other shared target that works would have to be a multiple of it, only making the total bet larger.  
> If they say how would you handle much larger multipliers, think about how the least common multiple could grow, and whether the required data types would still be sufficient.

### Interview Follow up Questions

- How would you prove that the least common multiple always gives the smallest possible total bet among all valid shared target choices?
- How would the solution change if bets were required to be distinct positive integers instead of simply positive integers?
- Can you adapt this approach if multipliers could be much larger, requiring careful handling of the least common multiple's growth?

### Pattern Connections

- Any problem where finding a shared, equalized target value across multiple constraints simplifies an otherwise complex distribution question.
- Least common multiple and greatest common divisor problems in general, where number theory identities replace an open ended search.
- Feasibility construction problems, where building one specific, well justified candidate solution serves as a definitive existence proof.

> **Complexity Summary**
> 
> The optimized method runs in O(n log of the maximum multiplier) time, dominated by the least common multiple computation, using O(n) space to store the bets.

---

## 13. Final Summary

- Pattern: least common multiple based construction for a feasibility problem.
- Core Idea: making every outcome pay back the least common multiple of all multipliers gives the smallest possible total bet, turning the problem into one clean feasibility check.
- Time: O(n log of the maximum multiplier) for the optimized method. Unbounded for the naive candidate search brute force.
- Space: O(n) for both methods.
- Most Important Observation: the least common multiple simultaneously constructs a valid candidate and proves optimality, since any other shared target would only increase the total bet.
- Interview Difficulty: intermediate, a clean example of using a number theory identity to replace an open ended search.
- One line memory trick: equalize every payout using the least common multiple, then check if the total bet still comes in under it.

---

# Practice in the code editor

## Problem

You have been offered to play a game with n possible outcomes. For each outcome you must bet a positive integer number of coins. If the i-th outcome turns out to be the winning one, you receive back your bet on that outcome multiplied by k_i. Exactly one of the n outcomes will be winning.

Distribute your coins so that you come out ahead whichever outcome wins. Formally, if x_i is your bet on outcome i, you need sum(x_1, ..., x_n) < k_i * x_i for every i from 1 to n, and every bet must satisfy 1 <= x_i <= 10^9. If no such distribution exists, report -1.

On Codeforces any valid distribution is accepted. The tests on this site expect one fixed distribution: let L be the least common multiple of k_1, k_2, ..., k_n and bet x_i = L / k_i on outcome i, so that every outcome pays back exactly L. If x_1 + x_2 + ... + x_n < L, print these bets; otherwise print -1. (If any valid distribution exists, this one is valid too, so -1 is printed exactly when the task is impossible.)

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the number of outcomes. The second line contains n integers k_1, k_2, ..., k_n, the multipliers.

Output format: For each test case print one line: either the n bets x_1, x_2, ..., x_n separated by spaces, or the single number -1.

## Examples

**Example 1**

```
Input:  t = 6
n = 3, k = [3, 2, 7]
n = 2, k = [3, 3]
n = 5, k = [5, 5, 5, 5, 5]
n = 6, k = [7, 9, 3, 17, 9, 13]
n = 3, k = [6, 3, 2]
n = 5, k = [9, 4, 6, 8, 3]
Output: 14 21 6
1 1
-1
1989 1547 4641 819 1547 1071
-1
8 18 12 9 24
```

Test 1: L = lcm(3, 2, 7) = 42, so the bets are 42 / 3 = 14, 42 / 2 = 21 and 42 / 7 = 6. The total is 41, and every outcome pays back 42 > 41.
Test 3: L = 5 and every bet is 1, giving a total of 5, which is not less than the payout 5. In fact no distribution works, so the answer is -1.
Test 5: L = 6 and the bets 1, 2, 3 sum to 6, not less than 6, so the answer is -1.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 50`
- `2 <= k_i <= 20`
- `The sum of n over all test cases does not exceed 2 * 10^5`
- `Every printed bet must satisfy 1 <= x_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Choose a shared target payout that every multiplier divides evenly, and bet target/k[i] on each outcome.

</details>

<details><summary>Hint 2</summary>

The least common multiple of all multipliers is the smallest valid shared target, minimizing the total bet.

</details>

<details><summary>Hint 3</summary>

If the total bet using this LCM-based approach is still not less than the LCM, no distribution can ever work.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Compute LCM of all k[i], bet LCM/k[i] on each, check sum(bets) < LCM.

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

        // Write your solution here.
        // Compute LCM of all k[i], bet LCM/k[i] on each, check sum(bets) < LCM.
    }
}

```

**python**

```python
from math import gcd


def main():
    t = int(input())

    # Write your solution here.
    # Compute LCM of all k[i], bet LCM/k[i] on each, check sum(bets) < LCM.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const t = parseInt(lines[0], 10);

// Write your solution here.
// Compute LCM of all k[i], bet LCM/k[i] on each, check sum(bets) < LCM.

```

## Sample test cases

**Test 1**

Input:

```
6
3
3 2 7
2
3 3
5
5 5 5 5 5
6
7 9 3 17 9 13
3
6 3 2
5
9 4 6 8 3
```

Expected output:

```
14 21 6
1 1
-1
1989 1547 4641 819 1547 1071
-1
8 18 12 9 24
```

