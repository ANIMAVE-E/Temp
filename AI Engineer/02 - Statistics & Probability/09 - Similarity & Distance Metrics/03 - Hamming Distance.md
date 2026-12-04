# Hamming Distance

*AI Engineer › Statistics & Probability › Similarity & Distance Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/hamming-distance

Hamming distance answers one of the most literal questions any distance measure can ask: comparing two equal-length sequences position by position at how many positions do they simply disagree. There is no notion of how much two positions differ no square roots no angles only a plain count of mismatches. That simplicity is exactly what makes Hamming distance the workhorse metric for comparing binary codes hash values and fixed-length symbolic sequences throughout computing.

![Overview of Hamming distance](../images/hamming-distance/1785439732276-420730927.png)

*Counting mismatched positions between two equal-length sequences*

---

## 1. What Hamming Distance Measures

Hamming distance counts the number of positions at which two sequences of equal length differ. Given two strings bit vectors or symbol sequences of the same length it walks through them position by position and for every position where the two disagree it adds one to a running count. The final count is the Hamming distance.

Unlike Minkowski-family distances that measure how far apart numeric coordinates are Hamming distance only asks a yes or no question at each position: same symbol or different symbol. It makes no distinction between a small mismatch and a large one since for discrete symbols like bits or letters there is no meaningful notion of "how different" one mismatch is from another.

> **Named after Richard Hamming**
> 
> Hamming distance is named after Richard Hamming who introduced it in 1950 while working on error-detecting and error-correcting codes at Bell Labs a lineage that still shows up directly in how the metric is used today.

---

### 1.1 A Non-Binary Example

Hamming distance is not limited to bits. Any two equal-length sequences drawn from a fixed alphabet work including ordinary text strings DNA sequences drawn from the four-letter alphabet A C G T or even sequences of categorical labels like colors. The only requirement is that both sequences have the same length and use a comparable notion of position.

---

## 2. The Equal-Length Requirement

Hamming distance is only defined for two sequences of exactly the same length since it works by lining sequences up position by position and comparing each aligned pair. There is no position 6 to compare in a 5-character string so a 5-character and a 6-character string simply have no Hamming distance defined between them.

This is a meaningful restriction compared to something like Jaccard similarity that happily compares two sets of completely different sizes. In practice this restriction is rarely a problem because Hamming distance is almost always applied to data that is naturally fixed-length by construction such as hash codes binary embeddings or DNA sequences aligned to a common reference length.

---

### 2.1 What Happens with Mismatched Lengths

A correct implementation should raise an error or otherwise refuse to proceed if given two sequences of different lengths rather than silently comparing only up to the shorter length. Silently truncating hides a real problem: it treats two sequences as more similar than they actually are since every unmatched extra symbol is a real difference being ignored.

---

## 3. The Hamming Distance Formula

For two equal-length sequences x and y each with n positions Hamming distance sums across every position i an indicator that equals 1 when x at position i differs from y at position i and 0 when they match.

```text
Hamming distance formula:

d_H(x, y) = sum over i from 1 to n of  [ x_i != y_i ]

where [ x_i != y_i ] equals 1 if positions i disagree, else 0

Equivalently, for binary strings, Hamming distance equals the
number of 1s in the bitwise XOR of x and y (popcount of x XOR y).
```

That final equivalence using bitwise XOR is especially important for binary data: XOR-ing two bit strings produces a new bit string with a 1 wherever the original bits differed and a 0 wherever they matched so simply counting the 1 bits in that XOR result gives the Hamming distance directly without a per-bit loop.

---

### 3.1 Hamming Distance as a True Metric

Hamming distance satisfies all the formal requirements of a distance metric: it is always nonnegative it equals zero exactly when the two sequences are identical it is symmetric since swapping which sequence is compared first does not change the mismatch count and it satisfies the triangle inequality meaning the distance between two sequences never exceeds the sum of their distances through any third sequence of the same length.

---

## 4. Implementing Hamming Distance in Code

For general strings or sequences of arbitrary symbols Hamming distance is a straightforward position-by-position comparison. For binary data specifically it is usually implemented far more efficiently using bitwise XOR and a population count since modern CPUs and libraries can count set bits extremely quickly.

