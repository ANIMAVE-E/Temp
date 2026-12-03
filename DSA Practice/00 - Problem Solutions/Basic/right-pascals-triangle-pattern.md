# Right Pascal’s Triangle Pattern

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: pattern-printing, math, dynamic-programming · Category: Basic

> Brute force to optimized: recomputing factorials from scratch versus a multiplicative row recurrence, then a further correctness-focused addition-only recurrence with no division at all.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/right-pascals-triangle-pattern  
Code editor: https://algorithmxlr8.io/solve-dsa/right-pascals-triangle-pattern

## Right Pascal's Triangle Pattern

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, print the first n rows of Pascal's Triangle, left aligned, where row i, counting from 0, contains i plus 1 numbers, the binomial coefficients i choose 0, i choose 1, and so on up to i choose i.

![](../images/right-pascals-triangle-pattern/1784793414291-322854507.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n, print the first n rows of Pascal's Triangle, row i containing i plus 1 binomial coefficients, left aligned and space separated. |
| Input | n, a non-negative integer. |
| Output | Printed text: n rows, row i (starting from 0) containing i plus 1 numbers; nothing when n is 0. |
| Constraints | 0 <= n <= 30, small enough that even the values themselves stay within ordinary integer range. |
| Requirements | This is an output-only problem, there is no input array to mutate. Rows must appear top to bottom, and row i must contain exactly the i plus 1 correct binomial coefficients, this ordering and set of values is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A math and counting pattern, building Pascal's Triangle through a recurrence between neighboring values instead of recomputing each binomial coefficient from its raw factorial definition. |
| Difficulty | Intermediate |
| Tags | Pattern Printing, Math, Dynamic Programming |
| Interview Focus | Recognizing both the multiplicative recurrence within a row and the standard additive recurrence between rows, and knowing exactly why the multiplicative version must multiply before it divides. |

---

## 3. Understand the Problem

Given a positive integer **n**, print the first n rows of Pascal's Triangle, left aligned, where row i, counting from 0, contains i plus 1 numbers, the binomial coefficients i choose 0, i choose 1, and so on up to i choose i.

> **Analogy: Counting Paths on a Grid**
> 
> Picture standing at the top of a triangular grid of pegs, like the ones in a bean machine, where a ball dropped at the top can bounce left or right at every peg it hits. The number written at any position is simply how many different paths a ball could take to land exactly there, and every row can be found by adding together the two numbers directly above it.

![](../images/right-pascals-triangle-pattern/1784647464029-598915353.png)

*Row i holds i plus 1 binomial coefficients, growing by one entry per row*

---

## 4. Understand with Examples

### Example: n = 5

| Row | Output | Why |
|---|---|---|
| Row 0 | 1 | 0 choose 0 is always 1, the single entry that starts every triangle. |
| Row 1 | 1 1 | 1 choose 0 and 1 choose 1 are both boundary values, always 1. |
| Row 2 | 1 2 1 | The middle value, 2, is 1 plus 1, the two entries directly above it in row 1. |
| Row 3 | 1 3 3 1 | Each interior value is the sum of the two entries above it: 3 is 1 plus 2, and the second 3 is 2 plus 1. |
| Row 4 | 1 4 6 4 1 | Continuing the same rule: 4 is 1 plus 3, 6 is 3 plus 3, and 4 is 3 plus 1, mirrored back down. |

### Example: n = 1

| Row | Output |
|---|---|
| Row 0 | 1 |

### Edge case: n = 0

No rows at all, so nothing is printed.

---

## 5. How Should We Think?

This problem sits in the pattern printing section of the sheet because it prints a triangular shape, but it is worth noticing upfront that its actual difficulty is entirely numeric, not geometric.

> 💡 **How Should We Think?**
> 
> Observation 1: Unlike the star and gap shapes solved elsewhere in this division, this triangle's real challenge is computing correct binomial coefficients, not building visual gaps and stars, so the geometric row-classification techniques used so far do not directly apply here.  
>   
> Observation 2: The raw mathematical definition, i choose j equals i factorial over j factorial times i minus j factorial, recomputes i factorial completely from scratch for every single entry in row i, even though it never changes across that entire row.  
>   
> Observation 3: Testing a small example, row i equal to 4, shows each entry can instead be derived directly from the entry just before it in the same row, using one multiplication and one division, no factorial needed at all.  
>   
> Observation 4: An entirely different, and even simpler, relationship also exists between rows rather than within one, every interior entry is exactly the sum of the two entries directly above it, the same additive rule already used for pascals-triangle in the Coding Foundations category.

This is one of the rare problems in this division where the optimization story is a numeric recurrence rather than a gap-and-star construction, closer in spirit to the earlier Coding Foundations problems than to the geometric shapes solved elsewhere in Basic.

---

## 6. Brute Force Solution

For every entry in every row, compute the binomial coefficient directly from its factorial definition, i choose j equals i factorial divided by j factorial times i minus j factorial, recomputing every factorial completely from scratch each time.

### Step by step algorithm

- Loop over each row i from 0 to n minus 1.
- For every column j from 0 to i, compute i factorial, j factorial, and i minus j factorial, each from scratch.
- Divide to get the binomial coefficient for that position.
- Print all i plus 1 values for the row, separated by spaces.

![](../images/right-pascals-triangle-pattern/1784647466610-591366584.png)

*Brute force flow: recompute the binomial coefficient from factorials for every single entry*

**python**

```python
def factorial(x):
    result = 1
    for k in range(2, x + 1):
        result *= k                              # recomputed from scratch on every single call
    return result

def right_pascals_triangle(n):
    for i in range(n):                          # row i has i + 1 entries
        row = []
        for j in range(i + 1):
            value = factorial(i) // (factorial(j) * factorial(i - j))  # the binomial coefficient formula
            row.append(str(value))
        print(" ".join(row))                      # left aligned, space separated


if __name__ == "__main__":
    right_pascals_triangle(5)
```

**java**

```java
import java.util.*;

public class Main {
    long factorial(int x) {
        long result = 1;
        for (int k = 2; k <= x; k++) {
            result *= k;                                // recomputed from scratch on every single call
        }
        return result;
    }

    void rightPascalsTriangle(int n) {
        for (int i = 0; i < n; i++) {                  // row i has i + 1 entries
            StringBuilder row = new StringBuilder();
            for (int j = 0; j <= i; j++) {
                long value = factorial(i) / (factorial(j) * factorial(i - j));  // the binomial coefficient formula
                if (j > 0) {
                    row.append(" ");
                }
                row.append(value);
            }
            System.out.println(row);                     // left aligned, space separated
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.rightPascalsTriangle(5);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long factorial(int x) {
    long long result = 1;
    for (int k = 2; k <= x; k++) {
        result *= k;                                 // recomputed from scratch on every single call
    }
    return result;
}

void rightPascalsTriangle(int n) {
    for (int i = 0; i < n; i++) {                  // row i has i + 1 entries
        string row;
        for (int j = 0; j <= i; j++) {
            long long value = factorial(i) / (factorial(j) * factorial(i - j));  // the binomial coefficient formula
            if (j > 0) {
                row += " ";
            }
            row += to_string(value);
        }
        cout << row << "\n";                        // left aligned, space separated
    }
}

int main() {
    rightPascalsTriangle(5);
    return 0;
}
```

### Why the code is written this way

- factorial(x) is a standalone helper that recomputes its result completely from scratch on every single call, with no memory of any factorial computed for a previous entry.
- The binomial coefficient formula is applied literally, calling factorial three separate times for every single entry, even though i factorial is identical for every j within the same row.
- Values are collected into a list and joined once per row, so the row level formatting is already efficient, it is only the per entry mathematics that is not.

---

## 7. Analyze the Brute Force

### Dry run for row i = 3

| Entry | Factorial computation | Value |
|---|---|---|
| 3 choose 0 | 3! / (0! times 3!) | 1 |
| 3 choose 1 | 3! / (1! times 2!) | 3 |
| 3 choose 2 | 3! / (2! times 1!) | 3 |
| 3 choose 3 | 3! / (3! times 0!) | 1 |

Every entry is correct, since each one is computed directly from the mathematical definition of a binomial coefficient.

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), computing a fresh factorial from scratch, itself an O(n) computation, for every one of the roughly n squared entries across all rows.  
> **Space:** O(1) extra space beyond the row currently being printed.

