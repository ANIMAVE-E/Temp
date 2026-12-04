# Entropy

*AI Engineer › Statistics & Probability › Information Theory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/entropy

Entropy measures how much uncertainty or surprise sits inside a probability distribution. A distribution that is nearly certain has low entropy while one where every outcome is equally likely has the highest entropy possible and this single number underlies loss functions decision trees and reinforcement learning throughout modern AI.

![Overview of entropy](../images/entropy/1785439726277-80301236.png)

*The core ideas this lesson connects together*

---

## 1. What Entropy Measures

Entropy quantifies how unpredictable the outcome of a random variable is. A coin that always lands heads carries zero entropy since there is no uncertainty at all about the outcome while a fair coin carries maximum entropy for a two-outcome variable since either result is equally likely.

Claude Shannon borrowed the name entropy from thermodynamics where a quantity with the same mathematical form (the Gibbs entropy) measures disorder. The core idea of quantifying unpredictability carries over from physical systems to probability distributions.

Every distribution has exactly one entropy value a single number summarizing its overall unpredictability regardless of how many outcomes it describes or how they are labeled.

---

## 2. The Formula

Shannon entropy is defined as `H(X) = negative sum over all outcomes of p(x) times log2 p(x)`. Each term measures the surprise of a single outcome weighted by how often that outcome actually occurs and summing them gives the average surprise across the whole distribution.

```python
import numpy as np

def entropy(probs):
    p = np.asarray(probs, dtype=float)
    p = p[p > 0]
    return float(-np.sum(p * np.log2(p))) + 0.0

print(entropy([0.5, 0.5]))              # 1.0 bit, a fair coin
print(round(entropy([0.9, 0.1]), 3))    # 0.469 bits, a biased coin
```

> **A concrete example**
> 
> For a fair coin each outcome has p equal to 0.5 so each carries a surprise of negative log2 of 0.5 which is exactly 1 bit. Entropy is the probability weighted average of the surprises: 0.5 times 1 plus 0.5 times 1 gives exactly 1 bit.

The negative sign at the front exists purely to flip the sign since log of a probability between 0 and 1 is always negative and entropy is defined to be a non-negative number.

---

## 3. Why Log Base 2 Gives Bits

Using log base 2 measures entropy in bits the same unit used to count binary yes or no questions needed on average to identify an outcome. An outcome with probability 0.25 carries 2 bits of surprise since it would take 2 well chosen yes or no questions to narrow it down among 4 equally likely options.

```python
import numpy as np
print(-np.log2(0.25))   # 2.0 bits of surprise for a probability-0.25 outcome
```

Some fields use the natural log instead giving units called nats rather than bits the underlying quantity being measured is identical only the scale of the unit changes similar to measuring the same distance in meters versus feet.

Numpy log function computes natural log by default so converting to log base 2 either uses np.log2 directly as this lesson code does or divides a natural log result by the natural log of 2.

---

## 4. Maximum and Minimum Entropy

Entropy is maximized when every outcome is equally likely a uniform distribution since there is no way to predict the result better than guessing randomly. Entropy is minimized exactly zero when one outcome has probability 1 and all others have probability 0 since there is no uncertainty left at all.

```python
import numpy as np

def entropy(probs):
    p = np.asarray(probs, dtype=float)
    p = p[p > 0]
    return float(-np.sum(p * np.log2(p))) + 0.0

print(entropy([0.25, 0.25, 0.25, 0.25]))   # 2.0 bits, the maximum for 4 outcomes
print(entropy([1.0, 0.0, 0.0, 0.0]))       # 0.0, a certain outcome
```

This maximum-at-uniform property holds for any number of outcomes. No other distribution over the same set of outcomes can have higher entropy than the uniform one and the maximum for n outcomes is log2 of n bits. It is also intuitive: if you have no reason to favour one outcome over another that state of complete ignorance is exactly where uncertainty peaks.

---

## 5. A Worked Coin Example

Compare a fair coin against a heavily biased coin that lands heads 95 percent of the time.

```python
import numpy as np

def entropy(probs):
    p = np.asarray(probs, dtype=float)
    p = p[p > 0]
    return float(-np.sum(p * np.log2(p))) + 0.0

fair = entropy([0.5, 0.5])
biased = entropy([0.95, 0.05])
print(fair, round(biased, 3))   # 1.0 0.286 : the biased coin is far more predictable
```

| Coin | P(heads) | Entropy (bits) |
|---|---|---|
| Fair | 0.5 | 1.0 |
| Biased | 0.95 | about 0.286 |

As the bias grows more extreme entropy keeps shrinking approaching zero as one outcome becomes near certain a smooth continuous relationship rather than a sudden jump.

This same code pattern defining a small reusable entropy function and feeding it different probability lists is exactly how entropy calculations show up throughout real decision tree and information theory implementations.