```python
def hamming_distance(seq_a, seq_b):
    if len(seq_a) != len(seq_b):
        raise ValueError("Hamming distance requires equal-length sequences")
    return sum(a != b for a, b in zip(seq_a, seq_b))

# General strings
print(hamming_distance("karolin", "kathrin"))  # 3

# Binary strings, via XOR and popcount
def hamming_distance_binary(int_a, int_b):
    return bin(int_a ^ int_b).count("1")

print(hamming_distance_binary(0b10110, 0b11100))  # 2

# Python 3.10+ has a built-in popcount on integers
print((0b10110 ^ 0b11100).bit_count())           # 2
```

---

### 4.1 Vectorized Computation for Many Comparisons

When comparing one query sequence against a large batch of stored sequences looping in plain Python becomes slow. Numpy can compute Hamming distance across an entire batch at once using vectorized not-equal comparisons and a sum that is dramatically faster than a Python-level loop over each stored sequence individually.

```python
import numpy as np

def hamming_distance_batch(query_bits, stored_bits_matrix):
    """query_bits: 1D numpy array of 0/1. stored_bits_matrix: 2D numpy
    array where each row is a stored code of the same length."""
    return np.sum(query_bits != stored_bits_matrix, axis=1)

query = np.array([1, 0, 1, 1, 0])
stored = np.array([
    [1, 0, 1, 1, 0],
    [1, 1, 1, 0, 0],
    [0, 0, 0, 1, 0],
])

print(hamming_distance_batch(query, stored))  # [0 2 2]
```

---

## 5. Hamming Weight and Its Relation to Hamming Distance

Hamming weight is the number of nonzero symbols in a single sequence most commonly the number of 1 bits in a binary string also called its popcount. Hamming distance between two binary strings is exactly the Hamming weight of their bitwise XOR connecting the two concepts directly: distance between two things equals the weight of what is different between them.

This relationship is why so many programming languages and hardware instruction sets provide an extremely fast built-in popcount operation: it is not just useful on its own for counting set bits it is also the core primitive that makes binary Hamming distance computation fast at scale since XOR followed by popcount reduces to two cheap hardware level operations.

---

### 5.1 Popcount as a Hardware Primitive

Most modern CPUs have a dedicated popcount instruction such as POPCNT on x86 that counts the set bits in a 64 bit word in one instruction. Programming languages expose it through built in functions such as `int.bit_count()` in Python and `np.bitwise_count` in NumPy 2. This is the low level reason binary Hamming distance computations can run so fast even over very large collections of codes.

---

## 6. Hamming Distance for Binary Vectors and Embeddings

Many systems represent data using binary vectors rather than continuous ones such as a 256-bit binary embedding of an image or a document where each bit encodes some coarse learned property. Hamming distance is the natural way to compare two such binary vectors since it directly counts how many of those learned bits disagree between them.

Binary embeddings and their Hamming distances are attractive specifically because they are compact and extremely cheap to compare relative to full floating point embeddings: a 256-bit binary vector uses 32 bytes of memory total while a 256-dimensional float32 vector uses 1024 bytes and comparing the binary version is a hardware-accelerated XOR and popcount rather than 256 floating point multiplications and additions.

---

### 6.1 How Binary Embeddings Are Produced

Binary embeddings are typically produced by taking a continuous embedding and applying a thresholding or hashing step such as checking whether each dimension or each random projection of the vector is positive or negative and recording a 1 or 0 accordingly. The random projections and hashing techniques used to produce these binary codes are covered in depth in the Random Projections and Hashing lessons of the ANN Search Mathematics module.

---

## 7. AI Relevance: Comparing Hash Codes and Binary Embeddings

Approximate nearest neighbor search frequently compresses high dimensional embeddings down into compact binary codes using a technique called locality sensitive hashing covered in full in the Hashing lesson of the ANN Search Mathematics module. Once two items are represented as binary hash codes Hamming distance becomes the standard way to measure how similar those codes are standing in as a cheap proxy for similarity in the original much larger embedding space.

This substitution is the whole point of the technique: comparing two 64-bit or 256-bit hash codes with Hamming distance is dramatically faster than comparing the original high dimensional vectors directly and if the hashing scheme was constructed well small Hamming distance between codes reliably corresponds to high similarity between the original items.

- Vector databases storing compact binary codes alongside or instead of full precision embeddings for a fast first-pass filter.
- Perceptual image hashing where visually similar images are designed to produce hash codes with small Hamming distance between them.
- Deduplicating near-identical binary fingerprints of files or media at scale using Hamming distance as the cheap comparison step.

---

## 8. AI Relevance and Beyond: Error Detection in Binary Transmission

