# Reinforcement Learning

*AI Engineer › Machine Learning Fundamentals › Introduction to Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/reinforcement-learning

Supervised unsupervised and semi-supervised learning all learn from a fixed dataset. Reinforcement learning works completely differently. It learns by taking actions and getting feedback over time.

![An agent taking an action in an environment and receiving a reward or penalty in return](../images/reinforcement-learning/1785841359920-362368531.png)

*This is exactly what reinforcement learning does: an agent learns by taking actions and receiving feedback as rewards or penalties.*

---

## 1. Introduction

### 1.1 What is it?

Reinforcement learning trains an agent to make decisions by taking actions in an environment and learning from the rewards or penalties it receives.

### 1.2 Why does it exist?

Some problems like playing a game or controlling a robot or deciding which notification to send have no fixed dataset of correct answers. The right move depends on what happens next and feedback often arrives late. Reinforcement learning exists to handle exactly this kind of problem.

### 1.3 Why should you learn it?

Reinforcement learning powers game playing AI and robotics. It is also one of the steps used to align chat models like ChatGPT with human preferences which matters for anyone working on LLMs. Understanding its basic idea rounds out your picture of the four types of Machine Learning.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A dog learning to sit through treats and praise is reinforcement learning in action. There is no fixed lesson plan just actions and rewards that shape behavior over time.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A quick commerce app has to decide which discount to show each user. There is no labeled answer for the right discount. Showing a discount and watching whether the user orders gives a reward. Over many users the system learns which offers work best while still trying new ones now and then.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without reinforcement learning problems involving a sequence of decisions with delayed feedback would have no natural Machine Learning approach to fall back on.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent | The decision maker that takes actions |
| Environment | The world the agent acts within |
| State | What the agent observes about the environment right now |
| Action | A choice the agent can make |
| Reward | Feedback telling the agent how good or bad its action was |
| Policy | The strategy the agent uses to pick its next action |
| Episode | One full run from start to finish such as one game |

### 3.2 Fundamental principles

An agent takes an action. The environment responds with a reward and a new state. The agent uses that reward to improve its future decisions. This cycle repeats many times. The agent must balance exploration which means trying actions it is unsure about and exploitation which means using the action that has worked best so far.

![An agent taking an action the environment giving a reward the agent learning from that reward and the cycle repeating](../images/reinforcement-learning/1785736867141-545041392.png)

*This loop act get feedback learn and repeat is the core of every reinforcement learning system.*

### 3.3 Important components

- The agent the system making decisions.
- The environment everything the agent interacts with.
- Rewards the feedback signal guiding the agent's learning.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent observes the current state of its environment.
> - It chooses an action based on its current strategy.
> - The environment responds with a reward and a new state.
> - The agent updates its strategy to earn better rewards in the future.

### 4.2 Internal processing

![Agent as the decision maker Environment as the world it acts in and Action and Reward as what it does and gets back four key pieces](../images/reinforcement-learning/1785736868880-84061702.png)

*These four pieces agent environment action and reward are present in every reinforcement learning setup.*

### 4.3 Data flow

There is no fixed dataset here. Data is generated continuously as the agent interacts with its environment over time.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This course focuses mainly on supervised and unsupervised learning since these are the most common types in everyday business applications. Reinforcement learning is introduced here as a concept.

![This course focusing on supervised and unsupervised learning with reinforcement learning getting a deeper look later](../images/reinforcement-learning/1785736870950-939795665.png)

*Reinforcement learning is introduced here conceptually with deeper coverage reserved for more specialized study.*

### 5.2 Component interaction

- The agent's policy is often a neural network. Deep reinforcement learning combines this lesson with the Deep Learning Fundamentals part of the course.
- The environment provides the ongoing stream of experience the agent learns from.
- Rewards guide every update to the agent's decision making strategy.

### 5.3 Scalability considerations

