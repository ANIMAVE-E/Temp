# What is Vertex AI Pipelines and how does it compare to a general purpose CI CD pipeline

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-vertex-ai-pipelines-and-how-does-it-compare-to-a-general-purpose-ci-cd-pipeline

#### **Interviewer:**

What is Vertex AI Pipelines and how does it compare to a general purpose CI CD pipeline?

#### **Himanshu:**

Vertex AI Pipelines orchestrates the steps of a machine learning workflow like data preparation training and evaluation as a repeatable pipeline.

It compares to a general purpose CI CD pipeline by applying similar orchestration concepts but tailored specifically to machine learning's distinct workflow steps.

#### **Interviewer:**

Why does a machine learning workflow need pipeline steps distinct from a typical application CI CD pipeline's build test deploy sequence?

#### **Himanshu:**

- Machine learning workflows include steps like data validation and model evaluation that a typical application pipeline has no equivalent for
- Those steps need to track artifacts like trained models and datasets rather than just compiled code
- Vertex AI Pipelines is purpose built to handle that different set of artifacts and workflow steps

#### **Interviewer:**

What kind of artifact would a Vertex AI Pipeline need to track that a typical CI CD pipeline for application code would never need to track?

#### **Himanshu:**

A trained model file along with its evaluation metrics and the specific dataset version used to produce it.

A typical application CI CD pipeline has no equivalent concept since it deals with compiled code rather than trained models and datasets.

#### **Interviewer:**

Would you use a general purpose CI CD tool instead of Vertex AI Pipelines for orchestrating a machine learning workflow?

#### **Himanshu:**

A general purpose tool can work for simple cases but lacks native support for ML specific artifacts and evaluation steps Vertex AI Pipelines provides.

That native support becomes increasingly valuable as the machine learning workflow grows more complex and artifact heavy.

#### **Interviewer:**

Have you built a Vertex AI Pipeline that benefited from its native support for machine learning specific workflow steps?

#### **Himanshu:**

Yes a pipeline needed to track model evaluation metrics across several versions to decide which model version should be promoted.

Vertex AI Pipelines' native artifact tracking made that comparison straightforward in a way a general purpose CI CD tool would not have supported natively.

That native capability was the deciding factor in choosing Vertex AI Pipelines over adapting a general purpose CI CD tool.