Outside of AI specifically Hamming distance has its historical roots in detecting errors introduced when binary data is transmitted over a noisy channel such as a network link or storage medium that can occasionally flip a bit. If the received bit string has a nonzero Hamming distance from the transmitted one at least one bit was corrupted in transit.

A parity check one of the simplest error detection schemes is really just a Hamming distance idea in disguise. It detects any odd number of flipped bits but it cannot tell which bit changed and it cannot correct it. An even number of flips cancels out and slips through unnoticed.

---

### 8.1 Parity Bits in Practice

A simple parity scheme appends one extra bit so the total number of 1 bits including the parity bit is always even. If a receiver counts an odd number of 1 bits it knows the received word is at Hamming distance 1 or 3 or some other odd number from what was sent. If exactly two bits flip the count is even again and the error is missed.

```python
def add_even_parity(bits):
    return bits + [sum(bits) % 2]

def parity_ok(bits):
    return sum(bits) % 2 == 0

sent = add_even_parity([1, 0, 1, 1, 0, 0, 1])
print(sent, parity_ok(sent))            # [1, 0, 1, 1, 0, 0, 1, 0] True

one_flip = sent.copy()
one_flip[2] ^= 1
print(one_flip, parity_ok(one_flip))    # [1, 0, 0, 1, 0, 0, 1, 0] False

two_flips = one_flip.copy()
two_flips[5] ^= 1
print(two_flips, parity_ok(two_flips))  # [1, 0, 0, 1, 0, 1, 1, 0] True, error missed
```

---

## 9. Hamming Distance in Error-Correcting Codes

Error-correcting codes such as the Hamming code that Richard Hamming originally developed work by choosing a set of valid codewords such that every pair of valid codewords has a large minimum Hamming distance between them. If the minimum Hamming distance between any two valid codewords is d the code can detect up to d minus 1 bit errors and correct up to floor of (d minus 1) divided by 2 bit errors.

The intuition is geometric: if valid codewords are spread far apart measured in Hamming distance then a small number of bit flips leaves a corrupted codeword closer to its original codeword than to any other valid codeword so the receiver can correctly guess which codeword was intended and fix the error. The classic Hamming(7 4) code sends 4 data bits as 7 bits with a minimum distance of 3 so by the table below it corrects any single bit error.

| Minimum Hamming distance between codewords | Errors detectable | Errors correctable |
|---|---|---|
| 1 | 0 | 0 |
| 2 | 1 | 0 |
| 3 | 2 | 1 |
| 5 | 4 | 2 |

---

## 10. Hamming Distance Versus Euclidean and Manhattan Distance on Binary Data

It is worth noticing that for binary vectors specifically whose entries are only 0 or 1 Hamming distance and Manhattan distance from the Geometry module actually give the same numeric answer. Since |0 minus 1| equals 1 and |0 minus 0| equals |1 minus 1| equals 0 summing absolute differences across binary coordinates counts mismatches exactly the way Hamming distance does.

Squared Euclidean distance on binary vectors also happens to equal the Hamming distance since squaring 0 or 1 leaves it unchanged but plain Euclidean distance instead gives the square root of the Hamming distance a subtly different number. In practice Hamming distance is preferred for binary data specifically because it can be computed with XOR and popcount that is far faster than the floating point arithmetic implied by the Euclidean or Manhattan formulas.

---

### 10.1 A Small Numeric Comparison

Take binary vectors x = (1 0 1) and y = (0 0 1). Hamming distance is 1 since only the first position disagrees. Manhattan distance is |1-0| + |0-0| + |1-1| = 1 matching exactly. Euclidean distance is the square root of (1 squared + 0 + 0) that is also 1 in this case but that agreement is coincidental to having only a single mismatch; with two mismatches Euclidean distance would give the square root of 2 while Hamming and Manhattan distance would both still give the plain count of 2.

---

## 11. Computational Efficiency of Hamming Distance

One of the biggest practical advantages of Hamming distance is raw speed. Computing it for binary vectors reduces to a bitwise XOR followed by a population count both of which map to single extremely fast CPU instructions on modern hardware in stark contrast to the multiplications additions and square roots required by Euclidean distance.

This speed advantage compounds at scale: comparing a query hash code against millions of stored hash codes using Hamming distance can be orders of magnitude faster than comparing the corresponding full precision embeddings with cosine similarity or Euclidean distance that is precisely why binary hashing schemes trade off a small amount of accuracy for such large gains in comparison speed.

