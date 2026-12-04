# Preference Learning

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-preference-learning

Asking users to grade an answer from one to five gives noisy numbers. One user gives a four to everything and another never gives more than three. Asking which of two answers is better is easier and more reliable. People agree far more on comparisons than on scores. **Preference learning** turns many such choices into a model of what users like. Each answer is described by features such as whether it has prices or how long it is. A simple model learns weights for those features so that preferred answers score higher. The agent then writes several drafts and sends the one the model scores best. The same idea at large scale is used to train models from human preferences.

![Two answers are shown. The user picks the better one. A preference model is fit on the choices. New drafts are scored. The draft users would pick is sent](../images/aad-preference-learning/overview.png)

*Learning taste from choices.*

This lesson covers why comparisons beat ratings and how a preference model works. It also covers the traps in learning from choices. A Python example then learns what travellers like in trip plans from 600 choices.

---

## 1. Understanding Preferences

These words describe learning from choices.

- **Pairwise comparison:** Showing two answers and asking which is better.
- **Preference data:** A list of pairs with the winner marked.
- **Feature:** A measurable property of an answer such as length.
- **Preference model:** A model that gives higher scores to answers people prefer.
- **Reranking:** Writing several drafts and choosing the highest scoring one.
- **Agreement rate:** How often the model picks the same winner as people.

> 💡 **Think of It Like This**
> 
> Think of a homestay owner in Jhargram who prints two kinds of visitor guides. One is a long story about the forest and the other is a short card with room rates and the bus timetable. She asks guests which one they kept.
> 
> After a season she knows guests keep the card with prices far more often. She does not ask them to score the guides from one to ten.
> 
> **Asking which guide they kept is a pairwise comparison. Her sense of what guests keep is the preference model.**

---

## 2. A Real Story: The Long Trip Plans

Jhargram is a district in the west of West Bengal known for sal forests and old palaces and tribal villages. Many visitors come from Kolkata for short weekend trips.

### 2.1 The Setup

A homestay association in Jhargram ran an agent that wrote trip plans for guests. Coordinator Sumitra Hansda wanted plans that made guests book. Developer Rahul Mahato believed detailed plans looked more professional and told the agent to write long ones with friendly emojis.

### 2.2 What Went Wrong

Plans grew to five hundred words. The few facts guests needed such as room prices and bus times from Kolkata were buried in the middle. Star ratings were mixed and did not show why.

Bookings from the agent's plans fell by a third over two months.

![The team believed longer is better. The agent wrote long trip plans. Prices and bus times got lost. Guests booked elsewhere](../images/aad-preference-learning/long.png)

*A guess about taste that nobody tested.*

### 2.3 Asking Which One

Rahul changed how feedback was gathered.

> 💡 **Step by Step**
> 
> - For some guests the agent showed two short plan drafts side by side.
> - Guests tapped the one they liked better.
> - Each draft was described by a few features.
> - A small model learned weights for the features from 600 choices.
> - The agent wrote four drafts and sent the one with the best score.
> - The model was checked on choices it had not seen.

---

## 3. How a Preference Model Learns

The model compares the two drafts in each pair.

![The preference model learns from draft A with prices and draft B with emojis and the choice that A won and the features of each draft](../images/aad-preference-learning/pairs.png)

*Each choice nudges the weights.*

- **Score each draft:** Add up feature values times their weights.
- **Compare:** The bigger the score gap the surer the model is about the winner.
- **Learn:** If the model guessed wrong move weights toward the real winner.
- **Repeat:** Many passes over all pairs settle the weights.

This setup has a name. The chance that draft A beats draft B is the sigmoid of the score gap. That is the **Bradley Terry model** and it is fitted with ordinary logistic regression on feature differences. Reward models used in RLHF use the same pairwise loss. The only change is that a neural network reads the whole answer and gives the score instead of a few hand picked features. The lesson **Preference Optimization Concepts** later in this module shows how such choices are used to train the model itself.

> **Golden Rule**
> 
> Collect comparisons and not only ratings. People disagree on what a four means but agree on which of two answers is better.

---

## 4. Uses in Agents

Preference models appear in many places.

| Use | What It Does |
|---|---|
| Reranking drafts | Pick the best of several answers |
| Prompt choice | Compare two prompts by user picks |
| Reward model | Score answers during model training |
| Personal taste | Learn one user's style over time |

---

## 5. Traps in Preference Data

Choices carry biases too.

- **Position bias:** People pick the first option more often so swap the order.
- **Length bias:** Longer answers can look better at a glance.
- **Style over truth:** A confident wrong answer may win.
- **Narrow raters:** Choices from one group may not fit others.
- **Reward hacking:** An agent tuned to the model may exploit its blind spots.

---

## 6. Preference Learning in Python

This example describes each trip plan by four features. These are whether it lists prices and whether it gives the bus schedule plus its length and its emojis. Simulated guests have a hidden taste and pick between two random drafts. A logistic model learns weights from 600 choices and is tested on 300 new pairs. The old rule that longer is better is tested too. The learned model then picks the best of four drafts.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seeds are fixed.