**Limitation:** almost all of that factorial work is repeated needlessly, i factorial is recomputed for every single entry in row i, even though it never changes across that row. Each entry in a row can instead be derived directly from the entry right before it, without recomputing any factorial at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why recomputing every factorial works but is wasteful: i factorial is calculated fresh for every one of the i plus 1 entries in row i, even though it is the exact same value each time.  
>   
> What is the actual relationship between neighboring entries: i choose j equals i choose j minus 1, multiplied by i minus j plus 1, then divided by j, a single multiply and divide step instead of three fresh factorials.  
>   
> Why must the multiplication happen before the division: the intermediate value is only guaranteed to be a whole number after the multiplication, dividing first, or using floating point, risks truncating a value that has not been multiplied back up yet.  
>   
> Can this per entry recurrence be applied across an entire row: yes, starting each row at 1 and repeatedly applying this one step builds the whole row without ever computing a single factorial.  
>   
> The core idea: derive each entry directly from the one before it in the same row, using one multiplication and one division, instead of three independent factorial computations.

Within a row, each binomial coefficient can be obtained from the previous one using a simple multiplicative relationship, i choose j equals i choose j minus 1, multiplied by i minus j plus 1, then divided by j. Starting each row at 1 and applying this step repeatedly avoids computing a single factorial.

