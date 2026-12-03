# Beautiful Numbers

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: combinatorics, brute-force, math · Category: CF combinatorics

> Counting numbers built from two favorite digits whose digit sum is also built from those digits, using digit count based combinatorics.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-300c-beautiful-numbers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-300c-beautiful-numbers

## 1. Problem Statement

Vitaly has two favorite digits, a and b. A positive integer is called good if every digit in its decimal representation is either a or b. A good number is called excellent if the sum of its digits is itself a good number. Given a, b, and a length n, we need to count how many excellent numbers of exactly length n exist, printed modulo one billion and seven.

![An excellent number is made only of digits a and b, and its digit sum is also made only of digits a and b.](../images/cf-300c-beautiful-numbers/1786228788021-76338377.png)

*An excellent number is made only of digits a and b, and its digit sum is also made only of digits a and b.*

| Field | Detail |
|---|---|
| Problem Summary | Count length n numbers made only of digits a and b, whose digit sum is also made only of digits a and b. |
| Input | Three integers a, b, and n. |
| Output | The count of excellent numbers of length n, modulo one billion and seven. |
| Constraints | a and b are between 1 and 9 with a strictly less than b, and n is up to one million. |
| Requirements | A number's length is its digit count without any leading zeros, and since a and b are never zero, this is never an issue here. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Combinatorial counting by digit composition. |
| Difficulty | Intermediate |
| Tags | Combinatorics, Brute Force, Math |
| Interview Focus | Recognizing that a good number's digit sum depends only on how many of each digit it uses, not on their specific arrangement, collapsing an exponential search into a linear one. |

---

## 3. Understand the Problem

A good number of length n is entirely described by how many of its digits are a, since the rest are automatically b. If k digits are a and n minus k digits are b, the digit sum is always exactly k times a plus n minus k times b, no matter which specific positions the a digits occupy. This means we do not need to consider actual arrangements at all when checking whether the digit sum is itself good, we only need to check, for every possible count k from 0 to n, whether the resulting digit sum is good. If it is, every arrangement using that same count k is excellent, and there are exactly n choose k such arrangements.

> **A Simple Way to Picture This**
> 
> Picture filling n boxes with either a red digit a or a blue digit b, in any pattern you like. The total digit sum only cares about how many boxes ended up red versus blue, not the actual pattern. So for every possible split between red and blue boxes, check just once whether that split's total sum is itself good, and if so, count every single pattern sharing that same split as excellent.

---

## 4. Understand with Examples

### Example: a = 1, b = 3, n = 3

Trying every possible count of digit 1, from 0 to 3, gives digit sums of 9, 7, 5, and 3 respectively. Only the sum 3, coming from using digit 1 zero times and digit 3 three times, is itself made only of the digits 1 and 3. There is exactly 1 way to arrange 0 ones and 3 threes, giving the expected answer of 1.

![Only the arrangement with zero 1s and three 3s produces a digit sum that is itself good, giving a single excellent number.](../images/cf-300c-beautiful-numbers/1786228796522-402379715.png)

*Only the arrangement with zero 1s and three 3s produces a digit sum that is itself good, giving a single excellent number.*

### Example: a = 2, b = 3, n = 10

Trying every possible count of digit 2, the digit sums range from 30 down to 20. Checking each one, only the sums 23 and 22 turn out to be good, made only of the digits 2 and 3. These correspond to using digit 2 exactly 7 times, or exactly 8 times, giving 10 choose 7, which is 120, plus 10 choose 8, which is 45, for a total of 165, matching the expected output.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A good number of length n is fully determined, for digit sum purposes, by how many of its digits are a, since the digit sum formula only depends on this count.  
>   
> Observation 2: This means we only need to check n plus 1 possible counts, from 0 to n, rather than every one of the exponentially many possible arrangements.  
>   
> Observation 3: For each count, computing the digit sum directly and checking whether it is itself good is a fast, simple test.  
>   
> Observation 4: Whenever a count passes this test, every arrangement sharing that count is excellent, and the number of such arrangements is a direct combination count.

![Since digit sum only depends on the count of each digit, checking every possible count replaces checking every possible arrangement.](../images/cf-300c-beautiful-numbers/1786228808311-370734655.png)

*Since digit sum only depends on the count of each digit, checking every possible count replaces checking every possible arrangement.*

This means the whole problem reduces to a single loop over possible counts, combined with a combination formula.

---

## 6. Brute Force Solution

A much slower way to think about this is to generate every possible arrangement of digits a and b of length n directly, and check whether each one's digit sum is itself good.

### Step by step algorithm

