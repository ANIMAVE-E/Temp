# Fly

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: binary-search, math · Category: CF data Structures

> Finding the minimum starting fuel for a rocket to complete a full round trip through n planets, using a direct product-of-fractions formula instead of simulation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1011c-fly  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1011c-fly

## 1. Problem Statement

Natasha will fly a rocket from planet 1, called Earth, to planet n, called Mars, landing on n minus 2 planets in between, and then return all the way back to planet 1. This means she makes exactly n flights in total, forming the round trip 1 to 2 to 3 and so on up to n and back to 1 again. Every single flight has two phases, a takeoff from the current planet and a landing on the next planet, and each of those phases burns fuel. Burning one ton of fuel during takeoff from planet i can lift a_i tons of total rocket weight, and burning one ton of fuel during landing on planet i can land b_i tons of total rocket weight. The rocket structure itself, without any fuel, weighs m tons, and all fuel must be loaded once at the very start on Earth. We need to find the minimum amount of starting fuel that lets Natasha complete the entire round trip, or report that it is impossible.

![The rocket makes a full round trip through every planet, burning fuel proportional to its current weight at every takeoff and landing.](../images/cf-1011c-fly/1786228981740-128017179.png)

*The rocket makes a full round trip through every planet, burning fuel proportional to its current weight at every takeoff and landing.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum starting fuel so a rocket of structural weight m can complete a full round trip through n planets, given takeoff and landing fuel coefficients for each planet. |
| Input | First line has n. Second line has m. Third line has the n takeoff coefficients. Fourth line has the n landing coefficients. |
| Output | The minimum required starting fuel with high precision, or -1 if the trip is impossible. |
| Constraints | 2 <= n <= 1000, 1 <= m <= 1000, and 1 <= a_i, b_i <= 1000 for every planet. |
| Requirements | Fuel can be a non integral amount, and the answer needs an absolute or relative error within 10 to the negative 6. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct formula derivation using repeated fractional shrinking. |
| Difficulty | Intermediate |
| Tags | Binary Search, Math |
| Interview Focus | Recognizing that each stage multiplies the current weight by a fixed fraction, so the entire trip reduces to one product and one equation, no simulation search needed. |

---

## 3. Understand the Problem

At any single stage, if the current total weight, structure plus remaining fuel, is W, and the coefficient for that stage is c, then the fuel burned t satisfies t times c equals W, so t equals W divided by c. The weight remaining after the stage is W minus t, which simplifies to W times the quantity c minus 1, divided by c. This means every stage simply multiplies the current weight by a fixed fraction that depends only on that stage's own coefficient, and none of the earlier stages. Since there are exactly 2 times n stages in total, one takeoff and one landing for every planet visited, the final weight after the whole trip is just the starting weight multiplied by the product of all these fractions in order.

> **A Simple Way to Picture This**
> 
> Picture repeatedly shrinking a number by multiplying it by a series of fractions, each one smaller than 1. No matter how many fractions there are, the final result is always just the original number times the product of every fraction. Here, the starting weight, which is the structural mass plus the unknown fuel, gets shrunk this way at every takeoff and landing, and the final result must land exactly on the structural mass alone once all fuel is spent.

---

## 4. Understand with Examples

### Example: one stage in isolation

Suppose the current total weight is 12 tons and the coefficient for this stage is 11. The fuel burned is 12 divided by 11, and the weight remaining afterward is 12 minus that amount, which works out to 12 times 10 over 11. This single multiplication by the fraction 10 over 11 is exactly what happens at every stage, just with a different coefficient each time.

![Each stage burns a fraction of the current weight and leaves the rest, shrinking the total by a fixed multiplier.](../images/cf-1011c-fly/1786228988473-211859564.png)

*Each stage burns a fraction of the current weight and leaves the rest, shrinking the total by a fixed multiplier.*

### Example: chaining several stages together

