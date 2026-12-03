# Pow(x, n)

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: math, recursion · Category: Coding Foundations

> Brute force to optimized: multiplying one copy of x at a time versus exponentiation by squaring, then an iterative version with no recursion stack.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/powx-n  
Code editor: https://algorithmxlr8.io/solve-dsa/powx-n

## 1. Problem Statement

**Problem Summary:** Given a real number x and an integer n, compute x raised to the power n, without using a built-in power function.

![](../images/powx-n/1784753838273-325111388.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given x and n, compute x raised to the power n. A negative n means the reciprocal of x raised to the positive version of n. |
| Input | x, a floating point number; n, an integer that can be negative. |
| Output | A floating point number, x to the power n. |
| Constraints | -100.0 < x < 100.0, -2^31 <= n <= 2^31 minus 1, the typical range for this problem. |
| Requirements | There is no array or list to mutate in place, both inputs are single values. There is no sequence of outputs whose order needs to stay stable either, the answer is a single number. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Exponentiation by squaring, halving the exponent instead of shrinking it by one, expressible recursively or by walking the exponent's binary representation iteratively. |
| Difficulty | Intermediate |
| Tags | Math, Recursion |
| Interview Focus | Recognizing halving beats linear stepping for repeated multiplication, correctly handling negative exponents via reciprocal, and converting the recursive halving solution into an iterative bit-walking version to drop the recursion stack. |

---

## 3. Understand the Problem

Given a real number **x** and an integer **n**, compute x raised to the power n, without using a built-in power function. A negative n means the reciprocal of x raised to the positive version of n.

> **Analogy: Doubling Your Investment**
> 
> Picture reinvesting money by doubling it at every step. To reach a target that would normally take many single dollar additions, doubling gets there in far fewer steps: 1, 2, 4, 8, 16, and so on. Computing x to a large power works the same way, instead of multiplying by x one copy at a time, repeatedly **squaring** what you already have reaches the answer in far fewer multiplications.

![](../images/powx-n/1784639984971-6876329.png)

*Halve the exponent and square the result, instead of multiplying one copy at a time*

---

## 4. Understand with Examples

### Example: x = 2, n = 10

| x | n | Result | Why |
|---|---|---|---|
| 2 | 10 | 1024 | 2 raised to the 10th power, computed directly as the baseline example for the rest of this problem. |

### Example: x = 2, n = -2

| x | n | Result | Why |
|---|---|---|---|
| 2 | -2 | 0.25 | A negative exponent means take the reciprocal first: 1 divided by 2 squared, which is 0.25. |

A negative exponent means take the reciprocal: 2 to the power -2 is 1 divided by 2 squared, which is 0.25.

### Example: x = 2, n = 0

Any non-zero number raised to the power 0 is **1**, by definition.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what repeated multiplication is really building.

> 💡 **How Should We Think?**
> 
> Observation 1: Multiplying x by itself n times, one copy at a time, does exactly n units of work, no matter how those n copies are grouped together.  
>   
> Observation 2: x to the power n can also be written as (x to the power n divided by 2) squared, meaning the same final answer can be reached by solving a problem roughly half the size, then just one extra multiplication.  
>   
> Observation 3: Halving the problem at every step, instead of shrinking it by one, is what turns a linear amount of work into a logarithmic amount, the same idea used in binary search and fast exponentiation generally.  
>   
> Observation 4: This halving idea can be expressed either as recursion, solve the half, square it, or iteratively by walking through n's binary representation directly, squaring a running value and folding it in wherever a bit of n is set.

That reasoning alone already points past the linear loop, straight at halving the exponent instead of decrementing it.

---

## 6. Brute Force Solution

The most direct approach is to multiply x by itself, once for every unit of n, handling a negative exponent by first taking the reciprocal of x.

### Step by step algorithm

- If n is negative, replace x with 1 divided by x, and make n positive.
- Start a running result at 1.
- Multiply the result by x, n times in a row.
- Return the final result.

![](../images/powx-n/1784639987250-760334986.png)

*Brute force flow: multiply in one copy of x at a time, n times total*

**python**

```python
def my_pow(x, n):
    if n < 0:
        x = 1 / x                 # a negative exponent means take the reciprocal instead
        n = -n
    result = 1
    for _ in range(n):
        result *= x                 # multiply in one more copy of x, one at a time
    return result


if __name__ == "__main__":
    x, n = 2.0, 10
    print(my_pow(x, n))
```

**java**

```java
import java.util.*;

public class Main {
    double myPow(double x, int n) {
        long exponent = n;
        if (exponent < 0) {
            x = 1 / x;                    // a negative exponent means take the reciprocal instead
            exponent = -exponent;
        }
        double result = 1;
        for (long i = 0; i < exponent; i++) {
            result *= x;                    // multiply in one more copy of x, one at a time
        }
        return result;
    }

    public static void main(String[] args) {
        double x = 2.0;
        int n = 10;
        Main solution = new Main();
        System.out.println(solution.myPow(x, n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double myPow(double x, int n) {
    long long exponent = n;
    if (exponent < 0) {
        x = 1 / x;                    // a negative exponent means take the reciprocal instead
        exponent = -exponent;
    }
    double result = 1;
    for (long long i = 0; i < exponent; i++) {
        result *= x;                    // multiply in one more copy of x, one at a time
    }
    return result;
}

int main() {
    double x = 2.0;
    int n = 10;
    cout << myPow(x, n) << endl;
    return 0;
}
```

### Why the code is written this way

- The negative exponent case is handled first, converting x to its own reciprocal and n to its positive magnitude, specifically so the rest of the logic only ever needs to deal with a positive exponent.
- result starts at 1, not 0, since 1 is the correct answer for n = 0 and also the correct multiplicative identity to start accumulating from.
- The loop multiplies result by x exactly n times, in a fixed, unconditional pattern, which is precisely what makes this version take time proportional to n itself rather than to the number of bits in n.

---

## 7. Analyze the Brute Force

This works because repeated multiplication by x, exactly n times, is the direct definition of x raised to the power n.

> **Time and Space Complexity**
> 
> **Time:** O(n), one multiplication per unit of the exponent.  
> **Space:** O(1).

**Limitation:** for a very large exponent, like n close to 2 billion, looping that many times is far too slow. The key insight that unlocks a much faster approach is that x to the power n can be built from x to the power n divided by 2, squared, cutting the remaining work roughly in half at every step instead of by one.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why multiplying one copy at a time works but is slow: for a very large exponent, like n close to 2 billion, looping that many times is far too slow to ever finish in practice.  
>   
> What repeated multiplication is really building: the same final product, regardless of how the individual multiplications are grouped or ordered.  
>   
> Can the problem be split in half instead of reduced by one: yes, x to the power n equals x to the power n divided by 2, squared, with one extra multiplication tacked on if n is odd.  
>   
> What does that buy: solving a problem roughly half the size, then doing a constant amount of extra work, exactly the recurrence that produces logarithmic time.  
>   
> The core idea: recursively compute half the exponent's result, then square it, adjusting for an odd exponent.

Instead of multiplying by x one copy at a time, compute the result for half the exponent first, then square it. If the exponent is odd, multiply in one extra copy of x after squaring to account for the leftover.

This is **exponentiation by squaring**, a classic technique for computing large powers efficiently.

---

## 9. Optimized Solution

Recursively compute the result for half the exponent. If the exponent is even, square that half result directly. If it is odd, square the half result and multiply in one more copy of the base.

### Dry run for x = 2, n = 10

| Call | Exponent | Computation | Result | Why |
|---|---|---|---|---|
| fastPower(2, 0) | 0 | Base case | 1 | The recursion bottoms out here, anything to the power 0 is 1. |
| fastPower(2, 1) | 1 | 1 times 1 times 2 | 2 | Odd exponent: the half result (1) is squared, then one extra copy of the base is multiplied in. |
| fastPower(2, 2) | 2 | 2 times 2 | 4 | Even exponent: the half result (2) is simply squared. |
| fastPower(2, 5) | 5 | 4 times 4 times 2 | 32 | Odd exponent: the half result (4) is squared, then one extra copy of the base is multiplied in. |
| fastPower(2, 10) | 10 | 32 times 32 | 1024 | Even exponent: the half result (32) is simply squared, giving the final answer. |

![](../images/powx-n/1784639989073-366254761.png)

*Optimized flow: halve the exponent, square the result, recursively*

**python**

```python
def my_pow(x, n):
    if n < 0:
        x = 1 / x                 # a negative exponent means take the reciprocal instead
        n = -n

    def fast_power(base, exp):
        if exp == 0:
            return 1                # anything to the power 0 is 1
        half = fast_power(base, exp // 2)   # solve half the exponent, reuse it twice
        if exp % 2 == 0:
            return half * half        # even exponent: just square the half result
        else:
            return half * half * base  # odd exponent: square the half result, then multiply in one more base

    return fast_power(x, n)


if __name__ == "__main__":
    x, n = 2.0, 10
    print(my_pow(x, n))
```

**java**

```java
import java.util.*;

public class Main {
    double fastPower(double base, long exp) {
        if (exp == 0) {
            return 1;                        // anything to the power 0 is 1
        }
        double half = fastPower(base, exp / 2);  // solve half the exponent, reuse it twice
        if (exp % 2 == 0) {
            return half * half;                 // even exponent: just square the half result
        } else {
            return half * half * base;          // odd exponent: square the half result, then multiply in one more base
        }
    }

    double myPow(double x, int n) {
        long exponent = n;
        if (exponent < 0) {
            x = 1 / x;                        // a negative exponent means take the reciprocal instead
            exponent = -exponent;
        }
        return fastPower(x, exponent);
    }

    public static void main(String[] args) {
        double x = 2.0;
        int n = 10;
        Main solution = new Main();
        System.out.println(solution.myPow(x, n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double fastPower(double base, long long exp) {
    if (exp == 0) {
        return 1;                        // anything to the power 0 is 1
    }
    double half = fastPower(base, exp / 2);  // solve half the exponent, reuse it twice
    if (exp % 2 == 0) {
        return half * half;                 // even exponent: just square the half result
    } else {
        return half * half * base;          // odd exponent: square the half result, then multiply in one more base
    }
}

double myPow(double x, int n) {
    long long exponent = n;
    if (exponent < 0) {
        x = 1 / x;                        // a negative exponent means take the reciprocal instead
        exponent = -exponent;
    }
    return fastPower(x, exponent);
}

int main() {
    double x = 2.0;
    int n = 10;
    cout << myPow(x, n) << endl;
    return 0;
}
```

### Why This Works

This works because x to the power n and (x to the power n divided by 2) squared are mathematically identical whenever n is even, and squaring the half result while multiplying in one more copy of the base correctly accounts for the leftover factor whenever n is odd. Every recursive call halves the exponent, so the recursion reaches its base case, exponent 0, after only about log base 2 of n calls, rebuilding the full answer on the way back up through a constant number of multiplications per level.

| Case | What Happens | Result |
|---|---|---|
| Exponent is even | The half result is squared directly | x to the power n, exactly |
| Exponent is odd | The half result is squared, then one more copy of the base is multiplied in | x to the power n, exactly, accounting for the leftover factor of x |

### Code walkthrough

- fast_power is written as a separate nested helper specifically so the sign handling, taking the reciprocal for a negative n, only needs to happen once, outside the recursive halving logic, which only ever deals with a non-negative exponent.
- half is computed by a single recursive call and then reused twice, multiplied by itself, rather than making two separate recursive calls, which is exactly what keeps the number of recursive calls logarithmic instead of doubling at every level.
- The even and odd branches both square half first, differing only in whether one extra copy of base gets multiplied in afterward, since an odd exponent always has exactly one leftover factor after halving.

> **Time and Space Complexity**
> 
> **Time:** O(log n), a genuine complexity class improvement, since the exponent is halved at every recursive call.  
> **Space:** O(log n), for the recursive call stack, one frame per halving.

---

## 10. Further Optimization: Iterative, No Recursion Stack

The recursive version still uses O(log n) call stack space. The exact same halving idea can be done **iteratively** instead, walking through the binary representation of n directly: repeatedly square a running product, and fold it into the answer whenever the current bit of n is 1.

### Dry run for x = 2, n = 10 (binary 1010)

| Step | n before this step | Lowest bit | result after this step | current after squaring | Why |
|---|---|---|---|---|---|
| 1 | 10 | 0 | 1 | 4 | Bit is 0, nothing folds into result; current is squared in preparation for the next, smaller n. |
| 2 | 5 | 1 | 4 | 16 | Bit is 1, so result folds in the current running power, 1 times 4 equals 4; current is squared again. |
| 3 | 2 | 0 | 4 | 256 | Bit is 0 again, result stays unchanged; current keeps squaring. |
| 4 | 1 | 1 | 1024 | 65536 | Bit is 1, folding in the current power, 4 times 256 equals 1024, gives the final answer; the loop ends once n reaches 0 next. |

Once n reaches 0, result holds **1024**, matching the recursive version exactly.

![](../images/powx-n/1784639990791-55048891.png)

*Further optimization: walk the bits of n directly, squaring as you go, no recursion needed*

**python**

```python
def my_pow(x, n):
    if n < 0:
        x = 1 / x                 # a negative exponent means take the reciprocal instead
        n = -n
    result = 1
    current_product = x            # holds x, then x squared, then x to the 4th, doubling each round
    while n > 0:
        if n % 2 == 1:
            result *= current_product  # this bit of n is set, fold in the current power of x
        current_product *= current_product  # move to the next power of two
        n //= 2
    return result


if __name__ == "__main__":
    x, n = 2.0, 10
    print(my_pow(x, n))
```

**java**

```java
import java.util.*;

public class Main {
    double myPow(double x, int n) {
        long exponent = n;
        if (exponent < 0) {
            x = 1 / x;                          // a negative exponent means take the reciprocal instead
            exponent = -exponent;
        }
        double result = 1;
        double currentProduct = x;              // holds x, then x squared, then x to the 4th, doubling each round
        while (exponent > 0) {
            if (exponent % 2 == 1) {
                result *= currentProduct;          // this bit of n is set, fold in the current power of x
            }
            currentProduct *= currentProduct;      // move to the next power of two
            exponent /= 2;
        }
        return result;
    }

    public static void main(String[] args) {
        double x = 2.0;
        int n = 10;
        Main solution = new Main();
        System.out.println(solution.myPow(x, n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double myPow(double x, int n) {
    long long exponent = n;
    if (exponent < 0) {
        x = 1 / x;                          // a negative exponent means take the reciprocal instead
        exponent = -exponent;
    }
    double result = 1;
    double currentProduct = x;              // holds x, then x squared, then x to the 4th, doubling each round
    while (exponent > 0) {
        if (exponent % 2 == 1) {
            result *= currentProduct;          // this bit of n is set, fold in the current power of x
        }
        currentProduct *= currentProduct;      // move to the next power of two
        exponent /= 2;
    }
    return result;
}

int main() {
    double x = 2.0;
    int n = 10;
    cout << myPow(x, n) << endl;
    return 0;
}
```

### Code walkthrough

- current_product starts at x itself and is squared once per loop iteration, which is exactly what makes it hold x, then x squared, then x to the 4th, then x to the 8th, doubling its own exponent every single round.
- The check for whether n is odd tests exactly the bit of n currently being processed, folding current_product into result only when that bit is set, mirroring how binary numbers are built from powers of two.
- Dividing n by 2 each round, using integer division, is what advances to the next bit position, and the loop naturally ends once n reaches 0, having processed every bit of the original exponent.

> **Time and Space Complexity**
> 
> **Time:** O(log n), the same order as the recursive version.  
> **Space:** O(1), a genuine reduction from the O(log n) recursion stack, since the iterative version only tracks a few running values.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (multiply one copy at a time) | O(n) | O(1) | Not applicable, single numeric output | Correct, but far too slow for a large exponent; expect a follow up asking for a faster approach. |
| Optimized (recursive exponentiation by squaring) | O(log n) | O(log n), the recursion stack | Not applicable, single numeric output | Good default answer, the standard halving technique for fast exponentiation. |
| Further optimized (iterative bit walking) | O(log n) | O(1) | Not applicable, single numeric output | Strongest answer, same time as the recursive version with no recursion stack at all. |

---

## 12. Key Takeaways

The core pattern here is **halving the problem instead of shrinking it by one**, a technique that shows up constantly whenever repeated multiplication, repeated doubling, or divide and conquer structure is involved. Converting the recursive halving solution into an iterative one that walks the exponent's binary representation directly is a common follow up that removes the recursion stack entirely.

### Common Mistakes

- Forgetting to handle a negative exponent by taking the reciprocal of x before applying the halving logic.
- Off by one mistakes in the odd exponent case, forgetting the extra multiplication by the base.
- Not considering that n's most negative possible value cannot always be negated safely in a fixed width integer type, a wider type avoids this.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Always returns 1 regardless of x, the base case of the halving recursion and the natural starting value of the iterative result. |
| Negative n | Requires taking the reciprocal of x and negating n before applying the same halving process either way. |
| x = 0 with a positive n | Correctly returns 0, since multiplying any number of zeros together, however they are grouped, always gives 0. |

### Interview Tips

This is one of the most classic demonstrations of divide and conquer thinking applied to arithmetic. Moving from the naive O(n) loop, to the recursive O(log n) halving solution, to the iterative bit walking version, mirrors exactly the kind of layered optimization interviewers want to see walked through out loud.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid n multiplications"**, think: exponentiation by squaring, halve the exponent instead of subtracting one.  
> If the interviewer says **"can you avoid the recursion stack"**, think: walk the exponent's binary representation iteratively, squaring a running value and folding it in on set bits.  
> If the interviewer says **"what about a negative exponent"**, think: take the reciprocal of the base first, then apply the same halving logic to the positive exponent.

### Interview Follow-up Questions

- Why does halving the exponent produce logarithmic time instead of linear time?
- Can you convert the recursive halving solution into an iterative one without looking at the answer first?
- How would you handle an exponent so large it does not fit in a normal integer type?
- What changes if x itself is a matrix instead of a real number, computing a matrix power?
- Can you compute x to the power n modulo some other number m efficiently, without ever computing the full, possibly enormous, result?

### Pattern Connections

- Fast exponentiation in modular arithmetic, computing x to the power n modulo m, which reuses this exact same halving technique, just adding a modulo after each multiplication.
- Matrix exponentiation, which applies the identical halving idea to matrix multiplication instead of scalar multiplication, useful for computing large Fibonacci numbers or other linear recurrences quickly.
- Binary search and other halve-the-problem-instead-of-shrinking-it-by-one techniques, which share the same underlying logarithmic time reasoning.
- Bit manipulation problems that walk an exponent or index bit by bit, the same iterative pattern used in this problem's further optimized version.

> **Complexity Summary**
> 
> The brute force loop runs in O(n) time and O(1) space. Exponentiation by squaring brings time down to O(log n), a genuine complexity class improvement, first with O(log n) space for the recursive version, then down to O(1) space with the iterative bit walking version.

---

## 13. Final Summary

- **Pattern:** exponentiation by squaring, halving the exponent instead of shrinking it by one, expressible either recursively or iteratively.
- **Core Idea:** x to the power n equals (x to the power n divided by 2) squared, with one extra multiplication if n is odd, letting the exponent be halved at every step instead of decremented by one.
- **Time:** O(n) for the brute force, O(log n) for both the recursive and iterative optimized versions.
- **Space:** O(1) for the brute force, O(log n) for the recursive version's call stack, O(1) for the iterative version.
- **Most Important Observation:** halving a problem at every step instead of shrinking it by a fixed amount is what turns linear work into logarithmic work, a pattern far more general than just this one problem.
- **Interview Difficulty:** easy to write the naive loop; recognizing exponentiation by squaring, and then converting it to an iterative form, is what demonstrates real command of divide and conquer thinking.
- **One line memory trick:** square the half, and fold in one extra factor whenever the exponent is odd.

---

# Practice in the code editor

## Problem

Implement pow(x, n), which calculates x raised to the power n (i.e., x^n).

x is a real number and n is an integer that can be positive, zero or negative:
- If n > 0, x^n is x multiplied by itself n times.
- If n == 0, x^n is 1.
- If n  0, and the exact value of x^n always lies between -10^4 and 10^4.

Input format: a single line containing the real number x and the integer n, separated by a space.

Output format: print the value of x^n rounded to exactly 5 digits after the decimal point, for example 1024.00000 or 0.25000.

## Examples

**Example 1**

```
Input:  x = 2.00000, n = 10
Output: 1024.00000
```

2^10 = 2 multiplied by itself 10 times = 1024.
**Example 2**

```
Input:  x = 2.10000, n = 3
Output: 9.26100
```

2.1^3 = 2.1 * 2.1 * 2.1 = 4.41 * 2.1 = 9.261.
**Example 3**

```
Input:  x = 2.00000, n = -2
Output: 0.25000
```

2^-2 = 1 / 2^2 = 1/4 = 0.25.

## Constraints

- `-100.0 < x < 100.0`
- `-2^31 <= n <= 2^31 - 1`
- `n is an integer`
- `Either x is not zero or n > 0`
- `-10^4 <= x^n <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Multiplying x by itself n times works but is too slow when n is large; think about how repeated squaring can cut the number of multiplications roughly in half at each step.

</details>

<details><summary>Hint 2</summary>

If n is even, x^n equals (x^(n/2))^2. If n is odd, peel off one factor of x first, then use the even-power trick on what remains.

</details>

<details><summary>Hint 3</summary>

Handle a negative n by computing the positive-power result on 1/x instead, being careful about how you negate n.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    double x;
    long long n;
    cin >> x >> n;

    // Write your solution here.
    // Print x raised to the power n, formatted to exactly 5 decimal places.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        double x = sc.nextDouble();
        long n = sc.nextLong();

        // Write your solution here.
        // Print x raised to the power n, formatted to exactly 5 decimal places.
    }
}

```

**python**

```python
def main():
    x, n = input().split()
    x = float(x)
    n = int(n)

    # Write your solution here.
    # Print x raised to the power n, formatted to exactly 5 decimal places.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/);
const x = parseFloat(data[0]);
const n = parseInt(data[1]);

// Write your solution here.
// Print x raised to the power n, formatted to exactly 5 decimal places.

```

## Sample test cases

**Test 1**

Input:

```
2 10
```

Expected output:

```
1024.00000
```
**Test 2**

Input:

```
2.1 3
```

Expected output:

```
9.26100
```
**Test 3**

Input:

```
2 -2
```

Expected output:

```
0.25000
```

