# Information Gain

*AI Engineer › Statistics & Probability › Information Theory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/information-gain

Information gain measures how much a decision tree learns by splitting a dataset on a particular feature computed directly from the entropy covered in the first lesson of this module. It is the exact criterion greedy decision tree algorithms use to decide which feature to split on at every single step.

![Overview of information gain](../images/information-gain/1785439726280-598559027.png)

*The core ideas this lesson connects together*

---

## 1. What Information Gain Measures

Information gain answers a specific question: if a dataset is split into groups based on a feature value how much does the entropy the class-label uncertainty drop as a result. A feature that produces groups where one class clearly dominates gives high information gain while a feature that leaves each group just as mixed as before gives close to zero.

It is the same greedy idea a good player uses in a game of 20 questions. At every turn they ask the one question that narrows down the possibilities the most. Information gain puts a number on how much a split of the data narrows down the label.

Information gain can never be negative. Splitting a group and averaging the child entropies by size can only keep the label uncertainty the same or lower it because entropy is a concave function. So a split can be useless but it can never make the tree more confused on the training data.

A feature that leaves the label distribution completely unchanged after splitting on it produces exactly zero information gain correctly signaling it carries no useful predictive signal at that particular node.

---

## 2. The Formula

Information gain is defined as `IG = parent entropy minus the weighted average of the child entropies` where each child weight is the fraction of the total data points that ended up in that child group.

```python
import numpy as np

def entropy(labels):
    values, counts = np.unique(labels, return_counts=True)
    probs = counts / counts.sum()
    return -np.sum(probs * np.log2(probs))

def information_gain(parent_labels, left_labels, right_labels):
    parent_ent = entropy(parent_labels)
    n = len(parent_labels)
    weighted_child_ent = (len(left_labels)/n) * entropy(left_labels) + (len(right_labels)/n) * entropy(right_labels)
    return parent_ent - weighted_child_ent

print(round(information_gain(["yes", "yes", "no", "no"], ["yes", "yes"], ["no", "no"]), 4))   # 1.0 for a perfect split

```

> **A concrete example**
> 
> If a parent group has entropy 1.0 and splitting produces two children with a weighted average entropy of 0.4 the information gain is exactly 0.6 meaning the split removed 60 percent of the original uncertainty about the label.

This formula generalizes cleanly to splits with more than two child groups simply weight and sum the entropy of every resulting child not just a left and a right one.

Both the parent and child entropies in this formula are computed with the exact same entropy function introduced in the first lesson of this module nothing new needs to be learned mathematically only how the pieces fit together.

---

## 3. A Worked Split Example

Consider a dataset of 8 examples with labels [yes yes yes yes no no no no] split by a feature into a left group [yes yes yes no] and a right group [yes no no no].

```python
import numpy as np

def entropy(labels):
    values, counts = np.unique(labels, return_counts=True)
    probs = counts / counts.sum()
    return -np.sum(probs * np.log2(probs))

def information_gain(parent_labels, left_labels, right_labels):
    parent_ent = entropy(parent_labels)
    n = len(parent_labels)
    weighted_child_ent = (len(left_labels)/n) * entropy(left_labels) + (len(right_labels)/n) * entropy(right_labels)
    return parent_ent - weighted_child_ent

parent = ["yes","yes","yes","yes","no","no","no","no"]
left = ["yes","yes","yes","no"]
right = ["yes","no","no","no"]
print(round(information_gain(parent, left, right), 4))   # 0.1887 bits

```

| Group | Labels | Entropy |
|---|---|---|
| Parent | 4 yes 4 no | 1.0 bit maximum uncertainty |
| Left | 3 yes 1 no | about 0.811 bits |
| Right | 1 yes 3 no | about 0.811 bits |

Since both children still carry meaningful entropy this particular split only partially resolves the uncertainty leaving room for a decision tree to keep splitting further down each branch.

Running the code above confirms the information gain for this particular split lands around 0.189 bits a modest but genuinely positive reduction in uncertainty.

The two child groups share the same entropy here because the split is a mirror image. One side has 3 yes and 1 no while the other has 1 yes and 3 no. On real data the child groups will usually have different sizes and different entropies which is why the weights in the formula matter.

---

## 4. Choosing the Best Split

A decision tree algorithm computes information gain for every candidate feature and every possible split point for continuous features then picks whichever split produces the highest information gain at each node. ID3 the classic decision tree algorithm uses raw information gain this way and its successor C4.5 uses a refined version called gain ratio covered in section 8.

