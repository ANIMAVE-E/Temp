# Combinatorics

*AI Engineer › Statistics & Probability › Discrete Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/combinatorics

Combinatorics is the branch of mathematics devoted to counting: figuring out exactly how many ways something can happen without necessarily listing every single possibility by hand. It sounds almost too simple to deserve its own field yet counting correctly especially once a process involves several steps or thousands of possible choices turns out to require real technique. This lesson builds the foundational counting tools most importantly the fundamental counting principle that every later lesson on permutations and combinations builds directly on top of.

![From a multi-step choice process to the fundamental counting principle](../images/combinatorics/1785439733078-112624598.png)

*Counting principles are the shared foundation permutations and combinations both build on*

---

## 1. What Combinatorics Studies

At its core combinatorics answers one recurring question in many disguises: "how many distinct outcomes are possible." This shows up as how many different outfits can be assembled from a wardrobe how many different passwords satisfy a set of rules how many different ways a set of tasks can be scheduled and how many distinct configurations a machine learning experiment could try.

What makes combinatorics its own discipline rather than just careful listing is that the number of outcomes very quickly becomes far too large to list by hand sometimes larger than the number of atoms in the observable universe even for processes that sound modest when described in words. Combinatorics provides rules that compute the exact count directly without ever generating the full list.

---

## 2. The Fundamental Counting Principle

The fundamental counting principle also called the multiplication rule states that if one choice can be made in n1 ways and a second independent choice can then be made in n2 ways regardless of what the first choice was the two choices together can be made in n1 times n2 ways. The rule extends to any number of sequential independent choices: multiply the number of options at every stage together.

The word "independent" is doing important work here: the rule requires that the number of options at each stage does not depend on what was chosen earlier. Choosing a shirt from 4 options and then a pair of pants from 3 options where every shirt can be paired with every pair of pants gives 4 times 3 equals 12 total outfits since the pants choice does not shrink or change based on which shirt was picked.

```python
shirts = 4
pants = 3
outfits = shirts * pants
print(outfits)  # 12: every shirt can pair with every pair of pants
```

This single multiplication rule is the seed every other combinatorics formula in this lesson and the permutations and combinations formulas in the lessons ahead ultimately grows out of.

---

## 3. Extending the Rule to Many Sequential Choices

The fundamental counting principle is not limited to two stages; it extends cleanly to any number of sequential independent choices by simply multiplying every stage's option count together. A license plate made of 3 letters followed by 4 digits with every letter and digit chosen independently has 26 times 26 times 26 times 10 times 10 times 10 times 10 total possible plates one factor for each of the seven positions.

This is exactly why seemingly small building blocks produce enormous totals once combined across many stages: 26 letters and 10 digits are each individually modest numbers but multiplying seven of them together three letter-stages and four digit-stages produces 175760000 a total of more than 175 million.

```python
letters_per_position = 26
digits_per_position = 10

total_plates = (letters_per_position ** 3) * (digits_per_position ** 4)
print(total_plates)  # 175760000
```

---

## 4. The Addition Rule for Disjoint Alternatives

Where the multiplication rule combines sequential independent choices the addition rule handles a different situation: counting alternatives that cannot both happen at once mutually exclusive options. If an outcome can occur in n1 ways through one path or n2 ways through a completely separate non-overlapping path and never both simultaneously the total number of ways is n1 plus n2.

Choosing a snack that is either one of 5 kinds of fruit or one of 3 kinds of pastry but never both at the same time gives 5 plus 3 equals 8 total snack choices. Mixing up the addition rule and the multiplication rule is one of the most common combinatorics errors: multiplying here would incorrectly imply choosing a fruit and a pastry together that the "either or" framing explicitly rules out.

| Situation | Rule to use | Why |
|---|---|---|
| Choose a shirt then choose pants both happen together | Multiplication rule | Two sequential independent choices combine into one outcome |
| Choose either a fruit or a pastry not both | Addition rule | The two paths are mutually exclusive alternatives |

```python
fruit_options = 5
pastry_options = 3
snack_choices = fruit_options + pastry_options
print(snack_choices)  # 8: either a fruit OR a pastry, never both together
```

---

## 5. Choices With and Without Repetition