---

## 9. Optimized Solution

### Dry run for row i = 4

| Step | Computation | Value | Why |
|---|---|---|---|
| j = 0 | starting value | 1 | Every row begins at i choose 0, which is always 1 by definition. |
| j = 1 | 1 times 4, divided by 1 | 4 | Applying the recurrence once moves from i choose 0 to i choose 1. |
| j = 2 | 4 times 3, divided by 2 | 6 | The multiplier decreases and the divisor increases by 1 with each step. |
| j = 3 | 6 times 2, divided by 3 | 4 | Continuing the same recurrence, mirroring the row back down. |
| j = 4 | 4 times 1, divided by 4 | 1 | The final entry, i choose i, always returns to 1. |

![](../images/right-pascals-triangle-pattern/1784647468667-146936675.png)

*Optimized flow: derive each value from the previous one in the same row, no factorials*

**python**

```python
def right_pascals_triangle(n):
    for i in range(n):                          # row i has i + 1 entries
        row = [1]
        value = 1
        for j in range(1, i + 1):
            value = value * (i - j + 1) // j        # multiply first, divide second, stays an exact integer
            row.append(value)
        print(" ".join(map(str, row)))              # left aligned, space separated


if __name__ == "__main__":
    right_pascals_triangle(5)
```

**java**

```java
import java.util.*;

public class Main {
    void rightPascalsTriangle(int n) {
        for (int i = 0; i < n; i++) {                  // row i has i + 1 entries
            long value = 1;
            StringBuilder row = new StringBuilder("1");
            for (int j = 1; j <= i; j++) {
                value = value * (i - j + 1) / j;          // multiply first, divide second, stays an exact integer
                row.append(" ").append(value);
            }
            System.out.println(row);                     // left aligned, space separated
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.rightPascalsTriangle(5);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void rightPascalsTriangle(int n) {
    for (int i = 0; i < n; i++) {                  // row i has i + 1 entries
        long long value = 1;
        string row = "1";
        for (int j = 1; j <= i; j++) {
            value = value * (i - j + 1) / j;           // multiply first, divide second, stays an exact integer
            row += " " + to_string(value);
        }
        cout << row << "\n";                        // left aligned, space separated
    }
}

int main() {
    rightPascalsTriangle(5);
    return 0;
}
```

### Why This Works

