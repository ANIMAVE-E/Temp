# Discrete Random Variables

*AI Engineer › Statistics & Probability › Probability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/discrete-random-variables

A random variable turns the uncertain outcome of an experiment into a number that ordinary arithmetic can work with. This lesson covers discrete random variables specifically ones whose possible values can be listed out one by one like the number of heads in a series of coin flips or the class label a model assigns to an image and the probability mass function that describes how likely each of those values is.

![A random variable mapped through a probability mass function that sums to 1](../images/discrete-random-variables/1785178567234-461193511.png)

*From a random experiment to a probability mass function*

---

## 1. What a Random Variable Is

A random variable is a function that assigns a number to every possible outcome of a random experiment. Flipping a coin does not itself produce a number but defining a random variable X that equals 1 for heads and 0 for tails turns the flip into something arithmetic can operate on directly adding averaging and comparing outcomes numerically.

The word variable is slightly misleading a random variable is not unknown in the way an algebra variable like x in an equation is unknown it is a fixed rule for assigning numbers the randomness lives entirely in which outcome the underlying experiment happens to produce.

```python
import numpy as np
coin_flip_outcome = np.random.choice(["heads", "tails"])
X = 1 if coin_flip_outcome == "heads" else 0
print(X)
```

> **A concrete example**
> 
> Rolling a die and defining X as the number showing face up turns the physical die roll into a random variable taking values 1 through 6 letting arithmetic like averaging many rolls together apply directly to the outcome.

---

## 2. Discrete Versus Continuous Random Variables

A discrete random variable can only take a value from a countable list like the integers 0 1 2 and so on with clear gaps between consecutive possible values. Rolling a die counting emails in an inbox or counting the number of correct predictions out of 100 all produce discrete random variables.

This is in direct contrast to a continuous random variable covered in the next lesson that can take any value along a continuous range like a person's exact height with no gaps between possible values at all.

| Discrete examples | Continuous examples |
|---|---|
| Number of heads in 10 flips | Height of a randomly chosen adult |
| A dice roll result 1 through 6 | Time until a server crashes |
| Number of typos in a document | Temperature at noon tomorrow |

A helpful test for telling the two apart is to ask whether it makes sense to list every possible value one after another 0 1 2 and so on works fine for a discrete count but no such list exists for a continuous quantity like exact height since there are infinitely many possible values between any two heights no matter how close together they are.

---

## 3. The Probability Mass Function

The probability mass function almost always abbreviated PMF assigns a probability to every possible value a discrete random variable can take written P(X equals x). It is the discrete counterpart to what section 3 in the continuous random variables lesson calls a probability density function but unlike a density a PMF value is itself a genuine probability.

For a fair six sided die the PMF assigns exactly one sixth to each of the values 1 through 6 and zero to every other number since rolling a 7 or a 2.5 is simply not possible on a standard die.

```python
pmf = {1: 1/6, 2: 1/6, 3: 1/6, 4: 1/6, 5: 1/6, 6: 1/6}
print(round(pmf[4], 4))   # 0.1667, the probability of rolling a 4
```

A PMF can be written as a formula a table or plain code as shown above all three are equivalent descriptions of the exact same underlying random variable the choice of representation is purely a matter of convenience for the calculation at hand.

---

## 4. Every PMF Must Sum to 1

Because a random variable must take exactly one of its possible values on any given trial summing the PMF over every possible value must give exactly 1 a direct application of the sum-to-1 rule covered in the probability rules lesson.

```python
import numpy as np
pmf = {1: 1/6, 2: 1/6, 3: 1/6, 4: 1/6, 5: 1/6, 6: 1/6}
probs = list(pmf.values())
print(np.isclose(sum(probs), 1.0))   # True, the whole PMF sums to 1
```

> **A concrete example**
> 
> A biased coin with P(heads) equal to 0.7 must have P(tails) equal to 0.3 since heads and tails are the only two possible outcomes and the PMF for this random variable 0.7 plus 0.3 must sum to exactly 1.