- Generate every possible sequence of length n using only digits a and b.
- Compute the digit sum of each generated sequence.
- Check whether this digit sum, written out in decimal, is itself made only of digits a and b.
- Count every sequence that passes this check.

![Generating every possible arrangement directly grows exponentially and is far too slow for large n.](../images/cf-300c-beautiful-numbers/1786228821762-283442787.png)

*Generating every possible arrangement directly grows exponentially and is far too slow for large n.*

**python**

```python
MOD = 10**9 + 7


def is_good(x, a, b):
    allowed = {str(a), str(b)}
    return all(c in allowed for c in str(x))


def solve_small(a, b, n):
    from itertools import product
    count = 0
    for digits in product([a, b], repeat=n):
        digit_sum = sum(digits)
        if is_good(digit_sum, a, b):
            count += 1
    return count % MOD


def main():
    a, b, n = map(int, input().split())
    print(solve_small(a, b, n))


if __name__ == "__main__":
    main()
```

**java**

```java
// Generating every arrangement of a's and b's directly is only shown
// conceptually here, since it does not scale to n up to one million.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every possible arrangement of
        // digits a and b of length n, and check whether the digit sum
        // is itself good. See the optimized solution for the actual
        // working approach.
    }
}
```

**cpp**

```cpp
// Generating every arrangement of a's and b's directly is only shown
// conceptually here, since it does not scale to n up to one million.
int main() {
    // A real brute force would try every possible arrangement of
    // digits a and b of length n, and check whether the digit sum
    // is itself good. See the optimized solution for the actual
    // working approach.
    return 0;
}
```

### Why the code is written this way

- Generating every arrangement directly matches the problem's definition exactly, making correctness easy to verify on tiny inputs.
- The number of arrangements doubles with every additional digit, making this approach infeasible almost immediately as n grows.
- This cannot handle n anywhere close to one million, since the number of arrangements would be astronomically large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely examines every possible arrangement and checks the digit sum condition directly.

> **Time and Space Complexity**
> 
> Time: O(2 to the power n times n), since every arrangement requires summing and checking its digits.  
> Space: O(n), for storing each candidate arrangement.

With n up to one million, this exponential approach is completely impractical, since the number of arrangements vastly exceeds any feasible computation.

---

## 8. Optimize the Solution

Instead of generating arrangements, we realize that the digit sum only depends on how many digits are a, so we check every possible count from 0 to n directly, and use a combination formula to count every arrangement sharing a count that passes the check.

- Precompute factorials and their modular inverses up to n, to allow fast combination lookups.
- For every possible count k of digit a from 0 to n, compute the resulting digit sum directly using the formula k times a plus n minus k times b.
- Check whether this digit sum is itself good, meaning every digit of it is a or b.
- If it is, add the combination count of choosing k positions out of n for digit a to the running total.

---

## 9. Optimized Solution

### Dry run for a = 1, b = 3, n = 3

Trying k equal to 0, 1, 2, and 3 gives digit sums of 9, 7, 5, and 3. Checking each, only 3 is made purely of the digits 1 and 3. The combination count for k equal to 3 out of 3 is exactly 1, giving a final total of 1, matching the expected output.

### Why This Works

Since the digit sum of a good number depends only on how many of each digit it contains, not their specific positions, checking every possible count once, instead of every possible arrangement, still covers every case correctly. Adding the combination count for every count that passes the check correctly tallies every excellent number, since arrangements sharing the same count always produce the same digit sum and therefore the same pass or fail result.

![Checking each possible digit count once, and adding its combination count when the resulting sum is good, replaces checking every arrangement individually.](../images/cf-300c-beautiful-numbers/1786228837345-712091142.png)

*Checking each possible digit count once, and adding its combination count when the resulting sum is good, replaces checking every arrangement individually.*

### Code walkthrough

**python**