---

## 6. Entropy in Decision Trees

Decision tree algorithms use entropy to measure how mixed the class labels are within a group of data points a pure group with only one class present has zero entropy while a group evenly split between classes has high entropy. Choosing the split that reduces entropy the most is exactly the information gain criterion covered in its own lesson later in this module.

A leaf node containing only one class entropy zero is the ideal fully resolved state a decision tree tries to reach through repeated splitting choosing at each step whichever feature reduces the mixed-up entropy the most.

Some decision tree implementations use a related but distinct measure called Gini impurity instead of entropy both quantify how mixed a group of labels is and generally lead to similar tree structures in practice.

---

## 7. Entropy Regularization in Reinforcement Learning

Reinforcement learning agents sometimes add an entropy bonus to their training objective rewarding a policy for staying somewhat unpredictable rather than collapsing too early onto a single action. This encourages exploration preventing an agent from prematurely committing to a possibly suboptimal strategy before it has tried enough alternatives.

Without this bonus a reinforcement learning agent can settle too quickly into a single possibly mediocre strategy never discovering a better one simply because it stopped trying alternatives too soon.

---

## 8. Entropy for More Than Two Outcomes

The entropy formula generalizes directly to any number of outcomes simply summing the surprise contribution from every possible outcome in the distribution not just two.

```python
import numpy as np

def entropy(probs):
    p = np.asarray(probs, dtype=float)
    p = p[p > 0]
    return float(-np.sum(p * np.log2(p))) + 0.0

dice_probs = [1/6] * 6
print(round(entropy(dice_probs), 3))   # 2.585 bits, the maximum entropy for 6 equally likely outcomes
```

Notice that a fair 6-sided die carries more entropy than a fair coin more possible outcomes at equal likelihood always means more uncertainty to resolve.

This scaling to any number of outcomes is exactly what makes entropy useful for classification problems with dozens or hundreds of possible labels not just simple binary yes or no cases.

---

## 9. Entropy of a Skewed Distribution

A distribution where one outcome dominates but several others still have meaningful probability sits somewhere between the two extremes more uncertain than a near-certain distribution but less uncertain than a perfectly uniform one.

```python
import numpy as np

def entropy(probs):
    p = np.asarray(probs, dtype=float)
    p = p[p > 0]
    return float(-np.sum(p * np.log2(p))) + 0.0

skewed = [0.7, 0.2, 0.1]
print(round(entropy(skewed), 3))   # 1.157 bits
```

Most real world categorical data looks like this skewed case rather than perfectly uniform or perfectly certain a handful of common categories alongside several rarer ones giving entropy values that sit meaningfully between the two theoretical extremes.

Comparing the entropy of two datasets side by side is a fast quantitative way to check which one is genuinely more predictable rather than relying on a visual impression of a bar chart alone.

---

## 10. Joint and Conditional Entropy

Entropy extends naturally to two variables at once. Joint entropy H(X, Y) measures the uncertainty in their combined outcome while conditional entropy H(Y | X) measures how much uncertainty remains in Y once X is known. It can be computed as H(X, Y) minus H(X). Conditional entropy is always less than or equal to the plain entropy of Y. Knowing X can never increase uncertainty about Y on average though a particular value of X can sometimes leave Y more uncertain than before.

```python
import numpy as np

def entropy(probs):
    p = np.asarray(probs, dtype=float)
    p = p[p > 0]
    return float(-np.sum(p * np.log2(p))) + 0.0

joint = np.array([[0.3, 0.1], [0.2, 0.4]])   # rows are X, columns are Y
h_xy = entropy(joint.ravel())                 # joint entropy H(X, Y)
h_x = entropy(joint.sum(axis=1))              # H(X) from the row totals 0.4 and 0.6
h_y = entropy(joint.sum(axis=0))              # H(Y) from the column totals 0.5 and 0.5
h_y_given_x = h_xy - h_x                      # conditional entropy H(Y | X)
print(round(h_xy, 3), round(h_y, 3), round(h_y_given_x, 3))   # 1.846 1.0 0.875
```

In the example H(Y) is 1.0 bit and H(Y | X) is 0.875 bits so knowing X removes 0.125 bits of uncertainty about Y. This never increases on average property is the mathematical backbone behind information gain. Learning the value of a feature can only reduce or leave unchanged the expected uncertainty about a target label.

That 0.125 bits is the mutual information between X and Y: the amount the two variables reduce each other's uncertainty. It is defined directly in terms of joint and conditional entropy and is the formal basis behind the information gain lesson later in this module.

---

## 11. Entropy in Practice: Password Strength