This sum-to-1 requirement is exactly what makes a PMF a valid probability distribution rather than just an arbitrary list of non negative weights any list of non negative numbers can be turned into a valid PMF by dividing each one by the total sum a process called normalizing.

---

## 5. Bernoulli Random Variables

A Bernoulli random variable is the simplest possible discrete random variable it takes only two values usually written 0 and 1 representing failure and success. A single coin flip a single spam or not spam classification and a single click or no click on an advertisement are all naturally modeled as Bernoulli random variables.

A Bernoulli random variable is fully described by a single number p the probability of success its PMF is simply P(X equals 1) equals p and P(X equals 0) equals 1 minus p.

```python
from scipy import stats
p_success = 0.3
bernoulli = stats.bernoulli(p_success)
print(round(bernoulli.pmf(1), 4))   # 0.3
print(round(bernoulli.pmf(0), 4))   # 0.7
```

The name honours Jacob Bernoulli the Swiss mathematician whose book on probability published in 1713 studied these repeated two outcome trials and the same name reappears throughout statistics a Bernoulli trial is simply one instance of flipping such a two outcome random variable.

---

## 6. Binomial Random Variables

A binomial random variable counts the number of successes across a fixed number of independent Bernoulli trials each with the same success probability p. Counting the number of heads in 10 independent coin flips is the textbook example but a click through count across 500 independent ad impressions is exactly the same structure.

A binomial random variable is fully described by two numbers n the number of trials and p the success probability of each trial and its PMF requires counting how many distinct sequences of successes and failures produce a given total that is where the combinatorial coefficient in the formula below comes from.

```python
from scipy import stats
n, p_success = 10, 0.5
binomial = stats.binom(n, p_success)
print(round(binomial.pmf(5), 4))    # 0.2461, probability of exactly 5 heads in 10 flips
print(round(binomial.pmf(10), 6))   # 0.000977, probability of all 10 flips landing heads
```

The full binomial PMF is P(X equals k) = C(n, k) times p^k times (1 minus p)^(n minus k). C(n, k) read as n choose k counts the distinct orderings that produce exactly k successes out of n trials. p^k covers the k successes and (1 minus p)^(n minus k) covers the failures. For 5 heads in 10 fair flips that is 252 times 0.5^10 which is about 0.2461. scipy computes all three pieces internally whenever pmf is called but the formula is easy to check by hand.

```python
from math import comb
n, k, p = 10, 5, 0.5
manual = comb(n, k) * p**k * (1 - p)**(n - k)
print(comb(n, k), round(manual, 4))   # 252 0.2461, same as scipy above
```

| Symbol | Meaning |
|---|---|
| n | total number of independent trials |
| p | success probability shared by every trial |
| k | the specific number of successes being asked about |

---

## 7. The Dice Roll as a Discrete Random Variable

A single fair die roll is a useful example because every one of its six outcomes shares exactly the same probability a case called a uniform discrete random variable. This flat PMF makes it an easy first example for visualizing what a PMF actually looks like as a shape.

![PMF of a fair six sided die flat across all six outcomes](../images/discrete-random-variables/inline-50.svg)

*Every outcome of a fair die shares exactly the same probability one sixth*

Because every face shares exactly the same probability this particular PMF is called a discrete uniform distribution the discrete counterpart to the continuous uniform distribution covered in section 9 of the next lesson on continuous random variables.

---

## 8. Plotting a PMF

A PMF is almost always plotted as a bar chart one bar per possible value with bar height equal to the probability of that value rather than as a smooth curve. The gaps between bars in a PMF plot are meaningful they visually reinforce that only the labeled values are actually possible unlike the smooth continuous curves covered in the next lesson.

```python
import matplotlib.pyplot as plt
values = [1, 2, 3, 4, 5, 6]
probs = [1/6] * 6
plt.bar(values, probs)
plt.xlabel('Die outcome')
plt.ylabel('Probability')
plt.show()
```

