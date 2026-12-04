# Hidden Markov Models

*AI Engineer › Machine Learning Fundamentals › Probability-Based Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/hidden-markov-models

The previous lesson covered Bayesian networks connecting variables through cause and effect. Hidden Markov Models bring this same probabilistic thinking to variables that unfold step by step over time where the true state is never directly observed.

![Hidden states transitioning over time each producing an observable output](../images/hidden-markov-models/1785842426547-523303645.png)

*This is exactly what a hidden Markov model captures: unseen states that change over time each producing something we can actually observe.*

---

## 1. Introduction

### 1.1 What is it?

A Hidden Markov Model represents a system that moves through a sequence of hidden states over time where only indirect observable signals of those states can actually be seen.

It is a special Bayesian network unrolled over time. At every time step there is one hidden state and one observation. The hidden state at step t points to the hidden state at step t + 1 and to the observation at step t. An HMM is fully described by three sets of numbers: the starting probabilities the transition probabilities and the emission probabilities.

### 1.2 Why does it exist?

Many real systems have a true underlying state that cannot be directly observed only inferred from visible clues. Hidden Markov Models exist to model exactly this kind of situation.

### 1.3 Why should you learn it?

Hidden Markov Models were the backbone of speech recognition for about three decades and are still used for gene finding protein family search part of speech tagging and regime detection in finance. Their algorithms (forward Viterbi and Baum-Welch) are classic dynamic programming that every ML engineer should be able to read.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> You cannot directly see whether it is sunny or rainy outside from inside a windowless room but you can observe whether a colleague walks in carrying an umbrella. A Hidden Markov Model captures exactly this kind of reasoning from indirect clues to a hidden state.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team analyzing customer behavior wants to infer a customer's true hidden intent like browsing versus ready to buy from their sequence of observable actions on a website. Hidden Markov Models are built precisely for this kind of inference.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Hidden Markov Models reasoning about a hidden evolving state from only indirect sequential observations would lack a solid mathematical framework.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hidden state | The true underlying condition that is never directly observed |
| Observation | The visible signal that hints at the hidden state |
| Start probability | The chance of each hidden state at the first time step |
| Transition probability | The chance of moving from one hidden state to another between time steps |
| Emission probability | The chance of seeing each observation while in a given hidden state |
| Markov assumption | The next hidden state depends only on the current hidden state and not on the older history |

### 3.2 Fundamental principles

An HMM makes two assumptions. First the Markov assumption: the next hidden state depends only on the current one. Second each observation depends only on the hidden state at that same time step. With these assumptions the probability of a whole sequence becomes a product of start transition and emission terms. That is what makes the algorithms fast.

![A hidden state of sunny or rainy not directly seen an observed behavior of carrying an umbrella or not and only the observed behavior actually being visible](../images/hidden-markov-models/1785752832773-429236910.png)

*This separation between hidden truth and observable clue is the defining idea behind every Hidden Markov Model.*

### 3.3 Important components

- Hidden states the true unobservable conditions the system moves through.
- Observations the visible signals produced by each hidden state.
- The start vector transition matrix and emission matrix. Every row of each must sum to 1.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the possible hidden states and their transition probabilities.
> - Define how likely each hidden state is to produce each possible observation.
> - Collect a sequence of actual observations over time.
> - Use these observations to infer the most likely sequence of hidden states.

### 4.2 Internal processing

HMMs answer three classic questions. Evaluation asks how likely an observation sequence is and is solved by the forward algorithm. Decoding asks for the most likely hidden state sequence and is solved by the Viterbi algorithm. Learning asks which probabilities best explain the data and is solved by the Baum-Welch algorithm which is a form of Expectation Maximisation. Forward and Viterbi both run in O(T × N²) time for T steps and N states. Checking every possible path would take N^T.

### 4.3 Data flow