```python
import numpy as np

def entropy(labels):
    values, counts = np.unique(labels, return_counts=True)
    probs = counts / counts.sum()
    return -np.sum(probs * np.log2(probs))

def information_gain(parent_labels, left_labels, right_labels):
    parent_ent = entropy(parent_labels)
    n = len(parent_labels)
    weighted_child_ent = (len(left_labels)/n) * entropy(left_labels) + (len(right_labels)/n) * entropy(right_labels)
    return parent_ent - weighted_child_ent

parent = ["yes","yes","yes","yes","no","no","no","no"]
left_a, right_a = ["yes","yes","yes","no"], ["yes","no","no","no"]
left_b, right_b = ["yes","yes","yes","yes","no"], ["no","no","no"]

candidates = {
    "feature_a": information_gain(parent, left_a, right_a),
    "feature_b": information_gain(parent, left_b, right_b),
}
best_feature = max(candidates, key=candidates.get)
print({k: round(float(v), 4) for k, v in candidates.items()})   # {'feature_a': 0.1887, 'feature_b': 0.5488}
print(best_feature)                                       # feature_b

```

This greedy one-node-at-a-time strategy never looks ahead to consider whether a different locally worse split might lead to a better overall tree several levels down that is a known limitation of decision trees compared to more exhaustive search methods.

This process repeats recursively at every new child node treating each one as its own smaller dataset needing its own best split until a stopping condition like maximum depth or minimum group size is reached.

This exhaustive per-feature comparison is exactly why training a decision tree on a dataset with many features and many unique values can take noticeably longer than training on a smaller cleaner one.

---

## 5. A Perfectly Pure Split

The best possible information gain occurs when a split produces perfectly pure child groups each containing only one class label driving child entropy all the way down to 0 and recovering the entire parent entropy as pure gain.

```python
import numpy as np

def entropy(labels):
    values, counts = np.unique(labels, return_counts=True)
    probs = counts / counts.sum()
    return -np.sum(probs * np.log2(probs))

def information_gain(parent_labels, left_labels, right_labels):
    parent_ent = entropy(parent_labels)
    n = len(parent_labels)
    weighted_child_ent = (len(left_labels)/n) * entropy(left_labels) + (len(right_labels)/n) * entropy(right_labels)
    return parent_ent - weighted_child_ent

parent = ["yes","yes","yes","yes","no","no","no","no"]
pure_left = ["yes","yes","yes","yes"]
pure_right = ["no","no","no","no"]
print(round(information_gain(parent, pure_left, pure_right), 4))   # 1.0, the maximum possible gain here

```

A perfectly pure split like this is rare on real noisy data most useful splits fall somewhere between zero gain and this theoretical maximum still meaningfully reducing uncertainty without fully resolving it in one step.

This maximum-gain case corresponds directly to a leaf node in a decision tree once a group is fully pure there is no more uncertainty left to reduce and that branch of the tree can safely stop growing.

Achieving this maximum in a single split requires a feature that already perfectly aligns with the label an ideal rarely occurring case worth recognizing when it does happen.

---

## 6. Information Gain and Overfitting

A feature with many unique values like a customer ID can produce an artificially high information gain simply by creating many tiny pure groups one per unique value without capturing any genuinely useful pattern. This is a well known weakness of raw information gain addressed by a related measure called gain ratio that penalizes features with excessively many possible values.

A tree that keeps splitting on high-cardinality identifier-like columns tends to memorize training data rather than learn a genuinely useful pattern exactly the overfitting risk that limiting tree depth or using gain ratio helps guard against.

Removing obviously identifier-like columns before training or applying gain ratio instead of raw information gain are two standard complementary defenses against this specific bias.

Cross-validating a decision tree rather than trusting a single training split is a broader safeguard against overfitting worth pairing with the gain-ratio fix catching cases the entropy criterion alone might miss.

---

## 7. Information Gain in Feature Selection

Beyond building trees information gain often called mutual information in this broader context is used directly to rank and select the most informative features for any model not just decision trees by measuring how much each feature alone reduces uncertainty about the target label.

```python
import numpy as np
from sklearn.feature_selection import mutual_info_classif

rng = np.random.default_rng(0)
y = rng.integers(0, 2, size=1000)
useful = y ^ (rng.random(1000) < 0.1)    # matches the label 90 percent of the time
noise = rng.integers(0, 2, size=1000)    # unrelated to the label
X = np.column_stack([useful, noise])

scores = mutual_info_classif(X, y, discrete_features=True, random_state=0)
print(scores.round(3))   # [0.357 0.   ] the useful feature scores far higher, values are in nats

```

This feature-ranking use case is exactly the mutual information idea introduced in the KL divergence lesson applied concretely ranking every candidate feature by how much it alone reduces uncertainty about the label.