A common plotting mistake is connecting the bar tops with a smooth line that visually implies values in between the bars are also possible exactly the discrete versus continuous confusion flagged in section 2 keeping the bars separate and unconnected avoids sending that wrong signal.

---

## 9. Expected Value of a Discrete Random Variable

The expected value of a discrete random variable is a weighted average of its possible values each value weighted by its own PMF probability written as the sum over every value x of x times P(X equals x). For a fair die this comes out to 3.5 the long run average result across a very large number of rolls even though 3.5 is not itself a possible single outcome.

```python
pmf = {1: 1/6, 2: 1/6, 3: 1/6, 4: 1/6, 5: 1/6, 6: 1/6}
expected_value = sum(x * p for x, p in pmf.items())
print(round(expected_value, 4))   # 3.5
```

Expectation gets its own lesson two steps ahead in this module where linearity and other useful properties are covered. This section only introduces the definition needed to make sense of discrete random variables as a whole.

Expected value describes only the center of a distribution it says nothing about how spread out the possible outcomes are around that center that is exactly what the variance lesson right after expectation is built to describe.

---

## 10. Discrete Random Variables in AI Practice

A classification model output once passed through softmax is itself best understood as the PMF of a discrete random variable over the set of possible class labels each class assigned a probability and every one of those probabilities summing to exactly 1 mirroring the sum-to-1 rule from section 4 exactly.

- A language model choosing its next token is sampling from a discrete random variable whose possible values are every token in its vocabulary each assigned a probability by the model output PMF.
- A recommendation system choosing which one of several candidate items to show a user is drawing from a discrete random variable over the candidate item identifiers.
- Counting the number of correctly classified examples out of a fixed test set batch is a binomial random variable directly matching the structure covered in section 6.

Discrete token sampling is worth calling out specifically generation temperature and top-k or nucleus sampling settings all work by reshaping the discrete PMF over the vocabulary before a single token is drawn from it.

Beam search and greedy decoding in language model generation are two different strategies for choosing which value to commit to from a discrete random variable over the vocabulary one keeping several candidate sequences alive at once and the other always taking the single highest probability token.

---

## 11. Cumulative Distribution of a Discrete Random Variable

### 11.1 Adding Up the PMF

The cumulative distribution function or CDF of a discrete random variable gives P(X is less than or equal to x) found by adding up every PMF value at or below x. For a fair die the CDF at 3 is P(X equals 1) plus P(X equals 2) plus P(X equals 3) that comes to one half.

```python
pmf = {1: 1/6, 2: 1/6, 3: 1/6, 4: 1/6, 5: 1/6, 6: 1/6}
cdf_at_3 = sum(p for x, p in pmf.items() if x <= 3)
print(round(cdf_at_3, 4))   # 0.5
```

Unlike a PMF that jumps up and down between individual values a CDF for a discrete random variable always climbs in a series of steps and never decreases reaching exactly 1 once x covers every possible value.

A CDF is often more convenient than a raw PMF whenever the question being asked is about a range of values rather than a single exact value for instance finding the probability of rolling a 3 or lower is a direct CDF lookup rather than three separate PMF lookups added by hand.

---

## 12. Joint and Marginal Discrete Random Variables

When two discrete random variables are considered together rather than separately the natural extension is a joint probability mass function exactly the joint probability tables from the joint probability lesson just before this one and summing out one variable from such a table recovers the marginal PMF of the other matching the marginal probability idea from that same lesson.

For example jointly modeling both a predicted class label and a predicted confidence bucket for a classifier produces a small joint PMF table over those two discrete random variables together with the class label marginal recoverable by summing out the confidence bucket dimension.

---

## 13. A Worked Example

A quality control process inspects light bulbs coming off a production line each bulb independently has a 5 percent chance of being defective. Out of a batch of 4 bulbs let X be the number of defective bulbs a binomial random variable with n equal to 4 and p equal to 0.05.