Observations are read one step at a time. At each step the model carries forward a score for every hidden state. It combines the previous scores with the transition matrix and multiplies by how well each state explains the new observation. Viterbi keeps the best path into each state. The forward algorithm keeps the sum over all paths.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A Hidden Markov Model tracks a sequence of hidden states evolving over time where each hidden state produces its own observation. Only the chain of observations is visible while the hidden states remain unseen.

![Hidden states at time 1 2 and 3 connected in sequence with each hidden state producing an observation at that same time step](../images/hidden-markov-models/1785752834295-730611178.png)

*This sequential structure is exactly what lets Hidden Markov Models model behavior that changes and evolves over time.*

### 5.2 Component interaction

- Hidden Markov Models extend the Bayesian networks from the previous lesson to sequences. The same network structure repeats at every time step.
- Module 21 Time Series Machine Learning comes at sequences from another side. It turns past values into features for ordinary regression models.
- Gaussian processes covered next model a smooth continuous function instead of a set of discrete hidden states.

### 5.3 Scalability considerations

Inference cost grows linearly with sequence length and with the square of the number of hidden states. A few hundred states over long sequences are fine. Thousands of states (as in large speech systems) need pruning such as beam search which keeps only the best few paths at each step.

### 5.4 Where it fits in production

Hidden Markov Models are commonly used in production speech recognition bioinformatics sequence analysis and behavior modeling systems.

---

## 6. Examples

### 6.1 Beginner example

Use the umbrella story with two hidden states (0 is Sunny and 1 is Rainy) and two observations (0 is no umbrella and 1 is umbrella). The code implements the forward algorithm and the Viterbi algorithm in NumPy. Viterbi works with log probabilities so long sequences do not underflow to zero.

```python
import numpy as np

states = ["Sunny", "Rainy"]
start = np.array([0.6, 0.4])
transition = np.array([[0.7, 0.3],
                       [0.4, 0.6]])
emission = np.array([[0.9, 0.1],
                     [0.2, 0.8]])

observations = [0, 0, 1, 1, 0]

def forward(obs):
    alpha = start * emission[:, obs[0]]
    for o in obs[1:]:
        alpha = (alpha @ transition) * emission[:, o]
    return alpha.sum()

def viterbi(obs):
    n_steps, n_states = len(obs), len(start)
    best = np.zeros((n_steps, n_states))
    back = np.zeros((n_steps, n_states), dtype=int)
    best[0] = np.log(start) + np.log(emission[:, obs[0]])
    for t in range(1, n_steps):
        scores = best[t - 1][:, None] + np.log(transition)
        back[t] = scores.argmax(axis=0)
        best[t] = scores.max(axis=0) + np.log(emission[:, obs[t]])
    path = [int(best[-1].argmax())]
    for t in range(n_steps - 1, 0, -1):
        path.append(int(back[t][path[-1]]))
    return path[::-1], float(np.exp(best[-1].max()))

path, path_prob = viterbi(observations)
print("Observed umbrella:", observations)
print("P(observations):", round(forward(observations), 5))
print("Most likely weather:", [states[s] for s in path])
print("Probability of that path:", round(path_prob, 5))
```

```text
Observed umbrella: [0, 0, 1, 1, 0]
P(observations): 0.03255
Most likely weather: ['Sunny', 'Sunny', 'Rainy', 'Rainy', 'Sunny']
Probability of that path: 0.01411
```

Brute force over all 2^5 = 32 weather paths gives the same total and the same best path. Viterbi gets there without listing them.

### 6.2 Intermediate example

Viterbi gives the single best path. Sometimes you instead want the probability of each hidden state at each step given the whole sequence. The forward backward algorithm computes this by combining a forward pass and a backward pass. The same idea applies to customer intent (browsing or ready to buy) inferred from a click sequence.

