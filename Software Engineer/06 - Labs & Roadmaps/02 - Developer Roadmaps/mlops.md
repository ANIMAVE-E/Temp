# MLOps Engineer

*role roadmap* · about 480 hours · Machine Learning, DevOps

> Step by step guide to shipping and running machine learning in production

Source: https://roadmap.algorithmxlr8.io/mlops

An MLOps engineer makes machine learning work in the real world. You build the pipelines, infrastructure and monitoring that take a model from a notebook to a reliable service that keeps working after launch.
The role combines DevOps, data engineering and machine learning. You do not need to invent new models, but you must understand how they fail, how data changes and how to ship updates safely.

## 1. Programming and Linux

### Overview

Everything in MLOps sits on solid engineering. Be comfortable writing code and working in a terminal.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/what-is-linux

- *official*: [Python documentation](https://docs.python.org/3/)

### Python

Typing, packaging, virtual environments, testing and clean project structure.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

### Linux and shell

Processes, permissions, networking and scripting for servers and containers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-what-is-shell-scripting

- *article*: [Linux](https://en.wikipedia.org/wiki/Linux)

### Git workflows

Branching, pull requests and tags for code and configuration.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-git-workflow

- *book*: [Pro Git book](https://git-scm.com/book/en/v2)

### Software testing

Unit, integration and data tests protect ML code like any other.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-unit-tests

- *official*: [pytest documentation](https://docs.pytest.org/)

### Networking basics

DNS, load balancing, TLS and ports matter when serving models.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/what-is-a-computer-network

## 2. ML Fundamentals

### Overview *(rec)*

You do not need to be a researcher, but you must understand what you are shipping.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/introduction-to-machine-learning/what-is-machine-learning

- *course*: [Google Machine Learning Crash Course](https://developers.google.com/machine-learning/crash-course)

### Model training cycle

Data split, training, validation, tuning and testing.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/training-deep-networks/training-loops

### Evaluation metrics

Accuracy, precision, recall, AUC, RMSE and why the right one depends on the business.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-evaluation-classification/confusion-matrix

### Common frameworks

scikit learn, PyTorch, TensorFlow and XGBoost and how their artifacts are saved.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-1-pytorch-fundamentals/introduction-to-pytorch

- *official*: [scikit-learn documentation](https://scikit-learn.org/stable/)

### Overfitting and leakage

Recognise the problems that make offline scores lie.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/data-leakage

### Deep learning and LLM basics

Know how big models differ in size, hardware and serving needs.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/introduction-to-machine-learning/ai-vs-ml-vs-deep-learning

## 3. Data Foundations

### Overview *(rec)*

Models are only as good as their data. MLOps owns reliable data flow into training and serving.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/data-pipelines

### SQL and warehouses

Pull and shape training data with confidence.

Lesson: https://algorithmxlr8.io/hld/topic/data-warehousing

- *official*: [PostgreSQL documentation](https://www.postgresql.org/docs/)

### Batch and stream pipelines

Understand how data is ingested and transformed upstream.

Lesson: https://algorithmxlr8.io/hld/topic/batch-vs-stream-processing

### Data validation

Check schema and distributions before training with tools like Great Expectations.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/dataset-fundamentals/data-validation

- *official*: [Great Expectations](https://docs.greatexpectations.io/)

### Data versioning

DVC and lakeFS track datasets as they change.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/mlops-for-deep-learning/data-versioning

- *official*: [DVC documentation](https://dvc.org/doc)

### Feature engineering for production

Features must be computed the same way in training and serving.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/time-series-machine-learning/feature-engineering

### Data lakes and formats

Parquet, object storage and table formats.

Lesson: https://algorithmxlr8.io/hld/topic/data-lakes

## 4. Containers

### Overview *(rec)*

Containers make models portable and reproducible across laptops, CI and clusters.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-a-container

- *official*: [Docker documentation](https://docs.docker.com/)

### Docker

Images, layers, volumes and compose files. Build small and secure images.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/deployment/docker

### Container registries

Store and scan images in ECR, GCR, GHCR or Docker Hub.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-registry

### GPU containers

CUDA images and the NVIDIA container toolkit.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/deployment/gpu-deployment

### Image hygiene

Pin versions, use multi stage builds and avoid secrets in layers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-size-optimization

### More

#### checkpoint

Checkpoint: Reproducible model. You can package a trained model and its environment into a container that runs the same anywhere.

## 5. Experiment Tracking

### Overview *(rec)*

Without records you cannot reproduce or explain a result. Track everything about every run.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/experiment-tracking

### MLflow *(rec)*

Open source tracking of parameters, metrics, artifacts and models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/production-fine-tuning/mlflow

- *official*: [MLflow documentation](https://mlflow.org/docs/latest/)

### Weights and Biases *(alt)*

Hosted experiment tracking with rich dashboards.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/production-fine-tuning/weights-biases

- *official*: [Weights and Biases docs](https://docs.wandb.ai/)

### Reproducibility

Fix seeds, pin dependencies and record code and data versions.

### Hyperparameter tuning

Optuna and Ray Tune automate searching.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/hyperparameter-tuning/hyperparameter-spaces

- *official*: [Optuna](https://optuna.org/)

### Notebook to pipeline

Refactor exploratory code into modules with parameters.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/ml-pipelines

## 6. Model Registry and Versioning

### Overview *(rec)*

A registry is the single source of truth for which model is approved for which stage.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/model-registry

### Model registry

Store versions with metadata, lineage and stage labels such as staging and production.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/model-registry

### Artifact storage

Keep model files and metrics in versioned object storage.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-artifact-storage

### Model cards and documentation

Record intended use, data, limits and metrics.

### Approval workflows

Require checks and sign off before promotion.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-manual-approval

## 7. CI and CD for ML

### Overview *(rec)*

Automate testing and release for code, data and models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/ci-cd-for-ml

- *official*: [GitHub Actions documentation](https://docs.github.com/en/actions)

### Continuous integration

Lint, unit test and run smoke training on every change.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-continuous-integration

### Continuous delivery

Build images and deploy automatically with safe approvals.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-continuous-delivery

### Automated retraining

Trigger training on a schedule, new data or detected drift.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-deployment/retraining-strategies

### GitLab CI and Jenkins *(alt)*

Other popular automation platforms.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-gitlab-ci-yml

### Testing ML systems

Test data schemas, model behaviour, performance thresholds and fairness.

### Release strategies

Blue green, canary and shadow deployments for models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/production-fine-tuning/deployment-strategies

## 8. Pipeline Orchestration

### Overview *(rec)*

ML workflows have many dependent steps. Orchestrators schedule, retry and track them.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/ml-pipelines

### Apache Airflow

General purpose workflow scheduler written in Python.

- *official*: [Apache Airflow documentation](https://airflow.apache.org/docs/)

### Kubeflow Pipelines

ML pipelines that run on Kubernetes.

- *official*: [Kubeflow documentation](https://www.kubeflow.org/docs/)

### Prefect and Dagster *(alt)*

Modern Python first orchestrators.

### Metaflow and ZenML *(alt)*

Data scientist friendly pipeline frameworks.

### Pipeline design

Idempotent steps, caching and clear inputs and outputs.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pipeline-stages

### Cloud pipelines

SageMaker, Vertex AI and Azure ML provide managed options.

## 9. Kubernetes and Cloud

### Overview *(rec)*

Most production ML runs on cloud platforms and clusters.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-kubernetes

- *official*: [Kubernetes documentation](https://kubernetes.io/docs/home/)

### Kubernetes basics

Pods, deployments, services, config maps and autoscaling.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/deployment/kubernetes

### Helm and manifests

Package and version your deployments.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-deployment-manifest

- *official*: [Helm documentation](https://helm.sh/docs/)

### Cloud fundamentals

Compute, storage, networking and IAM on AWS, Azure or Google Cloud.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

### Infrastructure as code

Terraform to create repeatable environments.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-infrastructure-as-code

- *official*: [Terraform documentation](https://developer.hashicorp.com/terraform/docs)

### GPU scheduling

Node pools, quotas and sharing GPUs between workloads.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/training-infrastructure/gpu-fundamentals

### Cost management

Spot instances, rightsizing, autoscaling to zero and budgets.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/monitoring-observability/cost-monitoring

### More

#### checkpoint

Checkpoint: Automated pipeline. You can run a training pipeline on a schedule in the cloud and register the resulting model automatically.

## 10. Model Serving

### Overview *(rec)*

Serving turns a model into a product. Latency, throughput and cost drive the design.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-8-model-saving-deployment/serving-models

### Online inference APIs

Wrap models with FastAPI or a serving framework.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/production-deep-learning/real-time-inference

- *official*: [FastAPI documentation](https://fastapi.tiangolo.com/)

### Batch inference

Score large datasets on a schedule when real time is not needed.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/model-serving/batch-inference

### Model servers

BentoML, Triton, KServe and TorchServe add batching and scaling.

Lesson: https://algorithmxlr8.io/ai/engineering/home/huggingface/module-9-deployment/model-serving

- *official*: [KServe](https://kserve.github.io/website/)

### Optimisation

ONNX, quantisation and compilation reduce size and latency.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/production-deep-learning/quantization

- *official*: [ONNX](https://onnx.ai/)

### LLM serving

vLLM and similar engines handle batching and memory for large language models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/inference-serving/vllm

- *opensource*: [vLLM](https://github.com/vllm-project/vllm)

### Edge and mobile deployment

Run small models on devices when latency or privacy demands.

### Scaling and autoscaling

Scale on request rate, queue depth or GPU use.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/production-systems/scaling

## 11. Feature Stores

### Overview *(rec)*

A feature store keeps training and serving features consistent and reusable.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/feature-stores

### Feature store concepts

Offline and online stores, point in time joins and feature reuse.

- *official*: [Feast](https://docs.feast.dev/)

### Training serving skew

Mismatched feature logic is a top cause of silent failures.

### Streaming features

Compute features from events in near real time.

### Embeddings and vector stores

Serve vectors for search and retrieval.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/vector-databases/what-is-a-vector-database

## 12. Monitoring and Observability

### Overview *(rec)*

Models decay as the world changes. Monitoring tells you before users do.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-what-is-monitoring

### System monitoring

Latency, errors, saturation and cost with Prometheus and Grafana.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-monitoring

- *official*: [Prometheus documentation](https://prometheus.io/docs/)

### Data drift

Detect changes in the input distribution against training data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-deployment/drift-detection

### Concept drift and performance

Track real quality when labels arrive late with proxies and sampling.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-deployment/drift-detection

- *opensource*: [Evidently](https://github.com/evidentlyai/evidently)

### Logging predictions

Store inputs, outputs and versions for debugging and retraining.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/monitoring-observability/logging

### Alerting and runbooks

Define thresholds, on call ownership and rollback steps.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-runbooks

### Tracing

OpenTelemetry traces across services and model calls.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/monitoring-observability/tracing

- *official*: [OpenTelemetry](https://opentelemetry.io/docs/)

## 13. LLMOps

### Overview *(rec)*

Foundation models bring new operational concerns on top of the classic ones.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/mlops-fundamentals

### Prompt and config management

Version prompts and settings like code and test every change.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/llmops-fundamentals/prompt-versioning

### Evaluation of LLM apps

Test sets, LLM as judge and regression checks in CI.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/llm-evaluation-fundamentals/evaluation-pipeline

### Cost and token tracking

Monitor spend per feature, caching and routing.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/monitoring-observability/cost-monitoring

### RAG operations

Keep indexes fresh, evaluate retrieval and handle deletions.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/rag-evaluation/end-to-end-rag-evaluation

### Guardrails

Input and output filters, PII masking and prompt injection defence.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/safety-fundamentals/input-guardrails

### Fine tuning pipelines

Automate LoRA training, evaluation and release of adapters.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/introduction-to-fine-tuning/what-is-fine-tuning

## 14. Security and Governance

### Overview *(rec)*

ML systems carry data privacy, supply chain and regulatory risk.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/security-governance/audit-trails

### Secrets and access

Use vaults, short lived credentials and least privilege.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-what-are-secrets

### Supply chain security

Scan images and dependencies and verify model sources.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-supply-chain-security

### Privacy and compliance

Handle personal data per GDPR and keep audit trails.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/security-abuse-prevention/pii-protection

### Responsible AI

Fairness checks, explainability and documented limits.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/safety-fundamentals/responsible-ai

- *article*: [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework)

### Model risk management

Approval, monitoring and retirement policies for models.

## 15. Maturity and Practice

### Overview *(opt)*

How teams grow from manual scripts to reliable platforms.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/mlops-fundamentals

### MLOps maturity levels

Move from manual, to automated training, to full CI and CD.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/mlops-fundamentals

- *article*: [Google: MLOps pipelines](https://cloud.google.com/architecture/mlops-continuous-delivery-and-automation-pipelines-in-machine-learning)

### Platform engineering

Build internal platforms so data scientists ship without friction.

### Team collaboration

Define shared ownership between data science, data and platform teams.

### Staying current

Follow tool releases and re-evaluate your stack yearly.

### More

#### checkpoint

Checkpoint: Production ML. You can ship, monitor and safely update a model in production with drift alerts and a rollback plan.

## FAQ

**What background do I need for MLOps?**

Comfort with Python, Linux, Git and containers is the base. Experience in either DevOps or data science helps a lot. Then you learn the ML specific parts: experiment tracking, model registries, feature management and drift monitoring.

**Do I need to be good at machine learning math?**

You need to understand training, evaluation and common failure modes, but not research level theory. You should be able to read a training script, reason about metrics and talk with data scientists in their language.

**Is MLOps different from LLMOps?**

They share the same core of versioning, deployment, evaluation and monitoring. LLMOps adds prompt management, retrieval pipelines, token cost tracking, guardrails and evaluation of free text output. Good MLOps skills transfer directly.

**Which tools should I learn?**

Pick one tool per job and understand the idea behind it. A common stack is Docker, Kubernetes, MLflow, an orchestrator like Airflow or Kubeflow, and one monitoring tool. Tools change often but the workflow does not.

## Related roadmaps

- [devops](devops.md)
- [python](python.md)
- [ai-data-scientist](ai-data-scientist.md)
- [kubernetes](kubernetes.md)

