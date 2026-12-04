# Fine-Tuning Workflow

*AI Engineer › Fine-Tuning › Introduction to Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/fine-tuning-workflow

The previous lesson mapped the types of fine-tuning. Whatever type you pick the project follows the same workflow from a clear goal to a model that is safely in production. This lesson walks through that workflow step by step so later modules on datasets and training and evaluation slot into place.

![Data collected and prepared training configured the model trained evaluated and deployed](../images/fine-tuning-workflow/1785846439802-207570254.png)

*This is exactly the fine-tuning workflow at a glance: a defined sequence from raw data all the way to a deployed model.*

---

## 1. Introduction

### 1.1 What is it?

The fine-tuning workflow is the repeatable sequence a project follows: define the task and metric then measure a baseline then prepare data then choose a base model and method then train then evaluate against the baseline then deploy and monitor and loop back when something falls short.

### 1.2 Why does it exist?

It exists because fine-tuning has many places to go wrong quietly. A duplicated example can leak from the training set into the test set. A learning rate can be too high. A model can score well on its own data and still be worse than the plain prompt it was meant to beat. A fixed workflow catches these before users do.

### 1.3 Why should you learn it?

Interviewers and teammates expect you to explain how you would run a fine-tuning project end to end. Knowing the steps and the checks at each step is what separates a reliable project from a one off experiment that nobody can reproduce.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a pharma company making a new tablet batch. There is a written process for sourcing ingredients then mixing then testing samples in a lab and only then releasing the batch with a batch number. If a problem shows up later the batch number tells them exactly what went in. A fine-tuning workflow gives every model the same traceability.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tuned a support model over a weekend and shipped it. Two weeks later customers complained that refund questions were being answered worse than before. Nobody had compared the new model with the old prompt on refund questions and nobody could say which data version produced it. A defined workflow with a baseline and an evaluation gate and run records would have stopped this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson explained which type of fine-tuning to use. This lesson explains the steps around it which stay the same whether you run SFT with LoRA or DPO or full fine-tuning.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Success metric | The number that decides if the project worked such as accuracy on intents or a judged quality score |
| Baseline | The score of the current solution such as the base model with the best prompt |
| Train validation and test split | Training data the model learns from and validation data for tuning settings and a test set kept untouched for the final decision |
| Data leakage | When test examples or near copies appear in the training data and make scores look better than they are |
| Hyperparameters | Settings such as learning rate and epochs and batch size and LoRA rank |
| Evaluation gate | A rule a model must pass on the test set before it can be deployed |
| Run record | A saved note of data version and config and base model and scores for each training run |

### 3.2 Fundamental principles

An ad hoc attempt changes data and settings and the test set all at once so nobody knows what helped. A defined workflow changes one thing per run and keeps the test set fixed so each score can be compared with the last.

![An ad hoc attempt with no clear steps and unpredictable results compared with a defined repeatable workflow](../images/fine-tuning-workflow/1785846441717-54574544.png)

*This comparison is exactly why a defined workflow matters: it turns fine-tuning from a gamble into a reliable repeatable process.*

### 3.3 Important components

- Task definition and success metric: written before any training.
- Baseline: the best prompt on the base model scored on the test set.
- Data pipeline: collect then clean then deduplicate then format then split.
- Training config: base model and method and hyperparameters saved with the run.
- Evaluation gate: the model must beat the baseline and a minimum score without breaking safety checks.
- Deployment and monitoring: a gradual rollout and live metrics that feed the next loop.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the task and the success metric and the minimum score needed.
> - Build a test set from real inputs and score the baseline on it.
> - Collect and clean and deduplicate and format training data and make sure no test example is in it.
> - Pick the base model and method and hyperparameters and train while watching validation loss.
> - Score the new model on the same test set and pass it through the evaluation gate.
> - Roll it out to a small share of traffic then to everyone while monitoring.
> - When the gate fails or live metrics drop look at the errors and loop back to the data or config.

### 4.2 Internal processing

