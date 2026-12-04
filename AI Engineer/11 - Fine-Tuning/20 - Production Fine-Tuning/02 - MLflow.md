# MLflow

*AI Engineer › Fine-Tuning › Production Fine-Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/mlflow

The previous module covered inference and serving. This module turns to production fine-tuning practices. It starts with MLflow which is a popular open source tool for tracking fine-tuning experiments and managing model versions.

![Multiple fine-tuning runs tracked by MLflow for parameters metrics and artifacts letting runs be compared and the best version identified](../images/mlflow/1785874436567-135444602.png)

*This is exactly what MLflow does: it tracks parameters metrics and artifacts for every fine-tuning run making it easy to compare runs and identify the best version.*

---

## 1. Introduction

### 1.1 What is it?

MLflow is an open source platform from Databricks for the machine learning lifecycle. For fine-tuning you mainly use two parts. Tracking records the parameters and metrics and files of every training run. The Model Registry gives the models you choose a name and numbered versions and aliases such as champion so serving code can ask for the right one.

Everything is grouped into experiments. An experiment such as support-bot-lora holds many runs. Each run stores parameters (lora_r = 16) and metrics over time (train_loss at step 100) and tags and artifacts such as the adapter folder or an evaluation report.

### 1.2 Why does it exist?

A single LoRA project quickly has dozens of runs with different ranks and learning rates and datasets. Without a tracker people copy numbers into spreadsheets and forget which dataset version or base model a good result came from. MLflow records all of this automatically from your training code so any result can be traced and repeated.

### 1.3 Why should you learn it?

MLflow is free and self hosted and built into managed platforms such as Databricks and Azure Machine Learning and Amazon SageMaker. Hugging Face Trainer can log to it with one argument. Knowing it lets you answer the question every reviewer asks: which exact run produced the model in production?

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A scientist keeping a detailed organized lab notebook of every experiment's conditions and results can reliably reproduce and compare findings later. MLflow provides this same kind of organized record for fine-tuning experiments.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team running many fine-tuning experiments with different settings needs a reliable way to track which configuration actually produced the best results that is exactly what MLflow provides.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every fine-tuning technique covered throughout this course from LoRA settings to learning rate schedules produces results that need tracking. MLflow is the practical tool that makes tracking those experiments manageable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Experiment | A named group of related runs such as support-bot-lora |
| Run | One execution of a training job with its own parameters and metrics and artifacts |
| Parameter | An input setting logged once such as lora_r or learning_rate |
| Metric | A number logged over steps such as train_loss or eval_loss |
| Artifact | Any file saved with the run such as adapter weights or plots or eval reports |
| Tracking server | The service that stores runs. It uses a database for metadata and a file or object store for artifacts |
| Model registry | Named models with numbered versions and aliases such as champion that point to one version |

### 3.2 Fundamental principles

Manual tracking like spreadsheets or notes is easy to lose or miss details in. MLflow instead provides automatic structured tracking of every run.

![Manual tracking with spreadsheets or notes being easy to lose or miss compared with MLflow providing automatic structured tracking of every run](../images/mlflow/1785874438632-522542944.png)

*This comparison is exactly why MLflow became a standard tool for any serious fine-tuning project involving multiple experiments.*

### 3.3 Important components

- The tracking API (mlflow.start_run and log_params and log_metric and log_artifacts) called from training code.
- The tracking server with a backend store (SQLite or PostgreSQL) and an artifact store (local disk or S3).
- The MLflow UI for comparing runs and charts side by side.
- The model registry with versions and aliases used by deployment code.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A fine-tuning script gets instrumented with MLflow.
> - Each run logs parameters metrics and model artifacts.
> - MLflow stores this information in a central tracking server.
> - Runs get compared side by side in a dashboard.

### 4.2 Internal processing

When your script calls mlflow.start_run the client creates a run record on the tracking server. Each log_param and log_metric call sends a small request that is stored in the backend database. Artifacts are uploaded to the artifact store and the run keeps their location in artifact_uri. When you register a version the registry stores a pointer to those files plus the run ID so you can always go back from a deployed model to its training run.

![A fine-tuning script instrumented with MLflow each run logging parameters metrics and artifacts stored centrally compared side by side](../images/mlflow/1785874441460-86464130.png)