```python
import numpy as np

rng = np.random.default_rng(0)
embeddings = rng.normal(size=(100_000, 256)).astype(np.float32)
query = embeddings[42] + 0.3 * rng.normal(size=256).astype(np.float32)

codes = np.packbits(embeddings > 0, axis=1)   # 256 sign bits -> 32 bytes per vector
query_code = np.packbits(query > 0)

print(embeddings.nbytes // len(embeddings), codes.nbytes // len(codes))   # 1024 32

distances = np.bitwise_count(codes ^ query_code).sum(axis=1)
print(int(np.argmin(distances)), int(distances.min()))   # 42 18
```

This is binary quantisation in a few lines. Each 256 dimension float vector keeps only the sign of each dimension packed into 32 bytes. The query is a noisy copy of vector 42 and the XOR plus popcount search over 100000 codes still finds vector 42 first with 18 of its 256 bits flipped. Many vector databases use this as a fast first pass and then re-rank the top candidates with the full float vectors.

---

### 11.1 Storage Savings Alongside Speed

Beyond faster comparisons binary codes compared with Hamming distance also take far less memory to store than full precision embeddings. A collection of a billion 256-bit binary codes needs about 32 gigabytes of storage while the same collection as 256-dimensional float32 embeddings would need roughly 1 terabyte a difference that often determines whether an index fits in memory at all.

---

## 12. Worked Example: Comparing Two Sequences

Consider two 8-bit binary strings representing compact hash codes for two images: A equals 10110100 and B equals 10011100.

---

### 12.1 Comparing Position by Position

| Position | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| A | 1 | 0 | 1 | 1 | 0 | 1 | 0 | 0 |
| B | 1 | 0 | 0 | 1 | 1 | 1 | 0 | 0 |
| Match? | yes | yes | no | yes | no | yes | yes | yes |

Positions 3 and 5 disagree and every other position matches so the Hamming distance between A and B is 2. In a DNA-like context imagine A and B are short genetic sequences using letters instead of bits such as A equals "ACGTACGT" and B equals "ACCTACAT"; comparing position by position the same way positions 3 and 7 disagree giving a Hamming distance of 2 for that pair as well.

---

## 13. Common Mistakes

- Trying to compute Hamming distance between two sequences of different lengths by truncating to the shorter one silently hiding real differences instead of raising an error.
- Using Hamming distance on continuous non-discrete numeric data where a small numeric gap should count as a small difference when Hamming distance only ever records a match or a mismatch.
- Implementing binary Hamming distance with a slow bit-by-bit loop instead of using XOR followed by a hardware accelerated popcount.
- Confusing Hamming distance with Hamming weight that measures the nonzero symbols in a single sequence rather than the disagreement between two sequences.
- Assuming a small Hamming distance between two hash codes always guarantees high similarity between the original items when this depends entirely on the hashing scheme being well designed for that purpose as covered in the Hashing lesson.

---

## 14. Practice: Compare Two Binary Embedding Codes

A vector database stores compact 16-bit binary codes for fast candidate filtering before a more expensive precise comparison. Write a function that computes the Hamming distance between two 16-bit integers representing such codes using XOR and popcount and use it to compare a query code against three stored candidate codes to find the closest one.

```python
def hamming_distance_binary(int_a, int_b):
    return bin(int_a ^ int_b).count("1")

query_code = 0b1010110010110101
candidates = {
    "item_1": 0b1010110010110100,
    "item_2": 0b0101001101001010,
    "item_3": 0b1010110000110101,
}

# TODO: compute the Hamming distance from query_code to each candidate,
# print all three distances, and identify which candidate is closest
# (smallest Hamming distance) to the query code
```

As a check on your reasoning: item_1 differs from the query only in the last bit and item_3 differs only in one middle bit so both have a Hamming distance of 1. item_2 is the exact bitwise opposite of the query so its distance is the maximum possible 16. Because two candidates tie your code needs a tie rule such as keeping the first one found or returning both for the precise re-ranking step.

---

## Key Takeaway

Hamming distance counts the number of positions at which two equal-length sequences differ with no concept of how large a mismatch is only whether it exists. Its restriction to equal-length inputs is what makes it so fast in practice especially for binary data where it reduces to a bitwise XOR followed by a population count.

That combination of simplicity and speed is exactly why Hamming distance underlies error detection and correction in binary transmission and why it is the default way to compare compact hash codes and binary embeddings in modern approximate nearest neighbor systems. The next module ANN Search Mathematics builds on this in its Random Projections and Hashing lessons.

