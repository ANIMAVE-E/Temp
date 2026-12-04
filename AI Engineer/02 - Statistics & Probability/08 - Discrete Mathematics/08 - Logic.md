# Logic

*AI Engineer › Statistics & Probability › Discrete Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/logic

Propositional logic gives a precise way to combine true or false statements using operators like AND OR and NOT and it is the exact same boolean logic underlying every conditional statement filtering operation and decision boundary throughout programming and machine learning.

![Overview of logic](../images/logic/1785439733789-777373655.png)

*The core ideas this lesson connects together*

---

## 1. Propositions: Statements That Are True or False

A proposition is a statement that is either true or false never both and never neither. "It is raining" is a proposition while a question or a command is not since neither has a truth value.

```python
is_raining = True
is_sunny = False
print(is_raining, is_sunny)   # True False
```

This binary true-or-false nature is exactly what makes propositional logic so directly translatable into computer code where every boolean variable is either True or False nothing in between.

```python
print(7 > 3)           # True, "7 is greater than 3" is a proposition
print("ai" in "chai")  # True, "the text chai contains ai" is a proposition
# "Is it raining?" is a question, so it has no truth value of its own
```

---

## 2. The AND Operator

AND combines two propositions into one that is true only when both original propositions are true.

```python
print(True and True)     # True
print(True and False)    # False
print(False and False)   # False
```

> **A concrete example**
> 
> A loan application might require both a good credit score AND sufficient income if either condition fails the combined AND result is False and the application is rejected.

---

## 3. The OR Operator

OR combines two propositions into one that is true when at least one of the original propositions is true.

```python
print(True or False)    # True
print(False or False)   # False
```

This inclusive definition true when either or both are true is the standard mathematical meaning throughout logic and programming distinct from the sometimes exclusive meaning of or in casual English.

---

## 4. The NOT Operator

NOT flips a single proposition true to false or false to true.

```python
print(not True)    # False
print(not False)   # True
```

NOT is the only unary operator covered in this lesson acting on a single proposition while AND OR and implication each combine two.

---

## 5. Truth Tables

A truth table lists every possible combination of true and false inputs alongside the resulting output giving a complete exhaustive definition of a logical operator.

| A | B | A AND B | A OR B |
|---|---|---|---|
| True | True | True | True |
| True | False | False | True |
| False | True | False | True |
| False | False | False | False |

A truth table with n input propositions always has exactly 2 to the power n rows covering every possible combination of true and false values.

> **Why 2 to the n**
> 
> Two propositions give 4 rows three propositions give 8 rows since each added proposition doubles the number of true or false combinations that must be checked.

---

## 6. Implication: If Then Statements

Implication written A implies B is false only in the single case where A is true but B is false. In every other case it is considered true including when A itself is false. This often surprises newcomers. Python has no implication operator so it is written as `(not A) or B` which has exactly the same truth table.

| A | B | A implies B |
|---|---|---|
| True | True | True |
| True | False | False |
| False | True | True |
| False | False | True |

This unusual true-when-A-is-false behavior is called vacuous truth the statement makes no claim at all about B whenever its condition A never actually holds.

```python
rains = True
bring_umbrella = False
# "if rains then bring_umbrella" is False here, the one case implication forbids
is_valid = (not rains) or bring_umbrella
print(is_valid)   # False
```

---

## 7. Combining Multiple Operators

Complex logical expressions combine AND OR and NOT together. They follow fixed precedence rules much like multiplication happening before addition in arithmetic and parentheses make the intended grouping explicit.

```python
age = 25
has_license = True
can_drive_alone = age >= 18 and has_license
print(can_drive_alone)   # True
```

In Python comparisons such as age >= 18 are evaluated first then NOT then AND and finally OR. So `not a or b and c` is read as `(not a) or (b and c)`. Parentheses always override this default order.

> **Reading tip**
> 
> When in doubt about precedence add explicit parentheses a slightly longer expression that always evaluates unambiguously beats a shorter one that depends on memorized rules.

### 7.1 De Morgan's Laws