```python
MOD = 10**9 + 7


def is_good(x, a, b):
    allowed = {str(a), str(b)}
    return all(c in allowed for c in str(x))


def main():
    a, b, n = map(int, input().split())

    # precompute factorials and inverse factorials for combinations
    fact = [1] * (n + 1)
    for i in range(1, n + 1):
        fact[i] = fact[i - 1] * i % MOD
    inv_fact = [1] * (n + 1)
    inv_fact[n] = pow(fact[n], MOD - 2, MOD)
    for i in range(n, 0, -1):
        inv_fact[i - 1] = inv_fact[i] * i % MOD

    def comb(n_, k_):
        return fact[n_] * inv_fact[k_] % MOD * inv_fact[n_ - k_] % MOD

    total = 0
    for k in range(n + 1):  # k copies of digit a, n - k copies of digit b
        digit_sum = k * a + (n - k) * b
        if is_good(digit_sum, a, b):
            total = (total + comb(n, k)) % MOD

    print(total)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static final long MOD = 1_000_000_007L;

    static boolean isGood(long x, int a, int b) {
        String s = Long.toString(x);
        char ca = Character.forDigit(a, 10);
        char cb = Character.forDigit(b, 10);
        for (char c : s.toCharArray()) {
            if (c != ca && c != cb) return false;
        }
        return true;
    }

    static long power(long base, long exp, long mod) {
        long result = 1;
        base %= mod;
        while (exp > 0) {
            if ((exp & 1) == 1) result = result * base % mod;
            base = base * base % mod;
            exp >>= 1;
        }
        return result;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int a = sc.nextInt();
        int b = sc.nextInt();
        int n = sc.nextInt();

        long[] fact = new long[n + 1];
        fact[0] = 1;
        for (int i = 1; i <= n; i++) fact[i] = fact[i - 1] * i % MOD;
        long[] invFact = new long[n + 1];
        invFact[n] = power(fact[n], MOD - 2, MOD);
        for (int i = n; i >= 1; i--) invFact[i - 1] = invFact[i] * i % MOD;

        long total = 0;
        for (int k = 0; k <= n; k++) {
            long digitSum = (long) k * a + (long) (n - k) * b;
            if (isGood(digitSum, a, b)) {
                long comb = fact[n] * invFact[k] % MOD * invFact[n - k] % MOD;
                total = (total + comb) % MOD;
            }
        }

        System.out.println(total);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 1000000007LL;

long long power(long long base, long long exp, long long mod) {
    long long result = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}

bool isGood(long long x, int a, int b) {
    string s = to_string(x);
    char ca = '0' + a, cb = '0' + b;
    for (char c : s) {
        if (c != ca && c != cb) return false;
    }
    return true;
}

int main() {
    int a, b, n;
    cin >> a >> b >> n;

    vector<long long> fact(n + 1), invFact(n + 1);
    fact[0] = 1;
    for (int i = 1; i <= n; i++) fact[i] = fact[i - 1] * i % MOD;
    invFact[n] = power(fact[n], MOD - 2, MOD);
    for (int i = n; i >= 1; i--) invFact[i - 1] = invFact[i] * i % MOD;

    long long total = 0;
    for (int k = 0; k <= n; k++) {
        long long digitSum = (long long)k * a + (long long)(n - k) * b;
        if (isGood(digitSum, a, b)) {
            long long comb = fact[n] * invFact[k] % MOD * invFact[n - k] % MOD;
            total = (total + comb) % MOD;
        }
    }

    cout << total << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already reduces the problem to a single loop over n plus 1 possible counts, with a constant time combination lookup and digit sum check at each step, which is already close to the minimum work needed, since every possible count must be considered at least once. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every possible split between digit a and digit b must be checked at least once to determine whether it produces a good digit sum, and the optimized method already achieves this with a single linear pass after a one time factorial precomputation.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (generate every arrangement) | O(2 to the power n times n) | O(n) | Completely infeasible for n up to one million. |
| Optimized (count based checking with combinations) | O(n) | O(n) | The expected answer, checking each possible digit count once using precomputed combinations. |

---

## 12. Key Takeaways

The core idea is recognizing that a digit sum depends only on how many of each digit are used, not their arrangement, which collapses an exponential search over arrangements into a linear search over counts.

### Common Mistakes

- Trying to generate or reason about actual digit arrangements instead of realizing only the count of each digit matters for the digit sum check.
- Forgetting to precompute factorials and modular inverses efficiently, instead recomputing combinations from scratch for every count, which would be too slow for large n.
- Checking whether the digit sum equals a or b directly instead of checking whether every one of its own digits is a or b.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | Only two possible numbers exist, the single digit a or the single digit b, and each is checked directly against its own digit sum, which is itself. |
| No count k produces a good digit sum | The answer is 0, since no arrangement of length n can ever be excellent. |
| Every count k produces a good digit sum | The answer becomes the sum of every combination count from k equals 0 to n, which is 2 to the power n. |
| a and b close together, like 1 and 2 | The digit sums span a narrow range, making it easy to check each one directly. |

### Interview Tips

This problem rewards recognizing that a digit sum's dependence only on digit counts, not positions, is the key simplification that makes an otherwise exponential problem linear. Explaining this insight clearly before mentioning combinations shows a solid grasp of the underlying structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid generating every arrangement, think about what information actually determines the digit sum, and whether the specific arrangement matters at all.  
> If they say why do you need modular inverses here, think about how large n can get, and why computing combinations directly without them would be far too slow.  
> If they say what if there were three favorite digits instead of two, think about how the counting would need to track two independent counts instead of just one.

### Interview Follow up Questions

- How would the solution change if there were three favorite digits instead of just two?
- How would you count numbers whose digit sum needs to be good after applying the check recursively, more than once?
- Can you adapt this approach to count numbers within a length range instead of an exact fixed length?

### Pattern Connections

- Any problem where an aggregate property, like a digit sum, depends only on counts of categories, not their specific arrangement, collapsing a combinatorial search.
- Combination counting problems in general, where precomputed factorials and modular inverses enable fast repeated combination lookups.
- Digit based counting problems, where checking a small number of representative cases replaces enumerating every possible digit sequence.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time after a one time factorial precomputation, using O(n) space to store the factorial tables.

---

## 13. Final Summary

- Pattern: combinatorial counting by digit composition.
- Core Idea: a good number's digit sum depends only on how many of each digit it uses, so checking every possible count, instead of every arrangement, is enough.
- Time: O(n) for the optimized method. O(2 to the power n times n) for the brute force method.
- Space: O(n) for both methods.
- Most Important Observation: arrangements sharing the same digit count always produce the same digit sum, letting one check stand in for every arrangement with that count.
- Interview Difficulty: intermediate, a clean example of collapsing an exponential search using a counting based insight.
- One line memory trick: only the split count matters, check each split's sum, add its combination count if good.

---

# Practice in the code editor

## Problem

Vitaly has two favourite digits a and b. He calls a positive integer good if its decimal representation contains only the digits a and b. He calls a good number excellent if the sum of its digits is also a good number.

For example, if the favourite digits are 1 and 3, then 12 is not good while 13 and 311 are good. The number 111 is excellent because its digit sum 3 is good, while 11 is not excellent because its digit sum 2 is not good.

Vitaly wants to know how many excellent numbers have length exactly n. The length of a number is the number of digits in its decimal representation without leading zeroes. Since a >= 1, every string of n digits taken from {a, b} is a valid n digit number.

The answer can be very large, so print it modulo 1000000007 (10^9 + 7).

Hint: if a number uses digit a exactly i times and digit b exactly n - i times, its digit sum is a * i + b * (n - i), and there are C(n, i) such numbers. So the answer is the sum of C(n, i) over all i from 0 to n for which that digit sum is good.

Input format: a single line with three integers a, b and n.

Output format: print one integer, the number of excellent numbers of length exactly n, modulo 1000000007.

## Examples

**Example 1**

```
Input:  a = 1, b = 3, n = 3
Output: 1
```

The possible digit sums of a 3 digit number made of 1s and 3s are 3, 5, 7 and 9. Only 3 is good (it uses only the digit 3), and the only number with digit sum 3 is 111. So the answer is 1.
**Example 2**

```
Input:  a = 2, b = 3, n = 10
Output: 165
```

If the digit 2 is used i times, the digit sum is 2i + 3(10 - i) = 30 - i, which ranges from 20 to 30. Only 22 (i = 8) and 23 (i = 7) are made of the digits 2 and 3. So the answer is C(10, 8) + C(10, 7) = 45 + 120 = 165.

## Constraints

- `1 <= a < b <= 9`
- `1 <= n <= 10^6`

## Hints

<details><summary>Hint 1</summary>

A good number of length n is fully described by how many of its digits are a (the rest are b).

</details>

<details><summary>Hint 2</summary>

The digit sum for a count k of digit a is k*a + (n-k)*b, independent of arrangement.

</details>

<details><summary>Hint 3</summary>

For each k from 0 to n, check if this sum is itself good, and if so add C(n,k) to the answer (precompute factorials and modular inverses).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int a, b, n;
    cin >> a >> b >> n;

    // Write your solution here.
    // For each k in 0..n, check if k*a + (n-k)*b is good, add C(n,k) mod 1000000007 if so.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int a = sc.nextInt();
        int b = sc.nextInt();
        int n = sc.nextInt();

        // Write your solution here.
        // For each k in 0..n, check if k*a + (n-k)*b is good, add C(n,k) mod 1000000007 if so.
    }
}

```

**python**

```python
def main():
    a, b, n = map(int, input().split())

    # Write your solution here.
    # For each k in 0..n, check if k*a + (n-k)*b is good, add C(n,k) mod 1000000007 if so.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [a, b, n] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.
// For each k in 0..n, check if k*a + (n-k)*b is good, add C(n,k) mod 1000000007 if so.

```

## Sample test cases

**Test 1**

Input:

```
1 3 3
```

Expected output:

```
1
```
**Test 2**

Input:

```
2 3 10
```

Expected output:

```
165
```

