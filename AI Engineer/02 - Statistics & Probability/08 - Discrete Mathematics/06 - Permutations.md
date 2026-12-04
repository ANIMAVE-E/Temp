# Permutations

*AI Engineer › Statistics & Probability › Discrete Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/permutations

A permutation is an ordered arrangement of items where the same set arranged in a different order counts as a genuinely different result. Counting how many such arrangements exist is one of the most fundamental and widely used tools in combinatorics.

![Overview of permutations](../images/permutations/1785439733788-236496984.png)

*The core ideas this lesson connects together*

---

## 1. What a Permutation Is

A permutation is an arrangement of items where order matters the sequence A B C is considered a different permutation from C B A even though both use the exact same 3 letters.

```python
from itertools import permutations

result = list(permutations(["A", "B", "C"]))
print(len(result))   # 6
print(result)
# [('A', 'B', 'C'), ('A', 'C', 'B'), ('B', 'A', 'C'), ('B', 'C', 'A'), ('C', 'A', 'B'), ('C', 'B', 'A')]
```

This order-sensitivity is the single defining feature that separates a permutation from a combination covered in the very next lesson where order is deliberately ignored instead.

The word permutation comes from a Latin root meaning to change thoroughly fitting given how completely rearranging a sequence changes its identity as a distinct ordering.

A quick way to check understanding listing out all permutations of a very small set by hand and confirming the count matches the factorial formula is a good habit before relying on the formula for larger sets.

---

## 2. Arranging All n Items: n Factorial

The number of ways to arrange all n distinct items in a sequence is n factorial written n! computed as n times n minus 1 times n minus 2 continuing down to 1.

```python
import math
print(math.factorial(3))   # 6, matching the 6 permutations of A, B, C
print(math.factorial(5))   # 120
```

> **A concrete example**
> 
> 4 factorial equals 4 times 3 times 2 times 1 that is 24 matching exactly the 24 distinct orderings of 4 distinct letters.

Factorial values grow extremely quickly. 10 factorial is already 3628800 and 20 factorial is about 2.43 times 10 to the power 18. That is more than the number of seconds that have passed since the Big Bang which is roughly 4.4 times 10 to the power 17.

---

## 3. Why n Factorial Counts All Arrangements

This formula follows directly from the fundamental counting principle covered in the combinatorics lesson there are n choices for the first position n minus 1 remaining choices for the second position and so on multiplying all these choices together gives n factorial.

Recognizing this connection means the n factorial formula never needs to be memorized blindly it can always be rederived directly from the fundamental counting principle whenever needed.

This same multiplicative reasoning extends naturally to the n permute r formula in the next section simply stopping the multiplication after r terms instead of continuing all the way down to 1.

---

## 4. Permutations of a Subset: n Permute r

Often only r items out of a larger set of n need to be arranged not all of them. The formula for this is `n permute r = n factorial divided by (n minus r) factorial` counting only the ordered arrangements of the chosen r items.

```python
import math

def n_permute_r(n, r):
    return math.factorial(n) // math.factorial(n - r)

print(n_permute_r(5, 2))   # 20, ways to arrange 2 items chosen from 5
print(math.perm(5, 2))     # 20, the same formula built into Python
```

Notice that n permute n arranging all n items with no subset restriction correctly reduces to plain n factorial since dividing by (n minus n) factorial that is 0 factorial defined as 1 leaves the formula unchanged.

This formula is sometimes written using the notation P(n r) or nPr instead of the words n permute r. All of them refer to the identical calculation. Python 3.8 and later ship it as `math.perm(n, r)` so the later examples in this lesson use that built in function directly.

---

## 5. A Worked Example: Ranking Top 3 Finishers

If 8 runners compete in a race how many different possible orderings are there for who finishes 1st 2nd and 3rd?

```python
import math

print(math.perm(8, 3))   # 336 possible orderings of the top 3 finishers
```

The hand calculation is 8 choices for the gold medal then 7 for silver then 6 for bronze and 8 times 7 times 6 is 336. The same style of calculation applies to any ranking scenario such as award positions competition standings or the order of the top results on a search page.

Notice this counts only the top 3 positions specifically the remaining 5 runners finishing positions do not factor into this particular calculation at all.

---

## 6. Permutations with Repetition Allowed

When repetition is allowed such as choosing a 4-digit PIN where digits can repeat the count is simply n raised to the power r rather than the standard permutation formula since each position independently has n choices regardless of what was chosen before.

