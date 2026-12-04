# Hyperband

*AI Engineer › Deep Learning Fundamentals › Hyperparameter Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/hyperband

The previous lesson covered population-based training which evolves a whole population of models together and lets weak members copy strong ones. Hyperband takes a different and simpler approach. It stops weak trials early and spends the saved compute on the promising ones.

![Many configurations started with resources given adaptively and weak configurations stopped early](../images/hyperband/1785843326255-199368691.png)

*This is exactly what Hyperband does: it adaptively allocates more budget to promising configurations and cuts off weak ones early.*

---

## 1. Introduction

### 1.1 What is it?

Hyperband is a hyperparameter search strategy that starts many trials with a small compute budget and then repeatedly eliminates the worst performers while giving the survivors more resources. The budget is usually epochs but it can also be training samples or training time.

Hyperband was introduced by Lisha Li and colleagues in 2017. It is built on an older idea called successive halving. Its own contribution is to run successive halving several times with different starting points so you do not have to guess how aggressive the early cuts should be.

### 1.2 Why does it exist?

Hyperband exists because most random hyperparameter settings are clearly bad within the first few epochs. Training them to the end wastes compute. Stopping them early frees up budget to try many more settings or to train the good ones longer.

### 1.3 Why should you learn it?

Hyperband and its descendants are among the most widely used tuning strategies in practice. They are built into Optuna which is covered next and into Ray Tune and KerasTuner and cloud tuning services. Knowing how brackets and budgets work helps you set them sensibly instead of using defaults blindly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A TV singing competition does not let every contestant perform a full song in every round. The first round gives thousands of contestants 30 seconds each. The best third go to a round with a full verse. The best third of those get a full song on stage. Judges spend most of their time on the most promising few. Hyperband applies this same early elimination idea to hyperparameter trials.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team running many hyperparameter trials notices most of the compute is spent on trials that were clearly underperforming from early on. Hyperband directly reduces this waste by stopping weak trials early.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Hyperband teams running many hyperparameter trials would need to let every single one run to completion wasting significant compute on trials that were never going to perform well.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Budget or resource | What a trial consumes as it trains such as epochs or training samples or minutes |
| R | The maximum budget any single trial can receive such as 27 epochs |
| eta | The elimination factor. Each round keeps the best 1 out of every eta trials and multiplies their budget by eta. 3 is the usual default |
| Successive halving | The underlying algorithm that repeatedly keeps the best fraction of trials and gives them more budget |
| Bracket | One run of successive halving with a particular number of starting trials and starting budget |
| Hyperband | A search strategy that runs several brackets from very aggressive to no early stopping at all |

### 3.2 Fundamental principles

Running many hyperparameter trials to full completion wastes compute because most of them turn out to perform poorly anyway. Successive halving avoids this by judging trials after a small budget. But it has a dilemma. Start with many trials and a tiny budget and you might kill slow starters. Start with few trials and a large budget and you explore too little. Hyperband does not pick one answer. It runs a bracket for each choice and keeps the best result.

![Many hyperparameter trials running to full completion most turning out to perform poorly anyway and compute spent on these being wasted](../images/hyperband/1785764899070-633330294.png)

*This exact waste is precisely what Hyperband is designed to eliminate.*

### 3.3 Important components

- Successive halving which is the core algorithm that repeatedly eliminates the worst-performing fraction of trials.
- Brackets which trade the number of trials against the starting budget per trial. The most aggressive bracket starts R trials at budget 1 and the safest bracket trains a few trials at the full budget R with no stopping.
- Random sampling of new configurations at the start of every bracket.
- A total compute budget per bracket that is roughly the same for every bracket.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick the maximum budget R per trial and the elimination factor eta.
> - For each bracket sample a fresh set of random configurations and give each a small starting budget.
> - Evaluate all trials and keep only the best 1 out of every eta.
> - Multiply the survivors' budget by eta and continue training them.
> - Repeat until the bracket reaches budget R then move to the next bracket and finally return the best configuration found.

### 4.2 Internal processing

Internally Hyperband computes s_max which is log of R to base eta. With R = 27 and eta = 3 that is 3 so there are 4 brackets. Bracket s starts n trials at budget R divided by eta to the power s where n is chosen so that every bracket costs roughly the same total compute. The code in section 6.1 prints this exact schedule.

### 4.3 Data flow

Validation metrics from each round flow into the elimination step which decides which trials continue to the next round with a larger budget. The best configuration across all brackets is the output. Trials that resume should continue from their checkpoint rather than restart so that earlier epochs are not wasted.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Hyperband starts many trials with a small compute budget keeps only the best-performing fraction then gives survivors a bigger budget and repeats.

