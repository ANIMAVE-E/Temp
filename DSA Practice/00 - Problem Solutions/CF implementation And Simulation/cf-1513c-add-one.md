# Add One

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: dynamic-programming, precomputation, modular-arithmetic · Category: CF implementation And Simulation

> Finding the length of a number after repeatedly replacing every digit with the digits of itself plus one, using per digit precomputation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1513c-add-one  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1513c-add-one

## 1. Problem Statement

We are given an integer n and asked to apply m operations to it. In one operation, every digit d of the current number is replaced with the decimal digits of d plus 1. For example, the digit 9 becomes the two digits 1 and 0, while the digit 3 becomes the single digit 4. We need to find the length of the resulting number after all m operations, printed modulo one billion and seven, since it can get extremely large.

![Each digit independently grows into more digits over repeated plus one operations, and we want the total final length.](../images/cf-1513c-add-one/1786229582488-440172224.png)

*Each digit independently grows into more digits over repeated plus one operations, and we want the total final length.*

| Field | Detail |
|---|---|
| Problem Summary | Apply m plus one digit operations to n, and find the length of the resulting number modulo one billion and seven. |
| Input | An integer t for the number of test cases, then t lines each containing two integers n and m. |
| Output | For each test case, print the length of the result after m operations, modulo one billion and seven. |
| Constraints | n is up to one billion, m is up to 200000, and t is up to 200000. |
| Requirements | Every digit is replaced independently and simultaneously in a single operation, based on its own value plus one. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Digit independent dynamic programming with precomputation. |
| Difficulty | Intermediate |
| Tags | Dynamic Programming, Precomputation, Modular Arithmetic |
| Interview Focus | Recognizing that each digit evolves completely independently, so the whole problem reduces to a small dynamic programming table over just ten possible digit values. |

---

## 3. Understand the Problem

Every digit in the number changes on its own, without depending on any of the other digits. This means the final length of the whole number after m operations is just the sum of how many digits each original digit turns into, tracked separately. Most digits simply become one bigger digit each operation, except 9, which becomes two digits, 1 and 0, and those two digits then continue evolving independently from that point on. Since there are only ten possible digit values, we can precompute exactly how many digits any single digit becomes after any number of operations, once, and then reuse that table for every query.

> **A Simple Way to Picture This**
> 
> Picture every digit as its own tiny seed that grows over time. Most seeds just turn into a slightly bigger single seed each round, but a 9 seed splits into two smaller seeds, 1 and 0, which then keep growing on their own. The final length of the whole number is just how many seeds are left after growing for m rounds.

---

## 4. Understand with Examples

### Example: digit 9, one operation

The digit 9 becomes 10 in one operation, which is written as two separate digits, 1 and 0. So after just one operation, a single 9 turns into two digits.

![A single 9 splits into the two digits 1 and 0 after one operation.](../images/cf-1513c-add-one/1786229584306-991005984.png)

*A single 9 splits into the two digits 1 and 0 after one operation.*

### Example: digit 5, six operations

Starting from 5, the digit grows 5, 6, 7, 8, 9 over the first four operations, becoming 9 after the fourth. On the fifth operation, 9 splits into 1 and 0. On the sixth operation, 1 becomes 2 and 0 becomes 1, giving the final digits 2 and 1, a length of 2, matching the expected output.

![A single digit 5 grows step by step, splits once it reaches 9, and both resulting digits keep evolving afterward.](../images/cf-1513c-add-one/1786229585892-37497808.png)

*A single digit 5 grows step by step, splits once it reaches 9, and both resulting digits keep evolving afterward.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Each digit of the original number evolves completely independently of every other digit, so the final total length is just the sum of each digit's own contribution.  
>   
> Observation 2: For a starting digit d less than 9, one operation simply turns it into the single digit d plus 1, so its future length matches the future length of digit d plus 1, one operation later.  
>   
> Observation 3: For the digit 9, one operation splits it into the two digits 1 and 0, so its future length equals the combined future lengths of digits 1 and 0, one operation later.  
>   
> Observation 4: This gives a small dynamic programming table over only 10 digit values and up to 200000 operation counts, which can be precomputed once and reused for every test case.