```python
from scipy import stats
n, p_success = 4, 0.05
X = stats.binom(n, p_success)
for k in range(n + 1):
    print(k, round(X.pmf(k), 4))
print('sum:', round(sum(X.pmf(k) for k in range(n + 1)), 4))   # 1.0
```

| Defective bulbs (x) | P(X = x) |
|---|---|
| 0 | 0.8145 |
| 1 | 0.1715 |
| 2 | 0.0135 |
| 3 | 0.0005 |
| 4 | 0.0000 |

Notice the probabilities decline sharply as the number of defective bulbs increases and the full PMF still sums to exactly 1 confirming no possible outcome was left out of the table.

> **Sanity checking with the complement rule**
> 
> P(at least one defective bulb) can be found quickly as 1 minus P(zero defective bulbs) that is 1 minus 0.8145 giving 0.1855 matching the complement rule from the probability rules lesson rather than requiring every other row of the table to be added by hand.

---

## 14. Common Mistakes

- Treating a discrete random variable value as though any number in between two listed values were also possible when the whole point of discreteness is that only the listed values can occur.
- Forgetting to verify a constructed PMF actually sums to 1 especially after manually adjusting individual probabilities without rebalancing the rest.
- Confusing the expected value of a random variable with its most likely single outcome the two frequently differ a fair die expected value of 3.5 is not even a possible roll.
- Applying the binomial PMF formula to trials that are not actually independent or do not share the same success probability silently producing an incorrect answer.
- Mixing up a PMF with a CDF reading a cumulative less-than-or-equal-to value as though it described a single exact outcome instead.

A related trap is assuming a binomial random variable applies whenever there are exactly two outcomes per trial when in fact the trials also need to be independent and share the same success probability a condition worth checking explicitly rather than assumed.

---

## 15. Practice: Build and Check a PMF

A weighted six sided die is built so that landing on 6 is twice as likely as landing on any of the other five faces that are all equally likely to each other. Find the full PMF and confirm it sums to 1.

```python
base = 1        # relative weight for faces 1 through 5
six_weight = 2  # relative weight for face 6
total_weight = base * 5 + six_weight
pmf_weighted = {i: base / total_weight for i in range(1, 6)}
pmf_weighted[6] = six_weight / total_weight
print({k: round(v, 4) for k, v in pmf_weighted.items()})
# {1: 0.1429, 2: 0.1429, 3: 0.1429, 4: 0.1429, 5: 0.1429, 6: 0.2857}
print(round(sum(pmf_weighted.values()), 6))   # 1.0
```

Each of faces 1 to 5 gets 1/7 and face 6 gets 2/7. Once the PMF checks out compute the expected value of this weighted die using the same weighted sum formula from section 9 and compare it against the fair die expected value of 3.5. It comes out noticeably higher at 27/7 which is about 3.857 because the extra weight on 6 pulls the average up.

As a further check compute P(X is greater than or equal to 5) for the weighted die using the CDF idea from section 11 and confirm it matches 1 minus the CDF evaluated at 4. Both give 3/7 which is about 0.4286.

```python
pmf_weighted = {1: 1/7, 2: 1/7, 3: 1/7, 4: 1/7, 5: 1/7, 6: 2/7}
expected = sum(x * p for x, p in pmf_weighted.items())
cdf_at_4 = sum(p for x, p in pmf_weighted.items() if x <= 4)
p_at_least_5 = pmf_weighted[5] + pmf_weighted[6]
print(round(expected, 3))                            # 3.857
print(round(p_at_least_5, 4), round(1 - cdf_at_4, 4))   # 0.4286 0.4286
```

---

## Key Takeaway

A discrete random variable turns a countable set of outcomes into numbers and its probability mass function assigns a genuine probability to each one with every value summing to exactly 1. Bernoulli and binomial random variables are the two most common building blocks and both extend naturally into the classification and token sampling settings that show up constantly in applied AI.

The next lesson in this module continuous random variables relaxes the countable-list assumption made throughout this lesson replacing sums with integrals and a PMF with a probability density function while keeping the same underlying goal of describing how likely different outcomes are.

