# What is Model Garden in Vertex AI

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-model-garden-in-vertex-ai

#### **Interviewer:**

What is Model Garden in Vertex AI?

#### **Himanshu:**

Model Garden is a curated catalog of pretrained and foundation models available for direct use or fine tuning within Vertex AI.

It removes the need to train a model entirely from scratch when a suitable pretrained option already exists in the catalog.

#### **Interviewer:**

Why does starting from a pretrained model in Model Garden matter compared to training a new model completely from scratch?

#### **Himanshu:**

- Training a model from scratch requires significant data compute and time investment
- A pretrained foundation model already captures broad general knowledge that fine tuning can specialize further
- That head start dramatically reduces the time and resources needed to reach a usable working model

#### **Interviewer:**

What would a team need to invest if they trained a large model entirely from scratch instead of starting from Model Garden?

#### **Himanshu:**

Substantial data collection compute resources and time that a pretrained starting point would have significantly reduced.

That investment often is not justified when a suitable pretrained model already exists and can be fine tuned instead.

#### **Interviewer:**

Would you always start from a Model Garden pretrained model or are there cases where training from scratch still makes sense?

#### **Himanshu:**

Training from scratch still makes sense for a truly novel problem with no suitable pretrained equivalent already available.

For most common use cases though starting from an existing pretrained model in Model Garden saves substantial time and resources.

#### **Interviewer:**

Have you used a Model Garden pretrained model as a starting point and seen it save real time compared to training from scratch?

#### **Himanshu:**

Yes a project needing a language understanding capability started from a pretrained foundation model rather than training one from scratch.

Fine tuning that pretrained model reached a usable result in a fraction of the time a from scratch approach would have required.

That time savings directly validated starting from Model Garden rather than reinventing a capability that already existed.
