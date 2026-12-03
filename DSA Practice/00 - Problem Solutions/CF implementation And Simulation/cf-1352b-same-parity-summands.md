# Same Parity Summands

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: constructive-algorithms, math, implementation · Category: CF implementation And Simulation

> Splitting a number into k positive integers that are all even or all odd, using a direct feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1352b-same-parity-summands  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1352b-same-parity-summands

## 1. Problem Statement

We are given two positive integers n and k. We need to represent n as the sum of exactly k positive integers, and all of those k integers must share the same parity, meaning either every one of them is even, or every one of them is odd. If such a split exists, we print YES followed by one valid split. If it does not exist, we print NO. There can be up to 1000 independent test cases.

![n must be split into exactly k positive numbers that are either all even or all odd.](../images/cf-1352b-same-parity-summands/1786229366559-272052527.png)

*n must be split into exactly k positive numbers that are either all even or all odd.*

| Field | Detail |
|---|---|
| Problem Summary | Split n into k positive integers of the same parity if possible, and report the split, otherwise report that it is impossible. |
| Input | An integer t, the number of test cases, followed by t lines each containing two integers n and k. |
| Output | For each test case, either YES followed by k numbers that sum to n and share a parity, or NO. |
| Constraints | n is between 1 and 1 followed by nine zeros. k is between 1 and 100. t is between 1 and 1000. |
| Requirements | Every one of the k numbers must be strictly positive, and they must all be even, or all be odd, not a mix. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive number splitting using a parity feasibility check. |
| Difficulty | Beginner to Intermediate |
| Tags | Constructive Algorithms, Math, Implementation |
| Interview Focus | Working out the minimum possible sum for a given shape of answer, then checking that the target fits that shape. |

---

## 3. Understand the Problem

There are only two shapes the answer could ever take, all even numbers, or all odd numbers. For each shape, there is a smallest possible total. The smallest sum using k positive even numbers is 2 for each one, giving 2 times k in total. The smallest sum using k positive odd numbers is 1 for each one, giving exactly k in total. If n is at least this smallest total, and its parity matches what that shape produces, then a valid split exists, and we can build one directly.

> **A Simple Way to Picture This**
> 
> Picture k empty boxes that must all hold either only even numbers or only odd numbers. Fill k minus 1 of them with the smallest allowed value, 2 for even or 1 for odd, and dump everything left over into the very last box. If that last box ends up positive and has the right parity, the split works.

---

## 4. Understand with Examples

### Example: n = 10, k = 3

For all even numbers, the smallest possible sum is 2 times 3, which is 6. Since 10 is even and 10 is at least 6, this shape works. Filling two boxes with 2 each uses up 4, leaving 6 for the last box, giving 2, 2, 6, which sums to 10 and is all even.

![10 is even and at least 6, so two boxes get the value 2 and the last box absorbs the remainder.](../images/cf-1352b-same-parity-summands/1786229368475-733433475.png)

*10 is even and at least 6, so two boxes get the value 2 and the last box absorbs the remainder.*

### Example: n = 97, k = 2

For all even numbers, 97 is odd, so this shape is immediately impossible. For all odd numbers, the sum of two odd numbers is always even, but 97 is odd, so this shape is impossible too. Since neither shape works, the answer is NO.

![Neither the all even shape nor the all odd shape can ever reach an odd total using exactly two odd numbers.](../images/cf-1352b-same-parity-summands/1786229370210-921942743.png)

*Neither the all even shape nor the all odd shape can ever reach an odd total using exactly two odd numbers.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Only two shapes of answer are possible, all even or all odd, so we only need to check two conditions, not search endlessly.  
>   
> Observation 2: The smallest possible sum for k even numbers is 2k, and for k odd numbers is k, since 2 and 1 are the smallest positive values of each parity.  
>   
> Observation 3: The sum of k odd numbers always has the same parity as k itself, since pairs of odd numbers always sum to an even number.  
>   
> Observation 4: Once we know a shape is feasible, we can build one valid answer directly, by using the smallest value for k minus 1 of the numbers and putting the rest into the last one.

![Two feasibility checks, one for the all even shape and one for the all odd shape, decide the entire answer.](../images/cf-1352b-same-parity-summands/1786229372060-607959196.png)