```python
print(10 ** 4)   # 10000 possible 4-digit PINs, with repetition allowed
```

This repetition-allowed formula grows even faster than the standard permutation formula for the same n and r since no items are ever removed from the pool of available choices.

This same formula applies directly to counting possible license plates passwords with repeated characters allowed or any other fixed-length code where each position is chosen independently.

The 10000 possible PINs computed here also directly explains why a 4-digit PIN alone provides fairly weak security compared to a longer password using a larger character set.

---

## 7. Permutations of a Set with Duplicate Items

When some items in the set to be arranged are identical the plain n factorial count overcounts since swapping two identical items produces an arrangement that looks the same. Dividing by the factorial of each repeated group size corrects for this overcounting.

```python
import math

def permutations_with_duplicates(n, *group_sizes):
    result = math.factorial(n)
    for size in group_sizes:
        result //= math.factorial(size)
    return result

print(permutations_with_duplicates(5, 2, 3))         # 10 arrangements of AABBB
print(permutations_with_duplicates(11, 4, 4, 2, 1))  # 34650 arrangements of MISSISSIPPI
```

Failing to divide out the duplicate group factorials is one of the most common counting errors silently multiplying the true answer by an incorrect factor.

This correction generalises to any number of repeated groups. Each group of identical items contributes its own factorial term to divide out. For AABBB the count is 5 factorial divided by 2 factorial times 3 factorial that is 120 divided by 12 which gives 10. For the word MISSISSIPPI with 4 S letters 4 I letters 2 P letters and 1 M the count is 11 factorial divided by (4 factorial times 4 factorial times 2 factorial) which gives 34650.

---

## 8. Permutations in AI: Search Space Size

In the travelling salesman problem a route visits each of n cities exactly once and returns to the start. There are n factorial orders in which the cities can be listed. Fixing the starting city and treating a route and its reverse as the same trip still leaves (n minus 1) factorial divided by 2 distinct tours. This search space is so large that it motivates the heuristic and approximate search methods used throughout applied optimisation.

This exact factorial explosion is why exhaustively checking every possible ordering becomes impossible past even a modest number of cities or items motivating approximate algorithms instead.

A 15 city problem can be listed in 15 factorial that is about 1.3 trillion orders. Even after removing rotations and reversed routes there are still 14 factorial divided by 2 that is about 43.6 billion distinct round trips. Brute force enumeration stops being practical after a small handful of cities.

This is precisely why real routing and scheduling systems rely on heuristic and approximate algorithms rather than checking every possible ordering directly.

### 8.1 Permutation Feature Importance

Permutations also appear inside model evaluation. Permutation feature importance shuffles one feature column of a validation set with a random permutation which breaks the link between that feature and the target while keeping its distribution the same. If the model score drops a lot the model relied on that feature. If the score barely moves the feature was not important for that model.

```python
from sklearn.datasets import load_iris
from sklearn.ensemble import RandomForestClassifier
from sklearn.inspection import permutation_importance
from sklearn.model_selection import train_test_split

X, y = load_iris(return_X_y=True)
X_train, X_val, y_train, y_val = train_test_split(X, y, random_state=0)
model = RandomForestClassifier(random_state=0).fit(X_train, y_train)

result = permutation_importance(model, X_val, y_val, n_repeats=10, random_state=0)
names = ["sepal length", "sepal width", "petal length", "petal width"]
for name, score in zip(names, result.importances_mean):
    print(f"{name}: {score:.3f}")
# sepal length: 0.000
# sepal width: 0.000
# petal length: 0.163
# petal width: 0.161
```

Here shuffling the petal measurements drops accuracy by about 16 points while shuffling the sepal measurements changes nothing so this model depends on petal size. The same idea powers permutation tests in statistics where labels are shuffled many times to see how often a result as strong as the real one appears by chance.

---

## 9. Permutations in Beam Search

Sequence generation models such as machine translation or LLM text generation do not search a factorial permutation space. Each output position can be any token from the vocabulary so the space is the permutations with repetition case from section 6. With a 50000 token vocabulary and a 20 token output there are 50000 to the power 20 that is about 9.5 times 10 to the power 93 possible sequences. Beam search keeps only the few most promising partial sequences at each step instead of exploring this space exhaustively.

Choosing the beam width how many partial orderings to keep at each step is itself a tradeoff between exploring more of the permutation space and staying computationally tractable.