![Starting many trials with a small compute budget keeping only the best-performing fraction and giving survivors a bigger budget before repeating](../images/hyperband/1785764900498-682739285.png)

*This repeating elimination cycle is the entire core mechanism behind Hyperband.*

### 5.2 Component interaction

- Hyperband uses random search from an earlier lesson to pick the configurations at the start of each bracket. BOHB replaces this with Bayesian optimization from an earlier lesson.
- It relies on early stopping from an earlier module applied systematically across many trials at once.
- Population-based training from the previous lesson reuses weak trials while Hyperband simply discards them.
- Optuna covered next provides HyperbandPruner and SuccessiveHalvingPruner as ready to use options.

### 5.3 Scalability considerations

Plain Hyperband is synchronous. A round must wait for all its trials before deciding who survives so idle GPUs wait for slow trials. ASHA which is Asynchronous Successive Halving promotes a trial as soon as it is in the top fraction of trials seen so far at its level. This keeps hundreds of workers busy and is what Ray Tune's ASHAScheduler uses.

### 5.4 Where it fits in production

Hyperband style schedulers are used in production tuning pipelines to make efficient use of limited GPU budgets. Teams usually set R to the number of epochs they would train a final model for and let the scheduler decide where the compute goes.

---

## 6. Examples

### 6.1 Beginner example

Printing the Hyperband schedule for a maximum budget of 27 epochs and eta = 3. No training happens here. It only shows how many trials each bracket starts and how the budget grows.

```python
import math

R, eta = 27, 3
s_max = round(math.log(R, eta))

for s in range(s_max, -1, -1):
    n = math.ceil((s_max + 1) / (s + 1) * eta ** s)
    r = R / eta ** s
    rounds = []
    for i in range(s + 1):
        n_i = n // eta ** i
        r_i = int(r * eta ** i)
        rounds.append(f"{n_i} trial(s) x {r_i} epochs")
    print(f"bracket s={s}: " + "  ->  ".join(rounds))
```

```text
bracket s=3: 27 trial(s) x 1 epochs  ->  9 trial(s) x 3 epochs  ->  3 trial(s) x 9 epochs  ->  1 trial(s) x 27 epochs
bracket s=2: 12 trial(s) x 3 epochs  ->  4 trial(s) x 9 epochs  ->  1 trial(s) x 27 epochs
bracket s=1: 6 trial(s) x 9 epochs  ->  2 trial(s) x 27 epochs
bracket s=0: 4 trial(s) x 27 epochs
```

Bracket s=3 is the most aggressive. It tries 27 configurations but judges them after just 1 epoch. Bracket s=0 is plain random search with 4 configurations trained fully. Each bracket costs about 108 epochs in total.

### 6.2 Intermediate example

Comparing the compute used by successive halving against plain random search with scikit-learn. HalvingRandomSearchCV uses the number of training samples as the budget. It still needs the enable_halving_search_cv import because the feature is marked experimental.

```python
from scipy.stats import loguniform
from sklearn.datasets import load_digits
from sklearn.experimental import enable_halving_search_cv
from sklearn.model_selection import HalvingRandomSearchCV, RandomizedSearchCV
from sklearn.svm import SVC

X, y = load_digits(return_X_y=True)
params = {"C": loguniform(1e-2, 1e3), "gamma": loguniform(1e-5, 1e-1)}

full = RandomizedSearchCV(SVC(), params, n_iter=40, cv=3, random_state=0).fit(X, y)
halving = HalvingRandomSearchCV(SVC(), params, n_candidates=40, factor=3,
                                resource="n_samples", cv=3, random_state=0).fit(X, y)

full_budget = 40 * len(X)
halving_budget = sum(int(n) * int(r) for n, r in zip(halving.n_candidates_, halving.n_resources_))
print("rounds (candidates, samples):",
      [(int(n), int(r)) for n, r in zip(halving.n_candidates_, halving.n_resources_)])
print(f"random search   sample budget {full_budget}  best CV accuracy {full.best_score_:.4f}")
print(f"halving search  sample budget {halving_budget}  best CV accuracy {halving.best_score_:.4f}")
```

```text
rounds (candidates, samples): [(40, 60), (14, 180), (5, 540), (2, 1620)]
random search   sample budget 71880  best CV accuracy 0.9750
halving search  sample budget 10860  best CV accuracy 0.9679
```

