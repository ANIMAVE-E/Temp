# Weights and Biases

*AI Engineer › Fine-Tuning › Production Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/weights-biases

The previous lesson covered MLflow which is an open source tracker you usually host yourself. This lesson covers Weights and Biases (W&B). It is a popular managed platform for tracking fine-tuning runs with live dashboards and hyperparameter sweeps and team reports.

![A live fine-tuning run logged in real time with rich visuals by Weights and Biases with interactive dashboards showing training progress live](../images/weights-biases/1785874542987-187408466.png)

*This is exactly what Weights and Biases does: it logs fine-tuning metrics in real time with rich visualizations showing training progress live through interactive dashboards.*

---

## 1. Introduction

### 1.1 What is it?

Weights and Biases is an experiment tracking platform. You add a few lines to your training script (wandb.init and run.log) and every metric and config value and file streams to a web dashboard while training runs. On top of tracking it offers sweeps for automated hyperparameter search and artifacts for versioned datasets and models and reports for sharing results. Its Weave product traces and evaluates LLM applications.

W&B is mainly used as a cloud service at wandb.ai with a free tier for individuals. For companies that cannot send data outside there are dedicated cloud and self managed server options. In 2025 W&B was acquired by the GPU cloud company CoreWeave and the product continues under the W&B name.

### 1.2 Why does it exist?

Fine-tuning runs take hours. You want to see the loss curve live and spot a diverging run early instead of finding out the next morning. You also want to overlay ten runs and ask which learning rate worked. W&B was built to make that easy for a whole team without anyone running a tracking server.

### 1.3 Why should you learn it?

W&B is common in open source fine-tuning repos and research code. Hugging Face Trainer and TRL and Axolotl can log to it with one setting. OpenAI's fine-tuning API can also send job metrics to a W&B project. You will see W&B links in many model cards and papers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shared live dashboard that an entire team can watch and discuss together during a project is far more collaborative than one person keeping private notes. Weights and Biases provides this same kind of shared live experience for fine-tuning experiments.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wanting rich real-time visibility into training progress and easy ways to collaborate and share results uses Weights and Biases for exactly that kind of engaging team-oriented experiment tracking.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> MLflow covered in the previous lesson is a strong open-source tracking option. Weights and Biases offers an alternative with a particular strength in rich visualization and team collaboration features.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Project | A group of related runs such as support-bot-lora |
| Run | One tracked execution of a training job |
| Config | The hyperparameters of a run stored with it so runs can be filtered and grouped |
| Sweep | An automated search over hyperparameters run by one or more agents |
| Artifact | A versioned file or folder such as a dataset or an adapter linked to the runs that made or used it |
| Report | A shareable document with live charts and notes |

### 3.2 Fundamental principles

MLflow is open source and you usually host it yourself. W&B is a managed platform with rich visualisation and collaboration built in. Both log the same kind of data. The choice is mostly about who runs the infrastructure and where your data may go.

![MLflow being an open-source self-hosted tracking option compared with Weights and Biases being a hosted platform with rich visualization and collaboration](../images/weights-biases/1785874545218-727610820.png)

*This comparison is exactly the choice teams weigh between these two popular complementary experiment tracking approaches.*

### 3.3 Important components

- The wandb Python library which logs from your script and buffers data if the network drops.
- The web app with live charts and run tables and comparison views.
- Sweeps with a central controller that suggests the next hyperparameters and agents that run them.
- Artifacts and the registry for versioned datasets and models with lineage.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A fine-tuning script gets instrumented with Weights and Biases.
> - Metrics stream live to a hosted dashboard.
> - Team members view and compare runs collaboratively.
> - Insights get shared easily across the whole team.

### 4.2 Internal processing

wandb.init starts a background process that writes everything to a local folder and uploads it to the server. run.log sends a dictionary of metrics for a step. If the network fails the data stays on disk and syncs later. In offline mode nothing is uploaded until you run wandb sync. For a sweep the server keeps the search state and each agent asks it for the next config then runs your training function with that config.