![Each digit's future length depends only on a small number of related digits one step earlier, forming a compact dynamic programming table.](../images/cf-1513c-add-one/1786229587671-905286634.png)

*Each digit's future length depends only on a small number of related digits one step earlier, forming a compact dynamic programming table.*

This means the whole problem reduces to filling in a small table once, then answering every query with a quick lookup and sum.

---

## 6. Brute Force Solution

A much slower way to think about this is to actually build the literal resulting digit string, one full operation at a time, and simply measure its length once all m operations have been applied.

### Step by step algorithm

- Start with the digits of n as a string.
- For each of the m operations, build a brand new string by replacing every current digit with the decimal digits of that digit plus 1.
- Repeat this for all m operations.
- Measure the final length of the resulting string.

![Actually constructing the resulting digit string grows it far too large after many operations.](../images/cf-1513c-add-one/1786229589468-752414385.png)

*Actually constructing the resulting digit string grows it far too large after many operations.*

**python**

```python
MOD = 10**9 + 7


def simulate(n, m):
    # actually build the resulting digit string, one operation at a time,
    # only feasible for small m since the string can grow very fast
    s = str(n)
    for _ in range(m):
        new_s = []
        for ch in s:
            new_s.append(str(int(ch) + 1))
        s = "".join(new_s)
    return len(s) % MOD


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n, m = map(int, input().split())
        out.append(str(simulate(n, m)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Actually building the resulting digit string is only feasible for very
// small m, since the string length can grow close to doubling every step.
public class Main {
    public static void main(String[] args) {
        // A real brute force would build the literal resulting string one
        // operation at a time and measure its final length. See the
        // optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Actually building the resulting digit string is only feasible for very
// small m, since the string length can grow close to doubling every step.
int main() {
    // A real brute force would build the literal resulting string one
    // operation at a time and measure its final length. See the
    // optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Building the literal string directly matches the problem's description, which makes it easy to see it is correct.
- The string length can nearly double with every operation that touches a 9, so it explodes extremely quickly.
- This approach cannot handle m up to 200000 at all, since the string would become astronomically large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely builds the exact resulting digit string and measures it directly.

> **Time and Space Complexity**
> 
> Time and Space: exponential in m, since the string length can grow close to doubling with every operation, quickly becoming unmanageable.

With m up to 200000, this approach is completely infeasible, since the string size would vastly exceed any reasonable amount of memory or time long before reaching that many operations.

---

## 8. Optimize the Solution

Since each digit evolves independently, we do not need to track the actual digit values at all, only how many digits each original digit eventually becomes. We can precompute this for every one of the 10 possible digits and every operation count up to the maximum needed, using a straightforward recurrence, and then answer every query with a simple sum.

- Precompute a table where each entry represents how many digits a single starting digit becomes after a given number of operations.
- For digits less than 9, this equals the value for the next digit, one operation earlier.
- For digit 9, this equals the combined values for digits 1 and 0, one operation earlier.
- For each query, sum the precomputed values for every digit of n at the required operation count, modulo one billion and seven.

---

## 9. Optimized Solution

### Dry run for n = 5, m = 6

Using the precomputed table, the value for digit 5 after 6 operations is looked up directly, which comes out to 2, since 5 eventually splits once through 9 and both resulting digits survive one more operation each. Since n has only the single digit 5, the total length is simply that lookup, giving 2, matching the expected output.

### Why This Works

Because every digit evolves independently of every other digit, the total final length is always the sum of each digit's own final length, and since there are only ten possible digit values, precomputing their lengths for every needed operation count covers every possible query in advance.

![A precomputed table over 10 digits and every needed operation count answers every query with a quick lookup and sum.](../images/cf-1513c-add-one/1786229591129-739161998.png)

*A precomputed table over 10 digits and every needed operation count answers every query with a quick lookup and sum.*

### Code walkthrough

**python**

```python
MOD = 10**9 + 7
MAX_M = 200000


def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    queries = []
    for _ in range(t):
        n = data[idx]; m = int(data[idx + 1]); idx += 2
        queries.append((n, m))

    # length[d][k] = how many digits a single starting digit d becomes
    # after k operations
    length = [[0] * (MAX_M + 1) for _ in range(10)]
    for d in range(10):
        length[d][0] = 1
    for k in range(1, MAX_M + 1):
        for d in range(9):
            length[d][k] = length[d + 1][k - 1]
        length[9][k] = (length[1][k - 1] + length[0][k - 1]) % MOD

    out = []
    for n_str, m in queries:
        total = 0
        for ch in n_str:
            total = (total + length[int(ch)][m]) % MOD
        out.append(str(total))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static final long MOD = 1_000_000_007L;

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        String[] nums = new String[t];
        int[] ms = new int[t];
        int maxM = 1;
        for (int i = 0; i < t; i++) {
            nums[i] = sc.next();
            ms[i] = sc.nextInt();
            maxM = Math.max(maxM, ms[i]);
        }

        long[][] length = new long[10][maxM + 1];
        for (int d = 0; d < 10; d++) length[d][0] = 1;
        for (int k = 1; k <= maxM; k++) {
            for (int d = 0; d < 9; d++) length[d][k] = length[d + 1][k - 1];
            length[9][k] = (length[1][k - 1] + length[0][k - 1]) % MOD;
        }

        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < t; i++) {
            long total = 0;
            for (char ch : nums[i].toCharArray()) {
                total = (total + length[ch - '0'][ms[i]]) % MOD;
            }
            sb.append(total).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 1000000007LL;

int main() {
    int t;
    cin >> t;
    vector<string> nums(t);
    vector<int> ms(t);
    int maxM = 1;
    for (int i = 0; i < t; i++) {
        cin >> nums[i] >> ms[i];
        maxM = max(maxM, ms[i]);
    }

    vector<vector<long long>> length(10, vector<long long>(maxM + 1));
    for (int d = 0; d < 10; d++) length[d][0] = 1;
    for (int k = 1; k <= maxM; k++) {
        for (int d = 0; d < 9; d++) length[d][k] = length[d + 1][k - 1];
        length[9][k] = (length[1][k - 1] + length[0][k - 1]) % MOD;
    }

    string out;
    for (int i = 0; i < t; i++) {
        long long total = 0;
        for (char ch : nums[i]) {
            total = (total + length[ch - '0'][ms[i]]) % MOD;
        }
        out += to_string(total) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already precomputes the entire table once in time proportional to the maximum operation count, and answers each query in time proportional to the number of digits in n, which is already minimal. There is no meaningful algorithmic work left to remove, since every query needs at least one lookup per digit of n.

> **Why There Is Nothing Left to Improve**
> 
> The precomputation only needs to happen once regardless of how many test cases there are, and each individual query only needs to look at its own digits, which is already the smallest amount of work possible for that query.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (build the actual string) | Exponential in m | Exponential in m | Completely infeasible for m up to 200000, the string grows far too large. |
| Optimized (precomputed digit length table) | O(10 times maxM) precompute, O(digits) per query | O(10 times maxM) | The expected answer, using independence between digits to build a small reusable table. |

---

## 12. Key Takeaways

The core idea is recognizing that digits evolve completely independently, which shrinks an apparently huge simulation problem down to a tiny dynamic programming table over just ten digit values.

### Common Mistakes

- Trying to simulate the actual resulting number directly, which grows far too large to handle within the given limits.
- Forgetting to take the modulo at every addition step, which can cause overflow or incorrect results for large operation counts.
- Not handling the digit 9 specially, forgetting that it splits into two separate digits, 1 and 0, rather than becoming a single two digit number.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n contains the digit 9 | That digit eventually splits into two independently evolving digits, 1 and 0. |
| m is very large, close to 200000 | The precomputed table already covers this, since it is built once up to the maximum needed operation count. |
| n has only one digit | The answer is simply the precomputed length for that single digit at the given operation count. |
| Many test cases sharing the same or different m values | The single shared precomputed table serves every query without recomputation. |

### Interview Tips

This problem rewards noticing digit independence early, since it turns an intimidating simulation into a small, reusable lookup table. Explaining the recurrence for digits less than 9 versus the special case for 9 clearly shows a solid grasp of the underlying structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid simulating the actual number, think about whether each digit's future behavior depends only on itself, not on the rest of the number.  
> If they say what if we needed the actual resulting digits, not just the length, think about how tracking exact digit sequences would require a very different, much more expensive approach.  
> If they say how do you handle many queries efficiently, think about precomputing a shared table once instead of solving each query independently from scratch.

### Interview Follow up Questions

- How would you find the actual final digit string instead of just its length, and why is that a much harder problem?
- How would the solution change if operations replaced digits using a different rule, like doubling instead of adding one?
- Can you explain why digit independence is the key insight that makes this problem tractable at all?

### Pattern Connections

- Any problem where a transformation applies independently to each piece of a structure, allowing the pieces to be precomputed separately.
- Digit dynamic programming problems in general, where per digit behavior is tracked and combined.
- Precomputation problems where a shared table, built once, answers many queries efficiently instead of solving each one from scratch.

> **Complexity Summary**
> 
> The optimized method precomputes its table in O(10 times the maximum operation count) time and space, then answers each query in time proportional to the number of digits in n.

---

## 13. Final Summary

- Pattern: digit independent dynamic programming with a shared precomputed table.
- Core Idea: every digit evolves independently, and 9 is the only digit that splits into two digits, 1 and 0, on the next operation.
- Time: O(10 times maxM) precompute plus O(digits) per query for the optimized method. Exponential for the brute force method.
- Space: O(10 times maxM) for the optimized method, exponential for the brute force method.
- Most Important Observation: digits never interact with each other, so the whole number's final length is just the sum of each digit's own final length.
- Interview Difficulty: intermediate, a strong example of precomputing a small shared table to answer many queries efficiently.
- One line memory trick: ten digits, one small table, sum the lookups for every digit of n.

---

# Practice in the code editor

## Problem

You are given an integer n. You have to apply m operations to it.

In a single operation, you must replace every digit d of the number with the decimal representation of the integer d + 1. For example, 1912 becomes 21023 after applying the operation once: 1 becomes 2, 9 becomes 10, 1 becomes 2 and 2 becomes 3.

Every digit is replaced at the same time, and a 9 turns into the two digits 1 and 0, so the number can grow longer with each operation.

You have to find the length (the number of digits) of n after applying m operations. Since the answer can be very large, print it modulo 10^9 + 7.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains two integers n and m: the initial number and the number of operations.

Output format: For each test case print, on its own line, the length of the resulting number modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  t = 5, cases (n, m) = (1912, 1), (5, 6), (999, 1), (88, 2), (12, 100)
Output: 5
2
6
4
2115
```

1912 becomes 21023, length 5. 5 becomes 6, 7, 8, 9, 10 and then 21, length 2. 999 becomes 101010, length 6. 88 becomes 99 and then 1010, length 4. 12 after 100 operations has length 2115.
**Example 2**

```
Input:  t = 1, n = 9, m = 1
Output: 2
```

9 becomes 10, which has 2 digits.
**Example 3**

```
Input:  t = 1, n = 1, m = 1
Output: 1
```

1 becomes 2, which still has 1 digit.

## Constraints

- `1 <= t <= 2 * 10^5`
- `1 <= n <= 10^9`
- `1 <= m <= 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Each digit of n evolves completely independently of every other digit.

</details>

<details><summary>Hint 2</summary>

For a digit less than 9, its future length matches the future length of the next digit, one operation earlier.

</details>

<details><summary>Hint 3</summary>

For the digit 9, its future length equals the combined future lengths of digits 1 and 0, one operation earlier. Precompute this once for all 10 digits and reuse it for every query.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 1000000007LL;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Precompute length[digit][k] for digits 0-9 and k up to the max m, then sum per query.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static final long MOD = 1_000_000_007L;

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();

        // Write your solution here.
        // Precompute length[digit][k] for digits 0-9 and k up to the max m, then sum per query.
    }
}

```

**python**

```python
MOD = 10**9 + 7


def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    # Write your solution here.
    # Precompute length[digit][k] for digits 0-9 and k up to the max m, then sum per query.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const MOD = 1000000007n;
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const t = parseInt(lines[0], 10);

// Write your solution here.
// Precompute length[digit][k] for digits 0-9 and k up to the max m, then sum per query.

```

## Sample test cases

**Test 1**

Input:

```
5
1912 1
5 6
999 1
88 2
12 100
```

Expected output:

```
5
2
6
4
2115
```