Raw data becomes a clean formatted training set. The model is trained on it and then tested on a separate fixed test set. Only if it beats the baseline and the minimum score does it move towards deployment.

![Raw data cleaned and formatted a model trained evaluated against a held out set and deployed if it meets the bar](../images/fine-tuning-workflow/1785846443230-589209638.png)

*This flow is exactly the standard fine-tuning workflow moving deliberately from raw data through to a genuinely validated deployed model.*

### 4.3 Data flow

The loop back is where most of the real work happens. You read the failures on the test set and find a pattern such as a missing type of question. You add or fix training examples for that pattern and train again. Usually data fixes help more than hyperparameter changes.

![Evaluation revealing a weakness data or config adjusted retrained and re-evaluated](../images/fine-tuning-workflow/1785846444835-460380427.png)

*This is exactly why the workflow is iterative in practice: a first attempt rarely gets everything right and the process should expect to loop.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset with a version number feeds a training pipeline. The trained model goes through the evaluation gate. Passing models are registered and rolled out while failing runs send their error analysis back to the data step.

![A dataset driving a training pipeline through an evaluation gate deploying or looping back for adjustment](../images/fine-tuning-workflow/1785846446519-536162068.png)

*This end-to-end view is exactly how the fine-tuning workflow fits within the broader model development lifecycle covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers when to fine-tune and when not to which decides whether this workflow should start at all.
- The Dataset Fundamentals and Dataset Preparation for LLMs modules later in this course go deep into the data steps.
- The Evaluation module later in this course covers metrics and benchmarks for the evaluation gate.

### 5.3 Scalability considerations

Once the workflow is a script or pipeline the same steps can run for many models and for retraining every month. Manual steps are the first thing that breaks when a team grows.

### 5.4 Where it fits in production

In production the workflow usually lives in a pipeline tool with a model registry. Each registered model has links to its data version and config and scores.

---

## 6. Examples

### 6.1 Beginner example

For a first project write each step as a small Python function in one notebook: load data then split then train then evaluate. Keep the test set in a separate file that you never edit.

### 6.2 Intermediate example

Your first run fails the gate because the model confuses address change requests with tracking requests. You add 20 more address examples written in the way users actually type and the second run passes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank's AI team runs every fine-tuning project through the same pipeline. Data is versioned and scanned for personal details. Each run is tracked with its config and the evaluation gate checks accuracy and a set of safety prompts. Only registered models that pass can be deployed and they first get five percent of traffic for a week.

---

## 7. Code Implementation

### 7.1 Complete implementation

The runnable example below uses scikit-learn so it runs in seconds. A TF-IDF plus logistic regression classifier stands in for the model being fine-tuned on support intents. The steps and the gate are the same ones you will use with an LLM.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score
from sklearn.pipeline import make_pipeline

raw_v1 = [
    ("Where is my order", "track"), ("order kab aayega", "track"),
    ("Track my parcel please", "track"), ("my package has not arrived", "track"),
    ("When will my order be delivered", "track"), ("delivery status batao", "track"),
    ("parcel is late", "track"), ("I want to know where my order is", "track"),
    ("I want my money back", "refund"), ("refund kab milega", "refund"),
    ("Please return my payment", "refund"), ("money not refunded yet", "refund"),
    ("cancel and refund my order", "refund"), ("refund status", "refund"),
    ("I was charged twice refund please", "refund"), ("how do I get a refund", "refund"),
    ("change my delivery address", "address"), ("address galat hai", "address"),
    ("update my shipping address", "address"), ("I moved to a new flat", "address"),
    ("wrong pin code on my order", "address"), ("edit address for my order", "address"),
    ("deliver to my office instead", "address"), ("new address for delivery", "address"),
    ("Where is my order", "track"), ("refund status", "refund"), ("   ", "track"),
]

