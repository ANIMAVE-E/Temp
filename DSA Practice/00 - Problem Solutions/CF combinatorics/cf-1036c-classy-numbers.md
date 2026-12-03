# Classy Numbers

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: combinatorics, digit-dp, dynamic-programming · Category: CF combinatorics

> Counting integers in a huge numeric range with at most 3 non-zero digits, using digit dynamic programming and range subtraction.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1036c-classy-numbers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1036c-classy-numbers

## 1. Problem Statement

A positive integer is called classy if its decimal representation has no more than 3 non-zero digits. We are given several ranges, each described by two integers L and R, and for each one we need to count how many classy integers fall within that range, inclusive on both ends.

![A classy number has at most 3 non-zero digits, and values can be as large as 10 to the power 18.](../images/cf-1036c-classy-numbers/1786228631860-582924929.png)

*A classy number has at most 3 non-zero digits, and values can be as large as 10 to the power 18.*

| Field | Detail |
|---|---|
| Problem Summary | Count integers within a given range whose decimal representation has at most 3 non-zero digits. |
| Input | An integer T for the number of ranges, then T lines each containing two integers L and R. |
| Output | For each range, print the count of classy integers within it. |
| Constraints | T is up to 10000, and L and R can each be as large as 10 to the power 18. |
| Requirements | The range is inclusive on both ends, and leading zeros are never part of a number's actual decimal representation. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Digit dynamic programming with a range difference trick. |
| Difficulty | Advanced |
| Tags | Combinatorics, Digit DP, Dynamic Programming |
| Interview Focus | Recognizing that counting numbers with a property up to some bound N, then subtracting two such counts, replaces scanning an enormous numeric range entirely. |

---

## 3. Understand the Problem

Since ranges can span up to 10 to the power 18 numbers, checking each number one at a time is impossible. Instead, we build a helper that counts how many classy numbers exist from 1 up to some bound N, working through N's digits one at a time and tracking how many non-zero digits have been used so far. Once we can answer this helper question quickly for any N, the count for an arbitrary range from L to R becomes the count up to R minus the count up to L minus 1, a classic range difference trick.

> **A Simple Way to Picture This**
> 
> Picture building a number one digit at a time, left to right, keeping a small tally of how many non-zero digits you have used so far. As long as that tally never exceeds 3, the number you eventually finish building is classy. Counting how many ways this tally can stay valid up to some target number N, digit by digit, is far faster than checking every number individually.

---

## 4. Understand with Examples

### Example: range 1 to 1000

Every number from 1 to 999 has at most 3 digits total, so it automatically has at most 3 non-zero digits, satisfying the classy condition trivially. The number 1000 itself has only 1 non-zero digit. This means every single number in this range is classy, giving the full count of 1000, matching the expected output.

![Numbers with 3 or fewer digits are always classy automatically, since they cannot exceed 3 non-zero digits.](../images/cf-1036c-classy-numbers/1786228638556-651435233.png)

*Numbers with 3 or fewer digits are always classy automatically, since they cannot exceed 3 non-zero digits.*

### Example: range 999999 to 1000001

Within this narrow range, only 1000000 and 1000001 are classy, since 1000000 has a single non-zero digit and 1000001 has exactly two. The value 999999 itself has six non-zero digits, failing the condition, giving a total count of 2 for this range, matching the expected output.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Directly scanning a range up to 10 to the power 18 numbers long is completely infeasible, so we need a way to count classy numbers without examining each one individually.  
>   
> Observation 2: Building a number digit by digit, tracking how many non-zero digits have been placed so far, lets us prune any path that would exceed 3 non-zero digits early.  
>   
> Observation 3: Whether we are still bound by the specific digits of N, or free to place any digit from 0 to 9, changes which choices remain valid at each position, requiring a tight versus free tracking state.  
>   
> Observation 4: Counting classy numbers from 1 to R, and separately from 1 to L minus 1, then subtracting, gives the count for the exact range L to R.

