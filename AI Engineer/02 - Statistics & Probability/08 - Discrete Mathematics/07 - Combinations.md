# Combinations

*AI Engineer › Statistics & Probability › Discrete Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/combinations

A combination is an unordered selection of items where choosing A B C counts as exactly the same result as choosing C B A unlike a permutation where order matters. This distinction order matters or not determines which of the two closely related counting formulas actually applies to a given problem.

![Overview of combinations](../images/combinations/1785439733789-154190692.png)

*The core ideas this lesson connects together*

---

## 1. What a Combination Is

A combination selects a subset of items without regard to order choosing the group {A B C} is identical to choosing {C B A} both represent the exact same selection.

```python
from itertools import combinations

result = list(combinations(["A", "B", "C", "D"], 2))
print(len(result))   # 6
print(result)
# [('A', 'B'), ('A', 'C'), ('A', 'D'), ('B', 'C'), ('B', 'D'), ('C', 'D')]
```

This order-independence is precisely what separates a combination from a permutation and recognizing which property a real problem actually has is the key first step in choosing the correct formula.

A useful shorthand for remembering the distinction if rearranging the same chosen items would count as a different answer use permutations if it would not use combinations.

Confirming this rule on a tiny easy to list example such as choosing 2 letters from a 3 letter set builds confidence before applying the formula to larger harder to enumerate problems.

---

## 2. The n Choose r Formula

The number of ways to choose r items from n ignoring order is written n choose r computed as `n factorial divided by (r factorial times (n minus r) factorial)`.

```python
import math
def n_choose_r(n, r):
    return math.factorial(n) // (math.factorial(r) * math.factorial(n - r))

print(n_choose_r(4, 2))   # 6, matching the 6 unordered pairs from 4 letters
```

> **A concrete example**
> 
> Choosing 2 items from a set of 4 gives 4 factorial divided by 2 factorial times 2 factorial that simplifies to 24 divided by 4 exactly 6 matching every listed unordered pair directly.

This notation n choose r is read aloud exactly that way and is also written as C(n r) or nCr in textbooks and papers. Python 3.8 and later ship the formula as `math.comb(n, r)` so the later examples in this lesson use that built in function directly.

This same formula reappears throughout probability theory as well particularly in computing binomial probabilities where the number of ways an event can occur a certain number of times matters directly.

---

## 3. Deriving Combinations from Permutations

The n permute r formula from the permutations lesson counts every ordered arrangement of r items but since each unordered group of r items can itself be arranged in r factorial different orders dividing n permute r by r factorial removes that duplicate counting giving exactly the combinations formula.

```python
import math

def n_permute_r(n, r):
    return math.factorial(n) // math.factorial(n - r)

print(n_permute_r(4, 2))                        # 12 ordered pairs
print(n_permute_r(4, 2) // math.factorial(2))   # 6, matching n_choose_r(4, 2) exactly
```

This derivation is worth remembering directly rather than memorizing the combinations formula separately it can always be rebuilt on the spot from the permutations formula whenever needed.

Every combinations formula problem can in principle be solved by first counting permutations and then dividing by the redundant orderings though in practice it is faster to apply the combinations formula directly.

Seeing this derivation once tends to make the combinations formula feel far less arbitrary than simply memorizing it as a standalone rule.

---

## 4. A Worked Example: Choosing a Committee

From a group of 10 people how many different 3-person committees can be formed where the order people are selected in does not matter?

```python
from math import comb, perm

print(comb(10, 3))   # 120 possible committees
print(perm(10, 3))   # 720 if the 3 seats were different roles
```

If instead the problem had asked for a specific president secretary and treasurer role assignment order would matter and the permutation formula not this combination formula would be the correct one to use.

The ordered count for the same numbers is 10 times 9 times 8 that is 720. Each committee of 3 people can be ordered in 3 factorial that is 6 ways and 720 divided by 6 gives back exactly 120. That factor of 6 is the duplicate counting the combinations formula removes.

Committee selection is one of the most classic textbook examples specifically because it makes the order-independence property so intuitive a committee membership list does not care what order the members were chosen in.

---

## 5. Symmetry: n Choose r Equals n Choose (n minus r)

