# Jaccard Similarity

*AI Engineer › Statistics & Probability › Similarity & Distance Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/jaccard-similarity

Jaccard similarity answers a deceptively simple question: given two collections of distinct items how much do they overlap relative to how much ground they cover between them. Unlike the Geometry module's Euclidean Manhattan and cosine similarity lessons that all compare numeric vectors Jaccard similarity compares sets directly making it the natural tool whenever the objects being compared are collections of tags words categories or IDs rather than points in a coordinate space.

![Overview of Jaccard similarity](../images/jaccard-similarity/1785439731760-397362663.png)

*Intersection size divided by union size of two sets*

---

## 1. What Jaccard Similarity Measures

Jaccard similarity measures how similar two sets are by comparing what they share against everything they contain in total. Formally it is the size of the intersection of two sets divided by the size of their union. If two sets share every element and contain nothing else their Jaccard similarity is 1. If they share nothing at all it is 0.

This makes Jaccard similarity a pure measure of overlap that completely ignores order count and any notion of numeric distance between elements. Two sets of tags such as {"python" "backend" "api"} and {"python" "api" "database"} are compared purely on which tags are shared and which are not with no concept of one tag being "closer" to another.

> **Similarity between collections not points**
> 
> Jaccard similarity does not operate on coordinates or embeddings at all. It operates directly on sets of discrete items such as words tags categories or user IDs where the only question that matters is membership: is this item in the set or not.

---

### 1.1 A Non-Numeric Example

Consider two GitHub repositories compared by the set of programming languages each one uses. One repository uses {"Python" "SQL"} and another uses {"Python" "SQL" "JavaScript"}. Neither set contains anything that could meaningfully be treated as a coordinate or magnitude yet Jaccard similarity compares them cleanly: the shared languages divided by all languages used across both no numeric encoding required.

---

## 2. Why Sets Not Vectors

Many similarity measures including everything covered in the Geometry module treat data as vectors: ordered lists of numbers living in a coordinate space where distance and angle carry meaning. A great deal of real data however is naturally unordered and non-numeric: the set of tags attached to an article the set of products a customer purchased the set of words appearing in a document the set of users who liked a particular post.

Forcing this kind of data into a numeric vector is possible for example by one-hot encoding every possible tag into a 0 or 1 column but Jaccard similarity skips that conversion entirely and compares the underlying sets directly. This makes it simpler to reason about and cheaper to compute when the universe of possible items is large but any single set only contains a small handful of them.

---

### 2.1 A Concrete Contrast

Consider comparing two products by the set of categories each belongs to versus comparing two products by a numeric feature vector of price weight and rating. The categories comparison is naturally a set question best answered with Jaccard similarity; the numeric feature comparison is naturally a vector question best answered with Euclidean or cosine similarity from the Geometry module.

---

## 3. The Jaccard Similarity Formula

For two sets A and B Jaccard similarity is defined as the number of elements in both A and B divided by the number of elements in either A or B (or both). Written with set notation it is the size of A intersect B divided by the size of A union B.

```text
Jaccard similarity formula:

J(A, B) = |A intersect B| / |A union B|

where:
  A intersect B  is the set of elements present in BOTH A and B
  A union B      is the set of all elements present in A, B, or both
  |S|            denotes the number of elements (the size) of set S
```

Because the union always contains at least as many elements as the intersection the ratio is always between 0 and 1 inclusive. A ratio of 1 means the two sets are identical; a ratio of 0 means the two sets share nothing at all that is their intersection is empty.

---

### 3.1 An Equivalent Way to Write the Formula

The union size can also be written as the size of A plus the size of B minus the size of the intersection since simply adding |A| and |B| double counts every shared element once. This gives an equivalent sometimes more convenient formula: J(A B) equals |A intersect B| divided by (|A| plus |B| minus |A intersect B|) useful when a system already tracks the sizes of A and B and only needs to additionally compute the intersection size.

---

## 4. Jaccard Distance

Jaccard distance converts the similarity score into a dissimilarity score defined simply as 1 minus Jaccard similarity. Where Jaccard similarity of 1 means identical sets Jaccard distance of 0 means identical sets following the usual convention that a distance of 0 means no difference at all.

```text
Jaccard distance formula:

d_J(A, B) = 1 - J(A, B) = 1 - |A intersect B| / |A union B|
```

Jaccard distance is a true mathematical distance metric satisfying the triangle inequality that makes it usable in algorithms that expect a proper distance function such as certain clustering methods that need to compare how far apart two sets of items are rather than how similar they are.