An important detail in any counting problem is whether a choice can be reused. When repetition is allowed every stage has the same full set of options available regardless of earlier choices so the fundamental counting principle applies directly with a constant option count at each stage. A 4 digit PIN where digits can repeat has 10 times 10 times 10 times 10 possibilities since every digit position independently has all 10 digits available.

When repetition is not allowed each choice removes one option from what remains available at the next stage so the option count shrinks by one at every subsequent stage. A 4 digit PIN where no digit may repeat has 10 times 9 times 8 times 7 possibilities instead since each digit chosen is no longer available for the remaining positions; this shrinking-options pattern is exactly the seed of the permutation formula covered in the very next lesson.

```python
# Repetition allowed: every position has all 10 digits available
with_repetition = 10 * 10 * 10 * 10
print(with_repetition)  # 10000

# No repetition: each chosen digit shrinks what remains for later positions
without_repetition = 10 * 9 * 8 * 7
print(without_repetition)  # 5040
```

---

## 6. Complementary Counting

Sometimes it is far easier to count everything that is not wanted and subtract rather than count the wanted outcomes directly. This technique called complementary counting relies on the fact that the count of a desired outcome plus the count of its opposite always equals the total number of possible outcomes so the desired count equals the total minus the opposite count.

Counting how many 4 digit PINs contain at least one repeated digit is awkward to count directly since "at least one repeat" covers many different repeat patterns. It is far easier to count the PINs with no repeated digit at all using the without-repetition count from the previous section and subtract that from the total count with repetition allowed.

```python
total_pins = 10 ** 4                    # 10000, repetition allowed everywhere
pins_no_repeat = 10 * 9 * 8 * 7          # 5040, no digit reused
pins_with_at_least_one_repeat = total_pins - pins_no_repeat
print(pins_with_at_least_one_repeat)     # 4960
```

---

## 7. Tree Diagrams as a Visual Counting Tool

A tree diagram lays out every stage of a multi-step choice process as branches: the first choice becomes the first level of branches from a single root then every one of those branches splits again for the second choice and so on. Counting the total number of leaf nodes at the very bottom of the tree gives the same answer the fundamental counting principle would compute directly but a tree diagram makes the branching structure and therefore the multiplication visually obvious.

Tree diagrams become impractical to draw once the number of stages or options grows large since the number of branches explodes exactly as fast as the count itself; a 3 stage process with 10 options each stage would require drawing 1000 leaf nodes. This is precisely why the fundamental counting principle exists: it computes the same total the tree would show without ever having to draw it.

Even when a tree diagram is too large to draw fully sketching just the first one or two levels by hand remains a useful way to double check that a proposed multiplication rule computation is using the correct option count at each stage catching mistakes before they propagate through the full calculation.

---

### 7.1 Simulating a Tree Diagram in Code

Generating every branch of a small tree diagram in code is a useful way to sanity check a hand computed count even though it becomes impractical for large option counts.

```python
from itertools import product

toppings = ["cheese", "pepperoni"]
sizes = ["small", "large"]
crusts = ["thin", "thick"]

all_combinations = list(product(toppings, sizes, crusts))
print(len(all_combinations))   # 8, matching 2 * 2 * 2
print(all_combinations[0])     # ('cheese', 'small', 'thin')
```

---

## 8. The Pigeonhole Principle

The pigeonhole principle is a simple but surprisingly powerful counting idea: if more than n items are placed into n categories at least one category must contain more than one item. It sounds almost too obvious to be useful yet it proves guarantees that would be very hard to establish any other way.

For example among any 13 people at least two must share a birth month since there are only 12 possible months the "pigeonholes" and 13 people the "pigeons" cannot each get their own exclusive month. Notice the principle guarantees that a collision exists somewhere without saying which two people or which specific month it happens to be.

> **Where this shows up in engineering**
> 
> The pigeonhole principle is the underlying reason hash collisions are mathematically guaranteed once more items are hashed than there are available hash buckets; no hash function however well designed can avoid this once the pigeonhole condition is met.

---

### 8.1 A Generalized Version

A stronger version of the principle states that if more than k times n items are placed into n categories at least one category must contain more than k items. With 25 items placed into 12 categories since 25 is more than 2 times 12 at least one category must contain 3 or more items a guarantee the basic version alone could not produce.

---

## 9. Why Combinatorics Underlies Permutations and Combinations