Entropy is used outside machine learning too. Password strength is often quoted in bits of entropy. A password with N bits of entropy is one of 2 to the power N equally likely possibilities so a brute force attacker needs about 2 to the power N minus 1 guesses on average. A password picked at random from a larger character set carries more bits of entropy per character.

A random 8 character password using only lowercase letters has 8 times log2 of 26 which is about 37.6 bits. A random 12 character password drawn from all 94 printable keyboard characters has 12 times log2 of 94 which is about 78.7 bits. Each extra bit doubles the attacker's work. These numbers only hold when each character is truly random. Human chosen passwords such as names followed by a year carry far less entropy than their length suggests.

This is the same underlying math that estimates how many attempts a brute force attacker would statistically need before guessing correctly treating each character choice as its own small probability distribution.

---

## 12. Cross-Entropy: A Quick Preview

Plain entropy measures the uncertainty within a single distribution but machine learning training almost always needs to compare two distributions a model prediction against the true label. That comparison is called cross-entropy covered in full in the next lesson and it reduces to plain entropy exactly when the predicted distribution matches the true one perfectly.

This is precisely why cross-entropy makes such an effective classification loss it directly penalizes a predicted distribution for straying from the true one using the same log-based surprise measure entropy is built from.

---

## 13. A Worked Example

A weather station reports rain cloudy or sunny with probabilities 0.5 0.3 and 0.2. Compute the entropy of this distribution and compare it against a hypothetical uniform 1/3 1/3 1/3 distribution over the same 3 outcomes.

```python
import numpy as np

def entropy(probs):
    p = np.asarray(probs, dtype=float)
    p = p[p > 0]
    return float(-np.sum(p * np.log2(p))) + 0.0

weather = entropy([0.5, 0.3, 0.2])
uniform_3 = entropy([1/3, 1/3, 1/3])
print(round(weather, 3), round(uniform_3, 3))   # 1.485 1.585 : the skewed weather distribution is more predictable
```

| Distribution | Entropy (bits) |
|---|---|
| Weather (0.5 0.3 0.2) | about 1.485 |
| Uniform (1/3 1/3 1/3) | about 1.585 the maximum for 3 outcomes |

Notice the weather distribution despite having 3 possible outcomes just like the uniform comparison still falls short of the theoretical maximum exactly because rain is meaningfully more likely than the other two options.

Trying a few more weather-like distributions with different probability splits is a good way to build a feel for how entropy responds smoothly to changes in how evenly spread the outcomes are.

---

## 14. Common Mistakes

- Forgetting that entropy is always non-negative and always zero only for a fully certain outcome a negative entropy value signals a bug in the probability inputs.
- Confusing entropy with variance both measure a kind of spread but entropy applies specifically to probability distributions and surprise while variance measures numeric spread around a mean.
- Using natural log instead of log base 2 without realizing the units change from bits to nats a common source of numbers that look inconsistent across different code or papers.
- Assuming higher entropy is always undesirable in reinforcement learning exploration bonuses and generative model diversity higher entropy is often exactly the goal.

A related trap worth naming directly: including a zero probability outcome directly in the entropy formula without guarding against it since log of zero is undefined code implementations typically filter out zero-probability terms first exactly as this lesson code examples do.

It is also easy to forget entropy is a property of a distribution not of a single observed outcome asking what is the entropy of this one data point is not a well formed question.

---

## 15. Practice: Compute Entropy for Different Distributions

Compute the entropy of a loaded die with probabilities [0.5 0.1 0.1 0.1 0.1 0.1] and compare it against a fair die.

```python
import numpy as np

def entropy(probs):
    p = np.asarray(probs, dtype=float)
    p = p[p > 0]
    return float(-np.sum(p * np.log2(p))) + 0.0

loaded = entropy([0.5, 0.1, 0.1, 0.1, 0.1, 0.1])
fair_die = entropy([1/6] * 6)
print(round(loaded, 3), round(fair_die, 3))   # 2.161 2.585
```

Confirm your computed entropy for the loaded die comes out lower than the fair die entropy matching the intuition that a heavily weighted single outcome makes the overall result more predictable.

---

## Key Takeaway

Entropy measures the average surprise or uncertainty in a probability distribution computed as the negative sum of each probability times its own log base 2 giving a result in bits. It is maximized for a uniform distribution and zero for a fully certain outcome.

Joint and conditional entropy from section 10 extend this same intuition to multiple variables at once a foundation the mutual information idea behind feature selection quietly relies on.

Entropy shows up far outside machine learning as well from password strength estimates to data compression theory all resting on the same core idea of measuring how much genuine uncertainty a distribution contains.

Entropy is the foundation the rest of this module builds on. The next lesson on cross-entropy measures the cost of using a predicted distribution in place of the true one. KL divergence then measures how one distribution differs from another and information gain measures how much entropy a decision tree split removes.