---

## 5. Properties of Jaccard Similarity

A handful of properties make Jaccard similarity predictable and easy to reason about. It is symmetric meaning J(A B) always equals J(B A) since intersection and union do not care about the order their two arguments are given in. It always falls within the closed range from 0 to 1 with both ends included.

It equals exactly 1 only when the two sets are identical and it equals exactly 0 only when the two sets share no elements whatsoever. Duplicate elements within a single set are irrelevant since sets by definition only track distinct membership not counts that is an important distinction from techniques that do care about how many times an item appears.

| Property | Behavior |
|---|---|
| Range | 0 to 1 inclusive |
| Symmetry | J(A B) equals J(B A) |
| Identical sets | J(A A) equals 1 |
| Disjoint sets | J(A B) equals 0 when A and B share no elements |
| Sensitivity to duplicates | None sets only track distinct membership |

---

### 5.1 Jaccard Similarity Is Not Defined for Multisets by Default

Standard Jaccard similarity treats its inputs strictly as sets meaning repeated elements collapse to a single membership flag. If counts genuinely matter for example comparing two shopping carts where buying an item three times should count differently than buying it once a related measure called weighted Jaccard similarity is used. It divides the sum of the smaller count of each item by the sum of the larger count. Carts with 3 and 1 packets of Maggi give 1 divided by 3 for that item instead of a plain match.

---

## 6. Implementing Jaccard Similarity in Code

Because Python sets already support intersection and union directly implementing Jaccard similarity is a short direct translation of the formula with one small guard needed for the edge case where both input sets are empty that would otherwise divide by zero.

```python
def jaccard_similarity(set_a, set_b):
    set_a, set_b = set(set_a), set(set_b)
    if not set_a and not set_b:
        return 1.0  # two empty sets are considered identical by convention
    intersection_size = len(set_a & set_b)
    union_size = len(set_a | set_b)
    return intersection_size / union_size

def jaccard_distance(set_a, set_b):
    return 1 - jaccard_similarity(set_a, set_b)

tags_a = {"python", "backend", "api"}
tags_b = {"python", "api", "database"}

print("Jaccard similarity:", jaccard_similarity(tags_a, tags_b))
print("Jaccard distance:", jaccard_distance(tags_a, tags_b))

# Jaccard similarity: 0.5
# Jaccard distance: 0.5
```

The shared tags are python and api so the intersection has 2 elements. The union is python backend api and database with 4 elements. That gives 2 divided by 4 that is 0.5 for both the similarity and the distance.

---

### 6.1 Handling Very Large Sets

For sets containing millions of elements computing an exact intersection and union can become expensive. In those situations an approximation technique called MinHash is commonly used to estimate Jaccard similarity far more cheaply that is revisited briefly later in this lesson and covered more fully alongside hashing based approximate methods.

---

## 7. Contrasting Jaccard Similarity with Vector-Based Metrics

The Geometry module's Euclidean Manhattan and cosine similarity lessons all assume the inputs are numeric vectors of the same fixed length and dimension where each position means the same thing across every vector being compared. Jaccard similarity makes no such assumption: the two sets being compared can have completely different sizes and there is no notion of a shared coordinate axis.

This leads to a simple rule of thumb: reach for cosine similarity or Euclidean distance when comparing dense numeric representations such as embeddings and reach for Jaccard similarity when comparing raw collections of discrete items such as tags categories or purchased product IDs where converting to a numeric vector would be an unnecessary detour.

| Aspect | Jaccard similarity | Cosine similarity / Euclidean distance |
|---|---|---|
| Input type | Two sets of discrete items | Two numeric vectors of matching dimension |
| Cares about order or magnitude | No only membership | Yes magnitude and direction matter |
| Typical data | Tags categories word sets ID lists | Embeddings coordinates numeric features |
| Output range | 0 to 1 | Cosine: -1 to 1; Euclidean: 0 to infinity |

---

## 8. AI Relevance: Comparing Sets of Recommended Items

Recommendation systems frequently need to compare two users two sessions or two model versions by the set of items each one recommends or interacts with. Jaccard similarity gives a simple interpretable score for how much two recommendation lists overlap without needing any numeric embedding of the items involved.

A common use is comparing the top-K recommended items produced by two different model versions during an evaluation or comparing which items two similar users both purchased as a lightweight signal for user-based collaborative filtering where a high Jaccard similarity between two users' purchase sets suggests they may enjoy similar future recommendations.

