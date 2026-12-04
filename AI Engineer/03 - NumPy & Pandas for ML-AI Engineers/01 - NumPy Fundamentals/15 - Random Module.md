# Random Module

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/random-module

Every time you train a model randomness is quietly doing a lot of the work. The starting weights of your network the order your training examples get shuffled in which rows end up in your test set and which neurons get dropped during training all come from a random number generator. In data preparation and classic ML code that generator is very often NumPy's. If you don't control that randomness on purpose your experiments become impossible to repeat and debugging turns into chasing a ghost. This lesson walks through `numpy.random` end to end: the modern recommended way to generate random numbers why it replaced the old approach how seeding gives you reproducibility and the handful of generator methods you will reach for constantly as an ML engineer.

![Random Module](../images/random-module/1785441973285-516479885.png)

*Randomness shows up at almost every stage of a typical ML pipeline.*

---

## 1. Introduction

It helps to name the exact places randomness shows up before diving into the API itself. Once you see the list you'll notice that "random" in ML almost never means "arbitrary." It means "drawn from a controlled process so the model doesn't learn some accidental pattern in how the data happened to be ordered or initialized."

- Weight initialization: a network's weights start as small random numbers usually drawn from a normal or uniform distribution so different neurons don't all learn the exact same thing.
- Shuffling datasets: rows get reshuffled before each training epoch so the model doesn't memorize the order examples happen to appear in.
- Train and test splits: which rows land in training versus testing is a random decision and it needs to be a decision you can repeat.
- Dropout: during training a random subset of neurons gets temporarily switched off on each pass that helps prevent overfitting.
- Data augmentation: random crops rotations and flips applied to images or random word swaps in text all rely on the same random number tools.
- Sampling: picking a random batch from a large dataset or sampling a subset of rows for a quick experiment both come down to random selection.

All of these rely on the same underlying toolkit: `numpy.random`. NumPy actually ships two different ways to reach for randomness an older one built around global shared state and a newer one built around an explicit generator object. Understanding the difference between them is not just trivia it directly affects whether your experiments are reproducible.

> **What this lesson covers**
> 
> You will see both the legacy global state API and the modern Generator API understand exactly why the modern one is preferred learn how seeding gives you reproducibility and walk through the core generator methods you'll use constantly: `random` `integers` `normal` `choice` `shuffle` and `permutation`.

---

## 2. Modern vs Legacy Random APIs

NumPy has carried two parallel ways of generating random numbers for years. New code should almost always reach for the modern one but you will still run into the legacy one constantly in older codebases tutorials and papers' reference implementations so it's worth understanding both.

---

### 2.1 The Legacy Global State API

The original NumPy random API works by calling functions directly on the `numpy.random` module like `np.random.rand()` or `np.random.randint()`. Underneath these functions all read from and write to one single shared global random state that lives inside the module itself. You seed that global state with `np.random.seed(42)` and from that point on every call anywhere in your program pulls the next number out of that same shared stream.

```python
import numpy as np

np.random.seed(42)
print(np.random.rand())      # 0.3745401188473625
print(np.random.randint(10)) # 7

# both calls above advanced the SAME global stream
print(np.random.rand())      # 0.5986584841970366, the next number from that shared state
```

![The Legacy Global State API](../images/random-module/1785441973285-8714973.png)

*The legacy API funnels every call from every part of your program through one shared mutable object.*

The trouble is that this global state is shared by literally everything: your own code any library you import that also happens to call NumPy's legacy random functions even a testing framework running in the background. If two unrelated pieces of code both draw from that same global stream the order in which they happen to run changes what numbers each one gets. Reorder an import add an extra print statement that triggers a random call somewhere or upgrade a dependency that now calls `np.random` once more than it used to and your "reproducible" seeded run quietly stops being reproducible.

> **Gotcha: the legacy API is a shared mutable singleton**
> 
> Calling `np.random.seed()` resets state that every other consumer of `numpy.random` also reads from. Two libraries or even two unrelated modules in your own project drawing from that same stream can silently interfere with each other. This is exactly the class of bug that the modern Generator API was built to eliminate.

---

### 2.2 The Modern Generator API

The modern approach starts with `np.random.default_rng()` which returns a `Generator` object. That object holds its own private random state separate from the legacy global module state and separate from every other `Generator` you create. You call methods directly on that object like `rng.random()` or `rng.integers()` instead of calling functions on the module.

```python
import numpy as np

rng = np.random.default_rng(seed=42)
print(rng.random())      # 0.7739560485559633
print(rng.integers(10))  # 6

# a second, independent generator, completely unaffected by the one above
rng2 = np.random.default_rng(seed=123)
print(rng2.random())     # 0.6823518632481435, its own separate sequence
```