![A fine-tuning script instrumented with Weights and Biases metrics streamed live to a hosted dashboard team members comparing runs collaboratively](../images/weights-biases/1785874548307-541832938.png)

*This flow is exactly how Weights and Biases turns individual fine-tuning runs into a shared collaborative team experience.*

### 4.3 Data flow

Key W&B features are live training curves and system metrics such as GPU memory and utilisation and hyperparameter sweeps with grid and random and Bayesian search. Early stopping with Hyperband stops poor runs before they waste GPU hours.

![Key Weights and Biases features including real-time rich training curve visualization and hyperparameter sweep automation for tuning](../images/weights-biases/1785874550056-612711271.png)

*This is exactly the combination of features that makes Weights and Biases especially popular for both individual and team-based fine-tuning work.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Fine-tuning experiments across a team get tracked and visualized by Weights and Biases for every run with the team collaborating on comparing and selecting the best runs achieving faster more collaborative fine-tuning iteration.

![Fine-tuning experiments across a team tracked and visualized by Weights and Biases team collaborating on comparing and selecting best runs](../images/weights-biases/1785874551695-482101491.png)

*This end-to-end view is exactly how Weights and Biases fits into a collaborative team-based fine-tuning workflow.*

### 5.2 Component interaction

- The next lesson covers retraining pipelines that update a model automatically as new data arrives.
- MLflow from the previous lesson is the self hosted alternative. Some teams use W&B for experiments and MLflow for the model registry.
- Hugging Face Trainer and TRL from Module 16 log to W&B when you set report_to to wandb.

### 5.3 Scalability considerations

Weights and Biases scales from individual projects to large distributed teams running many simultaneous fine-tuning experiments.

### 5.4 Where it fits in production

Weights and Biases is widely used in production fine-tuning pipelines especially where team collaboration and rich visualization matter.

---

## 6. Examples

### 6.1 Beginner example

Install with pip install wandb. This script logs a simulated loss curve. mode="offline" keeps everything on your machine so you can try it without an account. Later run wandb login and drop the mode argument to see it live in the browser.

```python
import math
import wandb

config = {"base_model": "Qwen2.5-0.5B-Instruct", "lora_r": 16, "lora_alpha": 32, "learning_rate": 1e-4, "dataset": "support-v3"}

with wandb.init(project="support-bot-lora", config=config, mode="offline", tags=["lora", "baseline"]) as run:
    for step in range(1, 201):
        train_loss = 2.0 * math.exp(-step / 60) + 0.45
        run.log({"train/loss": train_loss, "train/lr": config["learning_rate"]}, step=step)
        if step % 50 == 0:
            run.log({"eval/loss": train_loss + 0.07}, step=step)
    run.summary["best_eval_loss"] = 0.52
```

Notice the train/ and eval/ prefixes. W&B groups charts by prefix so training and evaluation metrics land in separate sections of the dashboard.

### 6.2 Intermediate example

A sweep is defined as a config. This one uses Bayesian search over LoRA rank and learning rate and dropout and stops weak runs early with Hyperband.

```python
import wandb

sweep_config = {
    "method": "bayes",
    "metric": {"name": "eval/loss", "goal": "minimize"},
    "parameters": {
        "lora_r": {"values": [8, 16, 32, 64]},
        "learning_rate": {"distribution": "log_uniform_values", "min": 5e-5, "max": 5e-4},
        "lora_dropout": {"values": [0.0, 0.05, 0.1]},
    },
    "early_terminate": {"type": "hyperband", "min_iter": 2},
}

sweep_id = wandb.sweep(sweep=sweep_config, project="support-bot-lora")
print("Start agents with: wandb agent", sweep_id)
```

