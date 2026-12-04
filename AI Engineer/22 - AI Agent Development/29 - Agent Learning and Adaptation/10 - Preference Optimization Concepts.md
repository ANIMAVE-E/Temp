# Preference Optimization Concepts

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-preference-optimization-concepts

Supervised fine tuning needs a perfect answer for every example. For many tasks it is far easier to show two answers and ask which is better. **Preference optimization** trains a model from such choices. The idea is to raise the chance of answers people prefer and lower the chance of answers they reject. One classic route first trains a reward model on the choices. It then uses reinforcement learning to push the main model toward high reward. This is often called RLHF. A newer route such as DPO uses the pairs directly with no separate reward model. Both keep the tuned model close to the starting model through a setting usually called beta. Without that anchor the model can collapse onto one style or exploit gaps in what people rewarded.

![The SFT model writes two answers. People pick the better one. A model learns what people reward. The model is shifted toward winners. It stays close to the start model](../images/aad-preference-optimization-concepts/overview.png)

*Learn from which answer people chose.*

This lesson explains the two main routes and the role of beta. It also covers what can go wrong. A Python example then learns rewards from staff choices for a tomato price helper and shows how beta changes the tuned model.

---

## 1. Understanding Preference Optimization

These words describe training from choices.

- **Preference pair:** Two answers to one prompt with the better one marked.
- **Reward model:** A model that scores answers the way people would.
- **RLHF:** Reinforcement learning from human feedback using a reward model.
- **DPO:** Direct preference optimization that trains on pairs without a reward model.
- **Reference model:** The starting model that the tuned model is kept close to.
- **KL divergence:** A measure of how far one set of chances has moved from another.

> 💡 **Think of It Like This**
> 
> Think of a market announcer at the tomato yard in Madanapalle. He already reads the day's rates correctly. Traders tell him which of two styles they like better each morning.
> 
> He slowly shifts toward the style they prefer. A good manager tells him not to change completely overnight or he may start shouting only one line that traders happened to cheer once.
> 
> **Traders' choices are preference pairs. Shifting toward them is preference optimization. Not changing completely is the anchor to the reference model.**

---

## 2. A Real Story: Too Many Caveats

Madanapalle is a town in Annamayya district of Andhra Pradesh. Its market is one of the largest tomato markets in India.

### 2.1 The Setup

A farmer producer group in Madanapalle used an agent to send daily tomato rates and selling advice by chat. Chairman Srinivasulu Naidu wanted short answers farmers could act on. Developer Kavya Chowdary had fine tuned a model on past rate messages.

### 2.2 What Went Wrong

The rates were right but many replies were long reports full of caveats. A few replies gave exact forecasts for next week that nobody could know. Writing a perfect reply for every case was too slow for the small team.

Farmers stopped reading the messages after the first week.

![The SFT model gave correct rates. Answers were buried in long caveats. Some answers invented exact forecasts. Farmers stopped reading them](../images/aad-preference-optimization-concepts/hedge.png)

*Correct is not the same as preferred.*

### 2.3 Learning From Choices

Kavya asked staff to compare answers instead.

> 💡 **Step by Step**
> 
> - The model wrote two replies for each real question.
> - Staff picked the better reply in a few seconds each.
> - Hundreds of choices were collected over two weeks.
> - A reward was learned for each style of reply.
> - The model was shifted toward high reward styles.
> - Beta was chosen so the model kept some variety.

---

## 3. Two Routes

Both routes use the same pairs.

![One route trains a reward model from pairs and then optimises with RL under a KL limit. The other uses a direct loss such as DPO to get a tuned model in one step](../images/aad-preference-optimization-concepts/two.png)

*Reward model first or direct.*

| Point | RLHF | DPO |
|---|---|---|
| Reward model | Trained separately | Not needed |
| Training loop | Generate and score and update | One loss on pairs |
| Cost | Higher | Lower |
| Flexibility | Can score new answers | Tied to the pairs given |

> **Golden Rule**
> 
> Keep the tuned model close to where it started. A loose anchor lets the model chase the reward and lose the skills it already had.

### 3.1 The Loss Behind Each Route

A reward model is trained with a pairwise loss. For each pair it takes the reward of the chosen answer minus the reward of the rejected one. The loss is minus the log of the sigmoid of that gap. This is the Bradley Terry model of choices. The `fit_reward` function in section 6 uses exactly this rule.