Reinforcement learning often requires a huge number of interactions to learn well making it computationally demanding compared to the other three types.

### 5.4 Where it fits in production

Reinforcement learning powers specialized systems like game-playing AI robotics control and some recommendation systems that adapt over time.

---

## 6. Examples

### 6.1 Beginner example

A simple game where an agent learns to avoid obstacles through trial and error guided only by rewards for surviving longer. The classic CartPole environment in Gymnasium works this way: the agent earns a point for every step the pole stays upright.

### 6.2 Intermediate example

A robot learning to walk by receiving positive rewards for forward progress and negative rewards for falling.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DeepMind's AlphaGo defeated world champion Lee Sedol at Go in 2016. It first learned from records of human games with supervised learning and then improved with reinforcement learning by playing against itself. Its successor AlphaGo Zero skipped the human games entirely and learned only through self play.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a very simple reinforcement learning setup called a two armed bandit. The agent picks left or right. Right pays a reward 80 percent of the time and left only 20 percent of the time but the agent does not know this.

```python
import numpy as np

rng = np.random.default_rng(42)
actions = ["left", "right"]
average_reward = {"left": 0.2, "right": 0.8}
action_values = {"left": 0.0, "right": 0.0}
times_chosen = {"left": 0, "right": 0}
learning_rate = 0.1
epsilon = 0.2

for episode in range(200):
    if rng.random() < epsilon:
        action = str(rng.choice(actions))
    else:
        action = max(action_values, key=action_values.get)
    reward = 1 if rng.random() < average_reward[action] else 0
    action_values[action] += learning_rate * (reward - action_values[action])
    times_chosen[action] += 1

print("Learned value of each action:", {a: round(v, 2) for a, v in action_values.items()})
print("Times each action was chosen:", times_chosen)
print("Best action now:", max(action_values, key=action_values.get))
```

### 7.2 Code explanation

- average_reward simulates the environment. The agent never reads it directly. It only sees the 0 or 1 reward after each action.
- action_values tracks how good the agent currently believes each action to be. Each update moves the estimate a little towards the latest reward.
- epsilon is the exploration rate. 20 percent of the time the agent picks a random action and the rest of the time it picks the action with the highest value so far.
- After 200 episodes the values sit close to the true rates of 0.2 and 0.8 and the agent chooses right most of the time.

Output: the learned values are about 0.21 for left and 0.82 for right. Right was chosen 180 times and left 20 times and the best action now is right. Notice that the agent learned the hidden reward rates purely from experience. A full reinforcement learning problem adds states so the best action can change from one situation to the next but the learn from reward loop is the same.

### 7.3 Best coding practices

- Start with the simplest possible environment when learning reinforcement learning concepts.
- Always keep some exploration. An agent that never explores can get stuck on the first action that looked good.
- Remember that reinforcement learning generally needs far more interactions than supervised learning needs examples.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Gymnasium the maintained successor of OpenAI Gym provides standard environments such as CartPole for practising reinforcement learning.
- Stable-Baselines3 provides tested implementations of popular algorithms such as PPO and DQN on top of PyTorch.
- Hugging Face TRL provides tools for reinforcement learning on language models.

### 8.2 Frameworks

Reinforcement learning needs its own specialised tools quite different from the scikit-learn tools used for supervised and unsupervised learning in this course.

### 8.3 Tools

Simulated environments let an agent practise safely before ever being deployed in the real world. Robots are usually trained in simulation first because crashing a simulated robot costs nothing.

### 8.4 When to use each

Consider reinforcement learning for problems involving a sequence of decisions with delayed feedback. The next lesson compares AI Machine Learning and Deep Learning precisely.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles problems with no fixed dataset of correct answers.
- Can discover strategies a human might never have thought to try.

### 9.2 Drawbacks

- Often needs a huge number of interactions to learn well.
- Designing a good reward signal is genuinely difficult and easy to get wrong.

### 9.3 Trade-offs