```python
import numpy as np

start = np.array([0.6, 0.4])
transition = np.array([[0.7, 0.3], [0.4, 0.6]])
emission = np.array([[0.9, 0.1], [0.2, 0.8]])
observations = [0, 0, 1, 1, 0]
n = len(observations)

alpha = np.zeros((n, 2))
alpha[0] = start * emission[:, observations[0]]
for t in range(1, n):
    alpha[t] = (alpha[t - 1] @ transition) * emission[:, observations[t]]

beta = np.ones((n, 2))
for t in range(n - 2, -1, -1):
    beta[t] = transition @ (emission[:, observations[t + 1]] * beta[t + 1])

posterior = alpha * beta
posterior = posterior / posterior.sum(axis=1, keepdims=True)

for day, (obs, p_rain) in enumerate(zip(observations, posterior[:, 1]), start=1):
    print(f"Day {day} umbrella={obs}  P(Rainy | all observations) = {p_rain:.3f}")
```

```text
Day 1 umbrella=0  P(Rainy | all observations) = 0.103
Day 2 umbrella=0  P(Rainy | all observations) = 0.168
Day 3 umbrella=1  P(Rainy | all observations) = 0.862
Day 4 umbrella=1  P(Rainy | all observations) = 0.867
Day 5 umbrella=0  P(Rainy | all observations) = 0.228
```

These posterior probabilities are also the quantities Baum-Welch uses in its expectation step when it learns the matrices from unlabelled sequences.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Speech recognition used HMMs for decades. Each phoneme was modelled as a small HMM and audio frames were the observations. From around 2012 hybrid systems replaced the Gaussian emission models with deep neural networks while keeping the HMM for timing. Today most large systems are end to end neural models.

---

## 7. Code Implementation

### 7.1 Complete implementation

The NumPy code in 6.1 is a complete from scratch implementation. In practice you would use hmmlearn (pip install hmmlearn). Here is the same model with its CategoricalHMM class which is the class for discrete observations. Older tutorials use MultinomialHMM for this which now means something different in hmmlearn.

```python
import numpy as np
from hmmlearn import hmm

model = hmm.CategoricalHMM(n_components=2, random_state=42)
model.startprob_ = np.array([0.6, 0.4])
model.transmat_ = np.array([[0.7, 0.3], [0.4, 0.6]])
model.emissionprob_ = np.array([[0.9, 0.1], [0.2, 0.8]])

observations = np.array([[0, 0, 1, 1, 0]]).T
log_prob, hidden_states = model.decode(observations, algorithm="viterbi")
print("Most likely hidden state sequence:", hidden_states)
print("Probability of that path:", round(float(np.exp(log_prob)), 5))
```

```text
Most likely hidden state sequence: [0 0 1 1 0]
Probability of that path: 0.01411
```

### 7.2 Code explanation

- startprob_ transmat_ and emissionprob_ set the start transition and emission probabilities directly.
- Observations must be a column of integer symbols with shape (n_samples, 1).
- decode with algorithm="viterbi" returns the log probability of the best path and the path itself. predict returns just the path.
- To learn the matrices from data call fit on the observation sequences. hmmlearn then runs Baum-Welch. Pass lengths when you have several sequences stacked together.

### 7.3 Best coding practices

- Choose the number of hidden states using domain knowledge and compare a few choices with held-out log likelihood or BIC.
- Baum-Welch only finds a local optimum so fit several times with different random_state values and keep the best.
- Work with log probabilities for long sequences.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- hmmlearn for Gaussian categorical and mixture emission HMMs with a scikit-learn style API.
- pomegranate for flexible probabilistic models including HMMs.
- HMMER for profile HMM searches over protein and DNA sequences.

### 8.2 Frameworks

Probabilistic programming frameworks such as PyMC and NumPyro can express HMMs with custom emissions when hmmlearn's built-in types are not enough.

### 8.3 Tools

Classic speech toolkits such as HTK and Kaldi are built around HMMs. In bioinformatics HMMER and the Pfam database use profile HMMs to classify protein families.

### 8.4 When to use each

Use Hidden Markov Models when a system has a small number of hidden regimes observed through noisy signals over time and you want interpretable states. For long range patterns in large datasets prefer recurrent networks or Transformers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Models hidden evolving states from indirect observations naturally.
- Well-established efficient algorithms exist for training and inference.

### 9.2 Drawbacks