![The Modern Generator API](../images/random-module/1785441973286-744037654.png)

*Each Generator instance owns its own state. Nothing outside it can disturb its sequence of draws.*

Notice that `rng` and `rng2` above never touch each other. You decide who shares a generator. You can pass the same `rng` into a data loader a model initializer and a shuffling function so they all draw from one deliberately shared stream. Or you can give each of them its own generator. Either way it is an explicit choice you make in code not an accident of import order.

---

### 2.3 Why the Modern Generator Is Preferred

The core difference comes down to state ownership. The legacy API forces every consumer of randomness in your program to share one object whether they want to or not. The modern API lets each part of your code hold its own isolated independently seeded generator so behavior in one place can never leak into another place by accident.

| Aspect | Legacy np.random module | Modern Generator via default_rng |
|---|---|---|
| State ownership | One shared global state for the whole process | Each Generator instance owns its own private state |
| Interference risk | Any import or call anywhere can shift what you get next | Isolated from other generators and libraries |
| Reproducibility | Fragile and breaks if call order changes anywhere in the process | Robust as a given seed always produces the same sequence |
| Typical call style | np.random.seed(42) then np.random.rand() | rng = np.random.default_rng(42) then rng.random() |
| Recommended for new code | No and kept mainly for backward compatibility | Yes this is the officially recommended approach |

In practice this means new NumPy code and any ML code you write today should create a `Generator` with `default_rng()` right at the start and pass that single object wherever randomness is needed rather than calling `np.random.seed()` once and hoping every downstream function behaves.

---

## 3. Reproducibility via Seeding

Reproducibility is the entire point of seeding. A **seed** is just a starting number you hand to `default_rng()`. Every "random" number that generator produces afterward is actually the output of a deterministic algorithm running on that starting number. So the same seed used in the same order of calls produces the same sequence of draws every single time on any machine running the same NumPy version.

![Reproducibility via Seeding](../images/random-module/1785441973286-84018548.png)

*The same seed used the same way always produces the same sequence no matter how many times you run it.*

```python
import numpy as np

rng = np.random.default_rng(seed=7)
print(rng.integers(100, size=5))         # [94 62 68 89 57]

rng_again = np.random.default_rng(seed=7)
print(rng_again.integers(100, size=5))   # [94 62 68 89 57], identical
```

This matters enormously in ML work. When a model behaves oddly being able to rerun the exact same training loop and get the exact same weight initialization the exact same shuffle order and the exact same dropout mask lets you actually isolate what changed. Without a fixed seed every rerun is a different experiment and you can never be fully sure whether a fix actually fixed anything or the result just got lucky this time. Seeding is also what lets a teammate or a reviewer or your future self six months from now rerun your experiment and land on the same numbers you reported.

---

### 3.1 What a Seed Actually Does

A seed initializes the internal state of the generator's underlying algorithm (PCG64 by default for `default_rng`). Nothing NumPy produces is truly random in the physical sense. It is **pseudorandom**: a long well distributed sequence of numbers that looks random to statistical tests but is fully determined by that one starting seed. Give the same seed to the same version of NumPy and you get the same sequence back.

> **Pseudorandom not truly random**
> 
> This determinism is a feature not a limitation. It is exactly what makes seeded random number generation useful for science and engineering: you get numbers that behave statistically like randomness while still being fully reproducible whenever you need them to be.

---

### 3.2 When to Avoid True Randomness

If you call `np.random.default_rng()` with no seed at all NumPy pulls entropy from the operating system to seed itself and you get a genuinely different sequence on every run. During active model development that is almost always the wrong choice.

![When to Avoid True Randomness](../images/random-module/1785441973286-26950798.png)

*Skipping the seed during development turns every bug into a moving target.*

Picture debugging a training run that occasionally produces exploding gradients. Without a fixed seed every attempt to reproduce the failure uses a completely different weight initialization and a completely different shuffle order so the bug shows up on some runs and vanishes on others for no reason you can pin down. With a fixed seed you can rerun the exact same conditions as many times as you need add print statements step through with a debugger and trust that any change in behavior came from your code change not from a new roll of the dice.

> **A practical rule of thumb**
> 
> Fix a seed for every experiment while you are developing and debugging. Once a model is fully validated and you are running final production training it is reasonable to use a fresh unseeded run or a randomly chosen seed that you log and report alongside your results so the final numbers reflect genuine variation rather than one lucky roll.

---

## 4. Core Distributions and Generator Methods