*This flow is exactly how MLflow turns a collection of individual fine-tuning runs into an organized comparable experiment history.*

### 4.3 Data flow

Core MLflow components are tracking for parameters and metrics and artifacts and the model registry for versioned models. In MLflow 3 there is also tracing and evaluation for GenAI apps. Those matter later in the course when you monitor LLM applications.

![Core MLflow components including tracking for logging parameters metrics and artifacts and model registry for managing versioned artifacts](../images/mlflow/1785874443006-375870341.png)

*This is exactly the pair of components most teams use together when adopting MLflow for a fine-tuning project.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fine-tuning pipeline across many experiments has MLflow track every run's details centrally identifying and registering the best performing run achieving a reproducible well-documented fine-tuning process.

![A fine-tuning pipeline across many experiments with MLflow tracking every run centrally best performing run identified and registered](../images/mlflow/1785874444660-337319866.png)

*This end-to-end view is exactly how MLflow fits into managing a real organized fine-tuning project with many experimental runs.*

### 5.2 Component interaction

- The next lesson covers Weights and Biases which is a hosted alternative with richer dashboards.
- Hugging Face Trainer from Module 16 logs to MLflow when you set report_to to mlflow.
- Dataset versioning from Module 3 pairs with MLflow. Log the dataset version as a parameter or input so every run is traceable.

### 5.3 Scalability considerations

For a team run a shared tracking server backed by PostgreSQL with artifacts on S3 or similar object storage. Large adapters and checkpoints should go to object storage and not the server's local disk.

### 5.4 Where it fits in production

Production fine-tuning pipelines commonly use MLflow to maintain a reliable organized history of every experiment and model version.

---

## 6. Examples

### 6.1 Beginner example

This script logs three LoRA runs to a local SQLite store. The loss values are simulated so you can focus on the logging calls. Install MLflow with pip install mlflow first.

```python
import math
import mlflow

mlflow.set_tracking_uri("sqlite:///mlflow.db")
mlflow.set_experiment("support-bot-lora")

for rank, lr in [(8, 2e-4), (16, 1e-4), (32, 3e-4)]:
    with mlflow.start_run(run_name=f"r{rank}-lr{lr}"):
        mlflow.log_params({"lora_r": rank, "lora_alpha": 2 * rank, "learning_rate": lr, "epochs": 3})
        mlflow.set_tag("base_model", "Llama-3.1-8B-Instruct")
        for step in range(1, 101):
            fake_loss = 2.0 * math.exp(-step * lr * 50) + 0.4 + 0.002 * rank
            mlflow.log_metric("train_loss", fake_loss, step=step)
        mlflow.log_metric("eval_loss", fake_loss + 0.05)
```

Then run mlflow ui --backend-store-uri sqlite:///mlflow.db and open http://127.0.0.1:5000. You will see the experiment with three runs. Select them and click Compare to see loss curves and parameters side by side.

### 6.2 Intermediate example

Next pick the best run by eval loss and attach the trained adapter folder to it. Then register it in the model registry with the alias champion. Serving code then asks for support-bot@champion instead of a hard coded path.

```python
import mlflow
from mlflow import MlflowClient
from mlflow.exceptions import MlflowException

mlflow.set_tracking_uri("sqlite:///mlflow.db")
client = MlflowClient()

runs = mlflow.search_runs(
    experiment_names=["support-bot-lora"],
    order_by=["metrics.eval_loss ASC"],
    max_results=3,
)
print(runs[["run_id", "params.lora_r", "params.learning_rate", "metrics.eval_loss"]])

best = runs.iloc[0]
with mlflow.start_run(run_id=best["run_id"]):
    mlflow.log_artifacts("outputs/support-bot-lora", artifact_path="adapter")

try:
    client.create_registered_model("support-bot")
except MlflowException:
    pass

version = client.create_model_version("support-bot", source=f"{best['artifact_uri']}/adapter", run_id=best["run_id"])
client.set_registered_model_alias("support-bot", "champion", version.version)
print("Registered version", version.version, "as champion")

champion = client.get_model_version_by_alias("support-bot", "champion")
local_dir = mlflow.artifacts.download_artifacts(artifact_uri=champion.source)
print("Adapter for serving downloaded to", local_dir)
```