log_uniform_values samples learning rates evenly on a log scale which suits values that range over a factor of ten. The metric name must match a key your training code logs exactly.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team launches a sweep with three agents on three GPUs over a weekend. Hyperband stops half the runs early. On Monday they open a report with the parallel coordinates chart and pick the rank and learning rate for the weekly retraining job.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the training function a sweep agent runs. It reads hyperparameters from run.config and trains a LoRA adapter with Hugging Face Trainer which logs to W&B. It then saves the adapter as a versioned artifact. It downloads a small model so run it on a GPU machine after creating the sweep in 6.2.

```python
import os
import wandb
from datasets import load_dataset
from peft import LoraConfig, get_peft_model
from transformers import AutoModelForCausalLM, AutoTokenizer, Trainer, TrainingArguments, DataCollatorForLanguageModeling

os.environ["WANDB_PROJECT"] = "support-bot-lora"
BASE_ID = "Qwen/Qwen2.5-0.5B-Instruct"


def train():
    with wandb.init() as run:
        cfg = run.config
        tokenizer = AutoTokenizer.from_pretrained(BASE_ID)
        model = AutoModelForCausalLM.from_pretrained(BASE_ID)
        lora = LoraConfig(r=cfg.lora_r, lora_alpha=2 * cfg.lora_r, lora_dropout=cfg.lora_dropout, target_modules=["q_proj", "v_proj"], task_type="CAUSAL_LM")
        model = get_peft_model(model, lora)

        data = load_dataset("json", data_files={"train": "train.jsonl", "eval": "eval.jsonl"})
        data = data.map(lambda row: tokenizer(row["text"], truncation=True, max_length=512), remove_columns=["text"])

        args = TrainingArguments(
            output_dir=f"outputs/{run.id}",
            num_train_epochs=2,
            learning_rate=cfg.learning_rate,
            per_device_train_batch_size=8,
            logging_steps=10,
            eval_strategy="steps",
            eval_steps=50,
            report_to=["wandb"],
        )
        trainer = Trainer(
            model=model,
            args=args,
            train_dataset=data["train"],
            eval_dataset=data["eval"],
            data_collator=DataCollatorForLanguageModeling(tokenizer, mlm=False),
        )
        trainer.train()

        model.save_pretrained(args.output_dir)
        adapter = wandb.Artifact(name="support-bot-adapter", type="model", metadata=dict(cfg))
        adapter.add_dir(args.output_dir)
        run.log_artifact(adapter)


if __name__ == "__main__":
    wandb.agent(os.environ["SWEEP_ID"], function=train, count=6)
```

### 7.2 Code explanation

- wandb.agent calls train six times. Each call gets a new config chosen by the sweep controller.
- Inside train wandb.init joins the sweep and run.config holds that trial's lora_r and learning_rate and lora_dropout.
- report_to=["wandb"] makes Trainer log loss as train/loss and eval/loss into the active run which is the metric the sweep minimises.
- The adapter folder is logged as an artifact of type model with the config as metadata so you can trace any adapter back to its settings.

### 7.3 Best coding practices

- Put every hyperparameter in config and not only in the run name.
- Use consistent metric names with prefixes such as train/ and eval/.
- Log adapters and datasets as artifacts so lineage is recorded.
- Start with a small random or Bayesian sweep rather than a huge grid.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- wandb which is the Python client library.
- Hugging Face Transformers and TRL with the built in WandbCallback.
- Weave from W&B for tracing and evaluating LLM applications after deployment.

### 8.2 Frameworks

Axolotl and LLaMA-Factory and Unsloth examples from Module 16 expose a W&B project setting. PyTorch Lightning and Keras also have W&B loggers.

### 8.3 Tools

Sweeps and the parallel coordinates chart help you see which hyperparameters matter. Reports turn a set of charts into a document you can share with your manager.

### 8.4 When to use each