This works because of a known identity: multiplying the previous coefficient, i choose j minus 1, by i minus j plus 1 always produces a value that is exactly j times the true next coefficient, i choose j, before any division happens. Dividing by j at that exact point, and only at that point, therefore always yields a whole number with no truncation, letting the entire row be built using nothing but one multiplication and one division per step.

| Case | What Happens | Result |
|---|---|---|
| The multiplication by i minus j plus 1 happens before dividing by j | The intermediate product is guaranteed to be exactly j times the true coefficient | Dividing by j at that exact point always produces a whole number, with no truncation |
| The division were mistakenly performed before the multiplication, or computed in floating point | An intermediate value that is not yet guaranteed to be a whole number gets rounded or truncated | The resulting coefficient can silently come out wrong, especially for larger rows |

### Code walkthrough

- value starts at 1, exactly i choose 0, before any recurrence step has run.
- Each step multiplies by i minus j plus 1 first, producing a value guaranteed to be an exact multiple of j at that specific point.
- Only after that multiplication does the division by j happen, preserving exact integer arithmetic throughout the entire row.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), a genuine complexity class improvement, one constant time step per entry across all rows.  
> **Space:** O(1) extra space beyond the row currently being printed.

---

## 10. Further Optimization: Building Each Row by Addition Alone

The multiplicative version above already reaches the same O(n squared) time as this final version, but it still depends on getting the multiply-then-divide order exactly right. A completely different, and arguably more standard, way to build the same triangle avoids division entirely: every interior entry is just the sum of the two entries directly above it in the previous row, using nothing but addition.

### Dry run for row i = 4, using row i = 3 as [1, 3, 3, 1]

| Entry | Computation | Value |
|---|---|---|
| j = 0 | boundary | 1 |
| j = 1 | previous row[0] plus previous row[1], 1 plus 3 | 4 |
| j = 2 | previous row[1] plus previous row[2], 3 plus 3 | 6 |
| j = 3 | previous row[2] plus previous row[3], 3 plus 1 | 4 |
| j = 4 | boundary | 1 |

![](../images/right-pascals-triangle-pattern/1784647470734-412172777.png)

*Further optimization: each new value is just two values from the previous row added together*

**python**

```python
def right_pascals_triangle(n):
    prev_row = []
    for i in range(n):                          # row i has i + 1 entries
        row = [1] * (i + 1)                        # every row starts and ends with 1
        for j in range(1, i):
            row[j] = prev_row[j - 1] + prev_row[j]    # pure addition, no multiplication or division anywhere
        print(" ".join(map(str, row)))              # left aligned, space separated
        prev_row = row


if __name__ == "__main__":
    right_pascals_triangle(5)
```

**java**

```java
import java.util.*;

public class Main {
    void rightPascalsTriangle(int n) {
        long[] prevRow = new long[0];
        for (int i = 0; i < n; i++) {                  // row i has i + 1 entries
            long[] row = new long[i + 1];
            row[0] = 1;
            row[i] = 1;                                    // every row starts and ends with 1
            for (int j = 1; j < i; j++) {
                row[j] = prevRow[j - 1] + prevRow[j];         // pure addition, no multiplication or division anywhere
            }
            StringBuilder line = new StringBuilder();
            for (int j = 0; j <= i; j++) {
                if (j > 0) {
                    line.append(" ");
                }
                line.append(row[j]);
            }
            System.out.println(line);                     // left aligned, space separated
            prevRow = row;
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        solution.rightPascalsTriangle(5);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void rightPascalsTriangle(int n) {
    vector<long long> prevRow;
    for (int i = 0; i < n; i++) {                  // row i has i + 1 entries
        vector<long long> row(i + 1, 1);              // every row starts and ends with 1
        for (int j = 1; j < i; j++) {
            row[j] = prevRow[j - 1] + prevRow[j];         // pure addition, no multiplication or division anywhere
        }
        string line;
        for (int j = 0; j <= i; j++) {
            if (j > 0) {
                line += " ";
            }
            line += to_string(row[j]);
        }
        cout << line << "\n";                       // left aligned, space separated
        prevRow = row;
    }
}

int main() {
    rightPascalsTriangle(5);
    return 0;
}
```