*Two feasibility checks, one for the all even shape and one for the all odd shape, decide the entire answer.*

This means the whole problem reduces to two simple arithmetic checks, followed by a direct construction if either check passes.

---

## 6. Brute Force Solution

A much slower way to think about this is to actually search for a valid combination of k positive numbers summing to n, trying different values one at a time and backtracking whenever the running total goes over n or the parity stops matching.

### Step by step algorithm

- Try building the split one number at a time, choosing a value for each position.
- Keep track of how much of n is left to distribute and how many numbers are left to place.
- Once the first number is chosen, every later number must share its parity.
- If a complete valid split is found, use it, otherwise backtrack and try a different value.

![Searching through combinations directly does not scale once n can be as large as one billion.](../images/cf-1352b-same-parity-summands/1786229373736-635407446.png)

*Searching through combinations directly does not scale once n can be as large as one billion.*

**python**

```python
def solve_one(n, k):
    # try to search directly for a valid split, starting from a guessed
    # all ones base and adjusting, without using the parity formula
    from itertools import product

    # only feasible for very small n and k, shown here for clarity
    def backtrack(remaining, count, chosen):
        if count == 0:
            return chosen if remaining == 0 else None
        for value in range(1, remaining + 1):
            if chosen and (value % 2) != (chosen[0] % 2):
                continue
            result = backtrack(remaining - value, count - 1, chosen + [value])
            if result is not None:
                return result
        return None

    result = backtrack(n, k, [])
    return result


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n, k = map(int, input().split())
        result = solve_one(n, k)
        if result is None:
            out.append("NO")
        else:
            out.append("YES")
            out.append(" ".join(map(str, result)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Brute force search is exponential and only shown conceptually here,
// since it does not scale to n up to one billion.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every combination of k positive
        // numbers summing to n, which is not feasible for large n.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Brute force search is exponential and only shown conceptually here,
// since it does not scale to n up to one billion.
int main() {
    // A real brute force would try every combination of k positive
    // numbers summing to n, which is not feasible for large n.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- This approach only works for very small n and k, since the search space grows far too fast otherwise.
- It rediscovers, through brute trial, the exact same feasibility facts that a direct arithmetic check already tells us instantly.
- It does not scale at all to the actual constraints of this problem, where n can be up to one billion.

---

## 7. Analyze the Brute Force

This method is correct on small inputs, since it genuinely searches through valid combinations and would eventually find one if it exists.

> **Time and Space Complexity**
> 
> Time: exponential in n and k in the worst case, since it explores many possible partial sums before finding or ruling out a valid split.  
> Space: O(k), for the recursion depth while building one candidate split.

With n up to one billion and up to 1000 test cases, this approach would never finish in time, since it treats the problem as an open search instead of using the arithmetic structure of the answer.

---

## 8. Optimize the Solution

Instead of searching, we can check the two possible shapes directly using arithmetic. The all even shape works exactly when n is even and n is at least 2k. The all odd shape works exactly when n is at least k and n minus k is even, meaning n and k share the same parity. Whichever shape passes its check, we build the answer directly using the smallest value for k minus 1 numbers and the remainder for the last one.

- Check if n is even and n is at least 2 times k, if so build an all even split.
- Otherwise check if n is at least k and n minus k is even, if so build an all odd split.
- If neither check passes, print NO.
- To build a split, use the smallest allowed value, 2 or 1, for k minus 1 of the numbers, and put everything left over into the final number.

---

## 9. Optimized Solution

### Dry run for n = 10, k = 3

n is even and 10 is at least 2 times 3, which is 6, so the all even shape works. Two of the numbers get the smallest even value, 2, using up 4 in total, and the last number gets 10 minus 4, which is 6. The split 2, 2, 6 sums to 10 and is entirely even.

### Why This Works

Once a shape is known to be feasible, using the smallest allowed value for all but one position always leaves a valid, correctly signed remainder for the last position, because the feasibility check already guaranteed that n is large enough and has the right parity for that shape.

![Two direct arithmetic checks decide feasibility, then the split is built in one pass with no searching.](../images/cf-1352b-same-parity-summands/1786229375367-580947489.png)

*Two direct arithmetic checks decide feasibility, then the split is built in one pass with no searching.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    t = int(data[0])
    idx = 1
    out = []

    for _ in range(t):
        n = int(data[idx]); k = int(data[idx + 1]); idx += 2

        if n % 2 == 0 and n >= 2 * k:
            values = [2] * (k - 1) + [n - 2 * (k - 1)]
            out.append("YES")
            out.append(" ".join(map(str, values)))
        elif n >= k and (n - k) % 2 == 0:
            values = [1] * (k - 1) + [n - (k - 1)]
            out.append("YES")
            out.append(" ".join(map(str, values)))
        else:
            out.append("NO")

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            long n = sc.nextLong();
            int k = sc.nextInt();

            if (n % 2 == 0 && n >= 2L * k) {
                sb.append("YES\n");
                for (int i = 0; i < k - 1; i++) sb.append(2).append(' ');
                sb.append(n - 2L * (k - 1)).append('\n');
            } else if (n >= k && (n - k) % 2 == 0) {
                sb.append("YES\n");
                for (int i = 0; i < k - 1; i++) sb.append(1).append(' ');
                sb.append(n - (k - 1)).append('\n');
            } else {
                sb.append("NO\n");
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

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        long long n;
        int k;
        cin >> n >> k;

        if (n % 2 == 0 && n >= 2LL * k) {
            out += "YES\n";
            for (int i = 0; i < k - 1; i++) out += "2 ";
            out += to_string(n - 2LL * (k - 1)) + "\n";
        } else if (n >= k && (n - k) % 2 == 0) {
            out += "YES\n";
            for (int i = 0; i < k - 1; i++) out += "1 ";
            out += to_string(n - (k - 1)) + "\n";
        } else {
            out += "NO\n";
        }
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already answers each test case using only a few arithmetic operations and a single loop to print the k numbers, so there is no further algorithmic work to remove. Since printing k numbers is required by the problem itself, that part cannot be skipped, but no searching or repeated computation remains.

> **Why There Is Nothing Left to Improve**
> 
> Every test case is answered using a constant number of comparisons, plus one pass to output the k numbers, which is the minimum work needed to actually produce the required output.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search combinations) | Exponential | O(k) | Only works for tiny inputs, cannot handle n up to one billion. |
| Optimized (direct feasibility check and construction) | O(k) per test case | O(k) | The expected answer, using arithmetic feasibility checks and a direct construction. |

---

## 12. Key Takeaways

The core idea is recognizing that only two shapes of answer are possible, working out the minimum sum each shape can produce, and checking whether n fits that minimum with the right parity.

### Common Mistakes

- Forgetting that the sum of k odd numbers takes on the parity of k itself, not always even or always odd.
- Using an int type for n in languages with fixed size integers, when n can be up to one billion and intermediate sums could overflow smaller types.
- Checking only one of the two shapes and missing cases where the other shape is the one that actually works.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals 1 | The single number is just n itself, always valid regardless of parity. |
| n exactly equal to k, all ones | Works with the all odd shape, since the minimum sum for k odd numbers is exactly k. |
| n too small for k, like n less than k | Impossible, since even the smallest possible sum of k positive numbers is at least k. |
| n and k both very large, near the given limits | The construction still works directly, no special handling needed beyond using a wide enough integer type. |

### Interview Tips

This problem rewards thinking about the minimum possible value a shape of answer can produce before trying to build one. Mentioning both feasibility conditions clearly, and why the parity of a sum of odd numbers follows k, shows a solid grasp of the underlying number theory.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid searching entirely, think about computing the minimum possible sum for each shape and comparing it against n directly.  
> If they say what if negative numbers were allowed, think about how the feasibility conditions would need to change, since there would no longer be a fixed minimum sum.  
> If they say what if k could be larger than n, think about why that instantly rules out both shapes, since even the smallest possible sum could exceed n.

### Interview Follow up Questions

- How would the solution change if the k numbers needed to be distinct as well as same parity?
- How would you adapt this if the numbers were allowed to be zero or negative?
- Can you prove that whenever a shape passes its feasibility check, the construction described always produces a valid answer?

### Pattern Connections

- Any constructive problem where the answer has a small number of fixed shapes, each with its own simple feasibility condition.
- Splitting problems in general, where using minimum values for most positions and dumping the remainder into the last position builds a valid answer quickly.
- Parity based number theory problems, where tracking how parity behaves under addition decides which cases are even possible.

> **Complexity Summary**
> 
> The optimized method answers each test case in O(k) time to build and print the split, and O(1) time to check feasibility, using no extra space beyond the output itself.

---

## 13. Final Summary

- Pattern: constructive splitting with a parity based feasibility check.
- Core Idea: only two shapes are possible, all even or all odd, each with its own minimum achievable sum, check both and build directly.
- Time: O(k) per test case for the optimized method. Exponential for the brute force search.
- Space: O(k) for both methods, to hold or print the constructed split.
- Most Important Observation: the sum of k odd numbers always shares parity with k itself, which decides exactly when the all odd shape is even possible.
- Interview Difficulty: intermediate, a clean example of constructive thinking driven by minimum sum reasoning.
- One line memory trick: two shapes, two minimum sums, check both, build with the smallest values plus one remainder.

---

# Practice in the code editor

## Problem

You are given two positive integers n and k. Represent the number n as the sum of k positive integers of the same parity (all having the same remainder when divided by 2).

In other words, find a_1, a_2, ..., a_k such that all a_i > 0, n = a_1 + a_2 + ... + a_k, and either all a_i are even or all a_i are odd. If such a representation does not exist, report it.

Codeforces accepts any valid representation. This judge expects one fixed answer:
- first try even numbers: if n - 2(k - 1) is positive and even, print k - 1 twos followed by n - 2(k - 1);
- otherwise try odd numbers: if n - (k - 1) is positive and odd, print k - 1 ones followed by n - (k - 1);
- otherwise no representation exists.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each of the next t lines contains two integers n and k.

Output format: for each test case, print NO on one line if there is no representation. Otherwise print YES on one line and the k numbers a_1, ..., a_k on the next line, separated by spaces.

## Examples

**Example 1**

```
Input:  t = 8, (n, k) = [(10,3), (100,4), (8,7), (97,2), (8,8), (3,10), (5,3), (1000000000,9)]
Output: YES
2 2 6
YES
2 2 2 94
NO
NO
YES
1 1 1 1 1 1 1 1
NO
YES
1 1 3
YES
2 2 2 2 2 2 2 2 999999984
```

(10,3): 2 + 2 + 6 uses even numbers. (100,4): 2 + 2 + 2 + 94. (8,7): seven even numbers need at least 14, and 8 - 6 = 2 is even so odd parts fail too: NO. (97,2): odd n cannot be two even parts, and 96 is even so two odd parts fail: NO. (8,8): eight ones. (3,10): ten positive numbers need at least 10: NO. (5,3): 1 + 1 + 3. (1000000000,9): eight twos and 999999984.
**Example 2**

```
Input:  t = 1, (n, k) = [(1,100)]
Output: NO
```

One hundred positive integers sum to at least 100, which is more than 1, so the answer is NO.
**Example 3**

```
Input:  t = 1, (n, k) = [(100,1)]
Output: YES
100
```

With k = 1 the even check gives 100 itself, so the answer is the single number 100.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 10^9`
- `1 <= k <= 100`

## Hints

<details><summary>Hint 1</summary>

There are only two possible shapes for the answer: all even numbers, or all odd numbers.

</details>

<details><summary>Hint 2</summary>

The smallest possible sum using k positive even numbers is 2k. The smallest possible sum using k positive odd numbers is k.

</details>

<details><summary>Hint 3</summary>

Once a shape is known to be feasible, build the split using the smallest value for k minus 1 numbers, and put the remainder in the last number.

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
    // For each test case, check the all-even and all-odd feasibility conditions.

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
        // For each test case, check the all-even and all-odd feasibility conditions.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    t = int(data[0])

    # Write your solution here.
    # For each test case, check the all-even and all-odd feasibility conditions.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
const t = data[0];

// Write your solution here.
// For each test case, check the all-even and all-odd feasibility conditions.

```

## Sample test cases

**Test 1**

Input:

```
8
10 3
100 4
8 7
97 2
8 8
3 10
5 3
1000000000 9
```

Expected output:

```
YES
2 2 6
YES
2 2 2 94
NO
NO
YES
1 1 1 1 1 1 1 1
NO
YES
1 1 3
YES
2 2 2 2 2 2 2 2 999999984
```