- Assumes the next state depends only on the current state which can be an oversimplification.
- Requires choosing the number of hidden states in advance.
- Baum-Welch can get stuck in poor local optima.

### 9.3 Trade-offs

Hidden Markov Models offer efficient well-understood tools for sequence modeling. But they trade away the ability to capture longer-range dependencies that more modern sequence models can handle.

### 9.4 Common mistakes

- Choosing too few or too many hidden states without validating the choice.
- Applying an HMM when the next state clearly depends on more than the current state.
- Multiplying raw probabilities over long sequences until they underflow to zero instead of using logs.

---

## 10. Best Practices

### 10.1 Industry standards

Choose the number of hidden states based on domain knowledge then validate using held-out data.

### 10.2 Optimization techniques

Use the Baum-Welch algorithm to learn transition and observation probabilities directly from data when they are not known in advance.

### 10.3 Performance recommendations

Compare a Hidden Markov Model against simpler baselines to confirm the added complexity is genuinely justified for your problem.

---

## 11. Real Company Usage

### 11.1 Speech recognition

HMM based acoustic models were the standard approach in speech recognition from the 1980s to the early 2010s. Open toolkits such as HTK CMU Sphinx and Kaldi are built on them.

### 11.2 Deep neural network hybrids

The 2012 paper Deep Neural Networks for Acoustic Modeling in Speech Recognition by researchers from Toronto Microsoft Google and IBM described replacing Gaussian emission models with neural networks inside the HMM framework.

### 11.3 Protein families

The Pfam database and the HMMER software use profile HMMs to classify protein sequences into families.

### 11.4 Gene finding

GENSCAN a widely cited gene prediction program uses a generalised HMM to find gene structures in DNA.

### 11.5 Part of speech tagging

Before neural NLP HMM taggers such as TnT labelled each word with its part of speech by treating tags as hidden states and words as observations.

### 11.6 Production architecture

Production speech recognition and bioinformatics pipelines have historically relied on Hidden Markov Models as a core sequence modeling component.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a Hidden Markov Model that infers hidden weather states from a sequence of observed umbrella-carrying behavior.

### 12.2 Step-by-step implementation

1. Define two hidden states like sunny and rainy.
2. Define transition and observation probabilities based on reasonable assumptions.
3. Create a sequence of observed umbrella-carrying behavior.
4. Use the model to infer the most likely hidden weather sequence.

### 12.3 Production-ready approach

A production-ready approach validates a Hidden Markov Model's inferred hidden states against known ground truth wherever it is available before deploying it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is defining probability rows that do not sum to 1. Another is passing observations as a flat 1D array when the library expects a column of shape (n_samples, 1).

### 13.2 Debugging techniques

If inferred hidden states look wrong double check the transition and emission probability tables for errors first.

### 13.3 Monitoring

Periodically retrain a production Hidden Markov Model as the underlying data patterns shift over time.

### 13.4 Logging

Log the inferred hidden state sequence alongside the raw observations for easier debugging and auditing later.

### 13.5 Security

HMMs add no special security risk. Sequences such as clickstreams or health signals are personal data so store and log them with the usual care.

### 13.6 Cost optimization

Keep the number of hidden states reasonable since computational cost grows with the size of the state space.

---

## 14. Summary

### 14.1 Key takeaways

- Hidden Markov Models represent a sequence of hidden states observed only through indirect signals.
- They are defined by start transition and emission probabilities.
- Forward Viterbi and Baum-Welch answer the evaluation decoding and learning questions.
- They assume the next state depends only on the current state.

### 14.2 Important points to remember

- Choose the number of hidden states based on domain knowledge.
- Validate transition and observation probabilities carefully.
- Consider more modern sequence models for longer-range dependencies.

### 14.3 Quick revision

Hidden Markov Models track a sequence of hidden states observed only through indirect signals foundational for many sequence-based problems. The next lesson covers Gaussian processes that take a different approach modeling a smooth continuous function instead of a fixed set of discrete states.