### Code walkthrough

- Every new row is initialized with 1 at both boundary positions before any interior values are computed, matching Pascal's Triangle's boundary rule directly.
- Each interior entry is computed purely by reading two adjacent values from the previous row and adding them, with no multiplication or division anywhere in this version.
- The previous row is retained across iterations, so the next row always has the values it needs already available, without recomputing anything from scratch.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same order as the multiplicative version.  
> **Space:** O(n), to keep the previous row available while building the next one. This round is not about speed, it removes multiplication and division entirely, leaving no room at all for the kind of operation-order mistake the previous version had to be careful about.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (recompute factorials from scratch) | O(n cubed) | O(1) extra beyond the current row | Rows top to bottom, row i must hold i plus 1 binomial coefficients | Correct, but the factorial recomputation makes it needlessly slow for anything but the smallest n. |
| Optimized (multiplicative row recurrence) | O(n squared) | O(1) extra beyond the current row | Rows top to bottom, row i must hold i plus 1 binomial coefficients | Good default answer, a genuine complexity class improvement, but must get the multiply-before-divide order right. |
| Further optimized (additive row-to-row recurrence) | O(n squared) | O(n), to keep the previous row available | Rows top to bottom, row i must hold i plus 1 binomial coefficients | Equally fast and the more robust choice, since it uses no multiplication or division at all. |

---

## 12. Key Takeaways

Pascal's Triangle is a textbook example of how recomputing a value from its raw mathematical definition, factorials here, can hide an enormous amount of repeated work. Once a relationship between neighboring entries is spotted, whether multiplicative within a row or additive between rows, that repeated work disappears entirely, and the additive version is the more robust of the two, since it never risks a division related mistake.

### Common Mistakes

- Recomputing a factorial for every entry instead of noticing that i factorial stays fixed across an entire row.
- Dividing before multiplying in the multiplicative version, which can truncate a value that was not meant to be a whole number yet.
- Forgetting the boundary values, every row must start and end with 1.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Produces no rows at all. |
| n = 1 | A single row containing only the value 1. |

### Interview Tips

Noticing that this is the same additive relationship used to build Pascal's Triangle by hand, each number is the sum of the two above it, is usually the fastest path to the optimal solution, and mentioning the division order pitfall in the multiplicative approach shows attention to correctness beyond just complexity.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid recomputing factorials"**, think: derive each entry from the one before it in the same row using one multiply and one divide.  
> If the interviewer says **"is there a way to avoid division entirely"**, think: build each row purely by adding two entries from the row above, the standard Pascal's Triangle rule.  
> If the interviewer says **"why must you multiply before dividing"**, think: the intermediate value is only guaranteed to be a whole number after the multiplication, not before.

### Interview Follow-up Questions

- Why does recomputing a factorial from scratch for every entry cost an extra full factor of n compared to the recurrence based approaches?
- Can you explain why the multiply-then-divide order in the multiplicative recurrence always produces an exact integer?
- How would you compute a single entry, i choose j, in O(i) time without building the entire triangle first?
- How would this approach change if you needed every binomial coefficient modulo a large prime, as in many competitive programming problems?
- Can you adapt the additive recurrence to use only O(n) total space, keeping just one row in memory at a time instead of the whole triangle?

### Pattern Connections

- The pascals-triangle and pascals-triangle-ii problems in the Coding Foundations category, which already established this same additive row-to-row recurrence.
- Any problem computing binomial coefficients or combinatorial counts, where a raw factorial formula almost always hides a cheaper recurrence between neighboring values.
- Dynamic programming problems in general, where building a row or state purely from the previous one is one of the most common recurrence shapes.
- The multiply-before-divide correctness pattern, which reappears in other combinatorial formulas that are only guaranteed to be exact integers after a specific order of operations.

> **Complexity Summary**
> 
> The brute force factorial approach runs in O(n cubed) time and O(1) extra space. Both the multiplicative and additive approaches run in O(n squared) time, a genuine complexity class improvement, with the additive version trading O(1) extra space for O(n) in exchange for removing division entirely.

---