extra_v2 = [
    ("order abhi tak nahi aaya", "track"), ("is my order shipped", "track"),
    ("what is the status of my delivery", "track"), ("courier kahan hai", "track"),
    ("payment wapas chahiye", "refund"), ("return my payment to my card", "refund"),
    ("paise wapas kab aayenge", "refund"), ("I need a refund for a damaged item", "refund"),
    ("pin code change karna hai", "address"), ("ship it to my new address", "address"),
    ("my flat number is wrong", "address"), ("change delivery location", "address"),
    ("deliver it to my uncle's house", "address"), ("send the parcel to my hostel", "address"),
]


def prepare(rows):
    seen, clean = set(), []
    for text, label in rows:
        key = text.strip().lower()
        if key and key not in seen:
            seen.add(key)
            clean.append((key, label))
    return clean


def keyword_baseline(text):
    if "refund" in text or "money" in text:
        return "refund"
    if "address" in text:
        return "address"
    return "track"


TEST_SET = [
    ("mera order kahan hai", "track"), ("parcel not delivered yet", "track"),
    ("track order 4521", "track"), ("refund nahi aaya", "refund"),
    ("i returned the shoes where is my money", "refund"), ("get my payment back", "refund"),
    ("change address to pune", "address"), ("wrong flat number in order", "address"),
    ("send it to my parents house", "address"),
]


def run(version, rows, min_acc=0.9):
    data = prepare(rows)
    X_tr, y_tr = zip(*data)
    X_te, y_te = zip(*TEST_SET)
    model = make_pipeline(
        TfidfVectorizer(analyzer="char_wb", ngram_range=(2, 4)),
        LogisticRegression(C=10.0, max_iter=1000),
    )
    model.fit(X_tr, y_tr)
    base = accuracy_score(y_te, [keyword_baseline(t) for t in X_te])
    acc = accuracy_score(y_te, model.predict(X_te))
    deploy = acc >= min_acc and acc > base
    print(f"{version}: {len(rows)} raw rows -> {len(data)} clean | baseline {base:.2f} | model {acc:.2f} | deploy {deploy}")
    return deploy


if __name__ == "__main__":
    if not run("data v1", raw_v1):
        run("data v2", raw_v1 + extra_v2)