Note that scikit-learn reports mutual information in nats because it uses the natural log. For continuous features it estimates the score with a nearest neighbour method so set `random_state` to get repeatable numbers. Ranking features this way before training any model is a fast model-agnostic first pass at finding which raw inputs are likely to matter most.

Combining this feature ranking with domain knowledge rather than trusting the numeric score blindly usually produces the most reliable feature set for a final model.

---

## 8. Gain Ratio: Fixing the Many-Values Bias

Gain ratio corrects the many-unique-values bias covered in section 6 by dividing information gain by a term called split information that measures how many pieces a feature splits the data into and how evenly. A feature that splits data into many tiny groups gets a large split information penalty bringing its gain ratio back down closer to features that split more sensibly.

```python
import numpy as np

def entropy(labels):
    values, counts = np.unique(labels, return_counts=True)
    probs = counts / counts.sum()
    return -np.sum(probs * np.log2(probs))

def information_gain(parent_labels, left_labels, right_labels):
    parent_ent = entropy(parent_labels)
    n = len(parent_labels)
    weighted_child_ent = (len(left_labels)/n) * entropy(left_labels) + (len(right_labels)/n) * entropy(right_labels)
    return parent_ent - weighted_child_ent

def split_information(left_labels, right_labels):
    n = len(left_labels) + len(right_labels)
    p_left = len(left_labels) / n
    p_right = len(right_labels) / n
    return -(p_left * np.log2(p_left) + p_right * np.log2(p_right))

def gain_ratio(parent, left, right):
    ig = information_gain(parent, left, right)
    si = split_information(left, right)
    return ig / si if si > 0 else 0

parent = ["yes","yes","yes","yes","no","no","no","no"]
print(round(gain_ratio(parent, ["yes","yes","yes","no"], ["yes","no","no","no"]), 4))   # 0.1887, an even split has split information 1.0
print(round(gain_ratio(parent, ["yes","yes","yes","yes","no"], ["no","no","no"]), 4))   # 0.575, gain 0.5488 divided by 0.9544

```

C4.5 the successor to the original ID3 decision tree algorithm switched to gain ratio specifically to address the identifier-column bias covered in section 6 making it a more robust default in practice.

A feature with only two roughly equal-sized groups gets a modest split information penalty while a feature splitting into dozens of tiny groups gets a much steeper one exactly targeting the bias raw information gain suffers from.

---

## 9. Information Gain Versus Gini Impurity

Gini impurity is a related but distinct measure of how mixed a group of labels is computed differently from entropy but capturing a similar underlying idea. Some decision tree implementations including scikit-learn default use Gini impurity reduction instead of information gain since it is slightly cheaper to compute and tends to produce very similar trees in practice.

```python
from sklearn.tree import DecisionTreeClassifier
model_entropy = DecisionTreeClassifier(criterion="entropy")   # uses information gain
model_gini = DecisionTreeClassifier(criterion="gini")           # uses Gini impurity reduction
```

Both measures peak at the same maximally mixed 50/50 point and both reach zero at a perfectly pure group the specific numeric values differ slightly but the resulting choice of best split is very often identical or nearly so.

Entropy involves a logarithm making it very slightly more computationally expensive than Gini impurity that only involves squaring a small but real reason some large scale implementations default to Gini for speed.

---

## 10. Information Gain for Continuous Features

For a continuous numeric feature information gain is computed by first sorting the data by that feature then testing candidate split thresholds between consecutive distinct values and computing information gain for each candidate split keeping whichever threshold produces the highest gain.

```python
import numpy as np

def entropy(labels):
    values, counts = np.unique(labels, return_counts=True)
    probs = counts / counts.sum()
    return -np.sum(probs * np.log2(probs))

def information_gain(parent_labels, left_labels, right_labels):
    parent_ent = entropy(parent_labels)
    n = len(parent_labels)
    weighted_child_ent = (len(left_labels)/n) * entropy(left_labels) + (len(right_labels)/n) * entropy(right_labels)
    return parent_ent - weighted_child_ent

feature_values = [22, 25, 31, 35, 40, 48]
labels = ["no", "no", "no", "yes", "yes", "yes"]

sorted_vals = sorted(set(feature_values))
candidate_thresholds = [(sorted_vals[i] + sorted_vals[i+1]) / 2 for i in range(len(sorted_vals)-1)]

best = None
for t in candidate_thresholds:
    left = [lab for v, lab in zip(feature_values, labels) if v <= t]
    right = [lab for v, lab in zip(feature_values, labels) if v > t]
    gain = information_gain(labels, left, right)
    if best is None or gain > best[1]:
        best = (t, gain)
print(best[0], round(best[1], 4))   # 33.0 1.0

```

