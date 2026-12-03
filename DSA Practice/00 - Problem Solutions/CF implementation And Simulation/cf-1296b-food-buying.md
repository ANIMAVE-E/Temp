# Food Buying

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: greedy, simulation, math · Category: CF implementation And Simulation

> Maximizing total spending when every purchase earns cashback of one tenth of the amount spent, rounded down.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1296b-food-buying  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1296b-food-buying

## 1. Problem Statement

Mishka starts with s burles. He can repeatedly choose any positive amount x, as long as he currently has at least x burles, spend it on food, and receive a cashback of x divided by 10, rounded down. He wants to spend as many burles in total as possible over any number of these operations. We need to find that maximum total spend.

![Mishka repeatedly spends money and earns cashback, and we want the maximum total ever spent.](../images/cf-1296b-food-buying/1786229532679-568382063.png)

*Mishka repeatedly spends money and earns cashback, and we want the maximum total ever spent.*

| Field | Detail |
|---|---|
| Problem Summary | Starting with s burles, repeatedly spend and earn cashback of one tenth of the spend, rounded down, to maximize total spending. |
| Input | An integer t for the number of test cases, then t lines each containing one integer s. |
| Output | For each test case, print the maximum total amount that can ever be spent. |
| Constraints | s is between 1 and one billion, and t is up to 10000. |
| Requirements | Any positive amount up to the current balance can be spent in a single operation, any number of times. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy simulation using digit based cashback. |
| Difficulty | Beginner to Intermediate |
| Tags | Greedy, Simulation, Math |
| Interview Focus | Recognizing that maximizing total spend is the same as maximizing total cashback earned, and that spending exact multiples of ten never wastes any cashback. |

---

## 3. Understand the Problem

Every burle Mishka ever spends either came from his starting balance or from cashback he earned earlier. So the total amount spent always equals the starting balance plus every bit of cashback ever received. This means the real question is simply how to earn the most cashback possible. Cashback only comes from the part of a spend that is a multiple of ten, since dividing by ten and rounding down throws away anything past the last multiple of ten. So spending in chunks that are exact multiples of ten never wastes any potential cashback.

> **A Simple Way to Picture This**
> 
> Picture peeling off the largest round chunk of ten from your money each time, spending it, and getting one tenth of it back as a small bonus. Whatever small amount is left over under ten just waits and combines with the next bonus you earn.

---

## 4. Understand with Examples

### Example: s = 19

Mishka spends 10, the largest multiple of ten he has, and gets 1 back as cashback. He now has 9 leftover plus 1 cashback, which is 10. He spends that 10 too, gets 1 back, and now has 1 left, which he spends with no further cashback. In total he spent 10 plus 10 plus 1, which is 21.

![Repeatedly spending the largest round chunk of ten and reusing the cashback leads to a total of 21.](../images/cf-1296b-food-buying/1786229534839-826741435.png)

*Repeatedly spending the largest round chunk of ten and reusing the cashback leads to a total of 21.*

### Example: s = 10

Mishka spends the full 10, gets 1 back as cashback, and then spends that final 1 with no further cashback. Total spent is 10 plus 1, which is 11.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Total money ever spent equals the starting balance plus every cashback amount ever earned, since cashback is the only new money entering the system.  
>   
> Observation 2: Cashback only depends on the multiple of ten portion of a spend, so spending exact multiples of ten never loses any potential cashback.  
>   
> Observation 3: Repeating this, spend the current largest multiple of ten, keep the leftover remainder under ten aside, and add the cashback to it for the next round.  
>   
> Observation 4: This process shrinks the usable balance roughly by a factor each round, so it finishes quickly even for very large starting balances.

![Spending the largest multiple of ten each round maximizes cashback, since nothing is wasted by rounding down.](../images/cf-1296b-food-buying/1786229536890-416409195.png)

*Spending the largest multiple of ten each round maximizes cashback, since nothing is wasted by rounding down.*

This means the whole problem reduces to a small loop, repeatedly peeling off the largest multiple of ten and folding its cashback back in.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible amount to spend at each step, branching into every possible next state, and track the best total spend found across every possible sequence of choices.

### Step by step algorithm

- At the current balance, try every possible amount from 1 up to the balance as the next spend.
- For each choice, compute the new balance after spending and receiving cashback.
- Recursively explore every further sequence of choices from that new balance.
- Track the maximum total spend found across every explored sequence.

![Trying every possible spend amount at every step branches into an enormous number of sequences.](../images/cf-1296b-food-buying/1786229538497-208339108.png)

*Trying every possible spend amount at every step branches into an enormous number of sequences.*

**python**

