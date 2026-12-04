# Model Hub

*AI Engineer › Hugging Face Ecosystem › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/model-hub

This lesson starts the Deployment module. Earlier you saved a fine-tuned model to a local folder with save_pretrained. Now you will push that folder to the Hugging Face Model Hub so it becomes a versioned repository that servers teammates and deployment pipelines can pull from.

![A fine-tuned model saved locally covered in the Training Models module the Model Hub hosting it centrally versioned and ready to deploy resulting in fine-tuned model accessible to any deployment system anywhere](../images/model-hub/1785945926315-391386611.png)

*This is exactly what the Model Hub provides for deployment: turning a locally saved fine-tuned model into a centrally hosted versioned universally accessible resource.*

---

## 1. Introduction

### 1.1 What is it?

A model repository on the Hub is a Git based repository (with large files stored through Xet or Git LFS) that holds everything needed to load a model: config.json the weights in model.safetensors the tokenizer files and a README.md model card. Every push creates a commit so each version of the model has a commit hash and can also get a readable tag such as v1.0.

### 1.2 Why does it exist?

A model saved with save_pretrained lives on one machine. A deployment server in another region or a teammate on another laptop cannot reach it. Copying folders by hand leads to the classic question of which file is the latest one. The Hub gives one central place with access control and a full history of every version.

### 1.3 Why should you learn it?

Every other lesson in this module builds on a model that already sits on the Hub. The Inference API Inference Endpoints and most serving tools take a repo id like your-username/ticket-classifier as input. Knowing how to push tag and pin versions is the first step to a reliable deployment.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A company's official centrally maintained document repository rather than a single copy sitting on one employee's personal laptop ensures the whole organization can reliably access the correct current version. The Model Hub gives a fine-tuned model that same reliable central home.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team in Pune fine-tuned a ticket classifier. The only copy sat on one data scientist's laptop and the backend team deployed an older copy shared over chat weeks earlier. Customers saw wrong routing and nobody could say which weights were live. After they moved to a private Hub repository with tagged releases the backend pinned revision v1.0 and every server loaded exactly the same model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> save_pretrained and from_pretrained work with a local folder. push_to_hub and from_pretrained with a repo id work the same way but with a central versioned copy. Deployment needs the second form so that any machine can fetch the exact approved version.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Repo id | The name of a repository in the form owner/name such as your-username/ticket-classifier |
| Private repository | A repository only you or your organisation members can see and download |
| Commit | One saved change to the repository with its own hash |
| Revision | A branch name tag or commit hash passed as revision= to load an exact version |
| Tag | A readable label like v1.0 that points to one commit |
| Access token | A secret created at huggingface.co/settings/tokens used to authenticate uploads and private downloads |
| Model card | The README.md in the repository that documents the model its data metrics and limits |

### 3.2 Fundamental principles

A local folder has no history and no access control. A Hub repository has both. The key rule for deployment is to never load the moving main branch in production. Load a tag or a commit hash so the model only changes when you decide it should.

![A model saved only locally covered earlier being accessible on just that one machine compared with the Model Hub being centrally hosted accessible from anywhere fully versioned](../images/model-hub/1785945928536-994888998.png)

*This comparison shows exactly what the Model Hub adds for deployment: real universal accessibility a purely local save can never provide.*

### 3.3 Important components

- The model repository holding config.json model.safetensors tokenizer files and README.md.
- Visibility settings (public or private) and organisation membership controlling who can read or write.
- Version history where every push is a commit and important commits get tags.
- Access tokens with read or write scope used by people and by CI pipelines.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Log in once with hf auth login or set the HF_TOKEN environment variable.
> - Call push_to_hub on the model and on the tokenizer with private=True.
> - Tag the approved commit for example v1.0.
> - Deployment code calls from_pretrained with the repo id and revision="v1.0".
> - To roll back point the deployment to the previous tag.

### 4.2 Internal processing

push_to_hub first saves the model to a temporary folder in the same format as save_pretrained. It creates the repository if it does not exist and then uploads the changed files as a single commit. Large weight files go to Hugging Face storage and only the changed chunks are sent again on later pushes. When you load with from_pretrained the files are downloaded once into the local cache (by default under ~/.cache/huggingface/hub) and reused after that.