```

```text
data v1: 27 raw rows -> 24 clean | baseline 0.67 | model 0.89 | deploy False
data v2: 41 raw rows -> 38 clean | baseline 0.67 | model 1.00 | deploy True
```

### 7.2 Code explanation

- prepare lowercases and strips text and drops blanks and exact duplicates which removes 3 of the 27 raw rows.
- TEST_SET is fixed and separate from training data so every run is scored on exactly the same questions.
- keyword_baseline is the simple current solution the new model must beat.
- run trains on the cleaned data and applies the evaluation gate: at least 0.9 accuracy and better than the baseline.
- Data v1 scores 0.89 and fails because it sends a request to deliver to another house to the wrong intent. Data v2 adds examples written like real users plus two address examples of that kind and passes with 1.00.
- With only 9 test questions one answer changes the score by 0.11. Real projects use hundreds of test examples.

### 7.3 Best coding practices

- Freeze the test set before training starts and never tune on it.
- Change one thing per run so you know what caused a change in score.
- Save a run record with data version and config and base model and scores for every run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Datasets for loading and cleaning and splitting data.
- Hugging Face Transformers and TRL and PEFT for the training step on open models.
- MLflow or Weights and Biases for tracking runs and storing configs and scores.

### 8.2 Frameworks

Config driven frameworks such as Axolotl and LLaMA-Factory and torchtune turn the training step into one YAML file which makes runs easy to repeat and compare.

### 8.3 Tools

Pipeline tools such as SageMaker Pipelines or Azure Machine Learning pipelines or Kubeflow automate the steps and keep a model registry. DVC can version the datasets.

### 8.4 When to use each

For a first project a notebook with clear functions and a fixed test file is enough. Move to a pipeline tool when you retrain regularly or several people work on the same model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Results become reproducible because every run has a data version and config.
- The evaluation gate stops a worse model from replacing a better one.
- Error analysis in the loop tells you exactly what data to add next.

### 9.2 Drawbacks

- Setting up versioning and tracking and a gate takes time before the first result.
- A small or badly chosen test set can pass a weak model or block a good one.
- Too much process can slow down quick early experiments.

### 9.3 Trade-offs

You trade some setup time for results you can trust and repeat. For a one hour experiment keep it light. For anything that will reach users use the full workflow.

### 9.4 Common mistakes

- Skipping the baseline and so never knowing if fine-tuning beat the prompt.
- Letting test examples or near duplicates slip into training data.
- Tuning hyperparameters on the test set until it looks good.
- Deploying to all traffic at once with no rollback plan.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a fixed held out test set and a baseline and a written gate and tracked runs and a gradual rollout.

### 10.2 Optimization techniques

Automate the boring steps first: data cleaning and splitting and evaluation. These run on every iteration so automation pays back quickly.

### 10.3 Performance recommendations

Keep a table of runs with data version and key settings and scores. Comparing rows in that table is how you learn what actually helps.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud Vertex AI supervised tuning takes a training dataset in JSONL format and an optional validation dataset and reports tuning metrics so the evaluation step is built into the job.

### 11.2 OpenAI

The OpenAI fine-tuning API takes JSONL training and validation files and reports training and validation loss for every job. Its guide recommends starting with a small set of good examples and adding more based on errors.

### 11.3 Meta

Meta maintains torchtune a PyTorch library with ready recipes and YAML configs for fine-tuning Llama and other open models covering the data and training and evaluation steps.

### 11.4 Hugging Face

Hugging Face TRL provides SFTTrainer and DPOTrainer for the training step and the Hub stores trained models with model cards that document data and settings and results.

### 11.5 Amazon

Amazon SageMaker Pipelines can chain data processing and training and evaluation and conditional registration steps and the SageMaker Model Registry tracks approved model versions.

### 11.6 Microsoft

Microsoft Azure Machine Learning provides pipelines and a model registry and Azure AI Foundry runs hosted fine-tuning jobs for supported models.

### 11.7 Production architecture

A typical production setup has versioned data and config driven training and a tracked run for every attempt and an automatic evaluation gate and a registry and a staged rollout.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Turn the code example into a reusable mini pipeline that you can point at any small text classification dataset.

### 12.2 Step-by-step implementation

1. Move the data and test set into CSV files and load them with pandas.
2. Write each run record to a runs.jsonl file instead of printing it.
3. Add a step that prints the wrong test predictions so error analysis is easy.
4. Run it with two data versions and compare the run records.

### 12.3 Production-ready approach

A production ready approach runs these steps in a pipeline with versioned data and a registry and refuses to deploy any model that has no run record or that failed the gate.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is data leakage. A test question or a near copy of it sits in the training data so the test score looks great and the live score does not. Deduplicate across splits and not only within them.

### 13.2 Debugging techniques

When a deployed model underperforms compare its live inputs with the test set. Often the test set no longer looks like real traffic and needs fresh examples.

### 13.3 Monitoring

Track pass and fail counts at the gate and live metrics such as accuracy on sampled traffic and user complaints per thousand chats.

### 13.4 Logging

Log every run with its data version and config and base model and scores and keep the model id in every production response.

### 13.5 Security

Scan training data for personal details such as phone numbers and Aadhaar numbers and remove or mask them before training since models can repeat what they were trained on.

### 13.6 Cost optimization

Stop runs early when validation loss stops improving and use small models or LoRA for experiments. Catching a weak model at the gate is far cheaper than a bad rollout.

---

## 14. Summary

### 14.1 Key takeaways

- The workflow goes from task and metric to baseline to data to training to evaluation to deployment and monitoring.
- A fixed test set and a baseline make every result comparable.
- The loop back from error analysis to data is where most gains come from.

### 14.2 Important points to remember

- Never skip the evaluation gate and never tune on the test set.
- Keep a run record for every attempt.
- The next lesson covers when to fine-tune and when not to.

### 14.3 Quick revision

The fine-tuning workflow defines the goal and the baseline then prepares clean data then trains and evaluates on a fixed test set then deploys gradually and loops back on failures. The next lesson covers when to fine-tune and when not to.