Successive halving judged all 40 candidates on just 60 samples and only gave 1620 samples to the final 2. It used about 15 percent of the budget and got close to the best accuracy. It did not find the very best setting here which shows the real risk of judging on a small budget.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Amazon SageMaker Automatic Model Tuning offers Hyperband as a built-in strategy. KerasTuner provides a Hyperband tuner and Weights and Biases sweeps can stop runs early with Hyperband. Teams pick these when each training run takes hours and they want to try dozens of settings within a fixed GPU budget.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working Hyperband implementation. A made up val_loss function stands in for real training so it runs instantly. Loss falls with more epochs and the final loss depends on how good the learning rate and dropout are.

```python
import math
import random

random.seed(42)


def sample_config():
    return {"lr": 10 ** random.uniform(-4, -1), "dropout": random.uniform(0.0, 0.5)}


def val_loss(config, epochs):
    lr_penalty = (math.log10(config["lr"]) + 2.5) ** 2
    final = 0.20 + 0.10 * lr_penalty + 0.2 * abs(config["dropout"] - 0.2)
    return final + 1.0 / (1 + epochs * config["lr"] * 30)


def hyperband(R=27, eta=3):
    s_max = round(math.log(R, eta))
    best, used = (math.inf, None), 0
    for s in range(s_max, -1, -1):
        n = math.ceil((s_max + 1) / (s + 1) * eta ** s)
        r = R / eta ** s
        trials = [sample_config() for _ in range(n)]
        for i in range(s + 1):
            r_i = int(r * eta ** i)
            scored = sorted(((val_loss(c, r_i), c) for c in trials), key=lambda x: x[0])
            used += len(trials) * r_i
            if scored[0][0] < best[0]:
                best = scored[0]
            trials = [c for _, c in scored[: max(1, len(trials) // eta)]]
        print(f"bracket s={s} done  best so far {best[0]:.4f}")
    return best, used


(loss, config), epochs_used = hyperband()
n_configs = 27 + 12 + 6 + 4
print(f"best loss {loss:.4f}  lr {config['lr']:.4f}  dropout {config['dropout']:.2f}")
print(f"epochs used: {epochs_used}  vs {n_configs * 27} to train all {n_configs} configs fully")
```

```text
bracket s=3 done  best so far 0.3666
bracket s=2 done  best so far 0.3642
bracket s=1 done  best so far 0.3642
bracket s=0 done  best so far 0.3283
best loss 0.3283  lr 0.0238  dropout 0.21
epochs used: 423  vs 1323 to train all 49 configs fully
```

### 7.2 Code explanation

- Each bracket samples fresh random configurations and runs successive halving on them.
- In every round the trials are sorted by loss and only the best 1 out of eta = 3 continue. Their budget is multiplied by 3.
- Hyperband tried 49 configurations for 423 epochs in total. Training all 49 for the full 27 epochs would cost 1323 epochs which is about three times more.
- In this run the best configuration was sampled in bracket s=0 which trains every trial fully. Each bracket sees different random configurations and the safe bracket also gives slow starters a fair chance. That is why Hyperband keeps it.

### 7.3 Best coding practices

- Use an established implementation such as Optuna's HyperbandPruner or Ray Tune's ASHAScheduler or KerasTuner's Hyperband for real projects.
- Set R to the budget a final model would really get and keep eta at 3 unless you have a reason to change it.
- Make trials resume from checkpoints when they are promoted so earlier epochs are not repeated.
- Report the validation metric at every budget step so the scheduler has something to compare.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Optuna covered in the next lesson provides HyperbandPruner and SuccessiveHalvingPruner.
- Ray Tune provides HyperBandScheduler and the asynchronous ASHAScheduler and HyperBandForBOHB.
- KerasTuner provides keras_tuner.Hyperband for Keras models.
- Scikit-learn provides HalvingGridSearchCV and HalvingRandomSearchCV for successive halving.

### 8.2 Frameworks

Most modern hyperparameter tuning libraries provide Hyperband or asynchronous successive halving as a built-in option. Cloud services such as SageMaker Automatic Model Tuning also offer it.

### 8.3 Tools

Experiment tracking tools can visualize how many trials survive each elimination round helping confirm Hyperband is behaving as expected.

### 8.4 When to use each

Use Hyperband when running many hyperparameter trials under a limited compute budget and when early validation scores are a fair guide to final scores. Use Bayesian optimization from an earlier lesson when each trial is cheap and you can afford to run them fully. Use BOHB to get both.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly reduces wasted compute compared to running every trial to completion.
- Simple to understand and implement compared to more complex adaptive methods like population-based training from the previous lesson.
- Hedges against bad early judgements by including brackets with little or no early stopping.
- Works with any model that reports a validation score during training.

