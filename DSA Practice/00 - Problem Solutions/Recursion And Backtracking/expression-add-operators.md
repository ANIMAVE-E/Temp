# Expression Add Operators

Difficulty: **Advanced** · Level 2 · 12 min read · Tags: backtracking, string, recursion, math · Category: Recursion And Backtracking

> Brute force to optimized: evaluating full expression strings from scratch versus backtracking with incremental value and previous-operand tracking for correct operator precedence.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/expression-add-operators  
Code editor: https://algorithmxlr8.io/solve-dsa/expression-add-operators

## 1. Problem Statement

**Problem Summary:** Given a string num containing only digits, and an integer target, return all possible ways to insert the binary operators "+", "-", and "*" between the digits of num so that the resulting expression evaluates to target. Numbers in the expression cannot have leading zeros (except the number "0" itself), and standard operator precedence (multiplication before addition/subtraction) applies.

![](../images/expression-add-operators/1785416280858-385523755.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | num (digit string), target (integer) |
| Output | All valid expressions (as strings) built from num that evaluate to target |
| Goal | Try every way to split num into numbers and insert operators between them |
| Constraints | 1 <= num.length <= 10, num consists of digits 0-9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Insert operators between characters to reach a target value" | Backtracking: choose a split point for the next number, choose an operator, recurse |
| Multiplication has different precedence than addition/subtraction | Track the PREVIOUS operand separately so a multiplication can retroactively adjust the running total |

---

## 3. Understand the Problem

Digits must be used in their original left-to-right order, grouped into one or more consecutive digits to form each number in the expression, with an operator placed between consecutive numbers. The challenge is correctly handling multiplication's higher precedence when building the running total incrementally.

> **Analogy: Filling in Missing Math Symbols**
> 
> Picture a sequence of digits with the plus, minus, and multiply signs erased, and being asked to restore every possible way of filling them back in so the equation balances to a target number, remembering that multiplication binds tighter than addition or subtraction.

![](../images/expression-add-operators/1785416282819-596461149.png)

*At each step, choose how many digits form the next number, then choose the operator before it*

---

## 4. Understand with Examples

### Example: num = "123", target = 6

Result: ["1+2+3", "1*2*3"]. Both "1+2+3" and "1*2*3" evaluate to 6.

---

## 5. How Should We Think?

Before evaluating full expression strings after building them, notice that maintaining a running value ALONGSIDE the value of the most recently added operand lets multiplication be handled incrementally: instead of re-evaluating everything, undo the previous operand's contribution and reapply it multiplied by the new number.

> 💡 **Building the Intuition**
> 
> Observation 1: Building the expression digit group by digit group requires choosing, at each step, how many digits form the next number (its length), and (for all but the first number) which operator precedes it.  
>   
> Observation 2: A number with a leading zero is only valid if it IS zero itself (a single "0"); "05" or "00" as multi-digit numbers are invalid, so any split producing a multi-digit number starting with "0" must be skipped.  
>   
> Observation 3: For plus and minus, the running value simply increases or decreases by the new number's value, and the "previous operand" for future multiplication purposes becomes plus or minus that new number.  
>   
> Observation 4: For multiplication, the running value must first have the previous operand's contribution REMOVED (since it was already added or subtracted), then the product of the previous operand and the new number ADDED back in, and the new "previous operand" becomes that product (so a THIRD consecutive multiplication continues to compound correctly).

This leads to backtracking over every possible next-number length and every operator choice, maintaining both a running total and the value of the last operand actually applied, so multiplication can retroactively correct the running total in O(1) per step.

---

## 6. Brute Force Solution

Enumerate every way to insert operators between EVERY pair of adjacent digits (fixing the digit grouping to single digits only would miss valid multi-digit numbers, so instead enumerate every possible digit grouping AND every operator choice, then evaluate the full expression string using standard precedence rules at the end).

### Step by step algorithm

- Generate every way to partition num into consecutive digit groups (every possible set of split points).
- For each partition, try every combination of "+", "-", "*" between the resulting numbers.
- Fully evaluate each candidate expression string (respecting precedence) and keep those equal to target.

**python**

```python
def evaluate(expr):
    # Evaluate respecting standard operator precedence (parse and reduce multiplications first).
    tokens = []
    num = ''
    sign = '+'
    for ch in expr + '+':
        if ch.isdigit():
            num += ch
        else:
            if sign == '+':
                tokens.append(int(num))
            elif sign == '-':
                tokens.append(-int(num))
            elif sign == '*':
                tokens.append(tokens.pop() * int(num))
            sign = ch
            num = ''
    return sum(tokens)

# Conceptually: generate every digit partition and every operator assignment,
# build the expression string, evaluate it with evaluate(), and keep matches.
# Correct, but re-evaluates each full expression from scratch, duplicating
# work that incremental tracking could reuse.
```

**java**

```java
// Conceptually: generate every digit partition and every operator assignment,
// build the expression string, fully evaluate it respecting precedence, and
// keep those equal to target. Correct, but re-parses and re-evaluates each
// complete expression from scratch rather than tracking the value incrementally.
```

### Why the code is written this way

- Building the full expression string first, then parsing and evaluating it from scratch, repeats work that could instead be tracked incrementally during construction.
- This still correctly respects operator precedence, but at the cost of redundant re-evaluation for every candidate.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(4^n times n), roughly 3 operator choices times digit-grouping choices, each requiring an O(n) evaluation pass.  
> **Space:** O(n) for the expression string and recursion.

**Limitation:** evaluating the full expression from scratch for every candidate is unnecessary; tracking the running value AND the previous operand incrementally during construction lets multiplication be applied correctly in O(1) per step, without a separate evaluation pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-evaluating from scratch is wasteful: the running total after placing the first k numbers does not need to be recomputed once a (k+1)-th number and operator are chosen; only the CHANGE needs to be applied.  
>   
> The key trick for multiplication: since value = ... + prev (or ... - prev) already includes the previous operand's contribution added at face value, applying a multiplication instead requires first subtracting prev back out, then adding prev*cur in its place, which correctly "retroactively" upgrades the previous term's contribution to reflect the multiplication.  
>   
> Handling addition and subtraction: these simply adjust the running value directly by the new number (added or subtracted), with the new "previous operand" becoming plus or minus that new number, for the potential next multiplication to reference.  
>   
> The core idea: track (running value, previous operand value) as recursive state, updating both correctly for each of the three operator choices, avoiding any separate expression-parsing step.

Backtrack over the next number's digit length (skipping invalid leading-zero groupings) and operator choice, incrementally updating the running value and previous operand exactly as derived above, recording the built expression string once all digits are used and the running value equals target.

---

## 9. Optimized Solution

### Dry run for num = "123", target = 6, path "1*2*3"

| Step | value before | prev before | Operator + number | value after | prev after |
|---|---|---|---|---|---|
| Place "1" | - | - | first number: 1 | 1 | 1 |
| Place "*2" | 1 | 1 | multiply by 2 | 1 - 1 + 1*2 = 2 | 1*2 = 2 |
| Place "*3" | 2 | 2 | multiply by 3 | 2 - 2 + 2*3 = 6 | 2*3 = 6 |

![](../images/expression-add-operators/1785416285963-992063082.png)

*Track running value and previous operand; multiplication undoes the previous contribution and reapplies it multiplied*

**python**

```python
def add_operators(num, target):
    result = []
    n = len(num)

    def backtrack(index, path, value, prev):
        if index == n:
            if value == target:
                result.append(path)
            return
        for i in range(index, n):
            if i > index and num[index] == '0':          # no leading zero for multi-digit numbers
                break
            cur_str = num[index:i+1]
            cur = int(cur_str)
            if index == 0:
                backtrack(i + 1, cur_str, cur, cur)         # first number, no operator
            else:
                backtrack(i + 1, path + '+' + cur_str, value + cur, cur)
                backtrack(i + 1, path + '-' + cur_str, value - cur, -cur)
                backtrack(i + 1, path + '*' + cur_str, value - prev + prev * cur, prev * cur)  # undo, reapply

    backtrack(0, '', 0, 0)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<String> result;
    static String num;
    static int n, target;

    static List<String> addOperators(String numStr, int targetVal) {
        result = new ArrayList<>();
        num = numStr; n = num.length(); target = targetVal;
        backtrack(0, "", 0L, 0L);
        return result;
    }

    static void backtrack(int index, String path, long value, long prev) {
        if (index == n) {
            if (value == target) result.add(path);
            return;
        }
        for (int i = index; i < n; i++) {
            if (i > index && num.charAt(index) == '0') break;      // no leading zero
            String curStr = num.substring(index, i + 1);
            long cur = Long.parseLong(curStr);
            if (index == 0) {
                backtrack(i + 1, curStr, cur, cur);
            } else {
                backtrack(i + 1, path + "+" + curStr, value + cur, cur);
                backtrack(i + 1, path + "-" + curStr, value - cur, -cur);
                backtrack(i + 1, path + "*" + curStr, value - prev + prev * cur, prev * cur);  // undo, reapply
            }
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> result;
string num;
int n; long long target;

void backtrack(int index, string path, long long value, long long prev) {
    if (index == n) {
        if (value == target) result.push_back(path);
        return;
    }
    for (int i = index; i < n; i++) {
        if (i > index && num[index] == '0') break;                  // no leading zero
        string curStr = num.substr(index, i - index + 1);
        long long cur = stoll(curStr);
        if (index == 0) {
            backtrack(i + 1, curStr, cur, cur);
        } else {
            backtrack(i + 1, path + "+" + curStr, value + cur, cur);
            backtrack(i + 1, path + "-" + curStr, value - cur, -cur);
            backtrack(i + 1, path + "*" + curStr, value - prev + prev * cur, prev * cur);  // undo, reapply
        }
    }
}

vector<string> addOperators(string numStr, long long targetVal) {
    result.clear();
    num = numStr; n = num.size(); target = targetVal;
    backtrack(0, "", 0, 0);
    return result;
}
```

### Why This Works

Tracking the previous operand separately from the running value allows multiplication to be applied correctly without re-parsing the whole expression: since the previous operand's value was already folded into the running total (added or subtracted), subtracting it back out and adding the product in its place exactly reproduces what standard precedence rules would compute, but incrementally and in O(1) per step.

> **Time and Space Complexity**
> 
> **Time:** O(4^n), each position can branch into digit-length choices times 3 operators, bounded by n digits.  
> **Space:** O(n) recursion depth and path string.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate full expressions, evaluate from scratch | O(4^n times n) | O(n) | Correct, but repeats evaluation work unnecessarily. |
| Backtrack with incremental value/prev tracking | O(4^n) | O(n) recursion depth | The expected, efficient, and standard solution. |

---

## 11. Key Takeaways

Expression Add Operators is a strong example of tracking auxiliary state (the previous operand) during backtracking specifically to handle an operator with different precedence (multiplication) without needing to re-parse or re-evaluate the whole expression from scratch.

### Common Mistakes

- Forgetting the no-leading-zero rule for multi-digit numbers (e.g., "05" is invalid, but "0" alone is valid).
- Applying multiplication as if it had the same precedence as addition/subtraction, without the undo-and-reapply trick for the previous operand.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| num is a single digit | Only valid if that digit itself equals target, with no operators inserted. |
| num contains a "0" that could form invalid multi-digit numbers like "05" | Such groupings must be skipped entirely. |

### Interview Tips

Clearly explaining the "undo the previous operand, then reapply it multiplied" trick before coding demonstrates a solid grasp of how to handle operator precedence incrementally, which is the crux of this problem's difficulty.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"insert operators to reach a target, respecting precedence"**, think: backtrack while tracking the running value AND the previous operand, so multiplication can retroactively adjust the total.

### Interview Follow-up Questions

- How would you support parentheses as an additional operator choice?
- How would you count the number of valid expressions without generating all of them explicitly?

### Pattern Connections

- Basic Calculator style problems, which use the same "track previous operand for multiplication precedence" trick during expression evaluation.
- Any backtracking problem needing incremental state beyond just the running total, to correctly undo and reapply a prior contribution.

> **Complexity Summary**
> 
> Both approaches share the same exponential branching factor from digit groupings and operator choices; the incremental value/prev tracking approach avoids the extra O(n) re-evaluation cost per candidate that full re-parsing would require.

---

## 12. Final Summary

- **Pattern:** backtracking with auxiliary state (previous operand) to handle an operator of different precedence incrementally.
- **Core Idea:** at each step, choose the next number's digit length and an operator; for multiplication, undo the previous operand's contribution and reapply it multiplied by the new number.
- **Time:** O(4^n times n) for the full-evaluation brute force, O(4^n) for the optimized incremental approach.
- **Space:** O(n) recursion depth and path for both.
- **Most Important Observation:** tracking the previous operand alongside the running value lets multiplication be applied in O(1) without re-parsing the expression.
- **Interview Difficulty:** a genuinely tricky backtracking problem due to the operator precedence handling.
- **One line memory trick:** track value and previous operand; multiplication undoes and reapplies the previous term.

---

# Practice in the code editor

## Problem

Given a string num that contains only digits and an integer target, return all possibilities to insert the binary operators '+', '-', and/or '*' between the digits of num so that the resultant expression evaluates to the target value.

You may also put no operator between two digits, which joins them into one multi-digit operand. Note that operands in the returned expressions should not contain leading zeros: "0" alone is a valid operand, but "05" is not. The digits must stay in their original order and all of them must be used.

The expression is evaluated with the normal precedence rules: '*' is applied before '+' and '-'.

Note: the original LeetCode problem accepts the answers in any order. In this version the order is fixed. Build the expression from left to right: choose the first operand, then repeatedly choose the length of the next operand from shortest to longest, and for each length try the operators in the order '+', '-', '*'. Print the valid expressions in the order this search finds them.

Input format: the first line is num and the second line is target.

Output format: print each valid expression on its own line, with no spaces, in the order described above. If there is no valid expression, print nothing.

## Examples

**Example 1**

```
Input:  num = "123", target = 6
Output: ["1+2+3","1*2*3"]
```

Both 1+2+3 and 1*2*3 evaluate to 6. The search tries the first operand 1, then 2 with '+' before '*', so 1+2+3 is found before 1*2*3.
**Example 2**

```
Input:  num = "105", target = 5
Output: ["1*0+5","10-5"]
```

1*0+5 = 0 + 5 = 5 and 10-5 = 5. 1*05 is not allowed because 05 has a leading zero. Expressions starting with the operand 1 are found before expressions starting with 10, so 1*0+5 comes first.

## Constraints

- `1 <= num.length <= 10`
- `num consists of only digits`
- `-2^31 <= target <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Track a running value AND the previous operand as recursive state.

</details>

<details><summary>Hint 2</summary>

For +/-, adjust the running value directly by the new number.

</details>

<details><summary>Hint 3</summary>

For *, subtract the previous operand back out, then add previous*current in its place.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string num;
    long long target;
    cin >> num >> target;

    // Write your solution here.
    // Print each valid expression on its own line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String num = sc.next();
        long target = sc.nextLong();

        // Write your solution here.
        // Print each valid expression on its own line.
    }
}

```

**python**

```python
def main():
    num = input().strip()
    target = int(input())

    # Write your solution here.
    # Print each valid expression on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const num = data[0].trim();
const target = parseInt(data[1]);

// Write your solution here.
// Print each valid expression on its own line.

```

## Sample test cases

**Test 1**

Input:

```
123
6
```

Expected output:

```
1+2+3
1*2*3
```