---

## 9. AI Relevance: Document Similarity via Shared Word Sets

Treating each document as the set of distinct words or the set of distinct short phrases called shingles that appear in it turns document similarity into a Jaccard similarity computation. Two news articles covering the same event tend to share a large fraction of their distinct vocabulary giving them a high Jaccard similarity while two unrelated articles share very little.

This set based approach to text is coarser than modern embedding based similarity since it ignores word order meaning and synonyms entirely but it remains useful precisely because it is cheap requires no trained model and gives an easily explainable score: "these two documents share 40 percent of their distinct words."

---

### 9.1 Shingles Instead of Whole Words

Rather than splitting a document into individual words many implementations split it into overlapping sequences of a few consecutive words or characters called shingles or n-grams. Comparing documents through their sets of shingles rather than their sets of whole words captures some local word order information since a shared 3-word shingle is stronger evidence of real overlap than two documents merely sharing common individual words like "the" or "data".

```python
def jaccard_similarity(set_a, set_b):
    set_a, set_b = set(set_a), set(set_b)
    if not set_a and not set_b:
        return 1.0
    return len(set_a & set_b) / len(set_a | set_b)

def word_shingles(text, k=2):
    words = text.lower().split()
    return {" ".join(words[i:i + k]) for i in range(len(words) - k + 1)}

doc_1 = "dog bites man"
doc_2 = "man bites dog"

print(jaccard_similarity(set(doc_1.split()), set(doc_2.split())))   # 1.0
print(jaccard_similarity(word_shingles(doc_1), word_shingles(doc_2)))   # 0.0
```

The two sentences use exactly the same three words so their word sets give a Jaccard similarity of 1.0 even though they mean opposite things. Their 2 word shingles are {"dog bites" "bites man"} and {"man bites" "bites dog"} which share nothing so the similarity drops to 0.0. Shingles keep enough local order to tell these apart.

---

## 10. AI Relevance: Deduplication of Near-Identical Records

Data pipelines frequently contain near-duplicate records such as two customer entries that differ only by a typo or two scraped web pages that are copies of each other with minor formatting differences. Representing each record as a set of tokens such as words or character shingles and computing Jaccard similarity between records is a standard way to flag likely duplicates without requiring an exact string match.

A typical deduplication pipeline sets a similarity threshold for example flagging any pair of records with Jaccard similarity above 0.8 as likely duplicates for manual review or automatic merging. This threshold based approach tolerates small differences like a reordered word or a minor spelling variation that an exact string comparison would incorrectly treat as completely different records.

---

### 10.1 Choosing a Similarity Threshold

The right Jaccard similarity threshold for flagging duplicates depends entirely on the data and the cost of each type of mistake. A threshold set too low risks merging genuinely distinct records that happen to share some common tokens; a threshold set too high risks missing true duplicates that differ by more than a trivial amount. Teams typically tune this threshold empirically against a small hand-labeled sample of known duplicate and non-duplicate pairs.

---

## 11. Scaling Jaccard Similarity to Huge Collections: MinHash

Computing exact Jaccard similarity requires building the full intersection and union of two sets. That becomes slow when comparing millions of pairs of large sets such as deduplicating a web scale document collection against itself. MinHash estimates Jaccard similarity using a small fixed size signature per set instead of the full set. The key fact is this. If you hash every element with a random hash function and keep only the smallest hash value for each set then the chance that two sets have the same smallest value is exactly their Jaccard similarity. Repeating this with many hash functions and counting how often the minimums match gives an estimate.

This idea previews a theme that returns in the Hashing lesson of the ANN Search Mathematics module: instead of comparing full objects directly compress each one down to a compact signature such that similar objects are likely to produce matching signatures then compare the cheap signatures instead of the expensive originals. Libraries such as datasketch provide production ready MinHash and MinHash LSH so you rarely write it by hand.

```python
import hashlib

import numpy as np

def minhash_signature(items, num_hashes=256):
    signature = []
    for seed in range(num_hashes):
        smallest = min(
            int.from_bytes(hashlib.blake2b(f"{seed}:{item}".encode(), digest_size=8).digest(), "big")
            for item in items
        )
        signature.append(smallest)
    return np.array(signature)

def jaccard_similarity(set_a, set_b):
    return len(set_a & set_b) / len(set_a | set_b)

set_a = set(range(0, 800))
set_b = set(range(200, 1000))

sig_a = minhash_signature(set_a)
sig_b = minhash_signature(set_b)

print("exact Jaccard:", round(jaccard_similarity(set_a, set_b), 3))   # 0.6
print("MinHash estimate:", round(float(np.mean(sig_a == sig_b)), 3))   # 0.598
```