![Pushing a saved fine-tuned model to a Hub repository model hosted centrally with full version history tracked any authorized system or team member downloads it directly model deployed or reused consistently from a single trusted source](../images/model-hub/1785945930176-258592110.png)

*This flow is exactly the practical process behind using the Model Hub as a real deployment destination.*

### 4.3 Data flow

Files flow from your training machine to the Hub on push and from the Hub to each server on load. A server checks the requested revision and downloads only files it does not already have in its cache. This is why pinning a revision matters: if a server asks for main it may get a newer model than the one you tested.

![Why the Model Hub matters for real deployment workflows including centralizing a fine-tuned model accessible from any deployment environment tracking version history supporting rollback to a previous version and letting a whole team reliably reference the exact same trusted model](../images/model-hub/1785945931914-541683222.png)

*Recognizing these benefits together is exactly what a developer needs to see why the Model Hub is a standard essential part of real deployment workflows.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The training pipeline pushes a new commit after evaluation passes. A release step adds a tag. The deployment config stores the repo id and the tag. Every server or container downloads that exact revision at start up so all instances run the same weights.

![A fine-tuned model needing to reach a real deployment environment model pushed to a versioned repository on the Model Hub deployment systems download the exact correct version directly model deployed consistently and reliably from one trusted central source](../images/model-hub/1785945933569-83230837.png)

*This end-to-end view is exactly how the Model Hub fits into a real reliable deployment pipeline.*

### 5.2 Component interaction

- It builds on saving and loading models from the Training Models module because push_to_hub uploads the same files save_pretrained writes.
- The next lesson covers the Inference API which runs a hosted model by repo id without you downloading it.
- Inference Endpoints and model serving later in this module also start from a Hub repo id and revision.

### 5.3 Scalability considerations

The Hub stores models from a few megabytes to hundreds of gigabytes. Big models are split into several safetensors shards (push_to_hub has a max_shard_size argument). When many servers start at once pre-download the model into the container image or a shared volume so start up does not wait on large downloads.

### 5.4 Where it fits in production

The Hub sits between training and serving. Training writes to it and serving reads from it. Teams that cannot use the public cloud for weights can still follow the same pattern with their own storage but the push tag and pin idea stays the same.

---

## 6. Examples

### 6.1 Beginner example

Before you push anything it helps to see exactly which files a model repository holds. This example builds a tiny classifier locally saves it and loads it back. It runs offline. The same two files are what push_to_hub uploads for a model.

```python
import os
from transformers import BertConfig, BertForSequenceClassification

config = BertConfig(
    vocab_size=1000,
    hidden_size=64,
    num_hidden_layers=2,
    num_attention_heads=2,
    intermediate_size=128,
    num_labels=3,
    id2label={0: "billing", 1: "refund", 2: "technical"},
    label2id={"billing": 0, "refund": 1, "technical": 2},
)
model = BertForSequenceClassification(config)
model.save_pretrained("./ticket-classifier")

for name in sorted(os.listdir("./ticket-classifier")):
    print(name)

reloaded = BertForSequenceClassification.from_pretrained("./ticket-classifier")
print(reloaded.config.id2label)
```

```text
config.json
model.safetensors
{0: 'billing', 1: 'refund', 2: 'technical'}
```

Progress bars from Transformers may also print. A real fine-tuned model saved together with its tokenizer will also include files such as tokenizer.json and tokenizer_config.json.

### 6.2 Intermediate example

A deployment server should download one exact version. snapshot_download fetches the whole repository at a tag into the local cache and returns the folder path. Loading from that folder means no surprise updates when someone pushes to main. This needs network access and a token with read access for a private repository.