Use W&B when you want live dashboards and sweeps and collaboration without running servers and your data policy allows a managed service. Use MLflow when you need everything self hosted and free or your platform already provides it. Many teams use both.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Weights and Biases provides rich real-time visualization of training progress.
- Its collaborative features make sharing and discussing results across a team easy.

### 9.2 Drawbacks

- With the cloud service your metrics and any logged files leave your network.
- Larger teams need a paid plan.
- Logging huge artifacts such as full model checkpoints can use a lot of storage.

### 9.3 Trade-offs

Weights and Biases trades some data control and cost simplicity for rich visualization and strong team collaboration features.

### 9.4 Common mistakes

- Logging sample model outputs that contain customer data to a cloud project.
- Using a big grid search when a random or Bayesian sweep would find a good config with far fewer runs.
- A sweep metric name that does not match the logged key so the sweep cannot optimise anything.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses Weights and Biases sweeps for systematic hyperparameter search rather than manual trial and error.

### 10.2 Optimization techniques

Organize runs with clear naming and tagging conventions to make team collaboration and comparison efficient.

### 10.3 Performance recommendations

Log scalar metrics every few steps and not every step for very long runs. Log sample generations only at evaluation time.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's fine-tuning API has a W&B integration that sends fine-tuning job metrics to a W&B project you choose.

### 11.2 Hugging Face

Transformers and TRL ship a WandbCallback and many open source fine-tuning repos default to logging to W&B.

### 11.3 CoreWeave

CoreWeave acquired W&B in 2025 and offers it alongside its GPU cloud for AI training teams.

### 11.4 Open research

Many papers and model cards link to public W&B reports so others can inspect the exact training curves.

### 11.5 Production architecture

A typical production fine-tuning pipeline uses Weights and Biases to track experiments and collaborate across a distributed team.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Create a free W&B account. Run the beginner script online and then create the sweep from 6.2 with a fake training function that returns a simulated eval loss so you can watch the sweep controller pick new configs.

### 12.2 Step-by-step implementation

1. Run wandb login and the beginner script without offline mode.
2. Create the sweep and write a train function that logs a simulated eval/loss from the config.
3. Run wandb.agent with count set to 10 and watch the parallel coordinates chart.
4. Write a short W&B report explaining which hyperparameter mattered most.

### 12.3 Production-ready approach

A production-ready approach instruments fine-tuning scripts with real Weights and Biases tracking uses sweeps for hyperparameter search and organizes runs for team collaboration.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a sweep that never improves because the metric key is wrong and runs that log to the wrong project because WANDB_PROJECT was not set. With several processes for multi GPU training only the main process should log or you get duplicate runs.

### 13.2 Debugging techniques

When comparing team experiments proves difficult establish and enforce a consistent run naming and tagging convention.

### 13.3 Monitoring

Monitor live training curves during a run to catch instability or issues early before a full run completes.

### 13.4 Logging

Log comprehensive parameters and metrics for every run taking advantage of Weights and Biases' rich visualization capabilities.

### 13.5 Security

Keep the API key in an environment variable or secret store and never in code. Review what you log to a cloud project. For sensitive data use a self managed or dedicated deployment.

### 13.6 Cost optimization

Automated sweeps help find good configurations faster reducing the total compute spent on manual trial and error.

---

## 14. Summary

### 14.1 Key takeaways

- W&B tracks runs with live dashboards and offers sweeps and artifacts and reports.
- Hugging Face Trainer logs to it with report_to set to wandb.
- It is mainly a managed service with self managed options. MLflow is the usual self hosted alternative.

### 14.2 Important points to remember

- Use Bayesian or random sweeps with early stopping rather than large grids.
- Keep sensitive data out of cloud projects.
- The next lesson covers retraining pipelines that update a model automatically as new data arrives.

### 14.3 Quick revision

Weights and Biases streams fine-tuning metrics to live dashboards and automates hyperparameter search with sweeps. The next lesson covers retraining pipelines.