As a concrete example a beam width of 5 with a 50000 token vocabulary scores 5 times 50000 that is 250000 candidate extensions at each step and keeps only the best 5. A wider beam explores more of the space at the cost of more compute while a narrower beam is faster but can miss a better sequence. Greedy decoding is simply beam search with a width of 1.

---

## 10. Circular Permutations

When items are arranged around a circle rather than in a line rotating the entire arrangement produces what looks like the same circular pattern so circular permutations of n items are counted as (n minus 1) factorial rather than plain n factorial correcting for these equivalent rotations.

```python
import math

def circular_permutations(n):
    return math.factorial(n - 1)

print(circular_permutations(4))   # 6, seating 4 people around a circular table
```

This same correction appears in problems like arranging people around a circular table or beads on a circular bracelet wherever rotational symmetry makes certain arrangements indistinguishable from each other.

If the arrangement can additionally be flipped such as a bracelet that looks the same from either side an extra division by 2 further corrects for that additional symmetry.

---

## 11. Generating Permutations in Code

Python itertools.permutations directly generates every possible ordering of a given collection useful for small sets where exhaustively checking every arrangement is still computationally feasible.

```python
from itertools import permutations

for perm in permutations([1, 2, 3]):
    print(perm)
# (1, 2, 3)
# (1, 3, 2)
# (2, 1, 3)
# (2, 3, 1)
# (3, 1, 2)
# (3, 2, 1)
```

For larger sets generating every permutation explicitly quickly becomes impractical exactly the factorial growth problem covered in section 8 and a sampling or search based approach becomes necessary instead.

`itertools.permutations` returns a lazy iterator so it does not hold every ordering in memory at once. Time is still the problem. A 10 item set already has 3628800 orderings and a 13 item set has over 6 billion so looping over all of them stops being a viable strategy very quickly.

---

## 12. A Worked Example

A password must use 4 distinct letters chosen and arranged from the 26 letter alphabet. How many distinct passwords are possible?

```python
import math

print(math.perm(26, 4))   # 358800 possible distinct-letter passwords
```

This password counting example directly applies the without-repetition permutation formula since the problem explicitly requires 4 distinct letters rather than allowing any letter to repeat.

Increasing the password length or requiring more distinct letters would grow this count very quickly exactly the same factorial growth pattern covered throughout this lesson.

---

## 13. Common Mistakes

- Using the permutation formula when order does not actually matter in that case the combinations formula covered in the next lesson is the correct one to use instead.
- Forgetting to correct for duplicate items when the set to be arranged contains repeated elements leading to an overcounted result.
- Confusing permutations with repetition allowed n to the power r with permutations without repetition the n permute r formula these give very different results.
- Assuming n factorial always gives a reasonably sized number it grows extremely fast and can quickly overflow standard integer types or become computationally infeasible for even moderately large n.

A related trap is dividing by the wrong factorial. n permute r is n factorial divided by (n minus r) factorial not divided by r factorial. For 8 runners and 3 podium places the correct answer is 8 factorial divided by 5 factorial that is 336 while dividing by 3 factorial gives 6720 which is wrong.

It is also easy to apply the circular permutation correction to a problem that is actually linear not circular incorrectly reducing a count that should have used plain n factorial instead.

---

## 14. Practice: Count Permutations

A relay race has 6 runners who must be assigned to run in a specific order across 4 legs of the race. How many different orderings are possible?

```python
import math

print(math.perm(6, 4))
```

Check your answer by hand. The first leg has 6 possible runners then 5 then 4 then 3 so the count is 6 times 5 times 4 times 3 that is 360. This relay race is a direct instance of the n permute r formula because a specific subset of runners is assigned to a specific set of ordered positions.

Try varying the number of legs or runners in this same relay race scenario and observe how quickly the total number of possible orderings grows.

---

## Key Takeaway

A permutation counts ordered arrangements n factorial for arranging all n items and n permute r for arranging r items chosen out of n both formulas built directly from the fundamental counting principle. Order matters distinguishing permutations clearly from combinations.

The combinations lesson immediately ahead covers the closely related but distinct case where order does not matter and derives the combination formula directly from the permutation formula covered here.

Circular permutations and duplicate-item corrections covered in sections 10 and 7 are the two most common special cases layered on top of the basic permutation formula in real counting problems.

Whether counting race finishes passwords or search orderings the same underlying multiplicative logic from the fundamental counting principle drives every formula covered in this lesson.