DPO skips the reward model. For each answer it compares the tuned model's log probability with the reference model's log probability. The gap for the chosen answer minus the gap for the rejected answer is multiplied by beta. The loss is minus the log of the sigmoid of that number. So the loss falls when the tuned model raises the chosen answer or lowers the rejected one compared with where it started. The short script below computes this loss for one pair with made up log probabilities.

```python
import math


def dpo_loss(chosen, rejected, ref_chosen, ref_rejected, beta):
    margin = (chosen - ref_chosen) - (rejected - ref_rejected)
    return -math.log(1 / (1 + math.exp(-beta * margin)))


ref_chosen, ref_rejected = -42.0, -40.0
cases = [
    ("same as reference", -42.0, -40.0),
    ("chosen up by 2", -40.0, -40.0),
    ("chosen up 2 and rejected down 4", -40.0, -44.0),
]
for beta in (0.1, 0.5):
    print(f"beta {beta}")
    for name, chosen, rejected in cases:
        loss = dpo_loss(chosen, rejected, ref_chosen, ref_rejected, beta)
        print(f"  {name:<32} loss {loss:.3f}")

```

Running it prints the following.

```text
beta 0.1
  same as reference                loss 0.693
  chosen up by 2                   loss 0.598
  chosen up 2 and rejected down 4  loss 0.437
beta 0.5
  same as reference                loss 0.693
  chosen up by 2                   loss 0.313
  chosen up 2 and rejected down 4  loss 0.049
```

When the tuned model equals the reference the loss is log 2 or about 0.693. Moving toward the chosen answer lowers it. A larger beta makes the same move count for more. In practice teams run DPO with libraries such as Hugging Face TRL. Related methods include KTO which learns from single thumbs up or thumbs down labels and ORPO which folds the preference step into SFT. GRPO is an RL method that scores a group of sampled answers against each other and is popular for tasks with checkable answers such as maths and code.

---

## 4. The Role of Beta

Beta sets how strongly the model is held near the reference.

| Beta | Effect |
|---|---|
| Large | Small moves and the model stays like the start |
| Medium | Clear shift toward preferred answers with variety kept |
| Small | Model collapses onto the single top style |

---

## 5. What Can Go Wrong

Choices carry their own risks.

- **Reward hacking:** The model finds answers the reward likes but people do not.
- **Collapse:** Every reply looks the same.
- **Rater bias:** Staff may prefer confident answers even when wrong.
- **Forgotten skills:** Tasks not covered by pairs can get worse.
- **Few pairs:** Small sets give shaky rewards.

---

## 6. Preference Optimization in Python

This example treats the model as choosing among four reply styles. The SFT model starts with chances that favour long reports. Staff compare pairs of replies and pick the one they like. A reward per style is fitted from the choices. The tuned policy is the reference chances reweighted by the reward with beta controlling the strength. RLHF and DPO both aim at this same target.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Real training works on every token of every reply but the balance between reward and reference is the same.

