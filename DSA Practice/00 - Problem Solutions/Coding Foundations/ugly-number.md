# Ugly Number

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: math · Category: Coding Foundations

> Brute force to optimized: stripping out factors of 2, 3, and 5 one at a time, then exiting early once nothing is left to check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/ugly-number  
Code editor: https://algorithmxlr8.io/solve-dsa/ugly-number

## 1. Problem Statement

**Problem Summary:** Given a number, decide whether it is an ugly number, meaning its only prime factors are 2, 3, and 5.

![](../images/ugly-number/1784752433125-373933167.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, decide whether n is an ugly number, meaning its only prime factors are 2, 3, and 5. By convention, 1 counts as ugly. |
| Input | n, an integer. |
| Output | A boolean: true if n is ugly, false otherwise. |
| Constraints | -2^31 <= n <= 2^31 minus 1, the typical range for this problem. |
| Requirements | There is no array or list to mutate in place, n is a single integer. There is no sequence of outputs whose order needs to stay stable either, the answer is one boolean. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Systematically stripping out a restricted set of allowed prime factors, 2, 3, and 5, and checking what remains. |
| Difficulty | Beginner |
| Tags | Math |
| Interview Focus | Correctly using a while loop, not an if, to strip every copy of each factor, and recognizing the early-exit optimization once n reaches 1. |

---

## 3. Understand the Problem

Given a number **n**, decide whether it is an ugly number, meaning its only prime factors are **2, 3, and 5**. By convention, 1 counts as ugly, and any number that is 0 or negative does not.

> **Analogy: Sorting Groceries Into Only Three Baskets**
> 
> Picture unpacking a crate of items and sorting every item into one of exactly three baskets: a basket for pairs, a basket for triples, and a basket for groups of five. If every single item in the crate fits neatly into one of those three baskets with nothing left over, the crate is "ugly" in this problem's sense. If even one item does not belong in any of the three baskets, like a group of seven, the crate fails the sort.

![](../images/ugly-number/1784637569754-643542483.png)

*Strip out every factor of 2, 3, and 5, and see what is left*

---

## 4. Understand with Examples

### Example: n = 6

| n | Factor chain | Ugly? | Why |
|---|---|---|---|
| 6 | 6 divided by 2 is 3, then 3 divided by 3 is 1 | Yes | Every factor removed belongs to the allowed set of 2, 3, or 5, and nothing else is left over. |

### Example: n = 14

| n | Factor chain | Ugly? | Why |
|---|---|---|---|
| 14 | 14 divided by 2 is 7, and 7 is not divisible by 2, 3, or 5 | No, 7 is left over | A leftover factor outside the allowed set of 2, 3, and 5 disqualifies the number immediately. |

### Example: n = 1

1 is considered ugly by definition, with an empty factor chain, since it has no prime factors at all to check.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what "only built from 2, 3, and 5" really means.

> 💡 **How Should We Think?**
> 
> Observation 1: Every number can be broken down into its prime factors, and an ugly number is defined entirely by which primes are allowed to appear in that breakdown.  
>   
> Observation 2: If every copy of the factors 2, 3, and 5 is divided out completely, whatever number remains represents everything else the original number was built from.  
>   
> Observation 3: If that remainder is exactly 1, nothing outside the allowed set of 2, 3, and 5 was ever present, so the number is ugly. If it is anything else, some other prime factor exists.  
>   
> Observation 4: Since only three fixed factors ever need checking, and each division shrinks the number quickly, this check can stop early the moment the number reaches 1, since nothing left to check could change the answer at that point.

That reasoning alone already sketches the whole solution: strip the three allowed factors completely, and see if exactly 1 is left.

---

## 6. Brute Force Solution

The most direct approach is to strip every factor of 2, then every factor of 3, then every factor of 5 out of n, dividing each one out completely before moving to the next. Whatever remains at the end reveals whether n was ugly.

### Step by step algorithm

- If n is 0 or negative, return false immediately.
- While n is divisible by 2, divide it by 2.
- While n is divisible by 3, divide it by 3.
- While n is divisible by 5, divide it by 5.
- If n has been reduced all the way to 1, it is ugly, otherwise it is not.

![](../images/ugly-number/1784637572472-957399916.png)

*Brute force flow: strip out 2s, then 3s, then 5s, one factor family at a time*

**python**

```python
def is_ugly(n):
    if n <= 0:
        return False               # ugly numbers are always positive
    for factor in [2, 3, 5]:
        while n % factor == 0:
            n //= factor              # keep dividing out this factor as long as it divides evenly
    return n == 1                  # only 1s and the allowed factors should remain


if __name__ == "__main__":
    n = 6
    print(is_ugly(n))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isUgly(int n) {
        if (n <= 0) {
            return false;                  // ugly numbers are always positive
        }
        int[] factors = {2, 3, 5};
        for (int factor : factors) {
            while (n % factor == 0) {
                n /= factor;                  // keep dividing out this factor as long as it divides evenly
            }
        }
        return n == 1;                      // only 1s and the allowed factors should remain
    }

    public static void main(String[] args) {
        int n = 6;
        Main solution = new Main();
        System.out.println(solution.isUgly(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isUgly(int n) {
    if (n <= 0) {
        return false;                  // ugly numbers are always positive
    }
    vector<int> factors = {2, 3, 5};
    for (int factor : factors) {
        while (n % factor == 0) {
            n /= factor;                  // keep dividing out this factor as long as it divides evenly
        }
    }
    return n == 1;                      // only 1s and the allowed factors should remain
}

int main() {
    int n = 6;
    cout << boolalpha << isUgly(n) << endl;
    return 0;
}
```

### Why the code is written this way

- The n <= 0 check happens first, as a dedicated rejection, since the factor-stripping loop has no natural way to reject zero or negative numbers on its own.
- Each factor uses its own while loop, not a single if check, specifically because a number can contain the same prime factor multiple times, like 32 containing five copies of 2, and every copy needs to be removed.
- The three factors are checked in a fixed order, 2 then 3 then 5, though the order among these three specific factors does not actually affect correctness, only convention and readability.

---

## 7. Analyze the Brute Force

This works because dividing out every copy of 2, then every copy of 3, then every copy of 5, removes exactly the allowed prime factors. Whatever is left over must be built from some other prime, which immediately disqualifies n.

> **Time and Space Complexity**
> 
> **Time:** O(log n), since each division shrinks n, and there are at most log base 2, log base 3, and log base 5 of n divisions combined.  
> **Space:** O(1).

**Limitation:** this solution already reaches a very good complexity, since it is bounded purely by how many times n can be repeatedly divided. The remaining opportunity is mostly about writing it more cleanly, with an early exit once n reaches 1, rather than continuing to check factors that can no longer matter.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking all three factors in every case works but is not fully necessary: once n has already been reduced to 1, none of the remaining factor checks can possibly change the outcome.  
>   
> What the wasted checks cost: a small, bounded number of modulo operations against factors that no longer apply, not a change in complexity class, just avoidable work.  
>   
> Can the loop recognize when nothing more can change: yes, checking whether n equals 1 right after fully stripping out each factor tells us exactly that.  
>   
> What should happen the moment that is detected: stop checking the remaining factors immediately, there is nothing left they could possibly affect.  
>   
> The core idea: strip each factor completely, but break out of the loop early the instant n reaches 1.

Once n has been reduced to 1, none of the remaining factor checks can change the answer, so there is no reason to keep testing them. Looping over the three factors and breaking out early the moment n hits 1 avoids that small amount of wasted work.

This does not change the complexity class, since the loop was already efficient, but it does avoid unnecessary modulo checks on factors that no longer apply.

---

## 9. Optimized Solution

Loop through the factors 2, 3, and 5 in order. For each one, divide it out of n completely. As soon as n reaches 1, stop checking the remaining factors early.

### Dry run for n = 6

| Step | Factor | n before | n after | Why |
|---|---|---|---|---|
| 1 | 2 | 6 | 3 | Only one copy of 2 divides out evenly, leaving 3 behind. |
| 2 | 3 | 3 | 1 (loop exits early) | Dividing out the one copy of 3 brings n down to 1, so factor 5 never even needs to be checked. |

n reaches 1 after only two divisions, and the factor 5 never needs to be checked at all, confirming **6 is ugly**.

![](../images/ugly-number/1784637574734-497533701.png)

*Optimized flow: divide out each factor completely, exit as soon as n reaches 1*

**python**

```python
def is_ugly(n):
    if n <= 0:
        return False               # ugly numbers are always positive
    for factor in (2, 3, 5):
        while n % factor == 0:
            n //= factor              # strip every copy of this factor out in one pass per factor
        if n == 1:
            break                      # nothing left to check once we hit 1 early
    return n == 1


if __name__ == "__main__":
    n = 6
    print(is_ugly(n))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isUgly(int n) {
        if (n <= 0) {
            return false;                  // ugly numbers are always positive
        }
        for (int factor : new int[]{2, 3, 5}) {
            while (n % factor == 0) {
                n /= factor;                  // strip every copy of this factor out in one pass per factor
            }
            if (n == 1) {
                break;                          // nothing left to check once we hit 1 early
            }
        }
        return n == 1;
    }

    public static void main(String[] args) {
        int n = 6;
        Main solution = new Main();
        System.out.println(solution.isUgly(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isUgly(int n) {
    if (n <= 0) {
        return false;                  // ugly numbers are always positive
    }
    for (int factor : {2, 3, 5}) {
        while (n % factor == 0) {
            n /= factor;                  // strip every copy of this factor out in one pass per factor
        }
        if (n == 1) {
            break;                          // nothing left to check once we hit 1 early
        }
    }
    return n == 1;
}

int main() {
    int n = 6;
    cout << boolalpha << isUgly(n) << endl;
    return 0;
}
```

### Why This Works

This works because stripping out every copy of 2, then every copy of 3, then every copy of 5 is mathematically identical to the brute force version, the early exit only changes when the loop stops, never what it computes. Once n has been reduced to 1, no further division by 3 or 5 could ever change n away from 1, since dividing 1 by anything larger than 1 never divides evenly, so continuing to check those factors is guaranteed to be wasted work, not a source of a different answer.

| Case | What Happens | Result |
|---|---|---|
| n reaches 1 during factor stripping | The loop breaks immediately, skipping any remaining factors | True, ugly number |
| n never reaches 1 after all three factors are stripped | Some other prime factor remains in n, disqualifying it | False, not an ugly number |

### Code walkthrough

- The break statement sits immediately after the n == 1 check, right after each factor's own while loop finishes, so it only ever skips factors that have not been checked yet, never the one currently being processed.
- Checking n == 1 after each factor, not just once at the very end, is what allows the early exit to trigger as soon as possible, rather than always running through all three factors regardless of whether n has already reached 1.
- The final return n == 1 is unchanged from the brute force version, since the early exit only affects how quickly the loop gets there, not what condition determines the final answer.

> **Time and Space Complexity**
> 
> **Time:** O(log n), the same order as the brute force, but with fewer wasted checks once n reaches 1 early.  
> **Space:** O(1). Since only three fixed factors are ever checked and each division shrinks n exponentially fast, this is already effectively optimal, there is no further complexity class to reach.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (strip all three factors always) | O(log n) | O(1) | Not applicable, single boolean output | Correct and already efficient, a fine starting answer. |
| Optimized (strip factors, exit early at 1) | O(log n), fewer wasted checks in practice | O(1) | Not applicable, single boolean output | Slightly cleaner in practice, though the complexity class is unchanged; shows attention to avoiding pointless work. |

---

## 11. Key Takeaways

The core pattern here is **systematically stripping out allowed prime factors** and checking what remains. This same "divide out the allowed factors one at a time" idea reappears in other problems about numbers built from a restricted set of primes, like problems asking for the n-th ugly number.

### Common Mistakes

- Forgetting to reject n = 0 and negative numbers before running the factor stripping loop.
- Checking the factors with if instead of while, which only removes one copy of each factor instead of all of them.
- Assuming a number is ugly just because it is divisible by 2, 3, or 5 once, rather than checking that nothing else is left over.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | Ugly by definition, with no factors to remove at all. |
| n = 0 and negative n | Both immediately not ugly, rejected before any factor stripping runs. |
| A number built entirely from a single allowed factor, like 32 (all factors of 2) or 125 (all factors of 5) | Correctly identified as ugly, since the corresponding factor's while loop strips out every copy, leaving exactly 1. |

### Interview Tips

This problem is often a stepping stone toward harder "ugly number" variants, like generating the n-th ugly number in order. Being comfortable with the factor stripping idea here builds directly toward those follow up problems, worth mentioning if asked what comes next.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid unnecessary checks"**, think: break out of the factor loop the moment n reaches 1.  
> If the interviewer says **"what if a factor appears more than once"**, think: use a while loop per factor, not an if, to strip every copy.  
> If the interviewer says **"what comes next after this problem"**, think: generating the n-th ugly number in order, which builds directly on this same factor idea.

### Interview Follow-up Questions

- Why must each factor be stripped with a while loop instead of a single if check?
- Can you generate the n-th ugly number in increasing order, building on this same idea?
- How would the approach change if the allowed prime factors were a different, possibly larger, set of primes?
- Does the order in which the three factors, 2, 3, and 5, are checked affect correctness or only performance?
- What is the largest number of times any single factor could need to be divided out for a valid 32 bit integer input?

### Pattern Connections

- The n-th ugly number problem, which builds directly on this same factor-restriction idea using a min-heap or dynamic programming approach.
- Any "is this number built only from an allowed set of primes" problem, which reuses the exact same strip-each-factor-completely technique.
- Prime factorization problems in general, where systematically dividing out each candidate factor reveals a number's complete structure.
- Early-exit optimizations in loops more broadly, recognizing the exact moment remaining iterations cannot change the outcome, and stopping there.

> **Complexity Summary**
> 
> The straightforward factor stripping approach already runs in O(log n) time and O(1) space. Adding an early exit once n reaches 1 avoids some wasted checks in practice, but does not change the underlying complexity class, since the factor stripping itself was already the efficient approach from the start.

---

## 12. Final Summary

- **Pattern:** systematically stripping out a restricted set of allowed prime factors, 2, 3, and 5, and checking what remains.
- **Core Idea:** divide out every copy of each allowed factor completely; if exactly 1 remains, no other prime factor was ever present, so the number is ugly.
- **Time:** O(log n) for both versions shown here.
- **Space:** O(1) for both.
- **Most Important Observation:** this problem is already efficient in its most direct form, the only real refinement available is stopping early once nothing left could change the answer.
- **Interview Difficulty:** easy to solve correctly, but this problem is often a stepping stone toward harder ugly-number variants like generating the n-th ugly number.
- **One line memory trick:** strip out 2s, 3s, and 5s completely, if only 1 remains, it is ugly.

---

# Practice in the code editor

## Problem

An ugly number is a positive integer which does not have a prime factor other than 2, 3, and 5.

Given an integer n, return true if n is an ugly number.

By this definition 1 is an ugly number, because it has no prime factors at all. Zero and negative numbers are never ugly, because an ugly number must be positive. A number such as 14 = 2 x 7 is not ugly, because 7 is a prime factor other than 2, 3 and 5.

Input format: a single line containing the integer n.

Output format: print true if n is an ugly number, otherwise print false.

## Examples

**Example 1**

```
Input:  n = 6
Output: true
```

6 = 2 x 3, and both prime factors are allowed.
**Example 2**

```
Input:  n = 1
Output: true
```

1 has no prime factors, therefore all of its prime factors are limited to 2, 3, and 5.
**Example 3**

```
Input:  n = 14
Output: false
```

14 is not ugly since it includes the prime factor 7.

## Constraints

- `-2^31 <= n <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Any number less than or equal to 0 can never be ugly, since ugly numbers are defined as positive.

</details>

<details><summary>Hint 2</summary>

Repeatedly divide n by 2 for as long as it divides evenly, then repeat the same process for 3, then for 5.

</details>

<details><summary>Hint 3</summary>

After removing every factor of 2, 3, and 5 you can, the number is ugly exactly when you are left with 1 — anything else means a different prime factor was hiding in there.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Print "true" if n is an ugly number, otherwise print "false".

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

        // Write your solution here.
        // Print "true" if n is an ugly number, otherwise print "false".
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print "true" if n is an ugly number, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print "true" if n is an ugly number, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
6
```

Expected output:

```
true
```
**Test 2**

Input:

```
1
```

Expected output:

```
true
```
**Test 3**

Input:

```
14
```

Expected output:

```
false
```