![Tracking position, non-zero digit count, and whether still tightly bound by N's digits, counts classy numbers efficiently.](../images/cf-1036c-classy-numbers/1786228641909-689928410.png)

*Tracking position, non-zero digit count, and whether still tightly bound by N's digits, counts classy numbers efficiently.*

This means the whole problem reduces to one efficient digit by digit counting function, applied twice and subtracted.

---

## 6. Brute Force Solution

A much slower way to think about this is to check every single number in the range directly, counting its non-zero digits one number at a time.

### Step by step algorithm

- Loop through every number from L to R.
- For each number, count how many of its digits are non-zero.
- Check whether this count is at most 3.
- Add 1 to the running total for every number that satisfies this condition.

![Checking every single number in the range directly is impossible when the range can span up to 10 to the power 18 values.](../images/cf-1036c-classy-numbers/1786228649953-291361411.png)

*Checking every single number in the range directly is impossible when the range can span up to 10 to the power 18 values.*

**python**

```python
def is_classy(x):
    nonzero = sum(1 for c in str(x) if c != "0")
    return nonzero <= 3


def solve_small(L, R):
    count = 0
    for x in range(L, R + 1):
        if is_classy(x):
            count += 1
    return count


def main():
    t = int(input())
    out = []
    for _ in range(t):
        L, R = map(int, input().split())
        out.append(str(solve_small(L, R)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Checking every number in the range directly is only shown
// conceptually here, since ranges can span up to 10^18 numbers.
public class Main {
    public static void main(String[] args) {
        // A real brute force would check every number from L to R and
        // count its non-zero digits directly. See the optimized
        // solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Checking every number in the range directly is only shown
// conceptually here, since ranges can span up to 10^18 numbers.
int main() {
    // A real brute force would check every number from L to R and
    // count its non-zero digits directly. See the optimized
    // solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Checking every number directly matches the problem's definition exactly, making correctness easy to verify on tiny ranges.
- This approach requires visiting every single number in the range, which becomes completely impossible once the range grows large.
- With L and R able to differ by up to 10 to the power 18, this brute force cannot even begin to finish in any reasonable time.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely examines every number in the range and checks the non-zero digit condition directly.

> **Time and Space Complexity**
> 
> Time: O(R minus L), since every number in the range is individually checked.  
> Space: O(1) extra, beyond a running count.

With ranges potentially spanning up to 10 to the power 18 numbers, this linear scan is entirely impractical, since it would never finish within any reasonable time limit.

---

## 8. Optimize the Solution

Instead of scanning the range directly, we build a digit dynamic programming function that counts classy numbers from 1 up to any given bound N efficiently, then apply it twice, once for R and once for L minus 1, and subtract the results.

- Convert the bound N into its individual digits.
- Process the digits from left to right, tracking how many non-zero digits have been placed so far, and whether the digits placed still exactly match N's own digits so far.
- At each position, try every valid digit choice, skipping any that would push the non-zero digit count above 3.
- Sum up every complete valid path to get the total count from 1 to N, then compute the range answer as the count for R minus the count for L minus 1.

---

## 9. Optimized Solution

### Dry run for counting classy numbers up to 1000001

Processing the digits of 1000001 one at a time, most positions allow trying digits from 0 up to 9 freely once we are no longer tightly bound by N's own digits, only tracking whether the running non-zero digit count stays at or below 3. This digit by digit counting correctly tallies every classy number from 1 up to 1000001 without ever listing them individually, and subtracting the equivalent count up to 999998 gives exactly the 2 classy numbers in the range 999999 to 1000001.

### Why This Works

Since a number is classy purely based on its total count of non-zero digits, building it digit by digit while tracking this running count, and pruning any path that exceeds 3, correctly counts every valid number up to a bound without ever needing to enumerate them individually. Subtracting the count up to L minus 1 from the count up to R isolates exactly the classy numbers within the requested range, since every number up to L minus 1 gets removed from the total.

![A digit by digit counting function, applied to R and to L minus 1, replaces scanning the entire range directly.](../images/cf-1036c-classy-numbers/1786228654667-621783508.png)

*A digit by digit counting function, applied to R and to L minus 1, replaces scanning the entire range directly.*

### Code walkthrough

**python**

```python
from functools import lru_cache


def count_up_to(n):
    # counts classy numbers in the range [0, n], including 0 itself
    if n < 0:
        return 0
    digits = str(n)
    length = len(digits)

    @lru_cache(maxsize=None)
    def rec(pos, nonzero_used, tight):
        if pos == length:
            return 1
        limit = int(digits[pos]) if tight else 9
        total = 0
        for d in range(0, limit + 1):
            new_used = nonzero_used + (1 if d != 0 else 0)
            if new_used > 3:
                continue
            total += rec(pos + 1, new_used, tight and d == limit)
        return total

    result = rec(0, 0, True)
    rec.cache_clear()
    return result


def f(n):
    # counts positive classy numbers from 1 to n
    return count_up_to(n) - 1  # subtract the count for 0 itself


def main():
    t = int(input())
    out = []
    for _ in range(t):
        L, R = map(int, input().split())
        out.append(str(f(R) - f(L - 1)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static long[][] memo;
    static boolean[][] visited;
    static String digits;
    static int length;

    static long rec(int pos, int nonzeroUsed, boolean tight) {
        if (pos == length) return 1;
        if (!tight && visited[pos][nonzeroUsed]) return memo[pos][nonzeroUsed];

        int limit = tight ? (digits.charAt(pos) - '0') : 9;
        long total = 0;
        for (int d = 0; d <= limit; d++) {
            int newUsed = nonzeroUsed + (d != 0 ? 1 : 0);
            if (newUsed > 3) continue;
            total += rec(pos + 1, newUsed, tight && d == limit);
        }

        if (!tight) {
            visited[pos][nonzeroUsed] = true;
            memo[pos][nonzeroUsed] = total;
        }
        return total;
    }

    static long countUpTo(long n) {
        if (n < 0) return 0;
        digits = Long.toString(n);
        length = digits.length();
        memo = new long[length][4];
        visited = new boolean[length][4];
        return rec(0, 0, true);
    }

    static long f(long n) {
        return countUpTo(n) - 1;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            long L = sc.nextLong();
            long R = sc.nextLong();
            sb.append(f(R) - f(L - 1)).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string digitsStr;
int lengthN;
long long memo[20][4];
bool visited[20][4];

long long rec(int pos, int nonzeroUsed, bool tight) {
    if (pos == lengthN) return 1;
    if (!tight && visited[pos][nonzeroUsed]) return memo[pos][nonzeroUsed];

    int limit = tight ? (digitsStr[pos] - '0') : 9;
    long long total = 0;
    for (int d = 0; d <= limit; d++) {
        int newUsed = nonzeroUsed + (d != 0 ? 1 : 0);
        if (newUsed > 3) continue;
        total += rec(pos + 1, newUsed, tight && d == limit);
    }

    if (!tight) {
        visited[pos][nonzeroUsed] = true;
        memo[pos][nonzeroUsed] = total;
    }
    return total;
}

long long countUpTo(long long n) {
    if (n < 0) return 0;
    digitsStr = to_string(n);
    lengthN = digitsStr.size();
    memset(visited, 0, sizeof(visited));
    return rec(0, 0, true);
}

long long f(long long n) {
    return countUpTo(n) - 1;
}

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        long long L, R;
        cin >> L >> R;
        out += to_string(f(R) - f(L - 1)) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already processes each bound in time proportional to its number of digits, which for values up to 10 to the power 18 is at most around 19 digits, making each query extremely fast. There is no meaningful algorithmic work left to remove, since every digit of the bound must be considered at least once.

> **Why There Is Nothing Left to Improve**
> 
> Since a bound as large as 10 to the power 18 has only about 19 digits, and each digit position only needs a handful of states tracked, the digit dynamic programming approach already runs in a tiny fraction of the time a direct scan would require.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every number in the range) | O(R minus L) | O(1) extra | Completely infeasible for ranges spanning up to 10 to the power 18 numbers. |
| Optimized (digit dynamic programming with range subtraction) | O(T times digits times non-zero count states) | O(digits times non-zero count states) | The expected answer, counting classy numbers digit by digit instead of scanning the range. |

---

## 12. Key Takeaways

The core idea is building numbers digit by digit while tracking a running count of non-zero digits, which turns an impossibly large range scan into a fast, bounded counting process.

### Common Mistakes

- Forgetting to subtract 1 to exclude the number 0 itself, since the problem asks for positive classy integers only.
- Mixing up the tight and free states, allowing invalid digit choices that would make the constructed number exceed the actual bound N.
- Using a fixed size integer type that cannot hold values up to 10 to the power 18, which requires a wide integer type in most languages.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| L equals R | The range contains exactly one number, and the answer is 1 if that number is classy, otherwise 0. |
| The entire range consists of small numbers with few digits | Every number automatically qualifies, since having few digits guarantees at most 3 non-zero digits. |
| L equals 1 | The count up to L minus 1, which is 0, contributes nothing, so the answer is simply the count up to R. |
| Very large L and R near 10 to the power 18 | The digit dynamic programming approach still answers instantly, since it only depends on the number of digits, not the actual magnitude. |

### Interview Tips

This problem is a strong test of digit dynamic programming fluency, a technique that turns range counting questions on enormous numeric bounds into fast, digit by digit computations. Explaining the tight versus free state clearly, and why the range subtraction trick correctly isolates an arbitrary range, shows solid command of the technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says the range can be astronomically large, think about digit dynamic programming, since it scales with the number of digits, not the range size itself.  
> If they say why subtract counts for R and L minus 1 instead of directly counting the range, think about how counting up to a single bound is much simpler to reason about correctly.  
> If they say what if the condition were about digit sums instead of digit counts, think about how the same digit by digit tracking idea would still apply, just tracking a different running total.

### Interview Follow up Questions

- How would the solution change if the condition were at most k non-zero digits instead of a fixed 3?
- How would you count numbers whose digit sum falls within a certain range, using a similar digit dynamic programming approach?
- Can you extend this approach to count numbers satisfying multiple simultaneous digit based conditions at once?

### Pattern Connections

- Any problem asking to count numbers with some digit based property within a huge numeric range, a classic signal for digit dynamic programming.
- Range difference problems in general, where counting up to a single bound twice and subtracting isolates an arbitrary range.
- Combinatorial counting problems where a running state, like a non-zero digit tally, needs to be tracked and pruned as choices are made one at a time.

> **Complexity Summary**
> 
> The optimized method answers each query in time proportional to the number of digits in the bound, roughly 19 digits for values up to 10 to the power 18, using a small number of tracked states.

---

## 13. Final Summary

- Pattern: digit dynamic programming combined with a range difference trick.
- Core Idea: count classy numbers up to a bound by building them digit by digit, tracking a running non-zero digit tally, then subtract the count up to L minus 1 from the count up to R.
- Time: O(T times digits times non-zero count states) for the optimized method. O(R minus L) for the brute force method.
- Space: O(digits times non-zero count states) for the optimized method, O(1) extra for the brute force method.
- Most Important Observation: counting up to a single bound, using digit by digit tracking, scales with the number of digits, not the size of the range itself.
- Interview Difficulty: advanced, a classic and important example of digit dynamic programming.
- One line memory trick: build digit by digit, track the non-zero tally, count up to R, count up to L minus 1, subtract.

---

# Practice in the code editor

## Problem

Call a positive integer classy if its decimal representation contains no more than 3 non-zero digits. For example, the numbers 4, 200000 and 10203 are classy, and the numbers 4231, 102306 and 7277420000 are not.

You are given a segment [L, R]. Count the number of classy integers x such that L <= x <= R.

Each test contains several segments, and for each of them you have to solve the problem separately.

Input format: The first line contains T, the number of segments. Each of the next T lines contains two integers L_i and R_i.

Output format: Print T lines; the i-th line must contain the number of classy integers on the segment [L_i, R_i].

## Examples

**Example 1**

```
Input:  segments = [[1,1000],[1024,1024],[65536,65536],[999999,1000001]]
Output: 1000
1
0
2
```

Every number from 1 to 1000 has at most 3 non-zero digits, giving 1000. 1024 has 3 non-zero digits, so it is classy. 65536 has 5 non-zero digits. In [999999, 1000001] only 1000000 and 1000001 are classy.
**Example 2**

```
Input:  segments = [[1,1]]
Output: 1
```

The number 1 has one non-zero digit, so the answer is 1.

## Constraints

- `1 <= T <= 10^4`
- `1 <= L_i <= R_i <= 10^18`

## Hints

<details><summary>Hint 1</summary>

Build a function f(N) that counts classy numbers from 1 to N using digit dynamic programming.

</details>

<details><summary>Hint 2</summary>

Track position, how many non-zero digits used so far (capped at 3), and whether still tightly bound by N's digits.

</details>

<details><summary>Hint 3</summary>

The answer for a range is f(R) - f(L-1).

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
    // Digit DP: f(N) counts classy numbers 1..N. Answer = f(R) - f(L-1).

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
        // Digit DP: f(N) counts classy numbers 1..N. Answer = f(R) - f(L-1).
    }
}

```

**python**

```python
def main():
    t = int(input())

    # Write your solution here.
    # Digit DP: f(N) counts classy numbers 1..N. Answer = f(R) - f(L-1).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const t = parseInt(lines[0], 10);

// Write your solution here.
// Digit DP: f(N) counts classy numbers 1..N. Answer = f(R) - f(L-1).

```

## Sample test cases

**Test 1**

Input:

```
4
1 1000
1024 1024
65536 65536
999999 1000001
```

Expected output:

```
1000
1
0
2
```