For a full trip between 2 planets, there are 4 stages in sequence, takeoff from planet 1, landing on planet 2, takeoff from planet 2, and landing back on planet 1. Multiplying the four individual shrink fractions together gives one overall fraction for the entire round trip, and the unknown starting fuel is exactly whatever value makes the structural mass, after this one combined shrink, come out equal to the structural mass alone.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every takeoff or landing stage multiplies the current total weight by the fixed fraction, coefficient minus 1, over coefficient.  
>   
> Observation 2: since these multiplications chain together in a fixed order, the final weight after the whole trip is simply the starting weight times the product of all 2n individual fractions.  
>   
> Observation 3: the trip is only possible if every single coefficient along the way is strictly greater than 1, since otherwise that stage would need more fuel than the rocket could ever carry.  
>   
> Observation 4: once the overall product is known, there is a single direct equation relating starting weight, this product, and the structural mass, which can be solved immediately without needing to guess or search for the fuel amount.

![Chaining every stage's shrink fraction together gives one overall multiplier for the whole trip, which leads directly to a single solvable equation.](../images/cf-1011c-fly/1786228994184-810586018.png)

*Chaining every stage's shrink fraction together gives one overall multiplier for the whole trip, which leads directly to a single solvable equation.*

This turns what looks like a long sequential simulation into one product of fractions and one straightforward equation.

---

## 6. Brute Force Solution

A more direct but slower way to think about this is to guess a starting fuel amount, simulate the entire trip stage by stage to see how much weight is left at the end, and then repeatedly adjust the guess using a binary search until the simulation lands exactly on the structural mass.

### Step by step algorithm

- Build the full sequence of 2n coefficients in the exact order the rocket experiences them during the round trip.
- If any coefficient in this sequence is 1 or less, the trip is immediately impossible, so report that and stop.
- Otherwise, binary search on the starting fuel amount, and for each candidate value, simulate every stage in order to find the leftover weight at the end.
- Narrow the binary search range based on whether the simulated leftover weight is above or below the structural mass, and repeat until the range is small enough for the required precision.

![Repeatedly simulating the whole trip for many guessed fuel amounts eventually converges on the right answer, but does much more work than necessary.](../images/cf-1011c-fly/1786228999996-795608832.png)

*Repeatedly simulating the whole trip for many guessed fuel amounts eventually converges on the right answer, but does much more work than necessary.*

**python**

```python
def simulate(m, f, sequence):
    weight = m + f
    for c in sequence:
        if c <= 1:
            return -1
        burn = weight / c
        weight -= burn
    return weight  # should end up equal to m if f is exactly right


def main():
    n = int(input())
    m = int(input())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    sequence = []
    for i in range(n):
        sequence.append(a[i])
        sequence.append(b[(i + 1) % n])

    if any(c <= 1 for c in sequence):
        print(-1)
        return

    # binary search on the starting fuel amount, repeatedly simulating
    # the whole trip and nudging the guess until it converges
    lo, hi = 0.0, 1e9
    for _ in range(200):
        mid = (lo + hi) / 2
        end_weight = simulate(m, mid, sequence)
        if end_weight >= m:
            hi = mid
        else:
            lo = mid

    print(f"{hi:.10f}")


if __name__ == "__main__":
    main()
```

**java**

```java
// Repeatedly simulating the entire 2n stage trip for every guess during
// a binary search is only shown conceptually here, since it repeats the
// same O(n) simulation many times instead of solving directly once.
public class Main {
    public static void main(String[] args) {
        // A real brute force would binary search over the starting fuel,
        // simulating every takeoff and landing stage for each guess.
        // See the optimized solution for the actual direct formula.
    }
}
```

**cpp**

```cpp
// Repeatedly simulating the entire 2n stage trip for every guess during
// a binary search is only shown conceptually here, since it repeats the
// same O(n) simulation many times instead of solving directly once.
int main() {
    // A real brute force would binary search over the starting fuel,
    // simulating every takeoff and landing stage for each guess.
    // See the optimized solution for the actual direct formula.
    return 0;
}
```

### Why the code is written this way

- Simulating the trip stage by stage directly matches how the problem is described, making correctness easy to see.
- Each binary search iteration redoes the full O(n) simulation from scratch, even though only the starting fuel value changed.
- Running enough iterations to reach the required precision multiplies this simulation cost many times over.

---

## 7. Analyze the Brute Force

This method is correct, since a fine enough binary search on the starting fuel, combined with an accurate simulation, converges to the true answer within the required precision.

> **Time and Space Complexity**
> 
> Time: O(n times number of binary search iterations), since every iteration reruns the full simulation.  
> Space: O(n), to store the coefficient sequence.

While this does eventually converge to the correct answer, redoing the entire simulation on every single guess is wasted effort once a direct formula for the final weight is available.

---

## 8. Optimize the Solution

Instead of guessing a fuel amount and simulating repeatedly, we compute the single overall shrink fraction for the entire trip once, and then solve the resulting equation directly for the exact starting fuel needed.

- Build the sequence of 2n coefficients in the exact order the rocket experiences them.
- If any coefficient is 1 or less, the trip is impossible, so report that immediately.
- Otherwise, multiply together the individual shrink fractions for every stage to get one overall product for the whole trip.
- Solve directly for the starting fuel using structural mass divided by this overall product, minus the structural mass itself.

---

## 9. Optimized Solution

### Dry run on a small case

For n equal to 2, with takeoff coefficients 11 and 8, and landing coefficients 7 and 5, the stage order is takeoff from planet 1 using 11, landing on planet 2 using 5, takeoff from planet 2 using 8, and landing on planet 1 using 7. Multiplying the four shrink fractions, 10 over 11, 4 over 5, 7 over 8, and 6 over 7, together gives an overall product of about 0.545455. Dividing the structural mass of 12 by this product gives about 22, and subtracting 12 gives a starting fuel of exactly 10, matching the known correct answer for this case.

### Why This Works

Since each stage's effect on the total weight is just multiplying by its own fixed fraction, and these multiplications simply chain together one after another, the final weight after the whole trip is mathematically identical to the starting weight times the product of every individual fraction. This means the entire trip can be summarized by a single number, the overall product, without ever needing to track the weight stage by stage, which turns the search for the right starting fuel into one direct algebraic equation.

![Computing one overall product for the whole trip replaces guessing and re-simulating the trip many times over.](../images/cf-1011c-fly/1786229004234-440246234.png)

*Computing one overall product for the whole trip replaces guessing and re-simulating the trip many times over.*

### Code walkthrough

**python**

```python
def main():
    n = int(input())
    m = int(input())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    sequence = []
    for i in range(n):
        sequence.append(a[i])
        sequence.append(b[(i + 1) % n])

    product = 1.0
    for c in sequence:
        if c <= 1:
            print(-1)
            return
        product *= (c - 1) / c

    fuel = m / product - m
    print(f"{fuel:.10f}")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        double m = sc.nextInt();
        int[] a = new int[n], b = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        for (int i = 0; i < n; i++) b[i] = sc.nextInt();

        double product = 1.0;
        boolean possible = true;
        for (int i = 0; i < n && possible; i++) {
            int c1 = a[i];
            int c2 = b[(i + 1) % n];
            if (c1 <= 1 || c2 <= 1) { possible = false; break; }
            product *= (c1 - 1.0) / c1;
            product *= (c2 - 1.0) / c2;
        }

        if (!possible) {
            System.out.println(-1);
        } else {
            double fuel = m / product - m;
            System.out.printf("%.10f%n", fuel);
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    double m;
    cin >> n >> m;
    vector<int> a(n), b(n);
    for (auto& x : a) cin >> x;
    for (auto& x : b) cin >> x;

    double product = 1.0;
    bool possible = true;
    for (int i = 0; i < n && possible; i++) {
        int c1 = a[i];
        int c2 = b[(i + 1) % n];
        if (c1 <= 1 || c2 <= 1) { possible = false; break; }
        product *= (c1 - 1.0) / c1;
        product *= (c2 - 1.0) / c2;
    }

    if (!possible) {
        cout << -1 << "\n";
    } else {
        double fuel = m / product - m;
        cout << fixed << setprecision(10) << fuel << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since building the coefficient sequence and multiplying the fractions together already takes time proportional only to n, and every coefficient must be read from the input at least once, this approach already runs in the minimum possible time relative to the input size.

> **Why There Is Nothing Left to Improve**
> 
> Reading all n takeoff and landing coefficients and combining them into a single product already takes the minimum possible time relative to the size of the input.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (binary search plus repeated simulation) | O(n times iterations) | O(n) | Eventually correct within precision, but repeats the same simulation unnecessarily. |
| Optimized (direct product and formula) | O(n) | O(n) | The expected answer, solving the equation directly in one pass. |

---

## 12. Key Takeaways

The core idea is that a chain of fixed fractional shrinks combines into one overall multiplier, which turns a problem that looks like it needs simulation or search into a single direct equation.

### Common Mistakes

- Forgetting to check every coefficient for being 1 or less before computing the product, which would otherwise produce a nonsensical or infinite answer.
- Mixing up the order of takeoff and landing coefficients when building the stage sequence, especially the wraparound from the last planet back to Earth.
- Using single precision floating point instead of double precision, which can fail the tight error tolerance required.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Any coefficient equal to exactly 1 | The trip is impossible, since that stage would need to burn more fuel than the rocket could ever carry. |
| n equal to 2 | The stage sequence still has exactly 4 stages, taking off and landing on both planets. |
| All coefficients at their maximum value | The overall product stays close to 1, so very little starting fuel is needed. |
| Coefficients just barely above 1 | The overall product becomes extremely small, requiring a very large amount of starting fuel. |

### Interview Tips

This problem is a good test of recognizing when a sequential process can be collapsed into a single closed form expression instead of being solved through search or simulation. Explaining why the multiplications chain together regardless of order within a stage, and why a search over the starting fuel is unnecessary once the product is known, shows strong mathematical reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to simulate the whole trip for every guess, think about whether the stages can be summarized by one combined multiplier computed just once.  
> If they say why does a coefficient of 1 make the trip impossible, think about what fuel amount would be required to move any positive weight using that coefficient.  
> If they say what if fuel could also be picked up along the way, think about how that would break the simple chain of independent multiplications.

### Interview Follow up Questions

- How would you prove that the order of multiplication does not affect the final overall product?
- How would the solution change if fuel could be refueled at intermediate planets?
- What precision issues could arise with very large n, and how would you guard against them?

### Pattern Connections

- Any problem where a sequence of operations each apply a fixed multiplicative effect, allowing the whole sequence to collapse into one product.
- Problems that look like they require search or simulation but actually reduce to solving a single algebraic equation directly.
- Feasibility checks based on a single disqualifying condition, like a coefficient of 1 or less, that can be detected in one pass before any further computation.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, building the coefficient sequence and multiplying the shrink fractions together in a single pass, using O(n) space to store the input coefficients.

---

## 13. Final Summary

- Pattern: direct formula derivation using repeated fractional shrinking.
- Core Idea: every takeoff or landing stage multiplies the current weight by a fixed fraction, so the whole trip reduces to one overall product and one direct equation for the starting fuel.
- Time: O(n) for the optimized method, O(n times iterations) for the binary search based brute force.
- Space: O(n) for both methods, to store the coefficient sequence.
- Most Important Observation: chaining fixed fractional multipliers together collapses an entire sequential trip into a single number, removing any need for simulation or search.
- Interview Difficulty: intermediate, a clean example of replacing search with a direct closed form solution.
- One line memory trick: multiply every shrink fraction once, then solve directly for the missing starting fuel.

---

# Practice in the code editor

## Problem

Natasha is going to fly on a rocket to Mars and return to Earth. On the way to Mars she will land on n - 2 intermediate planets. The planets are numbered from 1 to n, where 1 is Earth and n is Mars. Natasha makes exactly n flights: 1 -> 2 -> ... -> n -> 1.

A flight from x to y consists of two phases: take-off from planet x and landing on planet y. So the whole trip is: take-off from planet 1, landing on planet 2, take-off from planet 2, ..., landing on planet n, take-off from planet n, landing on planet 1.

The mass of the rocket with all useful cargo, but without fuel, is m tons. Fuel can only be loaded on Earth, before the trip. Fuel is needed for every take-off and every landing. One ton of fuel can lift off a_i tons of rocket from planet i, or land b_i tons of rocket onto planet i. The rocket has to carry the remaining fuel too, but not the fuel that has already been burnt.

For example, if the rocket weighs 9 tons, it carries 3 tons of fuel and the take-off coefficient is 8, then 1.5 tons of fuel are burnt (since 1.5 * 8 = 9 + 3), and 1.5 tons of fuel remain after take-off.

Fuel amounts may be non-integral. Find the minimum mass of fuel to load on Earth so that the whole trip can be completed. It is guaranteed that if the trip is possible, it needs no more than 10^9 tons of fuel.

Input format: The first line contains n. The second line contains m. The third line contains n integers a_1, a_2, ..., a_n, the take-off coefficients. The fourth line contains n integers b_1, b_2, ..., b_n, the landing coefficients.

Output format: If the trip is impossible, print -1. Otherwise print the minimum mass of fuel with exactly 10 digits after the decimal point. An absolute or relative error of at most 10^-6 is tolerated.

## Examples

**Example 1**

```
Input:  n = 2, m = 12, a = [11,8], b = [7,5]
Output: 10.0000000000
```

Load 10 tons of fuel, total 22 tons. Take-off from Earth burns 22 / 11 = 2 tons (20 left). Landing on Mars burns 20 / 5 = 4 tons (16 left). Take-off from Mars burns 16 / 8 = 2 tons (14 left). Landing on Earth burns 14 / 7 = 2 tons, leaving exactly the 12 ton rocket.
**Example 2**

```
Input:  n = 3, m = 1, a = [1,4,1], b = [2,5,3]
Output: -1
```

On Earth one ton of fuel lifts only one ton, so the take-off would have to burn the whole rocket including the fuel itself. The trip is impossible.
**Example 3**

```
Input:  n = 6, m = 2, a = [4,6,3,3,5,6], b = [2,6,3,6,5,3]
Output: 85.4800000000
```

Working backwards from the final mass of 2 tons through every landing and take-off gives a minimum of 85.48 tons of fuel.

## Constraints

- `2 <= n <= 1000`
- `1 <= m <= 1000`
- `1 <= a_i, b_i <= 1000`

## Hints

<details><summary>Hint 1</summary>

Each stage with coefficient c multiplies the current total weight by (c-1)/c. Build the sequence of 2n coefficients in trip order: a_1, b_2, a_2, b_3, ..., a_n, b_1.

</details>

<details><summary>Hint 2</summary>

If any coefficient in the sequence is <= 1, the trip is impossible.

</details>

<details><summary>Hint 3</summary>

Multiply all the (c-1)/c fractions into one product P, then the answer is m/P - m.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    double m;
    cin >> n >> m;
    vector<int> a(n), b(n);
    for (auto& x : a) cin >> x;
    for (auto& x : b) cin >> x;

    // Write your solution here.
    // Multiply (c-1)/c for the full trip sequence, then solve for the starting fuel.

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
        double m = sc.nextInt();
        int[] a = new int[n], b = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();
        for (int i = 0; i < n; i++) b[i] = sc.nextInt();

        // Write your solution here.
        // Multiply (c-1)/c for the full trip sequence, then solve for the starting fuel.
    }
}

```

**python**

```python
def main():
    n = int(input())
    m = int(input())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    # Write your solution here.
    # Multiply (c-1)/c for the full trip sequence, then solve for the starting fuel.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const m = parseInt(lines[1]);
const a = lines[2].split(' ').map(Number);
const b = lines[3].split(' ').map(Number);

// Write your solution here.
// Multiply (c-1)/c for the full trip sequence, then solve for the starting fuel.

```

## Sample test cases

**Test 1**

Input:

```
2
12
11 8
7 5
```

Expected output:

```
10.0000000000
```
**Test 2**

Input:

```
3
1
1 4 1
2 5 3
```

Expected output:

```
-1
```
**Test 3**

Input:

```
6
2
4 6 3 3 5 6
2 6 3 6 5 3
```

Expected output:

```
85.4800000000
```