Two rules let you push a NOT inside a bracket. NOT (A AND B) is the same as (NOT A) OR (NOT B). NOT (A OR B) is the same as (NOT A) AND (NOT B). In words the NOT flips each part and also flips AND into OR or OR into AND. These are called De Morgan's laws.

```python
from itertools import product

for a, b in product([True, False], repeat=2):
    law_1 = (not (a and b)) == ((not a) or (not b))
    law_2 = (not (a or b)) == ((not a) and (not b))
    print(a, b, law_1, law_2)
# True True True True
# True False True True
# False True True True
# False False True True
```

Checking every row of the truth table proves both laws hold for all inputs. They are useful when rewriting a filter. "Not (premium user and active)" becomes "free user or inactive" which is often easier to read and to index in a database query.

---

## 8. Predicate Logic: Quantifiers

Predicate logic extends propositional logic with quantifiers for all meaning a statement holds for every element in a set and there exists meaning at least one element in a set satisfies the statement letting logical claims be made about entire collections rather than single fixed statements.

```python
numbers = [2, 4, 6, 8]
all_even = all(n % 2 == 0 for n in numbers)   # for all: is every one of them even
any_even = any(n % 2 == 0 for n in numbers)   # there exists: is at least one even
print(all_even, any_even)   # True True
```

The for all and there exists quantifiers are written with the symbols ∀ (an upside down A) and ∃ (a backwards E) in formal mathematical notation. Plain English or code equivalents work just as well for practical purposes.

The all and any builtin functions in Python are a direct practical implementation of the for all and there exists quantifiers applied to any iterable collection of boolean conditions.

---

## 9. Boolean Logic in Conditional Code

Every if statement in any programming language is fundamentally evaluating a proposition true or false and branching execution based on the result making boolean logic the literal foundation of conditional program behavior.

```python
age = 16
has_license = False

if age >= 18 and has_license:
    print("can drive alone")
else:
    print("cannot drive alone")
# cannot drive alone
```

Nested if-elif-else chains are really just a structured way of testing a sequence of propositions in order executing the first block whose condition evaluates to True.

> **Short-circuit evaluation**
> 
> Python stops evaluating an AND expression as soon as it hits a False and stops an OR expression as soon as it hits a True since the final result is already determined this is called short-circuit evaluation.

---

## 10. Boolean Masks in Data Filtering

Filtering a dataset with a condition like age greater than 18 produces a boolean mask an array of True and False values one per row that pandas and numpy use directly to select only the rows where the condition holds.

```python
import pandas as pd

df = pd.DataFrame({"age": [15, 22, 30, 17]})
mask = df["age"] >= 18
print(mask.tolist())   # [False, True, True, False]
print(df[mask])
#    age
# 1   22
# 2   30
```

Multiple masks are combined with `&` for AND `|` for OR and `~` for NOT. Each condition must sit inside its own parentheses because these symbols bind more tightly than comparisons. The Python keywords and or and not do not work on a whole column and raise an error.

```python
import pandas as pd

df = pd.DataFrame({"age": [15, 22, 30, 17]})
adults_under_25 = df[(df["age"] >= 18) & (df["age"] < 25)]
print(adults_under_25)
#    age
# 1   22

try:
    df[df["age"] >= 18 and df["age"] < 25]
except ValueError as e:
    print("ValueError:", e)
# ValueError: The truth value of a Series is ambiguous. Use a.empty, a.item(), a.any() or a.all().
```

Every row of a boolean mask lines up positionally with the corresponding row of the original dataframe that is exactly what allows it to be used directly as a row selector.

---

## 11. Logic in Decision Trees

Every split in a decision tree is a boolean condition a feature value compared against a threshold and the tree structure itself is a nested chain of AND-combined logical conditions leading to each final leaf prediction.

Reading a full decision tree path from root to leaf is equivalent to reading one long AND-combined logical statement describing exactly which conditions a data point satisfied to reach that particular prediction.