Permutations and combinations each covered in their own dedicated lesson right after this one are not separate topics bolted onto combinatorics; they are the two most common and most useful specific applications of the fundamental counting principle covered here. A permutation counts ordered arrangements and its formula is derived by directly applying the without-repetition shrinking-options pattern from section 5 one stage at a time exactly as done for the PIN example.

A combination counts unordered selections and its formula is derived by first counting permutations then correcting for the fact that different orderings of the same chosen items have been overcounted a correction that itself relies on knowing how many ways a fixed set of items can be arranged another straightforward counting principle question. Every formula in the next two lessons can in principle be rederived from scratch using nothing but the multiplication rule and careful bookkeeping about what has and has not been overcounted.

It is worth previewing the relationship precisely since the next lesson leans on it directly: the number of permutations of n items taken r at a time will be shown to equal n factorial divided by (n minus r) factorial and the number of combinations of n items taken r at a time will be shown to equal that same permutation count divided by r factorial dividing out the orderings that combinations intentionally treat as identical.

---

## 10. AI Relevance: Search Space Size in Combinatorial Optimization

Many problems in AI and operations research boil down to searching through a combinatorially large space of possible configurations to find the best one and combinatorics is exactly what tells you how large that space actually is before you start searching. Scheduling n tasks onto machines choosing a subset of features or deciding the order in which a delivery route visits a set of stops are all combinatorial optimization problems whose full search space size is computed with the tools in this lesson.

Knowing the exact size of a search space is what tells an engineer whether exhaustive brute force search is even feasible. A delivery route visiting 15 stops has 15 factorial possible orderings which is 1307674368000 or about 1.3 trillion that makes checking every single ordering computationally impossible and is exactly why heuristic and approximate search algorithms exist for this class of problem rather than brute force enumeration.

```python
import math

number_of_stops = 15
possible_route_orderings = math.factorial(number_of_stops)
print(possible_route_orderings)  # 1307674368000
```

> **Why brute force fails fast**
> 
> Factorial growth is so aggressive that even modest increases in problem size make brute force enumeration impossible almost immediately: 10 stops already has over 3.6 million orderings 15 stops has over a trillion and 20 stops has about 2.4 quintillion (2432902008176640000). Checking a billion routes every second would still take about 77 years for 20 stops.

Recognizing when a search space grows combinatorially rather than linearly with problem size is often the first most important step in deciding whether an exhaustive search is even remotely feasible.

---

## 11. AI Relevance: Hyperparameter Grid Search as a Counting Problem

Grid search a standard technique for tuning a machine learning model's hyperparameters is a direct application of the fundamental counting principle: if a learning rate is chosen from 4 candidate values a batch size from 3 candidate values and a regularization strength from 5 candidate values all independently of one another the total number of configurations to try is 4 times 3 times 5 exactly the multiplication rule from section 2.

This count grows extremely fast as more hyperparameters are added that is precisely why grid search becomes impractical beyond a handful of hyperparameters a phenomenon often called the combinatorial explosion of the search space and why alternatives such as random search or Bayesian optimization that do not require evaluating every single combination are preferred once the multiplication rule shows the full grid is too large to run exhaustively.

```python
learning_rates = [0.1, 0.01, 0.001, 0.0001]
batch_sizes = [16, 32, 64]
regularization_strengths = [0.0, 0.01, 0.1, 1.0, 10.0]

total_configurations = len(learning_rates) * len(batch_sizes) * len(regularization_strengths)
print(total_configurations)  # 60 configurations for a full grid search
```

| Hyperparameters tuned | Values each | Total grid search configurations |
|---|---|---|
| 2 | 4 | 16 |
| 3 | 4 | 64 |
| 5 | 4 | 1024 |
| 8 | 4 | 65536 |

---

## 12. Worked Example

A team is designing an experiment tracking ID made of one letter from A through Z followed by 2 digits from 0 through 9 where repetition is allowed followed by one of 3 possible experiment type codes. Compute the total number of distinct IDs possible and then compute how many of those IDs have two different digits using complementary counting.

```python
letters = 26
digits_per_position = 10
experiment_types = 3

total_ids = letters * (digits_per_position ** 2) * experiment_types
print(total_ids)  # 7800

total_digit_pairs = digits_per_position ** 2
same_digit_pairs = digits_per_position
different_digit_pairs = total_digit_pairs - same_digit_pairs
print(different_digit_pairs)  # 90

ids_with_different_digits = letters * different_digit_pairs * experiment_types
print(ids_with_different_digits)  # 7020
```