```python
import math
import random

STYLES = [
    "rate plus advice in two lines",
    "rate only",
    "long report with many caveats",
    "made up exact forecast",
]
REF_LOGITS = [0.0, 0.3, 0.6, -0.5]
HUMAN_TASTE = [2.0, 1.0, -0.5, -2.0]


def softmax(logits):
    top = max(logits)
    ex = [math.exp(x - top) for x in logits]
    s = sum(ex)
    return [e / s for e in ex]


def kl(p, q):
    return sum(pi * math.log(pi / qi) for pi, qi in zip(p, q) if pi > 0)


def make_pairs(n, rng):
    ref = softmax(REF_LOGITS)
    pairs = []
    for _ in range(n):
        a, b = rng.choices(range(4), weights=ref, k=2)
        if a == b:
            continue
        pa = 1 / (1 + math.exp(-(HUMAN_TASTE[a] - HUMAN_TASTE[b])))
        pairs.append((a, b) if rng.random() < pa else (b, a))
    return pairs


def fit_reward(pairs, steps=2000, lr=0.05):
    r = [0.0] * 4
    for _ in range(steps):
        grad = [0.0] * 4
        for w, l in pairs:
            p = 1 / (1 + math.exp(-(r[w] - r[l])))
            grad[w] += 1 - p
            grad[l] -= 1 - p
        r = [x + lr * g / len(pairs) * 4 for x, g in zip(r, grad)]
        mean = sum(r) / 4
        r = [x - mean for x in r]
    return r


def tuned_policy(reward, beta):
    ref = softmax(REF_LOGITS)
    weights = [q * math.exp(rw / beta) for q, rw in zip(ref, reward)]
    total = sum(weights)
    return [w / total for w in weights]


def show(name, probs, ref):
    cells = "  ".join(f"{p:>5.0%}" for p in probs)
    print(f"  {name:<14} {cells}   KL from start {kl(probs, ref):.2f}")


def main():
    rng = random.Random(21)
    pairs = make_pairs(800, rng)
    ref = softmax(REF_LOGITS)
    wins = [sum(1 for w, _ in pairs if w == k) for k in range(4)]
    print(f"{len(pairs)} preference pairs from staff")
    for k, s in enumerate(STYLES):
        print(f"  style {k}: {s:<32} chosen {wins[k]} times")
    reward = fit_reward(pairs)
    print()
    print("Learned reward per style  " + "  ".join(f"{r:+.2f}" for r in reward))
    print()
    print(f"  {'policy':<14} {'s0':>5}  {'s1':>5}  {'s2':>5}  {'s3':>5}")
    show("SFT start", ref, ref)
    for beta in (5.0, 1.0, 0.5, 0.1):
        show(f"beta {beta}", tuned_policy(reward, beta), ref)


main()
```

### 6.2 What You Will See

Save the file as preference_optimization.py and run `python preference_optimization.py`.

```text
571 preference pairs from staff
  style 0: rate plus advice in two lines    chosen 219 times
  style 1: rate only                        chosen 220 times
  style 2: long report with many caveats    chosen 108 times
  style 3: made up exact forecast           chosen 24 times

Learned reward per style  +1.84  +0.68  -0.68  -1.83

  policy            s0     s1     s2     s3
  SFT start        21%    28%    38%    13%   KL from start 0.00
  beta 5.0         29%    31%    32%     8%   KL from start 0.03
  beta 1.0         63%    27%     9%     1%   KL from start 0.53
  beta 0.5         87%    11%     1%     0%   KL from start 1.11
  beta 0.1        100%     0%     0%     0%   KL from start 1.56
```

### 6.3 How the Code Works

1. **make_pairs.** Draws two replies from the SFT model and lets staff pick one.
2. **fit_reward.** Learns a reward per style so winners score above losers.
3. **tuned_policy.** Multiplies each reference chance by the exponent of reward over beta.
4. **kl.** Measures how far the tuned chances moved from the start.
5. **main.** Prints the rewards and the tuned chances for four values of beta.

Look at the rewards. Two line advice scored highest and made up forecasts scored lowest. With beta 5.0 the model barely moved. With beta 1.0 two line advice rose to 63 percent while plain rates kept 27 percent. At beta 0.1 every reply used one style. That is collapse and shows why a small beta is risky.

### 6.4 Try These Changes Yourself

1. Use only 50 pairs and see how the rewards change.
2. Make staff prefer confident forecasts and watch the result.
3. Print the share of made up forecasts at each beta.

---

## 7. Common Mistakes

These mistakes turn preferences into problems.

### 7.1 Mistakes Teams Make

- No anchor to the starting model.
- Trusting rater choices without checking facts.
- Too few pairs for the number of styles.
- Not testing tasks the pairs did not cover.
- Using one rater for every pair.
- Judging success only by the reward score.

> **Golden Rule**
> 
> Check tuned answers with people and not only with the reward model. A rising reward score can hide answers that people dislike.

---

## 8. Interview Questions

These questions check whether you understand preference optimization.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a preference pair? | Two answers with the better one marked. |
| What does a reward model do? | Scores answers the way people would. |
| How does DPO differ from RLHF? | It trains on pairs without a reward model. |
| What does beta control? | How close the tuned model stays to the reference. |
| What is reward hacking? | Gaming the reward with answers people dislike. |
| What happens with a very small beta? | The model collapses onto one style. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Preferences are easier to collect than perfect answers.
- RLHF uses a reward model and DPO does not.
- Beta anchors the model to its start.
- Watch for collapse and reward hacking.
- Check results with people.

### 9.2 What Comes Next

Fine tuning is powerful but not always the right tool. The next lesson **When to Use Fine-Tuning** covers the cases where it pays off.