With a `Generator` object in hand a handful of methods cover almost everything you'll need day to day as an ML engineer: drawing uniform floats drawing random integers drawing from a normal distribution sampling from an existing array and shuffling data. Each one is covered below with a small focused example.

---

### 4.1 Uniform Floats with rng.random

`rng.random()` returns a float sampled uniformly from the half open interval zero to one meaning zero is a possible result but one is not. Pass a shape to get back an entire array of them at once.

```python
rng = np.random.default_rng(seed=1)

single = rng.random()          # one float in [0.0, 1.0)
batch = rng.random(size=5)     # array of 5 floats, each in [0.0, 1.0)
print(single)   # 0.5118216247002567
print(batch)    # [0.9504637  0.14415961 0.94864945 0.31183145 0.42332645]
```

![Uniform Floats with rng.random](../images/random-module/1785441973287-324977070.png)

*rng.random gives you plain uniform floats the building block behind most other distributions.*

---

### 4.2 Random Integers with rng.integers

`rng.integers(low, high)` returns a random integer from `low` up to but not including `high`. This is what you reach for whenever you need a random index a random batch size or a random count of anything. Pass `endpoint=True` if you want `high` itself to be included.

```python
rng = np.random.default_rng(seed=1)

one_die_roll = rng.integers(1, 7)                # an integer from 1 through 6
random_indices = rng.integers(0, 1000, size=8)   # 8 random integers, each from 0 up to 999
print(one_die_roll)     # 3
print(random_indices)   # [511 755 950  34 144 822 948 249]
```

![Random Integers with rng.integers](../images/random-module/1785441973619-12786310.png)

*rng.integers is the go to method whenever you need a random index or count.*

---

### 4.3 Normal Draws with rng.normal

`rng.normal(loc, scale)` draws from a normal or Gaussian distribution where `loc` is the mean and `scale` is the standard deviation. This is the distribution behind many weight initialization schemes: you want a network's starting weights to be small random numbers clustered around zero not wildly spread out so training starts from a stable place.

```python
rng = np.random.default_rng(seed=1)

weights = rng.normal(loc=0.0, scale=0.05, size=(4, 3))
print(weights.shape)       # (4, 3)
print(weights.round(3))
# [[ 0.017  0.041  0.017]
#  [-0.065  0.045  0.022]
#  [-0.027  0.029  0.018]
#  [ 0.015  0.001  0.027]]
# about 99.7 percent of normal draws land within 3 standard deviations, here 0.15
```

![Normal Draws with rng.normal](../images/random-module/1785441973620-519611339.png)

*rng.normal is the distribution behind almost every weight initialization scheme in deep learning.*

> **Why normal and why small**
> 
> Real initialization schemes like Xavier (Glorot) or He initialization are a normal or uniform draw with a carefully chosen scale that depends on how many inputs and outputs the layer has. The math behind choosing that scale is a topic of its own but the underlying draw is exactly this kind of method. Deep learning frameworks such as PyTorch run these draws with their own generator which is why they have their own seed function.

---

### 4.4 Sampling with rng.choice

`rng.choice(array, size, replace)` picks random elements out of an existing array. With `replace=True` (the default) the same element can be picked more than once. With `replace=False` every picked element is unique. That is what you want for sampling a subset of rows without duplicating any of them. Asking for more unique items than the array holds raises a ValueError.

```python
data = np.array(['cat', 'dog', 'fish', 'bird', 'lion'])
rng = np.random.default_rng(seed=1)

with_dupes = rng.choice(data, size=8, replace=True)     # may repeat entries
no_dupes = rng.choice(data, size=3, replace=False)      # 3 distinct entries, never repeated
print(with_dupes)   # ['fish' 'fish' 'bird' 'lion' 'cat' 'cat' 'lion' 'lion']
print(no_dupes)     # ['lion' 'cat' 'dog']
```

![Sampling with rng.choice](../images/random-module/1785441973621-739603905.png)

*Whether replace is true or false decides if the same item can be picked twice.*

---

### 4.5 Shuffling In Place vs Permutation

`rng.shuffle(array)` reorders an array's elements randomly but it does so **in place**: the original array itself gets modified and the method returns nothing. `rng.permutation(array)` does the same kind of reordering but instead returns a brand new shuffled array and leaves the original untouched. On a 2D array both methods shuffle along the first axis by default so whole rows move together and each row keeps its values.

```python
rng = np.random.default_rng(seed=1)

original = np.array([0, 1, 2, 3, 4])
result = rng.shuffle(original)
print(result)            # None, shuffle returns nothing
print(original)          # [4 0 1 2 3], the original array itself was reordered

rng2 = np.random.default_rng(seed=1)
source = np.array([0, 1, 2, 3, 4])
shuffled_copy = rng2.permutation(source)
print(source)            # [0 1 2 3 4], unchanged
print(shuffled_copy)     # [4 0 1 2 3], a new reordered array
```