```python
from sklearn.datasets import load_iris
from sklearn.tree import DecisionTreeClassifier, export_text

iris = load_iris()
tree = DecisionTreeClassifier(max_depth=2, random_state=0).fit(iris.data, iris.target)
print(export_text(tree, feature_names=["sepal_len", "sepal_wid", "petal_len", "petal_wid"]))
# |--- petal_wid <= 0.80
# |   |--- class: 0
# |--- petal_wid >  0.80
# |   |--- petal_wid <= 1.75
# |   |   |--- class: 1
# |   |--- petal_wid >  1.75
# |   |   |--- class: 2
```

Reading the printed tree as logic the rule for class 2 is (petal_wid > 0.80) AND (petal_wid > 1.75). The rule for class 1 is (petal_wid > 0.80) AND (petal_wid <= 1.75). Every leaf is one AND chain and the whole tree is the OR of all chains that end in the same class.

---

## 12. XOR: Exclusive Or

XOR exclusive or is true when exactly one of two propositions is true but false when both are true or both are false distinct from ordinary OR which allows both to be true.

```python
def xor(a, b):
    return (a or b) and not (a and b)

print(xor(True, False))   # True
print(xor(True, True))    # False, unlike ordinary OR
```

XOR has a famous place in machine learning history. Marvin Minsky and Seymour Papert pointed out in their 1969 book Perceptrons that a single layer perceptron cannot learn XOR because no single straight line separates its True and False points. A network with one hidden layer can learn it which is part of the case for multi layer neural networks.

```python
# XOR via the caret operator on booleans
print(True ^ False)   # True
print(True ^ True)    # False
print(True != False)  # True, for booleans != gives the same result as XOR
```

---

## 13. A Worked Example

Evaluate the compound proposition (A OR B) AND (NOT C) for A = True B = False C = True.

```python
A, B, C = True, False, True
result = (A or B) and (not C)
print(result)   # False, since NOT C is False
```

Working through a compound expression like this one step by step innermost parentheses first is the most reliable way to avoid an operator precedence mistake.

> **Step by step**
> 
> A or B evaluates to True first since A is True then not C evaluates to False since C is True and finally True and False evaluates to the final answer False.

---

## 14. Common Mistakes

- Confusing implication direction A implies B is not the same statement as B implies A they can have different truth values.
- Forgetting operator precedence writing an ambiguous expression without parentheses that gets evaluated differently than intended.
- Misreading a false implication forgetting that A implies B is considered true whenever A itself is false regardless of B.
- Confusing the logical AND and OR with everyday English usage where or sometimes means exclusive or only one rather than the inclusive or logic normally uses.

A fifth common mistake is treating a predicate logic quantifier claim as proven by checking only one or a few examples a for all claim requires every single case to hold not just the ones that were checked.

---

## 15. Practice: Build a Truth Table

Build the truth table for the expression NOT (A AND B) by hand then verify it in code against every combination of True and False for A and B.

```python
for a in [True, False]:
    for b in [True, False]:
        print(a, b, not (a and b))
# True True False
# True False True
# False True True
# False False True
```

Only the first row is False which matches De Morgan's law from section 7.1 since NOT (A AND B) equals (NOT A) OR (NOT B). This expression is also called NAND and it is special because every other logical operator can be built from NAND alone.

Extending this same practice pattern to expressions with three propositions instead of two is a natural next exercise once the two-proposition case feels automatic.

---

## Key Takeaway

Propositional logic combines true or false statements using AND OR and NOT fully defined by truth tables while predicate logic extends this with quantifiers to make claims about entire collections. This exact boolean framework underlies every conditional statement data filter and decision tree split used throughout applied programming and machine learning.

This lesson closes the Discrete Mathematics module which covered sets relations functions graphs counting and now logic. The next module Similarity and Distance Metrics starts with Minkowski Distance and moves from true or false reasoning to measuring how close two data points are.

XOR from section 12 is a small but historically significant example of the limits of simple linear models and it directly motivated the more expressive architectures covered throughout the rest of an applied AI curriculum.

Short-circuit evaluation covered in the conditional code section is also a useful performance detail placing the cheaper or more likely to fail condition first in an AND chain can skip unnecessary work entirely.