```python
from huggingface_hub import snapshot_download
from transformers import AutoModelForSequenceClassification, AutoTokenizer

REPO_ID = "your-username/ticket-classifier"

local_path = snapshot_download(REPO_ID, revision="v1.0")
model = AutoModelForSequenceClassification.from_pretrained(local_path)
tokenizer = AutoTokenizer.from_pretrained(local_path)

inputs = tokenizer("I was charged twice for my order", return_tensors="pt")
predicted = model(**inputs).logits.argmax(dim=-1).item()
print(model.config.id2label[predicted])
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team's CI pipeline trains a model runs evaluation and pushes to a private repository only if F1 beats the current release. A human reviewer then adds a tag such as v1.4. The Kubernetes deployment reads MODEL_REVISION=v1.4 from its config so rolling back is a one line change to v1.3.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the full push tag and pin flow. It assumes ./ticket-classifier holds a fine-tuned model and its tokenizer saved with save_pretrained and that you are logged in with hf auth login (or HF_TOKEN is set). Replace your-username with your Hub user or organisation name.

```python
from huggingface_hub import HfApi
from transformers import AutoModelForSequenceClassification, AutoTokenizer

LOCAL_DIR = "./ticket-classifier"
REPO_ID = "your-username/ticket-classifier"

model = AutoModelForSequenceClassification.from_pretrained(LOCAL_DIR)
tokenizer = AutoTokenizer.from_pretrained(LOCAL_DIR)

model.push_to_hub(REPO_ID, private=True, commit_message="Fine-tuned on October tickets, eval F1 0.91")
tokenizer.push_to_hub(REPO_ID, commit_message="Add matching tokenizer")

api = HfApi()
api.create_tag(REPO_ID, tag="v1.0", tag_message="Approved for production")

for commit in api.list_repo_commits(REPO_ID):
    print(commit.commit_id[:8], commit.title)