```python
import math
import random

FEATURES = ["has prices", "has bus times", "length in 100 words", "uses emojis"]
HIDDEN = [1.6, 1.2, -0.5, -0.8]


def make_reply(rng):
    return [rng.randint(0, 1), rng.randint(0, 1), rng.uniform(1, 6), rng.randint(0, 1)]


def score(weights, reply):
    return sum(w * x for w, x in zip(weights, reply))


def user_prefers_first(a, b, rng):
    p = 1 / (1 + math.exp(-(score(HIDDEN, a) - score(HIDDEN, b))))
    return rng.random() < p


def make_pairs(n, seed):
    rng = random.Random(seed)
    pairs = []
    for _ in range(n):
        a, b = make_reply(rng), make_reply(rng)
        pairs.append((a, b, user_prefers_first(a, b, rng)))
    return pairs


def train(pairs, epochs=1500, lr=0.3):
    w = [0.0] * len(FEATURES)
    for _ in range(epochs):
        grad = [0.0] * len(w)
        for a, b, first in pairs:
            diff = [x - y for x, y in zip(a, b)]
            p = 1 / (1 + math.exp(-score(w, diff)))
            err = (1 if first else 0) - p
            for i, d in enumerate(diff):
                grad[i] += err * d
        w = [wi + lr * g / len(pairs) for wi, g in zip(w, grad)]
    return w


def agreement(weights, pairs):
    hits = 0
    for a, b, first in pairs:
        hits += (score(weights, a) > score(weights, b)) == first
    return hits / len(pairs)


def main():
    train_pairs = make_pairs(600, seed=1)
    test_pairs = make_pairs(300, seed=2)
    star_rule = [0.0, 0.0, 1.0, 0.0]
    learned = train(train_pairs)
    print("Learned weights from 600 choices")
    for name, w, h in zip(FEATURES, learned, HIDDEN):
        print(f"  {name:<20} learned {w:+.2f}   hidden {h:+.2f}")
    print()
    print("Agreement with real choices on 300 new pairs")
    print(f"  old rule longer is better  {agreement(star_rule, test_pairs):.0%}")
    print(f"  learned preference model   {agreement(learned, test_pairs):.0%}")
    print(f"  hidden true taste          {agreement(HIDDEN, test_pairs):.0%}")
    rng = random.Random(9)
    drafts = [make_reply(rng) for _ in range(4)]
    best = max(drafts, key=lambda d: score(learned, d))
    print()
    print("Four drafts for one trip question")
    for d in drafts:
        mark = "<- picked" if d is best else ""
        print(f"  prices {d[0]}  bus {d[1]}  words {d[2]*100:>4.0f}  emojis {d[3]}  score {score(learned, d):+.2f} {mark}")


main()
```

### 6.2 What You Will See

Save the file as preference_learning.py and run `python preference_learning.py`.

```text
Learned weights from 600 choices
  has prices           learned +1.49   hidden +1.60
  has bus times        learned +1.23   hidden +1.20
  length in 100 words  learned -0.48   hidden -0.50
  uses emojis          learned -0.63   hidden -0.80

Agreement with real choices on 300 new pairs
  old rule longer is better  39%
  learned preference model   74%
  hidden true taste          75%

Four drafts for one trip question
  prices 1  bus 1  words  234  emojis 0  score +1.60 
  prices 0  bus 1  words  351  emojis 0  score -0.46 
  prices 1  bus 0  words  464  emojis 0  score -0.74 
  prices 1  bus 1  words  179  emojis 0  score +1.86 <- picked
```

### 6.3 How the Code Works

1. **HIDDEN.** The real taste of guests that the model must discover.
2. **user_prefers_first.** Picks a winner with some randomness based on the hidden taste.
3. **train.** Fits weights on the feature differences of each pair by gradient steps.
4. **agreement.** Counts how often a set of weights picks the same winner as guests.
5. **main.** Compares the old rule with the learned model and reranks four drafts.

Look at the learned weights. They came close to the hidden taste with prices and the bus schedule positive and length and emojis negative. The old rule agreed with guests only 39 percent of the time which is worse than a coin. The learned model agreed 74 percent of the time which is almost as good as the hidden taste itself at 75 percent. Guests choose with some randomness so no model can reach 100 percent.

### 6.4 Try These Changes Yourself

1. Train on only 50 choices and see how the weights change.
2. Add a position bias where the first draft wins more often.
3. Add a feature for a map link and give it a hidden weight.

---

## 7. Common Mistakes

These mistakes teach the agent the wrong taste.

### 7.1 Mistakes Teams Make

- Guessing what users like without asking.
- Relying only on star ratings.
- Always showing the same draft first.
- Testing the model on the same choices it learned from.
- Ignoring correctness while learning style.
- Letting one group of users speak for all.

> **Golden Rule**
> 
> Test a preference model on choices it has not seen. A model that only fits its training pairs tells you nothing about new users.

---

## 8. Interview Questions

These questions check whether you understand preference learning.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why compare pairs instead of rating? | People agree more on which is better than on scores. |
| What does a preference model output? | A score that is higher for preferred answers. |
| What is reranking? | Writing several drafts and sending the best scored one. |
| What is position bias? | People favour the first option shown. |
| Why can no model reach 100 percent agreement? | People choose with some randomness. |
| What is reward hacking? | An agent exploiting blind spots in the preference model. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Ask which is better and not how good.
- Describe answers with clear features.
- Learn weights from many choices.
- Swap order and watch for length bias.
- Test on unseen pairs.

### 9.2 What Comes Next

All of this needs good data from users. The next lesson **Feedback Collection** covers how to gather it without annoying people.