Choosing r items to include is mathematically identical to choosing n minus r items to leave out so n choose r always equals n choose (n minus r) a useful symmetry for simplifying calculations.

```python
from math import comb

print(comb(10, 3))   # 120
print(comb(10, 7))   # also 120
```

This symmetry can meaningfully simplify hand calculations choosing 7 out of 10 committee members is exactly as many ways as choosing which 3 to leave out instead.

This property also gives a quick sanity check if a calculated n choose r value does not match its mirrored n choose (n minus r) counterpart an arithmetic mistake has likely been made somewhere.

Applying this shortcut whenever r is closer to n than to 0 keeps the factorial values involved as small and manageable as possible.

---

## 6. Pascal's Triangle

Pascal triangle arranges the n choose r values in a triangular grid where each entry equals the sum of the two entries directly above it giving a fast way to compute combination values without factorials for small n.

```python
from math import comb

def pascals_triangle_row(n):
    return [comb(n, r) for r in range(n + 1)]

for n in range(5):
    print(pascals_triangle_row(n))
# [1]
# [1, 1]
# [1, 2, 1]
# [1, 3, 3, 1]
# [1, 4, 6, 4, 1]
```

The same triangle gives the coefficients of the binomial theorem. Row 4 is 1 4 6 4 1 and (a plus b) to the power 4 expands to a^4 plus 4a^3b plus 6a^2b^2 plus 4ab^3 plus b^4 with exactly those coefficients.

Each row of the triangle sums to a power of 2. Row 4 adds up to 16 that is 2 to the power 4. The reason is simple. Choosing any subset of n items means deciding in or out for each item which gives 2 to the power n subsets in total and the row just splits those subsets by their size.

Building a few rows of the triangle by hand is a fast way to double check a computed combination value without needing a calculator at all.

---

## 7. Combinations in Feature Selection

Choosing which subset of features out of a larger set to use in a model is a combinations problem the number of possible feature subsets of size r out of n total features grows according to exactly the n choose r formula.

With 20 candidate features there are 20 choose 5 that is 15504 subsets of size exactly 5. Counting subsets of every size gives 2 to the power 20 that is 1048576 possible feature sets. Training and validating a model on each one is rarely affordable without a smarter search strategy.

Evaluating every possible feature subset is called best subset selection. It becomes computationally infeasible past a modest number of candidate features which is why greedy alternatives such as forward selection and backward elimination are used instead. scikit-learn offers this greedy approach as `SequentialFeatureSelector`.

Wrapper based feature selection methods that repeatedly train and evaluate a model on different feature subsets are directly bounded by this same combinatorial explosion.

---

## 8. Combinations in Cross Validation

Some cross validation schemes explicitly enumerate all possible ways to split a dataset into training and validation groups of specified sizes a direct application of the combinations formula to count how many such splits exist.

Leave-p-out cross validation tests every possible way of holding out p data points so the number of splits is exactly n choose p. With only 100 samples leaving 2 out gives 4950 splits and leaving 3 out gives 161700 splits each of which needs a separate model fit.

```python
import numpy as np
from sklearn.model_selection import LeavePOut

X = np.zeros((100, 3))   # 100 samples, contents do not matter for counting
print(LeavePOut(p=2).get_n_splits(X))   # 4950
print(LeavePOut(p=3).get_n_splits(X))   # 161700
```

This approach becomes computationally expensive quickly as dataset size grows that is why k-fold cross validation a much smaller structured subset of all possible splits is used far more often in practice.

Compare that with 5-fold cross validation which needs only 5 fits for the same 100 samples. Seeing leave-p-out as an n choose p count makes it obvious why it is reserved for very small datasets.

---

## 9. Combinations With Repetition

When items can be chosen more than once such as selecting 3 scoops of ice cream from 5 flavors where repeats are allowed a different formula applies called combinations with repetition computed as (n plus r minus 1) choose r rather than the standard n choose r.

```python
from math import comb
from itertools import combinations_with_replacement

def combinations_with_repetition(n, r):
    return comb(n + r - 1, r)

print(combinations_with_repetition(5, 3))   # 35 ways to choose 3 scoops from 5 flavours

flavours = ["vanilla", "chocolate", "mango", "kesar pista", "strawberry"]
print(len(list(combinations_with_replacement(flavours, 3))))   # 35, listed explicitly
```