prod_model = AutoModelForSequenceClassification.from_pretrained(REPO_ID, revision="v1.0")
prod_tokenizer = AutoTokenizer.from_pretrained(REPO_ID, revision="v1.0")
print(prod_model.config.id2label)
```

### 7.2 Code explanation

- push_to_hub with private=True creates a private repository on the first call and adds a commit on later calls. commit_message documents what changed.
- The tokenizer is pushed to the same repo id so the model and tokenizer always travel together.
- HfApi().create_tag marks the approved commit as v1.0.
- list_repo_commits prints the history so you can see every version that was pushed.
- from_pretrained with revision="v1.0" loads that exact version even after newer commits land on main.

### 7.3 Best coding practices

- Push the model and tokenizer together and keep id2label and label2id in the config so predictions map to readable labels.
- Use private repositories for anything trained on company or customer data.
- Pin a tag or commit hash in production instead of main.
- Never hard code a token in code. Use hf auth login on your machine and an HF_TOKEN secret in CI.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers adds push_to_hub and from_pretrained(repo_id revision=...) to models tokenizers and processors.
- huggingface_hub (covered in the Hugging Face Hub lesson) provides HfApi create_repo upload_folder create_tag snapshot_download and the hf command line tool.
- Diffusers sentence-transformers and PEFT also push and load through the same Hub repositories.

### 8.2 Frameworks

CI systems such as GitHub Actions can run hf upload or a Python script with an HF_TOKEN secret to push a model after tests pass. Hub webhooks can notify your deployment system when a new commit or tag appears.

### 8.3 Tools

The Hub website shows the file list commit history and model card for every repository. The hf command line tool covers the same tasks: hf auth login to sign in hf upload to push a folder and hf download to fetch a repository.

### 8.4 When to use each

Use push_to_hub from Python right after training. Use hf upload when you already have a folder on disk or work from a shell script. Use snapshot_download or hf download on servers that need the files before the app starts.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One central copy that any authorised machine can load by repo id.
- Full version history with tags so rollback is quick.
- Private repositories and organisation roles control who can read or write.
- Model cards keep documentation next to the weights.

### 9.2 Drawbacks

- Large models take time and bandwidth to push and download.
- Weights leave your own servers which some compliance rules do not allow.
- Tokens must be managed carefully because a leaked write token can overwrite models.

### 9.3 Trade-offs

Using the Hub adds an external dependency and some set up work. In return you get versioning access control and a standard way for every Hugging Face tool to find your model. Teams with strict data rules sometimes mirror models to their own storage but keep the same versioning habits.

### 9.4 Common mistakes

- Pushing only the model and forgetting the tokenizer.
- Creating a public repository for a model trained on private data.
- Loading main in production so a new push silently changes live behaviour.
- Committing an access token into the code or the repository.

---

## 10. Best Practices

### 10.1 Industry standards

Push model and tokenizer together. Keep models trained on internal data private. Tag every release and pin that tag in production. Fill in the model card with training data evaluation results and known limits.

### 10.2 Optimization techniques

Automate the push from your training pipeline only after evaluation passes. Use fine grained tokens so CI can write only to the repositories it needs.

### 10.3 Performance recommendations

Cache models on servers or bake them into container images so start up is fast. Store weights as safetensors which load quickly and safely. Keep shard sizes reasonable for very large models.

---

## 11. Real Company Usage

### 11.1 Meta Llama models

Meta publishes its Llama models on the Hub under the meta-llama organisation. These repositories are gated so users must accept the licence before downloading. It is a public example of access control on a model repository.

### 11.2 Google and Microsoft open models

Google publishes Gemma models under the google organisation and Microsoft publishes Phi models under the microsoft organisation. Each release has its own repository and model card that downstream users load by repo id.

### 11.3 Sentence Transformers

The sentence-transformers organisation hosts popular embedding models such as all-MiniLM-L6-v2. Libraries download them by repo id which is the same pattern you use for your own fine-tuned models.

### 11.4 Production architecture

A typical production setup has training push to a private repository a release step add a tag and every serving instance load that tag. Logs record the repo id and revision so any prediction can be traced back to the exact model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Push a small fine-tuned classifier to a private repository tag a release and load it back by tag on a different machine or a fresh Colab notebook.

### 12.2 Step-by-step implementation

1. Fine-tune or build a small classifier and save it with save_pretrained together with its tokenizer.
2. Run hf auth login with a write token.
3. Push the model and tokenizer with private=True and a clear commit message.
4. Create a v1.0 tag with HfApi().create_tag.
5. Change something small push again and confirm main has moved while revision="v1.0" still loads the old version.
6. Write a short model card describing the data and evaluation results.

### 12.3 Production-ready approach

A production-ready approach pushes from CI only after evaluation passes uses private repositories and fine grained tokens tags every release and pins that tag in the serving config.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a 401 or 404 error when loading a private repository without a token (both can appear for a missing token) a tokenizer missing from the repository and a server loading main and picking up an untested commit.

### 13.2 Debugging techniques

Run hf auth whoami to check which account you are using. Open the repository's commit history on the Hub to see what changed and when. Load the model with revision set to a specific commit hash to reproduce what a server is running.

### 13.3 Monitoring

Expose the loaded repo id and revision in your service health endpoint so you can always see which version is live on each server.

### 13.4 Logging

Log the repo id revision and commit hash at start up and with every deployment so incidents can be traced to an exact model.

### 13.5 Security

Use read only tokens on servers and write tokens only in CI. Store tokens as secrets not in code. Prefer safetensors weights because they cannot run code when loaded unlike older pickle based files.

### 13.6 Cost optimization

Download each model once per server and reuse the cache. Avoid pushing many large checkpoints you will never use. Push the final approved model instead.

---

## 14. Summary

### 14.1 Key takeaways

- The Model Hub stores a model as a versioned repository with config weights tokenizer and model card.
- push_to_hub uploads a model and from_pretrained with a repo id loads it anywhere.
- Tags and revision= let you pin and roll back exact versions.
- Private repositories and tokens control access.

### 14.2 Important points to remember

- Always push the model and its tokenizer together.
- Pin a tag or commit hash in production never main.
- Keep tokens out of code.
- The next lesson covers the Inference API which runs a hosted model without downloading it yourself.

### 14.3 Quick revision

The Model Hub turns a local model folder into a versioned shared repository. Push with push_to_hub tag the approved version and load it with revision= in production. The next lesson covers the Inference API which runs a hosted model without downloading it yourself.

