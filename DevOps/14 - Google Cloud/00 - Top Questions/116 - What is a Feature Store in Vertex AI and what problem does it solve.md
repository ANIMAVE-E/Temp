# What is a Feature Store in Vertex AI and what problem does it solve

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-feature-store-in-vertex-ai-and-what-problem-does-it-solve

#### **Interviewer:**

What is a Feature Store in Vertex AI and what problem does it solve?

#### **Himanshu:**

A Feature Store centrally manages and serves machine learning features ensuring consistency between training and real time serving.

It solves the problem of training and serving using different feature computation logic which can silently degrade a model's real world performance.

#### **Interviewer:**

Why does training and serving feature inconsistency matter so much for a model's real world performance in production?

#### **Himanshu:**

- A model trained on one feature computation but served with a slightly different computation sees different input than it learned from
- That mismatch can silently degrade prediction quality without any obvious error or crash occurring
- A Feature Store eliminates that mismatch by centralizing the feature computation logic used both for training and serving

#### **Interviewer:**

What would happen to a model's predictions if its serving time feature computation quietly diverged from its training time computation?

#### **Himanshu:**

Predictions would degrade in quality without any obvious error since the model is technically still running and returning output.

That silent degradation is exactly the kind of failure a Feature Store's centralized consistency is designed to prevent.

#### **Interviewer:**

Would every machine learning project need a Feature Store or is it more valuable at a certain scale of feature reuse across models?

#### **Himanshu:**

Its value grows significantly as more models reuse the same features while a single simple model gets far less benefit from it.

Matching Feature Store adoption to real feature reuse across multiple models avoids unnecessary complexity for a simple single model case.

#### **Interviewer:**

Have you used a Feature Store to catch or prevent a real training and serving consistency problem on a machine learning project?

#### **Himanshu:**

Yes a model's serving predictions had quietly degraded due to a subtle difference between training and serving feature computation.

Adopting a Feature Store to centralize that computation logic eliminated the mismatch and restored the model's expected prediction quality.

That fix addressed a problem that had gone unnoticed for a while precisely because it produced no obvious error.