The two sets have 800 elements each and share 600 so the exact Jaccard similarity is 600 divided by 1000 that is 0.6. Each set is reduced to just 256 numbers and the fraction of matching positions gives 0.598. Using more hash functions makes the estimate tighter. With k hash functions the typical error is about the square root of J times (1 minus J) divided by k which is about 0.03 here.

---

## 12. Worked Example: Two Sets of Tags

Consider two articles tagged by an editorial system. Article A carries the tags {"machine learning" "python" "tutorial" "beginner"}. Article B carries the tags {"machine learning" "python" "advanced" "deployment"}.

---

### 12.1 Computing the Intersection and Union

The intersection the tags present in both articles is {"machine learning" "python"} that has 2 elements. The union every distinct tag appearing in either article is {"machine learning" "python" "tutorial" "beginner" "advanced" "deployment"} that has 6 elements.

| Quantity | Elements | Size |
|---|---|---|
| Set A (Article A tags) | machine learning python tutorial beginner | 4 |
| Set B (Article B tags) | machine learning python advanced deployment | 4 |
| Intersection (A and B) | machine learning python | 2 |
| Union (A or B) | machine learning python tutorial beginner advanced deployment | 6 |

Jaccard similarity is therefore 2 divided by 6 that equals approximately 0.333. Jaccard distance is 1 minus 0.333 that equals approximately 0.667. In plain terms the two articles share about a third of their combined distinct tags suggesting moderate but not strong topical overlap.

---

## 13. Common Mistakes

- Passing in lists with duplicate elements and expecting duplicates to increase the similarity score when Jaccard similarity only ever considers distinct set membership.
- Applying Jaccard similarity to numeric feature vectors directly when the data is really continuous and a vector based measure like cosine or Euclidean distance from the Geometry module is more appropriate.
- Forgetting the empty set edge case where both sets being compared are empty that naively divides zero by zero unless handled explicitly.
- Assuming a low Jaccard similarity between two documents means they are unrelated in meaning when it may only mean they use different specific vocabulary to discuss the same topic.
- Computing exact Jaccard similarity over millions of large sets without considering MinHash or another approximation leading to unnecessarily slow pipelines.

---

## 14. Practice: Compare Two Customer Purchase Sets

An e-commerce system wants to check whether two customers have similar taste using the set of distinct product categories each customer has purchased from. Customer 1 has purchased from categories {"electronics" "books" "home" "fitness"}. Customer 2 has purchased from categories {"books" "fitness" "outdoors"}.

```python
def jaccard_similarity(set_a, set_b):
    set_a, set_b = set(set_a), set(set_b)
    if not set_a and not set_b:
        return 1.0
    intersection_size = len(set_a & set_b)
    union_size = len(set_a | set_b)
    return intersection_size / union_size

customer_1 = {"electronics", "books", "home", "fitness"}
customer_2 = {"books", "fitness", "outdoors"}

# TODO: compute and print the Jaccard similarity between the two
# customers, then compute the Jaccard distance, and decide whether a
# similarity threshold of 0.4 would flag them as having similar taste
```

As a check on your work: the intersection here is {"books" "fitness"} size 2 and the union is {"electronics" "books" "home" "fitness" "outdoors"} size 5 giving a Jaccard similarity of 0.4 and a Jaccard distance of 0.6. Whether a threshold of 0.4 flags them depends on how the rule is written. A rule of similarity at least 0.4 flags them while a rule of similarity strictly greater than 0.4 does not so always state which comparison your pipeline uses.

---

## Key Takeaway

Jaccard similarity measures overlap between two sets as the size of their shared elements divided by the size of everything they contain combined giving a score between 0 and 1 that needs no numeric vector representation at all. It complements rather than replaces the vector based metrics from the Geometry module and is the natural choice whenever the underlying data is a collection of discrete items such as tags words or IDs.

In AI systems Jaccard similarity shows up quietly and constantly: comparing recommended item sets measuring document overlap through shared vocabulary and flagging near-duplicate records during data cleaning and for very large collections its ideas extend naturally into hashing based approximations like MinHash covered later in this curriculum.