![Shuffling In Place vs Permutation](../images/random-module/1785441973621-621469099.png)

*Same idea different contracts: shuffle mutates permutation returns something new.*

| Aspect | rng.shuffle | rng.permutation |
|---|---|---|
| Modifies original array | Yes in place | No original is left untouched |
| Return value | None | A new shuffled array |
| Typical use | Reordering a dataset you already own and want to mutate directly | Getting a shuffled order without disturbing the source array |

---

## 5. Worked Example: Reproducible Train Test Split

Here is all of this put together in the exact shape you'll use it in practice: splitting a dataset into training and testing sets in a way that is fully reproducible because it is driven by one seeded generator.

```python
import numpy as np

# pretend we have 1000 rows of training data
num_rows = 1000
X = np.arange(num_rows)   # stand in for your actual feature rows

rng = np.random.default_rng(seed=42)

# shuffle a plain index array instead of shuffling X directly,
# so we can apply the exact same order to labels later too
indices = np.arange(num_rows)
rng.shuffle(indices)

split_point = int(num_rows * 0.8)
train_indices = indices[:split_point]
test_indices = indices[split_point:]

X_train = X[train_indices]
X_test = X[test_indices]

print(len(X_train), len(X_test))   # 800 200
print(X_train[:5])                 # [978 933 859 916 127], first 5 rows of the shuffled training set

# rerun with the same seed, and you get the exact same split every time
rng_repeat = np.random.default_rng(seed=42)
indices_repeat = np.arange(num_rows)
rng_repeat.shuffle(indices_repeat)
print(np.array_equal(indices, indices_repeat))   # True
```

![Worked Example: Reproducible Train Test Split](../images/random-module/1785441973622-833637949.png)

*Shuffle the index array with a seeded generator then slice it. Anyone with the same seed gets the same split.*

Shuffling the index array rather than shuffling the feature array directly is a small habit worth adopting. It means you can apply that exact same shuffled order to labels to a second array of extra features or to anything else tied row for row to your dataset and everything stays perfectly aligned.

> **Keep one generator or one seed per experiment**
> 
> Create a single `rng` at the top of your training script and pass it into every function that needs randomness: initialization shuffling splitting augmentation. Log the seed value alongside your results. That combination is what makes an experiment fully reproducible from a bare script.

---

### 5.1 Seeding the Other Random Sources Too

A NumPy generator only controls NumPy's draws. Python's built in `random` module and deep learning frameworks each keep their own state. A real training script that wants full reproducibility usually seeds all of them in one small helper. scikit-learn functions take a `random_state` argument and accept either an integer seed or a NumPy generator.

```python
import random
import numpy as np
import torch

def seed_everything(seed: int) -> np.random.Generator:
    random.seed(seed)          # Python's own random module
    torch.manual_seed(seed)    # PyTorch CPU and GPU generators
    return np.random.default_rng(seed)

rng = seed_everything(42)
print(rng.integers(100, size=3))   # [ 8 77 65]
print(torch.rand(2))               # tensor([0.8823, 0.9150])
```

Even with every seed fixed some GPU operations are not bit for bit deterministic so two runs on a GPU can still differ in the last few decimal places. For NumPy code on the CPU the same seed and the same NumPy version give identical results.

---

## 6. Wrap Up

Randomness in NumPy is not a side detail it is load bearing infrastructure for almost everything you do in ML engineering. The modern `default_rng()` approach gives you an isolated independently seeded `Generator` instance instead of a shared global state that anything in your process can quietly disturb. Seeding that generator is what turns "random" into "reproducible" which is exactly what you need while developing debugging and sharing results with other people.

- Prefer default_rng over the legacy np.random.seed plus module level functions for all new code.
- A Generator instance owns its own state so it cannot be disturbed by other libraries or other parts of your codebase.
- The same seed always produces the same sequence of draws that is essential for debugging and for others reproducing your results.
- rng.random gives uniform floats rng.integers gives random integers rng.normal gives Gaussian draws used constantly for weight init.
- rng.choice samples from an existing array with or without replacement depending on whether duplicates are acceptable.
- rng.shuffle reorders in place and returns nothing rng.permutation returns a new shuffled copy and leaves the original untouched.
- Fix a seed during development. Consider an unseeded or logged random seed only for a final production run.

Once this becomes second nature reproducibility stops being something you have to think hard about. It just falls out of always creating one seeded generator per experiment and threading it through every place your code needs a random number.