## 13. Final Summary

- **Pattern:** a math and counting pattern, building Pascal's Triangle through a recurrence between neighboring values instead of recomputing each binomial coefficient from its raw factorial definition.
- **Core Idea:** each entry can be derived directly from a neighboring value, either multiplicatively within the same row or additively from the row above, instead of computing three fresh factorials per entry.
- **Time:** O(n cubed) for the brute force, O(n squared) for both the multiplicative and additive recurrences.
- **Space:** O(1) extra beyond the current row for the brute force and the multiplicative version, O(n) for the additive version to retain the previous row.
- **Most Important Observation:** a formula's raw mathematical definition is often the slowest way to compute it, a cheaper recurrence between neighboring values is usually available.
- **Interview Difficulty:** easy to write the brute force factorial version; recognizing and correctly implementing either recurrence, and knowing why operation order matters in the multiplicative one, is what shows real understanding.
- **One line memory trick:** same additive rule as Coding Foundations' pascals-triangle, each entry is the sum of the two above it.

---

# Practice in the code editor

## Problem

Given a non-negative integer n, print the first n rows of Pascal's triangle, aligned to the left.

In Pascal's triangle each row starts and ends with 1, and every other number is the sum of the two numbers just above it in the previous row. With the rows aligned to the left, those two numbers are the one directly above and the one above and to the left. Row 0 is "1", row 1 is "1 1", row 2 is "1 2 1", and so on.

Equivalently, row i (counting from 0) has i + 1 numbers, and its j-th number (j from 0 to i) is the binomial coefficient C(i, j) = i! / (j! * (i - j)!). The rows are symmetric, and the numbers in row i add up to 2^i.

Numbers in a row are separated by a single space, with no leading spaces and no trailing spaces. If n is 0, nothing is printed. For n up to 30 every value fits in a 32-bit integer.

Input format: a single line containing the integer n.

Output format: print n lines; line i + 1 contains the i + 1 numbers of row i separated by single spaces.

## Examples

**Example 1**

```
Input:  n = 5
Output: 1
1 1
1 2 1
1 3 3 1
1 4 6 4 1
```

Each inner number is the sum of the two numbers above it: in row 3, 3 = 1 + 2 and 3 = 2 + 1; in row 4, 4 = 1 + 3, 6 = 3 + 3 and 4 = 3 + 1.
**Example 2**

```
Input:  n = 1
Output: 1
```

Only row 0 is printed, which is the single number 1.
**Example 3**

```
Input:  n = 6
Output: 1
1 1
1 2 1
1 3 3 1
1 4 6 4 1
1 5 10 10 5 1
```

Row 5 is built from row 4: 1, 1 + 4 = 5, 4 + 6 = 10, 6 + 4 = 10, 4 + 1 = 5, 1.

## Constraints

- `0 <= n <= 30`

## Hints

<details><summary>Hint 1</summary>

Every row always starts and ends with the value 1, regardless of how long the row is.

</details>

<details><summary>Hint 2</summary>

Any value strictly between the two ends equals the sum of the two values directly above it in the previous row.

</details>

<details><summary>Hint 3</summary>

Build the triangle one row at a time, using the row you just finished to compute the next one.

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
    // Print the first n rows of Pascal's Triangle. Row i (0-indexed) has
    // i + 1 binomial coefficients, left aligned and space separated.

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
        // Print the first n rows of Pascal's Triangle. Row i (0-indexed) has
        // i + 1 binomial coefficients, left aligned and space separated.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print the first n rows of Pascal's Triangle. Row i (0-indexed) has
    # i + 1 binomial coefficients, left aligned and space separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print the first n rows of Pascal's Triangle. Row i (0-indexed) has
// i + 1 binomial coefficients, left aligned and space separated.

```

## Sample test cases

**Test 1**

Input:

```
5
```

Expected output:

```
1
1 1
1 2 1
1 3 3 1
1 4 6 4 1
```
**Test 2**

Input:

```
1
```

Expected output:

```
1
```
**Test 3**

Input:

```
2
```

Expected output:

```
1
1 1
```

