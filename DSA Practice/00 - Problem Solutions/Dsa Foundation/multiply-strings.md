# Multiply Strings

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: strings, math · Category: Dsa Foundation

> Brute force to optimized: repeated string addition versus direct digit-by-digit multiplication with positional carries.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/multiply-strings  
Code editor: https://algorithmxlr8.io/solve-dsa/multiply-strings

## 1. Problem Statement

**Problem Summary:** Given two non negative integers num1 and num2, represented as strings, return their product, also as a string, without converting either input directly into a single large built in integer.

![](../images/multiply-strings/1784794794078-49220368.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given num1 and num2 as decimal strings, compute their product and return it as a string, without relying on a native big integer type. |
| Input | num1 and num2, each a non empty string representing a non negative integer, with no unnecessary leading zeroes except "0" itself. |
| Output | A single string, the decimal product of num1 and num2. |
| Constraints | 1 <= num1.length, num2.length <= 200, both consist only of digits, and are 0 or have no leading zero. |
| Requirements | This is a pure computation with a single string output; the input lengths are large enough that the true product would vastly exceed any native integer type, so the approach itself must not depend on one. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Digit by digit multiplication with positional carries, the grade school long multiplication algorithm applied directly to two digit strings. |
| Difficulty | Intermediate |
| Tags | Strings, Math |
| Interview Focus | Recognizing that repeated string addition is correct but scales with the numeric VALUE of one operand, not its digit count, and that value grows exponentially with digit count, making direct digit by digit multiplication the only approach that stays fast. |

---

## 3. Understand the Problem

Given two non negative integers **num1** and **num2**, represented as strings, return their product, also as a string, without converting either input directly into a single large built in integer.

> **Analogy: Multiplication the Way It Is Taught on Paper**
> 
> This is exactly the multiplication method taught in school, multiplying every digit of one number by every digit of the other, writing each partial product one column over from the last, and adding everything up column by column at the end. Doing it this way never requires holding either full number as one giant value at once.

![](../images/multiply-strings/1784657046372-147204647.png)

*Multiply every pair of digits, then place and combine the results by position*

---

## 4. Understand with Examples

### Example: num1 = "2", num2 = "3"

2 times 3 is **"6"**.

### Example: num1 = "123", num2 = "456"

123 times 456 is **"56088"**.

### Edge case: num1 = "0" or num2 = "0"

Multiplying by zero always gives **"0"**, regardless of how large the other number is.

---

## 5. How Should We Think?

This problem sits right next to Add Binary in the sheet, and it is worth checking exactly how far reusing that string addition idea gets you, and where it genuinely stops being enough.

> 💡 **How Should We Think?**
> 
> Observation 1: This problem forbids converting to a native big integer, echoing the exact same constraint as Add Binary, only now the operation is multiplication instead of addition.  
>   
> Observation 2: A tempting reuse of Add Binary's own string addition helper is to add num1 to a running total, once for every unit in num2's value, and this is genuinely correct.  
>   
> Observation 3: The problem is that this cost scales with the numeric VALUE num2 represents, not its digit count, and value grows exponentially with digit count, so a num2 with just a few more digits explodes the number of additions needed, a danger a small test case like 12 times 3 completely hides.  
>   
> Observation 4: Grade school long multiplication avoids this entirely by multiplying every individual pair of digits directly, and since a digit at position i in num1 and a digit at position j in num2 always contribute to exactly the same two positions, i plus j and i plus j plus 1, in the result, regardless of any other digit pair, every partial product can be placed directly into a shared result array instead of computed and added as a whole separate number each time.

That distinction, cost proportional to a value versus cost proportional to a digit count, is exactly what separates an approach that looks fine on small examples from one that is genuinely fast for any input this problem allows.

---

## 6. Brute Force Solution

Treat num2 as a count, and add num1 to a running total that many times, using string addition, similar to the technique from Add Binary, generalized to base 10.

### Step by step algorithm

- If either input is "0", return "0" immediately.
- Parse num2 into an ordinary number to use as a count.
- Start a running total at "0".
- Add num1 to the running total, using string addition, once for every count.
- Return the final running total.

![](../images/multiply-strings/1784657048371-611104766.png)

*Brute force flow: repeatedly add num1 to a running total, num2 times*

**python**

```python
def add_strings(x, y):                       # helper: add two non-negative decimal strings
    i, j = len(x) - 1, len(y) - 1
    carry = 0
    result = []
    while i >= 0 or j >= 0 or carry:
        total = carry
        if i >= 0:
            total += int(x[i])
            i -= 1
        if j >= 0:
            total += int(y[j])
            j -= 1
        result.append(str(total % 10))
        carry = total // 10
    return "".join(reversed(result))

def multiply(num1, num2):
    if num1 == "0" or num2 == "0":
        return "0"                                # multiplying by zero is always zero
    count = int(num2)                             # treat num2 as how many times to add num1
    total = "0"
    for _ in range(count):
        total = add_strings(total, num1)             # add num1 to the running total, one at a time
    return total


if __name__ == "__main__":
    num1, num2 = "123", "456"
    print(multiply(num1, num2))
```

**java**

```java
import java.util.*;

public class Main {
    String addStrings(String x, String y) {         // helper: add two non-negative decimal strings
        int i = x.length() - 1, j = y.length() - 1;
        int carry = 0;
        StringBuilder result = new StringBuilder();
        while (i >= 0 || j >= 0 || carry != 0) {
            int total = carry;
            if (i >= 0) { total += x.charAt(i) - '0'; i--; }
            if (j >= 0) { total += y.charAt(j) - '0'; j--; }
            result.append(total % 10);
            carry = total / 10;
        }
        return result.reverse().toString();
    }

    String multiply(String num1, String num2) {
        if (num1.equals("0") || num2.equals("0")) {
            return "0";                                    // multiplying by zero is always zero
        }
        int count = Integer.parseInt(num2);               // treat num2 as how many times to add num1
        String total = "0";
        for (int k = 0; k < count; k++) {
            total = addStrings(total, num1);                 // add num1 to the running total, one at a time
        }
        return total;
    }

    public static void main(String[] args) {
        String num1 = "123", num2 = "456";
        Main solution = new Main();
        System.out.println(solution.multiply(num1, num2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string addStrings(string x, string y) {           // helper: add two non-negative decimal strings
    int i = x.size() - 1, j = y.size() - 1;
    int carry = 0;
    string result;
    while (i >= 0 || j >= 0 || carry) {
        int total = carry;
        if (i >= 0) { total += x[i] - '0'; i--; }
        if (j >= 0) { total += y[j] - '0'; j--; }
        result += (char) ('0' + total % 10);
        carry = total / 10;
    }
    reverse(result.begin(), result.end());
    return result;
}

string multiply(string num1, string num2) {
    if (num1 == "0" || num2 == "0") {
        return "0";                                        // multiplying by zero is always zero
    }
    int count = stoi(num2);                                // treat num2 as how many times to add num1
    string total = "0";
    for (int k = 0; k < count; k++) {
        total = addStrings(total, num1);                       // add num1 to the running total, one at a time
    }
    return total;
}

int main() {
    string num1 = "123", num2 = "456";
    cout << multiply(num1, num2) << endl;
    return 0;
}
```

### Dry run for num1 = "12", num2 = "3"

| Addition number | Running total before | Running total after |
|---|---|---|
| 1 | "0" | "12" |
| 2 | "12" | "24" |
| 3 | "24" | "36" |

---

## 7. Analyze the Brute Force

This is correct, since repeatedly adding num1 exactly as many times as the value of num2 is precisely what multiplication means.

> **Time and Space Complexity**
> 
> **Time:** O(value of num2 times n), where n is the length of num1. Since the value of an m digit number can be as large as almost 10 to the power of m, this is exponential in the number of digits of num2, not just proportional to its length.  
> **Space:** O(n plus m), for the running total as it grows.

**Limitation:** the number of additions needed grows explosively with just a few more digits in num2, since the VALUE of a number grows exponentially with its digit count. Multiplying digit by digit directly, the same way multiplication is done on paper, needs only as many individual digit multiplications as there are pairs of digits, not one operation per unit of value.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why repeated addition works but is wasteful: it performs one full string addition per unit of num2's value, and that value can be exponentially larger than num2's digit count would suggest.  
>   
> What stays the same as Add Binary: the underlying discipline of never assuming a native integer type is wide enough, working with the digits directly instead.  
>   
> What is different here: instead of adding two numbers digit by digit, this problem multiplies two numbers, and each individual digit pair contributes to a fixed, predictable pair of positions in the final result.  
>   
> Can every digit pair be handled completely independently: yes, a digit at position i in num1 and a digit at position j in num2 always land at positions i plus j and i plus j plus 1 in the result, regardless of any other digit pair, so every product can be added directly into a shared result array.  
>   
> The core idea: multiply every pair of digits once, add each product into its two predictable result positions, letting values of 10 or more carry into the position just before, then read off the final digits.

Multiply every digit of num1 by every digit of num2 directly. A digit at position i in num1 and a digit at position j in num2, counting from the right, contributes to positions i plus j and i plus j plus 1 in the result. Add each product into its correct position, letting values of 10 or more carry into the position just before it, then read off the final digits.

---

## 9. Optimized Solution

Multiply every pair of digits directly, adding each product into its two predictable result positions and letting overflow carry into the position before it.

### Dry run for num1 = "12", num2 = "34"

| Step | Digits multiplied | Product | Positions affected | Result array so far |
|---|---|---|---|---|
| 1 | '2' x '4' | 8 | position 3 | [0, 0, 0, 8] |
| 2 | '2' x '3' | 6 | position 2 | [0, 0, 6, 8] |
| 3 | '1' x '4' | 4 | position 2 | position 2 becomes 10, carries 1 into position 1: [0, 1, 0, 8] |
| 4 | '1' x '3' | 3 | position 1 | position 1 becomes 4: [0, 4, 0, 8] |

Reading the result array gives "0408", and dropping the leading zero gives **"408"**.

![](../images/multiply-strings/1784657050095-789987737.png)

*Optimized flow: multiply each pair of digits and place the product at its correct position*

**python**

```python
def multiply(num1, num2):
    if num1 == "0" or num2 == "0":
        return "0"                                   # multiplying by zero is always zero
    n, m = len(num1), len(num2)
    result = [0] * (n + m)                           # one slot for every possible digit position
    for i in range(n - 1, -1, -1):
        for j in range(m - 1, -1, -1):
            mul = int(num1[i]) * int(num2[j])            # multiply this one pair of digits
            p1, p2 = i + j, i + j + 1                     # the two positions this product can affect
            total = mul + result[p2]
            result[p2] = total % 10                        # the digit that lands in this position
            result[p1] += total // 10                       # whatever carries into the next position
    digits = "".join(map(str, result)).lstrip("0")        # drop any leading zeroes
    return digits if digits else "0"


if __name__ == "__main__":
    num1, num2 = "123", "456"
    print(multiply(num1, num2))
```

**java**

```java
import java.util.*;

public class Main {
    String multiply(String num1, String num2) {
        if (num1.equals("0") || num2.equals("0")) {
            return "0";                                          // multiplying by zero is always zero
        }
        int n = num1.length(), m = num2.length();
        int[] result = new int[n + m];                        // one slot for every possible digit position
        for (int i = n - 1; i >= 0; i--) {
            for (int j = m - 1; j >= 0; j--) {
                int mul = (num1.charAt(i) - '0') * (num2.charAt(j) - '0');  // multiply this one pair of digits
                int p1 = i + j, p2 = i + j + 1;                    // the two positions this product can affect
                int total = mul + result[p2];
                result[p2] = total % 10;                            // the digit that lands in this position
                result[p1] += total / 10;                            // whatever carries into the next position
            }
        }
        StringBuilder sb = new StringBuilder();
        for (int d : result) {
            sb.append(d);
        }
        int start = 0;
        while (start < sb.length() - 1 && sb.charAt(start) == '0') {
            start++;                                                    // skip any leading zeroes
        }
        return sb.substring(start);
    }

    public static void main(String[] args) {
        String num1 = "123", num2 = "456";
        Main solution = new Main();
        System.out.println(solution.multiply(num1, num2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string multiply(string num1, string num2) {
    if (num1 == "0" || num2 == "0") {
        return "0";                                              // multiplying by zero is always zero
    }
    int n = num1.size(), m = num2.size();
    vector<int> result(n + m, 0);                              // one slot for every possible digit position
    for (int i = n - 1; i >= 0; i--) {
        for (int j = m - 1; j >= 0; j--) {
            int mul = (num1[i] - '0') * (num2[j] - '0');            // multiply this one pair of digits
            int p1 = i + j, p2 = i + j + 1;                         // the two positions this product can affect
            int total = mul + result[p2];
            result[p2] = total % 10;                                 // the digit that lands in this position
            result[p1] += total / 10;                                 // whatever carries into the next position
        }
    }
    string digits;
    for (int d : result) {
        digits += (char) ('0' + d);
    }
    int start = 0;
    while (start < (int) digits.size() - 1 && digits[start] == '0') {
        start++;                                                         // skip any leading zeroes
    }
    return digits.substr(start);
}

int main() {
    string num1 = "123", num2 = "456";
    cout << multiply(num1, num2) << endl;
    return 0;
}
```

### Why This Works

This works because the value of digit at position i in num1 (from the right, weighted 10 to the i) times the digit at position j in num2 (weighted 10 to the j) always contributes exactly 10 to the power of i plus j to the true product, and any single digit product that reaches 10 or more simply needs its excess carried one position further left, exactly the position i plus j formula already accounts for. Since this holds independently for every one of the n times m digit pairs, accumulating all of them into one shared result array, with carries resolved along the way, reconstructs the exact same product long multiplication produces on paper.

| Case | What Happens | Result |
|---|---|---|
| A single digit product, plus whatever already sits at position i plus j plus 1, stays below 10 | It is placed directly with no carry generated | That position is finalized correctly with no further changes needed from this step |
| A single digit product, plus whatever already sits at position i plus j plus 1, reaches 10 or more | The ones digit is kept at position i plus j plus 1, and the rest is added into position i plus j | The carry is resolved immediately, ready to combine correctly with whatever else lands at position i plus j |

> **Time and Space Complexity**
> 
> **Time:** O(n times m), a genuine complexity class improvement from exponential in the number of digits down to simply proportional to the number of digit pairs.  
> **Space:** O(n plus m), for the result array, this is the floor for this problem, since a product of that many digits must always be produced, and every pair of digits genuinely needs to be multiplied at least once.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (repeated string addition) | O(value of num2 times n) | O(n plus m), for the running total | Not applicable, a single string answer with no ordering requirement beyond the digits themselves | Correct, but exponential in num2's digit count, unusable beyond very small inputs. |
| Optimized (digit by digit multiplication with positional carries) | O(n times m) | O(n plus m), for the result array | Not applicable, a single string answer with no ordering requirement beyond the digits themselves | The correct general answer, proportional to the number of digit pairs, not the numeric value. |

---

## 11. Key Takeaways

This is the standard grade school multiplication algorithm, and its key insight is that a digit at position i and a digit at position j always combine at a fixed, predictable position in the result, letting every partial product be placed directly rather than computed and added separately. Very large number multiplication has even faster algorithms, such as Karatsuba multiplication, but those are well beyond what this problem or a typical interview setting expects.

### Common Mistakes

- Forgetting the special case where either input is "0", which should immediately return "0" rather than running through the general algorithm.
- Getting the two affected positions, i plus j and i plus j plus 1, backwards, which silently produces the wrong digit placement.
- Forgetting to strip leading zeroes from the final result array before returning it as a string.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Either input is "0" | Should short circuit to "0" directly. |
| Two single digit inputs whose product is itself two digits, like "9" times "9" | Makes sure the carry into position i plus j is handled correctly. |

### Interview Tips

This problem is explicitly designed to test digit by digit multiplication rather than relying on a built in big integer type, so proactively stating that constraint and why the position formula i plus j works is a strong way to show real understanding rather than just reciting a memorized solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"is repeated addition fast enough"**, think: no, its cost scales with num2's numeric value, which grows exponentially with its digit count, not with the digit count itself.  
> If the interviewer says **"how do you know where a digit product lands"**, think: a digit at position i times a digit at position j always contributes to positions i plus j and i plus j plus 1.  
> If the interviewer says **"how is this related to Add Binary"**, think: both avoid a native integer type by working digit by digit with explicit carries, just for a different operation.

### Interview Follow-up Questions

- Why does repeated addition's cost depend on num2's value rather than its digit count, and how does that distinction matter here?
- How would you extend this same positional digit by digit technique to handle a third factor, computing the product of three large numbers?
- Can you describe, at a high level, how Karatsuba multiplication reduces the number of single digit multiplications below n times m?
- How would you adapt this approach to also support negative numbers, given a separate sign for each input?
- How would this problem change if the inputs were given in a base other than 10, like hexadecimal strings?

### Pattern Connections

- Add Binary, whose string addition helper this problem's brute force reuses directly, and whose "avoid the native integer type" philosophy carries over unchanged.
- Add Two Numbers, the linked list digit by digit addition problem, which shares the same discipline of never assuming a value fits in one native variable.
- Any big integer arithmetic implementation, where multiplication is built from exactly this positional digit by digit technique before more advanced algorithms like Karatsuba become worthwhile.
- Pascal's Triangle style positional accumulation problems, which share the general idea of a fixed, predictable position for each independent contribution to a shared result.

> **Complexity Summary**
> 
> The repeated addition approach runs in time proportional to the actual value of num2, which grows exponentially with its digit count, using O(n plus m) space. The digit by digit multiplication approach runs in O(n times m) time, a genuine complexity class improvement, using the same O(n plus m) space for the result.

---

## 12. Final Summary

- **Pattern:** digit by digit multiplication with positional carries, the grade school long multiplication algorithm applied directly to two digit strings.
- **Core Idea:** a digit at position i in num1 times a digit at position j in num2 always contributes to exactly positions i plus j and i plus j plus 1 in the result, so every digit pair can be multiplied once and placed directly into a shared result array instead of relying on repeated addition scaled to a value that can be exponentially large.
- **Time:** O(value of num2 times n) for the brute force, exponential in num2's digit count; O(n times m) for the optimized version.
- **Space:** O(n plus m) for both versions.
- **Most Important Observation:** an approach whose cost depends on a number's value rather than its digit count looks fine on small examples but is not truly efficient.
- **Interview Difficulty:** easy to write the repeated addition version; recognizing why it is not truly efficient, and deriving the fixed digit-position formula, is what shows real understanding.
- **One line memory trick:** digit i times digit j lands at positions i plus j and i plus j plus 1, accumulate with carries, strip leading zeroes.

---

# Practice in the code editor

## Problem

Given two non-negative integers num1 and num2 represented as strings, return the product of num1 and num2, also represented as a string.

Note: You must not use any built-in BigInteger library or convert the inputs to integer directly.

Each number can have up to 200 digits, so the product can have up to 400 digits and does not fit in any built-in integer type. Compute it digit by digit, the way multiplication is done by hand: the digit at position i of num1 times the digit at position j of num2 contributes to position i + j of the result, and carries move to the left.

The result must not contain leading zeros. In particular, if either number is 0, the answer is the single digit "0".

Input format: The first line contains the string num1. The second line contains the string num2.

Output format: Print the product of num1 and num2 as a decimal string without leading zeros.

## Examples

**Example 1**

```
Input:  num1 = "123", num2 = "456"
Output: "56088"
```

123 x 456 = 123 x 400 + 123 x 50 + 123 x 6 = 49200 + 6150 + 738 = 56088.
**Example 2**

```
Input:  num1 = "2", num2 = "3"
Output: "6"
```

2 x 3 = 6.
**Example 3**

```
Input:  num1 = "0", num2 = "52"
Output: "0"
```

Anything multiplied by 0 is 0, and the result is printed as a single 0 with no extra zeros.

## Constraints

- `1 <= num1.length, num2.length <= 200`
- `num1 and num2 consist of digits only`
- `Both num1 and num2 do not contain any leading zero, except the number 0 itself`

## Hints

<details><summary>Hint 1</summary>

Think about how you multiply two numbers by hand on paper: each digit of one number multiplies against each digit of the other, and the results are added together at shifted positions.

</details>

<details><summary>Hint 2</summary>

Multiplying digit i of num1 (from the right) by digit j of num2 (from the right) contributes to positions i + j and i + j + 1 in the result array, since a single-digit times single-digit product can itself be two digits.

</details>

<details><summary>Hint 3</summary>

Use an array of size (num1.length + num2.length) to accumulate all these position-shifted contributions first, and only convert to a final digit string, handling carries, at the very end.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string num1, num2;
    cin >> num1 >> num2;

    // Write your solution here.
    // Print the product of num1 and num2 as a string. Do not convert either
    // input directly to a built-in integer type (they can be far too large).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String num1 = sc.next();
        String num2 = sc.next();

        // Write your solution here.
        // Print the product of num1 and num2 as a string. Do not convert either
        // input directly to a built-in integer type (they can be far too large).
    }
}

```

**python**

```python
def main():
    num1 = input().strip()
    num2 = input().strip()

    # Write your solution here.
    # Print the product of num1 and num2 as a string. Do not convert either
    # input directly to a built-in integer type (they can be far too large).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const num1 = data[0];
const num2 = data[1];

// Write your solution here.
// Print the product of num1 and num2 as a string. Do not convert either
// input directly to a built-in integer type (they can be far too large).

```

## Sample test cases

**Test 1**

Input:

```
2
3
```

Expected output:

```
6
```
**Test 2**

Input:

```
123
456
```

Expected output:

```
56088
```
**Test 3**

Input:

```
0
52
```

Expected output:

```
0
```