Aliases replaced the older Staging and Production stages which MLflow deprecated. Moving the champion alias to a new version is how you promote a model and moving it back is how you roll back.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team trains a LoRA adapter every week on fresh support tickets. Every run logs to a shared MLflow server with the dataset version as an input. A CI job compares the new run's eval scores with the current champion and only moves the alias if the new version wins.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a LoRA fine-tuning script with Hugging Face Trainer that logs to MLflow. Trainer's built in MLflow callback logs training arguments and loss and eval metrics. We add our own run so we can also log LoRA settings and the dataset and the adapter files. It downloads a small model so run it on a machine with internet and ideally a GPU.

```python
import os
import mlflow
from datasets import load_dataset
from peft import LoraConfig, get_peft_model
from transformers import AutoModelForCausalLM, AutoTokenizer, Trainer, TrainingArguments, DataCollatorForLanguageModeling

os.environ["MLFLOW_TRACKING_URI"] = "http://mlflow.internal:5000"
os.environ["MLFLOW_EXPERIMENT_NAME"] = "support-bot-lora"

BASE_ID = "Qwen/Qwen2.5-0.5B-Instruct"
tokenizer = AutoTokenizer.from_pretrained(BASE_ID)
model = AutoModelForCausalLM.from_pretrained(BASE_ID)

lora = LoraConfig(r=16, lora_alpha=32, lora_dropout=0.05, target_modules=["q_proj", "v_proj"], task_type="CAUSAL_LM")
model = get_peft_model(model, lora)

data = load_dataset("json", data_files={"train": "train.jsonl", "eval": "eval.jsonl"})
data = data.map(lambda row: tokenizer(row["text"], truncation=True, max_length=512), remove_columns=["text"])

args = TrainingArguments(
    output_dir="outputs/support-bot-lora",
    num_train_epochs=3,
    learning_rate=1e-4,
    per_device_train_batch_size=8,
    logging_steps=10,
    eval_strategy="steps",
    eval_steps=50,
    report_to=["mlflow"],
    run_name="r16-lr1e-4",
)

with mlflow.start_run(run_name=args.run_name):
    mlflow.log_params({"lora_r": lora.r, "lora_alpha": lora.lora_alpha, "base_model": BASE_ID})
    mlflow.log_input(mlflow.data.from_pandas(data["train"].to_pandas(), name="support-train-v3"), context="training")
    trainer = Trainer(
        model=model,
        args=args,
        train_dataset=data["train"],
        eval_dataset=data["eval"],
        data_collator=DataCollatorForLanguageModeling(tokenizer, mlm=False),
    )
    trainer.train()
    mlflow.log_metric("final_eval_loss", trainer.evaluate()["eval_loss"])
    model.save_pretrained(args.output_dir)
    mlflow.log_artifacts(args.output_dir, artifact_path="adapter")
```

### 7.2 Code explanation

- MLFLOW_TRACKING_URI and MLFLOW_EXPERIMENT_NAME tell both your code and the Trainer callback where to log.
- report_to=["mlflow"] turns on Trainer's MLflowCallback. Because a run is already active it logs into that run.
- log_params records the LoRA rank and alpha and base model which Trainer does not know about.
- log_input records which dataset the run used so results can be traced back to data.
- save_pretrained writes only the small adapter and log_artifacts uploads it under adapter/ in the run.
- transformers 5 uses eval_strategy. The old name evaluation_strategy no longer works.

### 7.3 Best coding practices

- Log every setting that can change results: base model and revision and LoRA config and learning rate and dataset version and seed.
- Log the git commit of the training code as a tag.
- Use registry aliases for promotion rather than copying files around.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MLflow itself which is open source under the Apache 2.0 licence.
- Hugging Face Transformers with its built in MLflowCallback.
- MLflow autologging for PyTorch and scikit-learn and other libraries.

### 8.2 Frameworks

Axolotl and LLaMA-Factory and plain Trainer scripts from Module 16 can all report to MLflow because they use Trainer underneath or expose a reporting option.

### 8.3 Tools