The total is 26 times 100 times 3 equals 7800. Out of the 100 digit pairs 10 repeat the same digit (00 11 up to 99) so 90 pairs use two different digits and 26 times 90 times 3 equals 7020. The full computation chains three separate counting ideas together: the multiplication rule combines the three independent stages letter digit pair and experiment type while complementary counting inside the digit-pair stage isolates exactly the "two different digits" condition without needing to enumerate every non-repeating pair by hand.

It is worth checking this kind of multi-stage answer with a smaller brute-forceable version of the same problem: shrinking the letter count to 2 and the digit range to 0 through 2 produces a small enough space to enumerate directly in code and compare against the formula-based count catching any off-by-one error before trusting the formula at full scale.

```python
from itertools import product

letters = ["A", "B"]
digits = ["0", "1", "2"]
types = ["x", "y", "z"]

all_ids = list(product(letters, digits, digits, types))
different = [i for i in all_ids if i[1] != i[2]]

print(len(all_ids), len(letters) * len(digits) ** 2 * len(types))                      # 54 54
print(len(different), len(letters) * (len(digits) ** 2 - len(digits)) * len(types))   # 36 36
```

---

## 13. Common Mistakes

- Multiplying option counts for alternatives that should be added treating an either-or situation as if both choices happen together.
- Applying the constant multiplication rule to a without-repetition process forgetting that the option count shrinks by one at every subsequent stage.
- Forgetting to check whether choices are truly independent before multiplying; if an earlier choice restricts what is available later a straight multiplication rule undercounts or overcounts.
- Trying to count a complex "at least one" condition directly instead of reaching for complementary counting leading to complicated and error prone case splitting.
- Assuming a search space is small enough to brute force without first actually computing its size using the fundamental counting principle.

Most of these mistakes come from skipping the step of explicitly asking three questions before computing anything: are the stages independent is repetition allowed and are the alternatives being combined actually mutually exclusive. Answering all three correctly first makes choosing between the multiplication rule the addition rule and complementary counting close to automatic.

---

## 14. Practice

Complete the function below to compute the total number of possible passwords of a given length built from a given alphabet size with repetition allowed then compute the number of those passwords that use every character position with a different symbol using complementary counting. For an alphabet of 26 and length 4 the three answers should be 456976 then 358800 then 98176.

```python
def total_passwords(alphabet_size: int, length: int) -> int:
    pass

def passwords_with_no_repeated_character(alphabet_size: int, length: int) -> int:
    pass

def passwords_with_at_least_one_repeat(alphabet_size: int, length: int) -> int:
    pass

print(total_passwords(26, 4))
print(passwords_with_no_repeated_character(26, 4))
print(passwords_with_at_least_one_repeat(26, 4))
```

As an extension modify passwords_with_at_least_one_repeat to instead compute the count using the addition rule directly by summing over exactly how many repeated positions occur and confirm both approaches agree; this is a useful way to build confidence that complementary counting was applied correctly.

> **Answer**
> 
> total_passwords returns alphabet_size ** length. passwords_with_no_repeated_character starts a result at 1 and multiplies it by alphabet_size then alphabet_size minus 1 and so on for length factors which gives 26 times 25 times 24 times 23 equals 358800. passwords_with_at_least_one_repeat returns the first minus the second: 456976 minus 358800 equals 98176.

---

## Key Takeaway

Combinatorics gives a small set of rules chiefly the multiplication rule for sequential independent choices the addition rule for mutually exclusive alternatives and complementary counting for awkward "at least one" conditions that compute exact counts of enormous outcome spaces without ever listing them. The pigeonhole principle adds guarantees such as unavoidable hash collisions that follow from counting alone.

Whether repetition is allowed at each stage changes the count dramatically and that single distinction is precisely what separates the permutation formula from a simple repeated multiplication.

These are not abstract exercises: computing a search space size before attempting brute force optimization and counting the total configurations in a hyperparameter grid before running it are both direct practical applications of the exact rules in this lesson. The next two lessons permutations and combinations take these rules and specialize them into the two most commonly needed formulas in all of applied counting.