```python
def solve_small(s):
    # try every possible spend amount at each step, keep the best total,
    # only feasible for very small s since choices branch heavily
    best = [0]

    def go(money, spent):
        best[0] = max(best[0], spent)
        for x in range(1, money + 1):
            cashback = x // 10
            go(money - x + cashback, spent + x)

    go(s, 0)
    return best[0]


def main():
    t = int(input())
    out = []
    for _ in range(t):
        s = int(input())
        out.append(str(solve_small(s)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible spend amount at each step branches exponentially
// and only shown conceptually here, since it cannot handle s up to one billion.
public class Main {
    public static void main(String[] args) {
        // A real brute force would recursively try every value of x to spend
        // at every step and track the maximum total. See the optimized
        // solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every possible spend amount at each step branches exponentially
// and only shown conceptually here, since it cannot handle s up to one billion.
int main() {
    // A real brute force would recursively try every value of x to spend
    // at every step and track the maximum total. See the optimized
    // solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every possible spend amount directly matches the problem's rules, so it is easy to see it explores every valid sequence.
- The number of sequences explodes very quickly, since every step branches into as many choices as the current balance.
- This approach only works for tiny starting balances and cannot handle s up to one billion at all.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely explores every possible sequence of spending choices and keeps the best total found.

> **Time and Space Complexity**
> 
> Time: exponential in s, since the number of branching choices grows with the balance at every step.  
> Space: O(s) for the recursion depth in the worst case.

With s up to one billion, this approach would never finish, since the branching factor alone makes it computationally impossible.

---

## 8. Optimize the Solution

Since spending exact multiples of ten never wastes cashback, we can skip trying every possible amount and always spend the largest multiple of ten available. This turns the problem into a simple loop that keeps shrinking the balance.

- While the current balance is at least ten, spend the largest multiple of ten within it.
- Add that spend to the running total.
- Compute the cashback from that spend, and combine it with the small remainder left over under ten.
- Once the balance drops below ten, spend it entirely, since no more cashback is possible.

---

## 9. Optimized Solution

### Dry run for s = 19

Starting balance is 19. Spend 10, the largest multiple of ten, total becomes 10, cashback is 1, remainder is 9, new balance is 10. Spend 10 again, total becomes 20, cashback is 1, remainder is 0, new balance is 1. Balance is now under 10, so spend the last 1, total becomes 21.

### Why This Works

Since spending exact multiples of ten never loses any cashback, always choosing the largest available multiple of ten maximizes the cashback earned at every step, and doing this repeatedly maximizes the total cashback earned overall, which directly maximizes the total amount spent.

![Always spending the largest multiple of ten and folding the cashback back in reaches the maximum total spend quickly.](../images/cf-1296b-food-buying/1786229540332-958045228.png)

*Always spending the largest multiple of ten and folding the cashback back in reaches the maximum total spend quickly.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    t = int(data[0])
    out = []

    for i in range(1, t + 1):
        s = int(data[i])
        total = 0
        m = s
        while m >= 10:
            spend = m - m % 10
            total += spend
            cashback = spend // 10
            m = m % 10 + cashback
        total += m
        out.append(str(total))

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
            long m = sc.nextLong();
            long total = 0;
            while (m >= 10) {
                long spend = m - m % 10;
                total += spend;
                long cashback = spend / 10;
                m = m % 10 + cashback;
            }
            total += m;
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

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        long long m;
        cin >> m;
        long long total = 0;
        while (m >= 10) {
            long long spend = m - m % 10;
            total += spend;
            long long cashback = spend / 10;
            m = m % 10 + cashback;
        }
        total += m;
        out += to_string(total) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized loop already runs in a small number of iterations, roughly proportional to the number of digits in s, since the balance shrinks by close to a factor of ten every couple of rounds. There is no meaningful algorithmic work left to remove, since every round performs only constant time arithmetic.

> **Why There Is Nothing Left to Improve**
> 
> Every round of the loop strictly reduces the usable balance, and the number of rounds needed is proportional to the number of digits in the starting balance, which is already extremely small even for the largest allowed input.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every spend amount) | Exponential | O(s) | Only works for tiny starting balances, completely infeasible for s up to one billion. |
| Optimized (always spend the largest multiple of ten) | O(log s) per test case | O(1) extra | The expected answer, a tight loop that shrinks the balance quickly. |

---

## 12. Key Takeaways

The core idea is realizing that total spend equals starting balance plus total cashback, and that spending exact multiples of ten never wastes any cashback.

### Common Mistakes

- Trying to search over spend amounts instead of realizing that multiples of ten are always at least as good as any other choice.
- Forgetting to add the final leftover amount under ten to the total spend at the very end.
- Using a 32 bit integer type in languages with fixed size integers, since the total spend can exceed the original balance and needs a wide enough type.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| s less than 10 | No cashback is ever possible, the answer is simply s itself. |
| s exactly a multiple of ten | Cashback chains cleanly without any leftover remainder complicating things. |
| Very large s, near one billion | The loop still finishes in a handful of rounds, since the balance shrinks quickly. |
| s equal to 1 | The answer is just 1, spent immediately with zero cashback. |

### Interview Tips

This problem rewards noticing the equivalence between maximizing total spend and maximizing total cashback earned. Explaining why exact multiples of ten are always the right choice, before writing any code, shows a clear grasp of the underlying reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid trying every spend amount, think about why multiples of ten never waste cashback, and why that is always the best choice.  
> If they say what if cashback were a different fraction, like a fifth instead of a tenth, think about how the same greedy idea would apply, just spending multiples of five instead.  
> If they say how many iterations does your loop take, think about how the balance shrinks roughly by a factor each round, giving a logarithmic number of steps.

### Interview Follow up Questions

- How would the solution change if the cashback rate were a different fraction of the spend?
- Can you prove that spending exact multiples of ten is always at least as good as any other spending strategy?
- How many iterations does the loop take in the worst case, and why?

### Pattern Connections

- Any problem involving repeated resource generation and consumption, where a greedy choice at each step maximizes a running total.
- Digit based simulation problems, where separating a number into a rounded part and a remainder simplifies the logic.
- Problems where a total outcome equals a starting value plus every bonus earned along the way, turning the question into maximizing the bonus.

> **Complexity Summary**
> 
> The optimized method runs in O(log s) time per test case and O(1) extra space, since the balance shrinks quickly with each round of the loop.

---

## 13. Final Summary

- Pattern: greedy simulation that repeatedly spends the largest multiple of ten to maximize cashback.
- Core Idea: total spend equals the starting balance plus every cashback earned, so maximize cashback by never wasting the remainder past the last multiple of ten.
- Time: O(log s) for the optimized method. Exponential for the brute force method.
- Space: O(1) extra for the optimized method, O(s) for the brute force method.
- Most Important Observation: cashback only comes from the multiple of ten portion of a spend, the rest is simply carried forward as leftover.
- Interview Difficulty: intermediate, a clean example of turning a greedy insight into a tight simulation loop.
- One line memory trick: peel off tens, bank the cashback, repeat, and spend whatever tiny bit remains at the end.

---

# Practice in the code editor

## Problem

Mishka wants to buy some food in the nearby shop. Initially, he has s burles on his card.

Mishka can perform the following operation any number of times, possibly zero: choose some positive integer x with 1 <= x <= s, buy food that costs exactly x burles, and receive floor(x / 10) burles back as cashback. In other words, Mishka spends x burles and gets floor(x / 10) back, so his balance becomes s - x + floor(x / 10). The value floor(a / b) means a divided by b, rounded down. Food of any price x can always be bought.

Find the maximum total number of burles Mishka can spend if he buys food optimally.

For example, if Mishka has s = 19 burles, he can spend at most 21 burles: first he spends x = 10 and gets 1 burle back, so he has 10 burles; then he spends x = 10 again and gets 1 burle back; finally he spends that last burle.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each of the next t lines contains one integer s.

Output format: for each test case print one line with a single integer, the maximum number of burles Mishka can spend.

## Examples

**Example 1**

```
Input:  t = 6, s = [1,10,19,9876,12345,1000000000]
Output: [1,11,21,10973,13716,1111111111]
```

For s = 1 he just spends 1. For s = 10 he spends 10, gets 1 back and spends it, 11 in total. For s = 19 he can spend 21 as shown above. In general, spending in blocks of 10 is optimal, because every 10 burles spent return 1 burle.
**Example 2**

```
Input:  t = 1, s = 100
Output: 111
```

He spends 100 and gets 10 back, spends 10 and gets 1 back, then spends 1: 100 + 10 + 1 = 111.
**Example 3**

```
Input:  t = 1, s = 5
Output: 5
```

Any purchase below 10 burles gives no cashback, so he can spend exactly 5.

## Constraints

- `1 <= t <= 10^4`
- `1 <= s <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Total spend equals the starting balance plus every cashback ever earned.

</details>

<details><summary>Hint 2</summary>

Spending an exact multiple of ten never wastes any cashback, since the remainder under ten would round down to zero anyway.

</details>

<details><summary>Hint 3</summary>

Repeatedly spend the largest multiple of ten available, and fold the cashback into the leftover remainder for the next round.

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
    // Repeatedly spend the largest multiple of 10, fold cashback into the remainder.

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
        // Repeatedly spend the largest multiple of 10, fold cashback into the remainder.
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
    # Repeatedly spend the largest multiple of 10, fold cashback into the remainder.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
const t = data[0];

// Write your solution here.
// Repeatedly spend the largest multiple of 10, fold cashback into the remainder.

```

## Sample test cases

**Test 1**

Input:

```
6
1
10
19
9876
12345
1000000000
```

Expected output:

```
1
11
21
10973
13716
1111111111
```