The formula comes from the stars and bars picture. Write the r scoops as stars and use n minus 1 bars to separate the n flavours. Every arrangement of r stars and n minus 1 bars in a row is one order. That is n plus r minus 1 positions of which r are stars so the count is (n plus r minus 1) choose r. For 5 flavours and 3 scoops that is 7 choose 3 which is 35.

Python can list these selections directly with `itertools.combinations_with_replacement`. This is handy for checking the formula on small cases.

---

## 10. Generating Combinations in Code

Python itertools.combinations directly generates every possible unordered selection of a given size useful for small sets where exhaustively checking every subset is still computationally feasible.

```python
from itertools import combinations

for combo in combinations(["A", "B", "C", "D"], 2):
    print(combo)   # prints all 6 unordered pairs one at a time
```

For larger sets the total number of combinations can still grow very large even though for r of 2 or more it is always smaller than the corresponding permutation count for the same n and r.

For larger sets generating every combination explicitly becomes impractical exactly the same scaling concern the permutations lesson raised for exhaustive permutation generation.

---

## 11. A Worked Example

A lottery draws 6 numbers from a pool of 49. How many different possible winning combinations are there?

```python
from math import comb

print(comb(49, 6))   # 13983816 possible combinations
```

Nearly 14 million possible combinations explains directly why winning this kind of lottery by chance alone is so improbable for any single ticket purchased.

This same style of calculation applies directly to any raffle lottery or random draw scenario where a fixed number of items are selected from a larger pool without regard to order.

Counting pairs is the case that matters most in AI work. Comparing every document in a collection with every other document needs n choose 2 comparisons. For 1 million documents that is 499999500000 pairs which is close to half a trillion. This is exactly why near duplicate detection uses tricks such as MinHash which you will meet in the Jaccard Similarity lesson instead of comparing all pairs.

```python
from math import comb

print(comb(1_000_000, 2))   # 499999500000 pairs to compare
```

---

## 12. Common Mistakes

- Using the combination formula when order actually does matter in that case the permutation formula is the correct one to use instead.
- Forgetting the symmetry property n choose r equals n choose (n minus r) leading to unnecessarily large factorial calculations that could have been simplified.
- Confusing n choose r with n permute r the combination formula includes an extra division by r factorial that the permutation formula does not.
- Assuming combinations always involve small numbers as the lottery example shows the count can grow into the millions or more even for modest values of n and r.

A related trap worth naming directly: applying the plain combinations formula to a problem that actually allows repeated selections when the combinations-with-repetition formula from section 9 is the one that applies instead.

It is also easy to forget the symmetry property from section 5 and compute a much larger factorial than necessary when a smaller mirrored calculation would have given the identical answer.

---

## 13. Practice: Count Combinations

A pizza shop offers 8 toppings and a customer can choose any 3 of them. How many different 3-topping pizzas are possible?

```python
from math import comb

print(comb(8, 3))
```

Check your answer. Without repeats the count is 8 choose 3 that is 56. If a customer may pick the same topping more than once the combinations with repetition formula gives 10 choose 3 that is 120 more than twice as many.

This pizza topping scenario is a natural everyday example of an unordered selection choosing pepperoni then mushroom results in the exact same pizza as choosing mushroom then pepperoni.

---

## Key Takeaway

A combination counts unordered selections computed with the n choose r formula directly derived from the permutation formula by dividing out the r factorial orderings each unordered group could otherwise be arranged in. Order not mattering is the single defining feature separating combinations from permutations.

The logic lesson immediately ahead shifts from counting problems to the foundations of propositional reasoning the boolean logic that underlies conditional statements decision boundaries and filtering operations throughout applied programming and machine learning.

Pascal triangle and the combinations-with-repetition formula covered in sections 6 and 9 are the two most useful extensions to keep in mind once the basic n choose r formula is comfortably understood.

Feature subset selection and cross validation splitting covered in sections 7 and 8 show that combinations are not just an abstract counting exercise they show up directly in everyday machine learning workflow decisions.

