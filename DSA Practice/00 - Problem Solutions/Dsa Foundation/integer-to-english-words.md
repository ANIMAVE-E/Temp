# Integer to English Words

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: math, strings · Category: Dsa Foundation

> Brute force to optimized: four separately duplicated group-conversion blocks versus one reusable three-digit helper called for every group.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/integer-to-english-words  
Code editor: https://algorithmxlr8.io/solve-dsa/integer-to-english-words

## 1. Problem Statement

**Problem Summary:** Given a non negative integer num, convert it into its English words representation, exactly the way it would be read aloud.

![](../images/integer-to-english-words/1784796405382-568994478.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given num, produce the English words that would be spoken aloud for that number, grouped in the usual thousand, million, and billion scale words. |
| Input | num, a non negative integer. |
| Output | A single string, the English words representation of num. |
| Constraints | 0 <= num <= 2^31 minus 1, so at most a ten digit number, up to the billions. |
| Requirements | This is a pure formatting computation with a single string output; the input size never grows beyond a small, fixed number of digits, so this problem has no real asymptotic complexity to optimize. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Duplicated logic extraction, recognizing that four separately written blocks of conversion logic are actually the exact same rule, and factoring it into a single reusable helper. |
| Difficulty | Advanced |
| Tags | Math, Strings |
| Interview Focus | Recognizing that this problem has no growing input size to optimize asymptotically, and that the real skill being tested is spotting repeated logic and factoring it out, a maintainability improvement rather than a speed one. |

---

## 3. Understand the Problem

Given a non negative integer **num**, convert it into its English words representation, exactly the way it would be read aloud.

> **Analogy: Reading a Long Number Aloud in Chunks**
> 
> This is exactly how a long number is read aloud, broken into chunks of three digits at a time, from the largest chunk down to the smallest, announcing "thousand", "million", or "billion" after each chunk that needs it. The way any single chunk of three digits is read never changes, whether it happens to be the billions chunk or the very last one.

![](../images/integer-to-english-words/1784657492156-623115346.png)

*Split the number into groups of three digits, convert each the same way, and attach a scale word*

---

## 4. Understand with Examples

### Example: num = 123

123 is **"One Hundred Twenty Three"**.

### Example: num = 12345

12345 is **"Twelve Thousand Three Hundred Forty Five"**.

### Edge case: num = 0

Zero is simply **"Zero"**, its own special case.

---

## 5. How Should We Think?

Unlike most problems on this sheet, it is worth first asking whether there is even an asymptotic complexity to chase here at all.

> 💡 **How Should We Think?**
> 
> Observation 1: The input is always at most ten digits long, so there is no growing input size here, and therefore no complexity class to improve, every version of this solution already runs in constant time.  
>   
> Observation 2: The real problem with a first attempt is not speed, it is that the exact same three digit group conversion rule, hundred, ten, one, ends up written out four separate times, once for billions, once for millions, once for thousands, and once for the final group, a maintenance and correctness risk rather than a performance one.  
>   
> Observation 3: Testing this against num equal to 12345 confirms it, whichever group is being converted, thousands or the final group, the exact same hundred-ten-one rule applies, only the group's value and its scale word differ.  
>   
> Observation 4: Since the conversion rule itself never depends on which group is being converted, it can be extracted into a single reusable helper, called once per non zero group, replacing four duplicated blocks with one that only ever needs to be tested a single time.

That reframing, this is a code duplication problem wearing a math problem's clothing, is what turns "optimize this" from a speed question into a maintainability one.

---

## 6. Brute Force Solution

Split the number directly into its billions, millions, thousands, and final three digit group. Then convert each of those four groups into words using its own separately written block of hundred, ten, and one digit logic.

### Step by step algorithm

- If the number is zero, return "Zero" immediately.
- Extract the billions, millions, thousands, and final group using division and modulo.
- For each of the four groups, if it is non zero, convert it to words using an inline block of logic, and append the group's scale word if it has one.
- Join every non empty piece together with spaces.

![](../images/integer-to-english-words/1784657494458-582974895.png)

*Brute force flow: convert each of the four fixed groups using its own separate inline logic*

**python**

```python
ONES = ["", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten",
        "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen"]
TENS = ["", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety"]

def number_to_words(num):
    if num == 0:
        return "Zero"
    billions = num // 1_000_000_000
    millions = (num // 1_000_000) % 1000
    thousands = (num // 1000) % 1000
    ones_group = num % 1000
    words = []

    if billions > 0:                              # convert the billions group, inline
        wb = []
        if billions >= 100:
            wb.append(ONES[billions // 100]); wb.append("Hundred"); billions %= 100
        if billions >= 20:
            wb.append(TENS[billions // 10]); billions %= 10
        if billions > 0:
            wb.append(ONES[billions])
        words.append(" ".join(wb))
        words.append("Billion")

    if millions > 0:                              # convert the millions group, inline, same logic repeated
        wm = []
        if millions >= 100:
            wm.append(ONES[millions // 100]); wm.append("Hundred"); millions %= 100
        if millions >= 20:
            wm.append(TENS[millions // 10]); millions %= 10
        if millions > 0:
            wm.append(ONES[millions])
        words.append(" ".join(wm))
        words.append("Million")

    if thousands > 0:                             # convert the thousands group, inline, same logic again
        wt = []
        if thousands >= 100:
            wt.append(ONES[thousands // 100]); wt.append("Hundred"); thousands %= 100
        if thousands >= 20:
            wt.append(TENS[thousands // 10]); thousands %= 10
        if thousands > 0:
            wt.append(ONES[thousands])
        words.append(" ".join(wt))
        words.append("Thousand")

    if ones_group > 0:                            # convert the final group, inline, same logic a fourth time
        wo = []
        if ones_group >= 100:
            wo.append(ONES[ones_group // 100]); wo.append("Hundred"); ones_group %= 100
        if ones_group >= 20:
            wo.append(TENS[ones_group // 10]); ones_group %= 10
        if ones_group > 0:
            wo.append(ONES[ones_group])
        words.append(" ".join(wo))

    return " ".join(words)


if __name__ == "__main__":
    num = 12345
    print(number_to_words(num))
```

**java**

```java
import java.util.*;

public class Main {
    String[] ONES = {"", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten",
        "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen"};
    String[] TENS = {"", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety"};

    String numberToWords(int num) {
        if (num == 0) {
            return "Zero";
        }
        int billions = num / 1_000_000_000;
        int millions = (num / 1_000_000) % 1000;
        int thousands = (num / 1000) % 1000;
        int onesGroup = num % 1000;
        List<String> words = new ArrayList<>();

        if (billions > 0) {                              // convert the billions group, inline
            List<String> wb = new ArrayList<>();
            if (billions >= 100) { wb.add(ONES[billions / 100]); wb.add("Hundred"); billions %= 100; }
            if (billions >= 20) { wb.add(TENS[billions / 10]); billions %= 10; }
            if (billions > 0) { wb.add(ONES[billions]); }
            words.add(String.join(" ", wb));
            words.add("Billion");
        }
        if (millions > 0) {                              // convert the millions group, inline, same logic repeated
            List<String> wm = new ArrayList<>();
            if (millions >= 100) { wm.add(ONES[millions / 100]); wm.add("Hundred"); millions %= 100; }
            if (millions >= 20) { wm.add(TENS[millions / 10]); millions %= 10; }
            if (millions > 0) { wm.add(ONES[millions]); }
            words.add(String.join(" ", wm));
            words.add("Million");
        }
        if (thousands > 0) {                             // convert the thousands group, inline, same logic again
            List<String> wt = new ArrayList<>();
            if (thousands >= 100) { wt.add(ONES[thousands / 100]); wt.add("Hundred"); thousands %= 100; }
            if (thousands >= 20) { wt.add(TENS[thousands / 10]); thousands %= 10; }
            if (thousands > 0) { wt.add(ONES[thousands]); }
            words.add(String.join(" ", wt));
            words.add("Thousand");
        }
        if (onesGroup > 0) {                             // convert the final group, inline, same logic a fourth time
            List<String> wo = new ArrayList<>();
            if (onesGroup >= 100) { wo.add(ONES[onesGroup / 100]); wo.add("Hundred"); onesGroup %= 100; }
            if (onesGroup >= 20) { wo.add(TENS[onesGroup / 10]); onesGroup %= 10; }
            if (onesGroup > 0) { wo.add(ONES[onesGroup]); }
            words.add(String.join(" ", wo));
        }
        return String.join(" ", words);
    }

    public static void main(String[] args) {
        int num = 12345;
        Main solution = new Main();
        System.out.println(solution.numberToWords(num));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> ONES = {"", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten",
    "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen"};
vector<string> TENS = {"", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety"};

string joinWords(vector<string>& parts) {
    string result;
    for (int i = 0; i < (int) parts.size(); i++) {
        if (i > 0) result += " ";
        result += parts[i];
    }
    return result;
}

string numberToWords(long long num) {
    if (num == 0) {
        return "Zero";
    }
    long long billions = num / 1000000000;
    long long millions = (num / 1000000) % 1000;
    long long thousands = (num / 1000) % 1000;
    long long onesGroup = num % 1000;
    vector<string> words;

    if (billions > 0) {                                // convert the billions group, inline
        vector<string> wb;
        if (billions >= 100) { wb.push_back(ONES[billions / 100]); wb.push_back("Hundred"); billions %= 100; }
        if (billions >= 20) { wb.push_back(TENS[billions / 10]); billions %= 10; }
        if (billions > 0) { wb.push_back(ONES[billions]); }
        words.push_back(joinWords(wb));
        words.push_back("Billion");
    }
    if (millions > 0) {                                // convert the millions group, inline, same logic repeated
        vector<string> wm;
        if (millions >= 100) { wm.push_back(ONES[millions / 100]); wm.push_back("Hundred"); millions %= 100; }
        if (millions >= 20) { wm.push_back(TENS[millions / 10]); millions %= 10; }
        if (millions > 0) { wm.push_back(ONES[millions]); }
        words.push_back(joinWords(wm));
        words.push_back("Million");
    }
    if (thousands > 0) {                               // convert the thousands group, inline, same logic again
        vector<string> wt;
        if (thousands >= 100) { wt.push_back(ONES[thousands / 100]); wt.push_back("Hundred"); thousands %= 100; }
        if (thousands >= 20) { wt.push_back(TENS[thousands / 10]); thousands %= 10; }
        if (thousands > 0) { wt.push_back(ONES[thousands]); }
        words.push_back(joinWords(wt));
        words.push_back("Thousand");
    }
    if (onesGroup > 0) {                               // convert the final group, inline, same logic a fourth time
        vector<string> wo;
        if (onesGroup >= 100) { wo.push_back(ONES[onesGroup / 100]); wo.push_back("Hundred"); onesGroup %= 100; }
        if (onesGroup >= 20) { wo.push_back(TENS[onesGroup / 10]); onesGroup %= 10; }
        if (onesGroup > 0) { wo.push_back(ONES[onesGroup]); }
        words.push_back(joinWords(wo));
    }
    return joinWords(words);
}

int main() {
    long long num = 12345;
    cout << numberToWords(num) << endl;
    return 0;
}
```

### Dry run for num = 12345

| Group | Value | Converted using |
|---|---|---|
| Billions | 0 | skipped entirely |
| Millions | 0 | skipped entirely |
| Thousands | 12 | the third copy of the inline logic, gives "Twelve" |
| Final group | 345 | the fourth copy of the inline logic, gives "Three Hundred Forty Five" |

---

## 7. Analyze the Brute Force

This is correct, since every one of the four possible groups is genuinely converted using the same hundred, ten, and one digit rules, just written out separately each time.

> **Time and Space Complexity**
> 
> **Time:** O(1), since the number of digits is always bounded by a small constant, there is no growing input size here to speak of.  
> **Space:** O(1) beyond the output string. This problem is not really about asymptotic complexity, since the input size never grows, it is about how the solution is structured.

**Limitation:** the exact same hundred, ten, and one digit conversion logic is written out four separate times, once for each group. That is a real maintenance risk, a bug fixed in one copy could easily be forgotten in the other three. Since every group is converted using identical rules, that logic only needs to be written once, as a single reusable helper called for every group in turn.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the four inline blocks work but are risky: they are copy pasted from each other, so any future bug fix or edge case correction has to be remembered and applied in all four places, not just one.  
>   
> What is genuinely different about the "optimization" here compared to most problems on this sheet: there is no speed to gain, the number of operations is already bounded by a small constant, the improvement is entirely about reducing duplicated logic.  
>   
> What stays true across every group: the exact same hundred-ten-one conversion rule applies no matter which group, billions, millions, thousands, or the final group, is being converted.  
>   
> Can that rule be factored out completely: yes, a single helper that converts any value from 0 to 999 into words handles every group identically, with only the group's own value and scale word varying from call to call.  
>   
> The core idea: write the three digit conversion rule exactly once, as a reusable helper, then peel the number into groups of three digits and call that one helper for each non zero group.

Write one helper function that converts any number from 0 to 999 into words. Then repeatedly peel off the last three digits of the input, call that single helper on each group, and attach the appropriate scale word, "Thousand", "Million", or "Billion", based on that group's position.

---

## 9. Optimized Solution

Peel the number into groups of three digits, and call one shared helper on every non zero group, attaching the correct scale word based on that group's position.

### Dry run for num = 12345

| Group position i | Group value | Helper result | After attaching a scale word |
|---|---|---|---|
| 1 (thousands) | 12 | "Twelve" | "Twelve Thousand" |
| 0 (final group) | 345 | "Three Hundred Forty Five" | "Three Hundred Forty Five" (no scale word needed) |

Joining these together in order gives **"Twelve Thousand Three Hundred Forty Five"**, the same result as before, using a single reusable helper instead of four separate copies.

![](../images/integer-to-english-words/1784657496425-581027581.png)

*Optimized flow: peel off one group at a time and send every group through the same helper*

**python**

```python
ONES = ["", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten",
        "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen"]
TENS = ["", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety"]
SCALES = ["", "Thousand", "Million", "Billion"]

def three_digits_to_words(n):                      # the one reusable helper, used for every group
    parts = []
    if n >= 100:
        parts.append(ONES[n // 100])
        parts.append("Hundred")
        n %= 100
    if n >= 20:
        parts.append(TENS[n // 10])
        n %= 10
    if n > 0:
        parts.append(ONES[n])
    return " ".join(parts)

def number_to_words(num):
    if num == 0:
        return "Zero"
    groups = []
    while num > 0:
        groups.append(num % 1000)                     # peel off the next group of three digits
        num //= 1000
    words = []
    for i in range(len(groups) - 1, -1, -1):           # walk from the most significant group down
        if groups[i] == 0:
            continue
        group_words = three_digits_to_words(groups[i])   # call the same helper for every group
        if SCALES[i]:
            group_words += " " + SCALES[i]
        words.append(group_words)
    return " ".join(words)


if __name__ == "__main__":
    num = 12345
    print(number_to_words(num))
```

**java**

```java
import java.util.*;

public class Main {
    String[] ONES = {"", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten",
        "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen"};
    String[] TENS = {"", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety"};
    String[] SCALES = {"", "Thousand", "Million", "Billion"};

    String threeDigitsToWords(int n) {                     // the one reusable helper, used for every group
        List<String> parts = new ArrayList<>();
        if (n >= 100) {
            parts.add(ONES[n / 100]);
            parts.add("Hundred");
            n %= 100;
        }
        if (n >= 20) {
            parts.add(TENS[n / 10]);
            n %= 10;
        }
        if (n > 0) {
            parts.add(ONES[n]);
        }
        return String.join(" ", parts);
    }

    String numberToWords(int num) {
        if (num == 0) {
            return "Zero";
        }
        List<Integer> groups = new ArrayList<>();
        while (num > 0) {
            groups.add(num % 1000);                           // peel off the next group of three digits
            num /= 1000;
        }
        List<String> words = new ArrayList<>();
        for (int i = groups.size() - 1; i >= 0; i--) {         // walk from the most significant group down
            if (groups.get(i) == 0) {
                continue;
            }
            String groupWords = threeDigitsToWords(groups.get(i));  // call the same helper for every group
            if (!SCALES[i].isEmpty()) {
                groupWords += " " + SCALES[i];
            }
            words.add(groupWords);
        }
        return String.join(" ", words);
    }

    public static void main(String[] args) {
        int num = 12345;
        Main solution = new Main();
        System.out.println(solution.numberToWords(num));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> ONES = {"", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten",
    "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen"};
vector<string> TENS = {"", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety"};
vector<string> SCALES = {"", "Thousand", "Million", "Billion"};

string threeDigitsToWords(int n) {                        // the one reusable helper, used for every group
    vector<string> parts;
    if (n >= 100) {
        parts.push_back(ONES[n / 100]);
        parts.push_back("Hundred");
        n %= 100;
    }
    if (n >= 20) {
        parts.push_back(TENS[n / 10]);
        n %= 10;
    }
    if (n > 0) {
        parts.push_back(ONES[n]);
    }
    string result;
    for (int i = 0; i < (int) parts.size(); i++) {
        if (i > 0) result += " ";
        result += parts[i];
    }
    return result;
}

string numberToWords(int num) {
    if (num == 0) {
        return "Zero";
    }
    vector<int> groups;
    while (num > 0) {
        groups.push_back(num % 1000);                        // peel off the next group of three digits
        num /= 1000;
    }
    vector<string> words;
    for (int i = (int) groups.size() - 1; i >= 0; i--) {      // walk from the most significant group down
        if (groups[i] == 0) {
            continue;
        }
        string groupWords = threeDigitsToWords(groups[i]);       // call the same helper for every group
        if (!SCALES[i].empty()) {
            groupWords += " " + SCALES[i];
        }
        words.push_back(groupWords);
    }
    string result;
    for (int i = 0; i < (int) words.size(); i++) {
        if (i > 0) result += " ";
        result += words[i];
    }
    return result;
}

int main() {
    int num = 12345;
    cout << numberToWords(num) << endl;
    return 0;
}
```

### Why This Works

This works because the three digit conversion rule is a pure function of the group's own value alone, it never depends on which position that group occupies; the position only ever affects which scale word gets appended afterward. Separating "how to convert a group" from "which scale word this group needs" means one correctly written and tested helper can safely serve every group, no matter how many of them there are.

| Case | What Happens | Result |
|---|---|---|
| A group's value is 0 | It is skipped entirely, contributing no words and no scale word | Prevents incorrect phrases like "Zero Thousand" from ever appearing |
| A group's value is non zero | The shared helper converts it to words, then the position-appropriate scale word is appended if there is one | Every group, regardless of position, is converted with the exact same tested logic |

> **Time and Space Complexity**
> 
> **Time:** O(1), the same order as the brute force, since the number of digits is still bounded by a constant.  
> **Space:** O(1) beyond the output string. The real improvement here is not in speed, it is that one well tested helper function replaces four duplicated blocks of logic, removing an entire category of copy paste mistakes.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (four separately duplicated inline blocks) | O(1) | O(1) beyond the output | Not applicable, a single string answer built group by group, most significant first | Correct, but a real maintenance risk from four copies of the same logic. |
| Optimized (one reusable three digit helper) | O(1) | O(1) beyond the output | Not applicable, a single string answer built group by group, most significant first | The stronger answer, same performance, far safer and easier to maintain. |

---

## 11. Key Takeaways

Not every problem is about finding a faster algorithm, some are about recognizing that the same piece of logic is being repeated and factoring it out into one place. This problem is a clean example of that, the billions, millions, thousands, and final groups are all converted by the exact same rule, and writing that rule once is both shorter and safer than writing it four times.

### Common Mistakes

- Forgetting that a group is only converted, and its scale word only attached, when that group is non zero, otherwise phrases like "Zero Thousand" would incorrectly appear.
- Getting the boundary between the tens words and the teen words wrong, values from ten through nineteen have their own irregular names rather than following the usual tens plus ones pattern.
- Leaving extra spaces in the final result when a group contributes no words at all.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| num = 0 | Handled as its own special case, "Zero". |
| A number made up entirely of one non zero group surrounded by zero groups, like one million exactly | Should not print any extra "Zero" words for the empty groups. |

### Interview Tips

Pointing out early that this problem has no real asymptotic complexity to optimize, since the input size never grows, and that the real skill being tested is recognizing repeated logic and factoring it into a single helper, shows a clear understanding of what this problem is actually asking.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you make this faster"**, think: there is no growing input here, the number of digits is already bounded by a constant, so speed is not the axis to improve.  
> If the interviewer says **"can you clean this up"**, think: the four group conversions are identical logic, extract one reusable helper.  
> If the interviewer says **"what about the teens"**, think: ten through nineteen are irregular names, they must be listed explicitly rather than derived from a tens-plus-ones formula.

### Interview Follow-up Questions

- Why does this problem have no meaningful asymptotic complexity to optimize, unlike most problems on this sheet?
- How would you extend this same three digit helper to also support negative numbers?
- Can you write the reverse function, parsing English number words back into an integer?
- How would you adapt this approach to support ordinal words instead, like "First" and "Twenty Third", instead of cardinal numbers?
- How would you generalize this to languages with different grouping rules, such as grouping by four digits instead of three?

### Pattern Connections

- Any problem where the true improvement is recognizing duplicated logic and factoring it into a single helper, rather than finding a faster algorithm.
- Excel Sheet Column Number and Reverse Integer, which share this category's broader theme of careful digit-by-digit construction, though those two do have genuine complexity improvements available.
- Roman to Integer and similar lookup-table-driven formatting problems, which also rely on a small set of hardcoded, irregular names rather than a purely arithmetic formula.
- Any large codebase refactor where the first step is noticing several near identical blocks of logic before consolidating them into one.

> **Complexity Summary**
> 
> Both approaches run in O(1) time and O(1) space beyond the output, since the number of digits is always bounded by a small constant. The real difference is not speed, it is that the optimized version replaces four duplicated blocks of conversion logic with a single reusable helper function, reused for every group.

---

## 12. Final Summary

- **Pattern:** duplicated logic extraction, recognizing that four separately written blocks of conversion logic are actually the exact same rule, and factoring it into a single reusable helper.
- **Core Idea:** the hundred-ten-one conversion rule is identical for every group regardless of its position, so it can be written once as a shared helper and called for every non zero group, with only the scale word varying by position.
- **Time:** O(1) for both versions, since the input is always bounded by a small, fixed number of digits.
- **Space:** O(1) beyond the output string for both versions.
- **Most Important Observation:** not every "optimize this" question is about speed, some are about recognizing and removing duplicated logic to reduce maintenance risk.
- **Interview Difficulty:** easy to produce a correct but duplicated brute force; explicitly naming that this is a code quality improvement, not a speed one, and then factoring out the shared helper is what shows real understanding.
- **One line memory trick:** one helper converts any group from 0 to 999 the same way, only the scale word depends on position.

---

# Practice in the code editor

## Problem

Convert a non-negative integer num to its English words representation.

Rules for the words:
- Group the number into chunks of three digits from the right: ones, Thousand, Million and Billion. Each nonzero chunk is written as its words followed by its scale word (no scale word for the lowest chunk), and chunks that are 0 are skipped entirely.
- A chunk is written as Hundred words (for example One Hundred), then the tens and ones part. Numbers from 1 to 19 have their own words (One ... Nineteen), and 20 to 99 use a tens word (Twenty, Thirty, Forty, Fifty, Sixty, Seventy, Eighty, Ninety) followed by a ones word if the last digit is not 0.
- Every word starts with a capital letter, words are separated by single spaces, and there are no hyphens, no commas and no word "and".
- The number 0 is written as Zero.

Input format: a single integer num.

Output format: print the English words representation of num on one line.

## Examples

**Example 1**

```
Input:  num = 123
Output: "One Hundred Twenty Three"
```

123 is one hundred, plus twenty three.
**Example 2**

```
Input:  num = 12345
Output: "Twelve Thousand Three Hundred Forty Five"
```

The chunks are 12 (Thousand) and 345, giving Twelve Thousand, then Three Hundred Forty Five.
**Example 3**

```
Input:  num = 1234567
Output: "One Million Two Hundred Thirty Four Thousand Five Hundred Sixty Seven"
```

The chunks are 1 (Million), 234 (Thousand) and 567.

## Constraints

- `0 <= num <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Break the number into groups of three digits each, from the right: ones, thousands, millions, billions.

</details>

<details><summary>Hint 2</summary>

Every group of three digits (0 through 999) can be converted to words using the exact same logic every time, since the only thing that changes between groups is which scale word (thousand, million, billion) gets appended.

</details>

<details><summary>Hint 3</summary>

Watch for duplicated logic: converting a 1-2 digit number and converting the last two digits of a 3-digit number use the exact same rules, so factor that into one reusable helper instead of writing it multiple times.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long num;
    cin >> num;

    // Write your solution here.
    // Print num as its English words representation.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long num = sc.nextLong();

        // Write your solution here.
        // Print num as its English words representation.
    }
}

```

**python**

```python
def main():
    num = int(input())

    # Write your solution here.
    # Print num as its English words representation.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const num = parseInt(data[0]);

// Write your solution here.
// Print num as its English words representation.

```

## Sample test cases

**Test 1**

Input:

```
123
```

Expected output:

```
One Hundred Twenty Three
```
**Test 2**

Input:

```
12345
```

Expected output:

```
Twelve Thousand Three Hundred Forty Five
```
**Test 3**

Input:

```
1234567
```

Expected output:

```
One Million Two Hundred Thirty Four Thousand Five Hundred Sixty Seven
```

