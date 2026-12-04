# AI and Data Scientist

*role roadmap* · about 700 hours · Machine Learning

> Step by step guide to becoming an AI and data scientist in 2026

Source: https://roadmap.algorithmxlr8.io/ai-data-scientist

An AI and data scientist uses statistics, programming and machine learning to find patterns, make predictions and build models that solve real problems. You frame a business question as a data problem, prepare the data, train and test models and explain what they mean.
The field now sits next to large language models and generative AI, but the foundations have not changed. Strong statistics, careful evaluation and honest communication are what make a model useful.

## 1. Math Foundations

### Overview

Mathematics is the language of machine learning. A working grasp helps you choose methods and debug strange results.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/linear-algebra/scalars-vectors-matrices

- *course*: [Khan Academy: Math](https://www.khanacademy.org/math)

### Linear algebra

Vectors, matrices, dot products and decompositions. Data and model weights are all arrays of numbers.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/linear-algebra/scalars-vectors-matrices

- *course*: [MIT OpenCourseWare: Linear Algebra](https://ocw.mit.edu/courses/18-06-linear-algebra-spring-2010/)

### Calculus

Derivatives and gradients explain how models learn by following a slope downhill.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/calculus-basic/derivatives

### Probability

Random variables, Bayes rule and expectation underpin almost all modelling.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/probability/probability-rules

### Statistics

Distributions, estimation, confidence intervals and hypothesis tests.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/statistics/mean

- *article*: [Statistics](https://en.wikipedia.org/wiki/Statistics)

### Optimization basics

Gradient descent and its variants, loss surfaces and convexity.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/optimization/gradient-descent

### Information theory

Entropy and cross entropy appear in losses and decision trees.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/information-theory/entropy

## 2. Python and Tools

### Overview *(rec)*

Python is the main language of the field. Fluency here lets you spend time on ideas, not syntax.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

- *official*: [Python documentation](https://docs.python.org/3/)

### Python fundamentals

Functions, classes, comprehensions, typing and error handling.

Lesson: https://algorithmxlr8.io/languages/python/module-2-variables-and-data-types/python-variables-and-assignment

### NumPy

Fast array math. The base of the scientific stack.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-1-numpy-fundamentals/introduction-to-numpy

- *official*: [NumPy documentation](https://numpy.org/doc/)

### pandas

Load, clean, reshape and summarise tabular data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-2-pandas-fundamentals/introduction-to-pandas

- *official*: [pandas documentation](https://pandas.pydata.org/docs/)

### Jupyter and notebooks

Great for exploration. Move stable code into modules and scripts.

- *official*: [Project Jupyter](https://jupyter.org/)

### Environments and packaging

Use venv or conda and pin dependencies so results can be reproduced.

Lesson: https://algorithmxlr8.io/languages/python/module-17-modules-and-packages/python-virtual-environments

### Git

Version everything including notebooks, configs and small data samples.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

### R *(alt)*

Still strong in statistics, bio and academia. Worth knowing the basics.

## 3. SQL and Data Access

### Overview *(rec)*

Most real data lives in databases. You will pull your own training data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-2-pandas-fundamentals/reading-data-csv-excel-json-sql

- *course*: [SQLBolt interactive lessons](https://sqlbolt.com/)

### SQL queries

Joins, aggregations, window functions and CTEs for building datasets.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

### Data warehouses

Query large tables in BigQuery, Snowflake or Postgres efficiently.

Lesson: https://algorithmxlr8.io/hld/topic/data-warehousing

### APIs and files

Read JSON, CSV and Parquet and call web APIs for data.

### Leakage aware extraction

Build features using only information that existed at prediction time.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/data-leakage

## 4. Data Wrangling and EDA

### Overview *(rec)*

Good models come from good data. Exploration shows you what the data can and cannot tell you.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-1-data-cleaning/introduction-to-data-cleaning

### Cleaning and missing values

Impute, drop or flag and understand why data is missing.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-1-data-cleaning/handling-missing-values

### Exploratory analysis

Distributions, correlations and group comparisons before any modelling.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/exploratory-data-analysis-eda/univariate-analysis

### Visualization

matplotlib, seaborn and plotly to see patterns and problems.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-2-visualization-fundamentals/why-data-visualization

- *official*: [matplotlib documentation](https://matplotlib.org/stable/)

### Outliers and noise

Decide whether extreme points are errors or signal.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/exploratory-data-analysis-eda/outlier-detection

### Data quality checks

Automated validation catches schema drift and bad batches.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/data-quality

### Handling imbalanced data

Resampling, class weights and the right metrics for rare events.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/handling-imbalanced-data/smote

### More

#### checkpoint

Checkpoint: Data fluency. You can pull data with SQL, clean it in pandas and describe it with clear charts and summary numbers.

## 5. Statistical Inference

### Overview *(rec)*

Understand uncertainty and avoid false conclusions. This is the heart of data science.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/statistics/hypothesis-testing

- *course*: [Khan Academy: Statistics and probability](https://www.khanacademy.org/math/statistics-probability)

### Hypothesis testing

Null hypotheses, p values, power and multiple comparisons.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/statistics/hypothesis-testing

### Confidence intervals

Report ranges, not just point estimates.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/statistics/confidence-intervals

### Bayesian thinking

Priors and posteriors give a natural way to update beliefs with data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/regression-algorithms/bayesian-regression

- *article*: [Bayesian inference](https://en.wikipedia.org/wiki/Bayesian_inference)

### Experiment design

Randomisation, sample size and A/B testing pitfalls.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/schema-design-basics

- *article*: [A/B testing](https://en.wikipedia.org/wiki/A/B_testing)

### Causal inference

Confounders, instruments and difference in differences when experiments are impossible.

### Regression analysis

Linear and logistic regression as both prediction and explanation tools.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/regression-algorithms/linear-regression

## 6. Classic Machine Learning

### Overview *(rec)*

These methods solve most structured data problems and teach the core ideas of the field.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/introduction-to-machine-learning/what-is-machine-learning

- *official*: [scikit-learn documentation](https://scikit-learn.org/stable/)
- *course*: [Google Machine Learning Crash Course](https://developers.google.com/machine-learning/crash-course)

### Supervised learning

Learn a mapping from inputs to labels with regression and classification.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/introduction-to-machine-learning/supervised-learning

### Linear and logistic models

Fast, interpretable baselines you should always try first.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-6-model-building/linear-models

### Decision trees and ensembles

Random forests and gradient boosting win on tabular data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/classification-algorithms/decision-trees

- *official*: [XGBoost documentation](https://xgboost.readthedocs.io/)

### Unsupervised learning

Clustering and dimensionality reduction find structure without labels.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/introduction-to-machine-learning/unsupervised-learning

### Support vector machines

Margin based classifiers that work well on smaller datasets.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/classification-algorithms/support-vector-machine

### Recommender systems

Collaborative and content based approaches to suggest items.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/association-rule-learning/recommendation-systems-basics

### Time series forecasting

Trend, seasonality, ARIMA and tree based forecasters.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/time-series-data

## 7. Model Evaluation

### Overview *(rec)*

A model is only as good as the way you test it. Most failures in practice are evaluation failures.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-evaluation-classification/confusion-matrix

### Train, validation and test splits

Keep a final test set untouched. Split by time or group when the data demands it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/train-validation-test-split

### Cross validation

Use repeated splits for stable estimates on small data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/cross-validation/k-fold-cross-validation

### Metrics

Accuracy, precision, recall, F1, ROC AUC, RMSE and calibration. Choose by the cost of each error type.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/evaluation-metrics/precision

### Overfitting and regularisation

Spot a gap between training and validation scores and reduce it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/regularization-techniques/overfitting

### Hyperparameter tuning

Grid, random and Bayesian search with tools like Optuna.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/hyperparameter-tuning/hyperparameter-spaces

- *official*: [Optuna](https://optuna.org/)

### Data leakage

Information from the future or the label sneaking into features inflates scores.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/data-leakage

### Error analysis

Look at the examples a model gets wrong to learn where to improve.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-evaluation-classification/confusion-matrix

## 8. Feature Engineering

### Overview *(rec)*

Good features often matter more than the choice of algorithm.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/time-series-machine-learning/feature-engineering

### Encoding categories

One hot, target and embedding encodings and their risks.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-4-data-cleaning-feature-engineering/encoding-categories

### Scaling and transforms

Standardise, log transform and bin where the model needs it.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/feature-scaling/robust-scaling

### Feature selection

Remove redundant or noisy columns to simplify and speed models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-7-numpy-pandas-for-ml/feature-selection

### Date and text features

Extract time parts and simple text signals such as TF IDF.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/feature-engineering/date-features

### Pipelines

Wrap preprocessing and model steps so training and serving match exactly.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/ml-pipelines

### More

#### checkpoint

Checkpoint: Solid modeller. You can build, tune and honestly evaluate a classic model on a real dataset and explain the result.

## 9. Deep Learning

### Overview *(rec)*

Neural networks power vision, language and speech. Learn the fundamentals before jumping to huge models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/introduction-to-deep-learning/what-is-deep-learning

- *course*: [fast.ai practical deep learning](https://course.fast.ai/)
- *official*: [PyTorch documentation](https://pytorch.org/docs/stable/)

### Neural network basics

Layers, activations, loss functions and backpropagation.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-3-neural-network-basics/building-a-neural-network

### PyTorch

The most popular framework for research and production. Learn tensors, autograd and training loops.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-1-pytorch-fundamentals/introduction-to-pytorch

### Training practices

Learning rates, batch size, normalisation, early stopping and mixed precision.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/training-deep-networks/training-loops

### TensorFlow and Keras *(alt)*

Another major framework with a gentle high level API.

- *official*: [TensorFlow documentation](https://www.tensorflow.org/learn)

### Convolutional networks

The classic approach for images and spatial data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/convolutional-neural-networks-cnn/convolution-operation

### Sequence models

RNNs and their limits, which led to attention based models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/recurrent-neural-networks-rnn/vanilla-rnn

### Transfer learning

Start from a pretrained model and adapt it with little data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/introduction-to-fine-tuning/transfer-learning

## 10. NLP and Transformers

### Overview *(rec)*

Transformers transformed language, vision and beyond. They are the base of modern generative AI.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-6-model-building/transformer-basics

- *official*: [Hugging Face NLP course](https://huggingface.co/learn/nlp-course)

### Text preprocessing

Tokenization, normalisation and embeddings.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/large-language-models-llms/tokenization

### Transformers and attention

How self attention builds context and why it scales.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/attention-mechanism/why-attention

- *article*: [Transformer (deep learning)](https://en.wikipedia.org/wiki/Transformer_(deep_learning_architecture))

### Using pretrained models

Load models from the Hugging Face Hub for classification, extraction and embeddings.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-8-model-saving-deployment/loading-models

### Fine tuning

Full and parameter efficient methods like LoRA on your data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/transfer-learning/fine-tuning

### Evaluating language models

Task benchmarks, human review and LLM as judge with careful calibration.

## 11. Generative AI

### Overview *(rec)*

Foundation models can write, summarise, code and create images. A data scientist should know how to use and assess them.

Lesson: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/rag-fundamentals/what-is-rag

### LLMs and prompting

Understand tokens, context and prompt design for text tasks.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/introduction-to-prompt-engineering/what-is-prompt-engineering

### Embeddings and retrieval

Semantic search and retrieval augmented generation over your own data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/transformers/embeddings

### Diffusion and image models

How image and video generators are trained and controlled.

Lesson: https://algorithmxlr8.io/ai/engineering/home/deep-learning/generative-models/diffusion-models

### Agents and tool use

Models that call tools and take steps toward a goal.

Lesson: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/building-ai-applications-with-apis/ai-agents

### Responsible and safe use

Bias, privacy, hallucination and misuse risks need explicit mitigation.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/hallucination-reliability/hallucination-evaluation

- *article*: [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework)

## 12. Big Data and Compute

### Overview *(rec)*

When data outgrows one laptop you need new tools and some cloud skills.

### Spark and distributed compute

Process large datasets across a cluster.

Lesson: https://algorithmxlr8.io/hld/topic/mapreduce

- *official*: [Apache Spark documentation](https://spark.apache.org/docs/latest/)

### Cloud notebooks and GPUs

Colab and cloud platforms provide hardware on demand.

### Parquet and columnar formats

Faster reads and smaller storage than CSV.

### Cost awareness

Track compute spend and stop idle resources.

Lesson: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/production-patterns/cost-optimization

## 13. Deployment Basics

### Overview *(rec)*

A model that never ships delivers no value. Know enough to hand it off or run it yourself.

Lesson: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/production-fine-tuning/deployment-strategies

### Packaging models

Save models and preprocessing together with versions.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-8-model-saving-deployment/saving-models

### Serving with APIs

Wrap a model in FastAPI and containerise it with Docker.

Lesson: https://algorithmxlr8.io/ai/engineering/home/pytorch/module-8-model-saving-deployment/serving-models

- *official*: [FastAPI documentation](https://fastapi.tiangolo.com/)

### Experiment tracking

MLflow or Weights and Biases record runs, params and metrics.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/experiment-tracking

- *official*: [MLflow documentation](https://mlflow.org/docs/latest/)

### Monitoring drift

Watch input data and prediction quality after launch.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/model-deployment/monitoring

### Working with MLOps

Learn how data engineers and MLOps teams will operate your model.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/mlops-fundamentals

## 14. Communication and Ethics

### Overview *(rec)*

Technical results only matter when others understand and trust them.

### Data storytelling

Lead with the answer, show evidence and give a clear recommendation.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-2-visualization-fundamentals/data-storytelling

### Explainability

SHAP, feature importance and simple surrogate models.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/explainable-ai-xai/shap

- *official*: [SHAP documentation](https://shap.readthedocs.io/)

### Fairness and bias

Check performance across groups and document limits.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/bias-fairness/fairness-evaluation

### Privacy and governance

Respect consent, minimise data and follow regulations.

Lesson: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/security-abuse-prevention/pii-protection

### Model documentation

Model cards and data sheets set expectations for users.

## 15. Research and Career

### Overview *(opt)*

Where to grow once the core is in place.

### Reading papers

Learn to skim, reproduce and critique ML papers.

- *official*: [arXiv machine learning](https://arxiv.org/list/cs.LG/recent)

### Kaggle and competitions

Practice on messy problems and learn from public notebooks.

- *official*: [Kaggle Learn](https://www.kaggle.com/learn)

### Portfolio projects

End to end projects with clear problem statements and honest metrics.

### Interview preparation

Statistics, ML theory, coding and case discussions.

### More

#### checkpoint

Checkpoint: Job ready. You can take a vague problem to a deployed or presented model with proper evaluation and a clear explanation.

## FAQ

**How much math do I need?**

You need linear algebra, basic calculus, probability and statistics at a working level. Focus on understanding what vectors, gradients and distributions mean rather than proving theorems. Libraries do the arithmetic but you must know what the numbers say.

**Do I need a master's degree?**

Not always. Many roles accept strong projects and relevant experience, but research heavy positions still prefer advanced degrees. A portfolio with real datasets, clean code and clear write ups goes a long way.

**Should I learn deep learning or classic machine learning first?**

Start with classic methods such as linear models and gradient boosted trees. They solve most tabular business problems and teach evaluation properly. Move to neural networks once you understand overfitting, validation and features.

**How is this different from an AI engineer?**

Data scientists mostly build, test and interpret models and experiments. AI engineers mostly integrate existing foundation models into products. Both need Python and good evaluation habits and many people move between the two.

## Related roadmaps

- [python](python.md)
- [data-analyst](data-analyst.md)
- [mlops](mlops.md)
- [ai-engineer](ai-engineer.md)