### 9.2 Drawbacks

- Can prematurely eliminate a trial that would have improved significantly with more training time.
- Requires a meaningful way to measure early performance that correlates with final performance.
- Samples configurations randomly so it does not learn from earlier results unless combined with Bayesian optimization as in BOHB.
- The synchronous version leaves workers idle while waiting for the slowest trial in a round.

### 9.3 Trade-offs

Hyperband trades the small risk of eliminating a slow-starting but ultimately strong trial for significant overall compute savings across many trials.

### 9.4 Common mistakes

- Using too aggressive a budget schedule so trials are cut after a few noisy steps.
- Applying Hyperband to a task where early performance does not correlate well with final performance such as training with a long learning rate warmup.
- Restarting promoted trials from scratch instead of resuming from a checkpoint.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice uses Hyperband or asynchronous successive halving as a compute-efficient default for hyperparameter search on deep learning models.

### 10.2 Optimization techniques

Choose R and eta and the minimum budget so that even the smallest budget is long enough for scores to be meaningful. If warmup lasts 2 epochs then a 1 epoch minimum budget is too small.

### 10.3 Performance recommendations

Combine Hyperband with a strong sampling strategy such as Bayesian optimization from an earlier lesson for the best overall results. This is exactly what BOHB and Optuna's default TPE sampler with a Hyperband pruner do.

---

## 11. Real Company Usage

### 11.1 Amazon

Amazon SageMaker Automatic Model Tuning offers Hyperband as one of its search strategies alongside random search and Bayesian optimization.

### 11.2 Google and Keras

KerasTuner which is maintained by the Keras team at Google ships a Hyperband tuner that many TensorFlow and Keras users rely on.

### 11.3 Ray Tune

Ray Tune ships HyperBandScheduler and ASHAScheduler. ASHA comes from the 2020 paper on massively parallel hyperparameter tuning by Lisha Li and colleagues.

### 11.4 Weights and Biases

Weights and Biases sweeps support Hyperband based early termination so runs that fall behind are stopped automatically.

### 11.5 Production architecture

A typical setup has a central scheduler and a pool of GPU workers. Workers report validation scores at each budget step. The scheduler promotes or stops trials and starts new ones as workers become free.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run a small Hyperband search on a real model and compare total compute used against running every trial to full completion.

### 12.2 Step-by-step implementation

1. Set up several hyperparameter trials for a small model.
2. Run these trials using a Hyperband-style elimination schedule.
3. Separately run the same trials to full completion without early elimination.
4. Compare total compute used and final best performance between the two approaches.

### 12.3 Production-ready approach

A production-ready approach uses an established tuning library's Hyperband implementation tuned to the available compute budget for the task.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using too small an initial budget per trial. Early scores are then too noisy to separate good trials from bad ones. Another common bug is reporting only the final metric so the scheduler never sees intermediate scores and cannot stop anything.

### 13.2 Debugging techniques

If Hyperband keeps eliminating trials that would have done well later then raise the minimum budget. Check also whether learning rate warmup or a schedule makes early scores misleading.

### 13.3 Monitoring

Monitor how many trials survive each elimination round to confirm the schedule matches the available compute budget.

### 13.4 Logging

Log the performance and elimination status of every trial across all rounds for later review.

### 13.5 Security

Hyperband has no special security risk. The workers often share storage for checkpoints and logs so control who can write there and do not load checkpoints from untrusted sources.

### 13.6 Cost optimization

Hyperband directly reduces hyperparameter search cost by avoiding wasted compute on trials that were never going to perform well.

---

## 14. Summary

### 14.1 Key takeaways

- Hyperband allocates compute efficiently by eliminating weak trials early.
- It runs several successive halving brackets from aggressive to no early stopping.
- Each round keeps the best 1 out of eta trials and multiplies their budget by eta.
- It works best when early validation scores predict final scores.

### 14.2 Important points to remember

- Choose an elimination fraction and budget schedule that fits the available compute.
- Combine Hyperband with a good initial sampling strategy for best results.
- The next lesson covers Optuna a practical toolkit that combines these search strategies.

### 14.3 Quick revision

Hyperband allocates compute efficiently by starting many trials small and progressively eliminating weak performers giving survivors more resources. The next lesson covers Optuna a practical toolkit that brings together search strategies like this into one easy-to-use library.