Testing one threshold between every pair of consecutive sorted values is enough to find the best split. Any threshold between the same two neighbouring values puts exactly the same points on each side so it gives exactly the same gain. The midpoint is simply the usual convention for where to place it.

This threshold search is more computationally expensive than the categorical feature case since it requires testing many candidate splits rather than one that is part of why decision tree training time grows with the number of continuous features and unique values.

---

## 11. A Worked Example

A dataset of 10 emails is labeled spam or not spam and a feature indicates whether the email contains the word free. Compute the information gain of splitting on this feature.

```python
import numpy as np

def entropy(labels):
    values, counts = np.unique(labels, return_counts=True)
    probs = counts / counts.sum()
    return -np.sum(probs * np.log2(probs))

def information_gain(parent_labels, left_labels, right_labels):
    parent_ent = entropy(parent_labels)
    n = len(parent_labels)
    weighted_child_ent = (len(left_labels)/n) * entropy(left_labels) + (len(right_labels)/n) * entropy(right_labels)
    return parent_ent - weighted_child_ent

parent = ["spam"]*6 + ["not_spam"]*4
contains_free = ["spam"]*5 + ["not_spam"]*1   # 6 emails contain the word
no_free = ["spam"]*1 + ["not_spam"]*3         # 4 emails do not
print(round(information_gain(parent, contains_free, no_free), 4))   # 0.2564 bits

```

The parent group has entropy of about 0.971 bits. Splitting on the word free leaves weighted child entropy of about 0.715 bits so the split removes about 0.256 bits of uncertainty. Word presence features like this are a classic first split when a decision tree is trained on text.

If a tree were trained on email text it would repeat this exact calculation for every candidate word and choose the word with the highest information gain for the first split. Then it would repeat the search inside each child group.

---

## 12. Common Mistakes

- Preferring a feature purely because it produces a high information gain without checking for the many-unique-values bias covered in section 6.
- Computing information gain on a very small sample where entropy estimates are noisy and unreliable and small groups can misleadingly appear pure by chance.
- Confusing information gain with information itself gain measures a reduction a difference between two entropy values not an absolute quantity.
- Forgetting to weight child entropy by group size an unweighted average would incorrectly let a tiny group influence the result as much as a large one.

A related trap worth naming directly: assuming a feature with 0 information gain is always useless it may still combine usefully with other features even though it carries no predictive signal entirely on its own.

Always sanity check a suspiciously high information gain against the number of unique values the feature has a near-perfect split on a column that is nearly unique per row is usually a red flag rather than a genuinely useful pattern.

---

## 13. Practice: Compute Information Gain

A dataset has labels [yes yes no no no] and a feature splits it into left [yes no] and right [yes no no]. Compute the information gain.

```python
import numpy as np

def entropy(labels):
    values, counts = np.unique(labels, return_counts=True)
    probs = counts / counts.sum()
    return -np.sum(probs * np.log2(probs))

def information_gain(parent_labels, left_labels, right_labels):
    parent_ent = entropy(parent_labels)
    n = len(parent_labels)
    weighted_child_ent = (len(left_labels)/n) * entropy(left_labels) + (len(right_labels)/n) * entropy(right_labels)
    return parent_ent - weighted_child_ent

parent = ["yes","yes","no","no","no"]
left = ["yes","no"]
right = ["yes","no","no"]
print(round(information_gain(parent, left, right), 4))   # 0.02 bits

```

Compare the resulting gain against the perfectly pure split example from section 5 this smaller value reflects a split that only partially not completely resolves the original label uncertainty.

Try computing the entropy of the parent left and right groups individually before combining them confirming by hand that the weighted subtraction matches whatever the information_gain function returns.

---

## Key Takeaway

Information gain measures how much a feature split reduces entropy computed as parent entropy minus the weighted average entropy of the resulting child groups. It is the exact criterion greedy decision tree algorithms use to pick the best feature to split on at every step and it generalizes into mutual information based feature selection for any model.

Within this module entropy measures uncertainty cross-entropy and KL divergence measure mismatch between distributions and information gain applies those same ideas to the concrete task of building a decision tree one split at a time. The next lesson perplexity closes the module by turning cross-entropy into the standard score for language models.

Gain ratio from section 8 and Gini impurity from section 9 are the two most common practical refinements applied on top of raw information gain worth recognizing by name when reading decision tree library documentation or research papers.

Whether building a tree from scratch for a class assignment or reading through a random forest documented split criterion the same underlying idea keeps reappearing reduce uncertainty about the label as much as possible with each decision made.