Reinforcement learning trades the simplicity of a fixed dataset for the ability to handle problems that unfold as a sequence of decisions over time.

### 9.4 Common mistakes

- Designing a reward signal that accidentally encourages the wrong behavior.
- Applying reinforcement learning to a problem that would be much simpler as supervised learning.

---

## 10. Best Practices

### 10.1 Industry standards

Only reach for reinforcement learning when a problem genuinely involves sequential decisions with delayed feedback.

### 10.2 Optimization techniques

Design your reward signal carefully. A poorly designed reward often leads to unexpected unwanted behavior.

### 10.3 Performance recommendations

Use a simulated environment for early testing whenever real-world interactions are costly or risky.

---

## 11. Real Company Usage

### 11.1 Google

DeepMind which is part of Google used reinforcement learning for AlphaGo and reported in 2016 that a similar approach cut the energy used for cooling its data centres by up to 40 percent.

### 11.2 OpenAI

OpenAI used reinforcement learning from human feedback known as RLHF to train InstructGPT and ChatGPT to follow instructions and give helpful answers.

### 11.3 Meta

Meta open sourced ReAgent formerly called Horizon an applied reinforcement learning platform it used for decisions such as which notifications to send.

### 11.4 Netflix

Netflix has written about using contextual bandits a simple form of reinforcement learning to choose which artwork to show for each title.

### 11.5 Amazon

Amazon researchers have published work on deep reinforcement learning for inventory management where the agent decides how much stock to order.

### 11.6 Microsoft

Microsoft Research maintains Vowpal Wabbit an open source library widely used for contextual bandit problems.

### 11.7 Production architecture

Reinforcement learning typically supports specialized systems like robotics or adaptive optimization alongside the more common supervised systems in production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple reinforcement learning setup where an agent learns to prefer a better action through repeated trials.

### 12.2 Step-by-step implementation

1. Define two or three possible actions each with a different hidden reward rate.
2. Implement a learning loop similar to this lesson's code with an epsilon for exploration.
3. Run many episodes and observe how the learned values shift toward the better action.
4. Try epsilon 0 and epsilon 0.5 and compare how often the best action gets chosen.
5. Discuss how you would design the reward signal for a real business problem of your choice.

### 12.3 Production-ready approach

A production-ready approach tests a reinforcement learning agent extensively in simulation before ever letting it act in the real world.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is designing a reward signal that technically maximises reward while missing the intended goal. This is called reward hacking. A well known OpenAI example is a boat racing agent that learned to circle and hit the same targets for points instead of finishing the race.

### 13.2 Debugging techniques

If an agent behaves strangely examine exactly what behavior its reward signal is actually encouraging.

### 13.3 Monitoring

Reinforcement learning systems need ongoing monitoring since an agent can develop unexpected strategies over time.

### 13.4 Logging

Log the agent's actions and rewards over time making it possible to trace how its behavior evolved.

### 13.5 Security

Test reinforcement learning agents thoroughly before deployment since a poorly trained agent can take genuinely harmful actions.

### 13.6 Cost optimization

Reinforcement learning often needs significant computation for training given how many interactions it typically requires.

---

## 14. Summary

### 14.1 Key takeaways

- Reinforcement learning trains an agent through actions and rewards not a fixed dataset.
- It suits problems with a sequence of decisions and delayed feedback.
- It generally needs far more interactions than supervised learning needs examples.

### 14.2 Important points to remember

- Reward design is one of the hardest and most important parts of this approach.
- An agent must balance exploring new actions with exploiting the best known one.
- Simulated environments let an agent practise safely before real deployment.
- This course focuses mainly on the supervised and unsupervised types covered earlier.

### 14.3 Quick revision

Reinforcement learning trains an agent through actions and rewards suited to problems with sequential decisions and delayed feedback. The next lesson compares AI Machine Learning and Deep Learning precisely completing this module's foundational concepts.