The MLflow UI compares runs and plots metrics. mlflow server starts a shared tracking server. Managed MLflow is available on Databricks and Azure Machine Learning and Amazon SageMaker.

### 8.4 When to use each

Choose MLflow when you want a free self hosted tracker and registry that you control or when your platform already includes it. Choose a hosted tool such as Weights and Biases from the next lesson when you want richer collaboration and no server to run.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- MLflow provides reliable automatic tracking of every fine-tuning experiment's details.
- Its model registry makes managing versioned models across a team straightforward.

### 9.2 Drawbacks

- Running a shared tracking server with a database and artifact store is your team's job.
- Its dashboards are simpler than hosted tools.
- Tracking is only as good as what the code logs.

### 9.3 Trade-offs

MLflow trades some initial setup effort for dramatically more organized reproducible fine-tuning experimentation over time.

### 9.4 Common mistakes

- Not logging enough detail per run making later comparison and reproduction difficult.
- Skipping the model registry losing a clear record of which model version is actually deployed.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice logs comprehensive parameters and metrics for every fine-tuning run using MLflow's model registry to track production-ready versions.

### 10.2 Optimization techniques

Tag and organize runs by experiment purpose making it easier to find and compare related fine-tuning attempts later.

### 10.3 Performance recommendations

Regularly review tracked experiments to identify patterns in which configurations tend to perform best.

---

## 11. Real Company Usage

### 11.1 Databricks

Databricks created MLflow and offers it as a managed service inside its platform including the model registry in Unity Catalog.

### 11.2 Microsoft

Azure Machine Learning workspaces expose an MLflow compatible tracking endpoint so standard MLflow code logs runs and models there.

### 11.3 Amazon

Amazon SageMaker offers managed MLflow tracking servers so teams can use MLflow without hosting it themselves.

### 11.4 Hugging Face

Transformers ships an MLflowCallback so any Trainer based fine-tuning job can log to MLflow with report_to set to mlflow.

### 11.5 Production architecture

A typical production fine-tuning pipeline uses MLflow to track every experiment and manage the promotion of models to production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run the beginner script. Then change it to read lora_r and learning_rate from a small grid and add a seed parameter. Use the UI to find the best setting and register it with the intermediate script.

### 12.2 Step-by-step implementation

1. Install MLflow and run the beginner script against a local SQLite store.
2. Add a grid of three ranks and two learning rates and log a seed for each run.
3. Open the UI and compare eval_loss across runs.
4. Register the best run with the champion alias and write a tiny loader that fetches the champion's files.

### 12.3 Production-ready approach

A production-ready approach instruments fine-tuning scripts with real MLflow tracking logs comprehensive details per run and uses the model registry for production model management.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is runs that land in the Default experiment because the experiment name was not set. Another is nested or duplicated runs when Trainer's callback starts its own run and your code starts a second one. Start your run first and let the callback reuse it.

### 13.2 Debugging techniques

When comparing runs proves difficult review whether logging code consistently captures all relevant parameters and metrics.

### 13.3 Monitoring

Monitor the MLflow tracking server's health and storage usage especially as experiment volume grows over time.

### 13.4 Logging

Log every meaningful hyperparameter metric and artifact for each run following a consistent naming convention.

### 13.5 Security

The open source tracking server has only basic authentication options so put it behind your company login or VPN. Artifacts can contain model weights trained on private data so restrict access to the artifact bucket too.

### 13.6 Cost optimization

Reliable experiment tracking avoids wasted compute from repeating experiments whose settings were not properly recorded.

---

## 14. Summary

### 14.1 Key takeaways

- MLflow tracks experiments and runs with their parameters and metrics and artifacts.
- The model registry gives chosen models versions and aliases such as champion.
- Hugging Face Trainer logs to MLflow with report_to set to mlflow.

### 14.2 Important points to remember

- Log base model and dataset version and LoRA settings for every run.
- Promote and roll back by moving an alias. Stages are deprecated.
- The next lesson covers Weights and Biases which is another popular experiment tracking platform.

### 14.3 Quick revision

MLflow records every fine-tuning run and lets you register the best adapter as a versioned model with an alias. The next lesson covers Weights and Biases.

