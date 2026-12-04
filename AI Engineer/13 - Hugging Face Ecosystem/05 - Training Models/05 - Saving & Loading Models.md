# Saving & Loading Models

*AI Engineer › Hugging Face Ecosystem › Training Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/saving-loading-models

The previous lesson covered evaluation which confirms that a fine-tuned model is genuinely good. This final lesson of the Training Models module covers saving and loading. It shows how to preserve that fine-tuned model in the standard Hugging Face format so you can reuse it or share it at any time without training again.

![A fine-tuned model confirmed genuinely good through evaluation saving preserving it permanently ready for sharing or deployment resulting in fine-tuned model reusable anytime without ever retraining again](../images/saving-loading-models/1785939773765-544999409.png)

*This is exactly what saving and loading does: preserving a genuinely good fine-tuned model permanently ready to reuse or share anytime.*

---

## 1. Introduction

### 1.1 What is it?

Saving and loading a Hugging Face model uses two methods. save_pretrained writes a model or tokenizer to a folder and from_pretrained reads it back. The model folder holds a config.json file and the weights in safetensors format. The tokenizer folder holds tokenizer.json and tokenizer_config.json. When you save both into the same folder you get the exact layout that every model repository on the Hub uses.

### 1.2 Why does it exist?

Fine-tuning a model costs GPU hours and money. Once evaluation confirms the result is good you need to keep it on disk in a form that loads back exactly as it was. The weights alone are not enough. The loader also needs the architecture settings in the config and the exact tokenizer used in training. save_pretrained stores all of this together in one standard format.

### 1.3 Why should you learn it?

Every fine-tuning project you build ends with this step. It also closes out the Training Models module that started with the Trainer API and TrainingArguments and continued with evaluation. Knowing what files get written and how to reload them safely saves you from the classic mistakes such as losing the tokenizer or losing your label names.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a chef in a Bengaluru restaurant who perfects a biryani after months of trials. Writing down only the quantity of rice is useless. The recipe card must also list the spices and the exact cooking steps or nobody can recreate the dish. A fine-tuned model is the same. The weights are the rice. The config and tokenizer are the spices and steps. save_pretrained writes the full recipe card.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tuned and evaluated a genuinely strong model but saved only its raw PyTorch weights forgetting the tokenizer and struggled to reload it correctly later. Using save_pretrained on both the model and tokenizer together fixed the issue producing a complete correctly matched reloadable result.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Evaluation covered in the previous lesson confirms a fine-tuned model is genuinely good. Saving and loading is what actually preserves that hard-won result useful for reusing sharing or deploying it anytime without ever retraining from scratch.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| save_pretrained | Method on every model and tokenizer that writes it to a folder in the standard Hugging Face layout |
| from_pretrained | Method that loads a model or tokenizer from a local folder or a Hub repository id |
| config.json | File with the architecture settings such as layer count hidden size and the id2label mapping |
| model.safetensors | File with the weights in the safetensors format which is safe to load and fast to memory map |
| Shard | One piece of a large checkpoint split into files like model-00001-of-00003.safetensors with an index file |
| Checkpoint | A folder the Trainer writes during training that also holds optimizer and scheduler state for resuming |
| push_to_hub | Method that uploads a saved model or tokenizer to a repository on the Hugging Face Hub |

### 3.2 Fundamental principles

A plain PyTorch state_dict save from the PyTorch category stores only the weights. To use it you must rebuild the exact same model class in code first. Hugging Face save_pretrained stores the weights together with config.json so from_pretrained can rebuild the architecture by itself. Saving the tokenizer into the same folder completes the bundle. Current versions of Transformers always write weights as safetensors and never as a pickle file.

| File | Written by | What it holds |
|---|---|---|
| config.json | model.save_pretrained | Model type layer sizes vocabulary size id2label and label2id |
| model.safetensors | model.save_pretrained | All weight tensors in one file for a small model |
| model-0000N-of-0000M.safetensors | model.save_pretrained | Weight shards when the model is larger than max_shard_size |
| model.safetensors.index.json | model.save_pretrained | Map that tells the loader which shard holds which tensor |
| generation_config.json | model.save_pretrained | Default decoding settings and only for generative models |
| tokenizer.json | tokenizer.save_pretrained | Vocabulary merges and the full fast tokenizer pipeline |
| tokenizer_config.json | tokenizer.save_pretrained | Tokenizer class special tokens padding side and max length |

![A plain PyTorch state_dict save covered in the PyTorch category saving just weights compared with Hugging Face save_pretrained saving weights config and tokenizer all together](../images/saving-loading-models/1785939775776-711919825.png)

*This comparison shows exactly what save_pretrained adds beyond a plain PyTorch save: the complete matched bundle a Hugging Face model genuinely needs.*

### 3.3 Important components

- model.save_pretrained writes config.json and the safetensors weights.
- tokenizer.save_pretrained writes the tokenizer files into the same folder.
- from_pretrained reads that folder back into a working model and tokenizer with the same Auto classes you used for a Hub model.
- Trainer.save_model saves the model and also the tokenizer when you passed it to the Trainer as processing_class.
- push_to_hub uploads the saved result to a Hub repository for sharing or deployment.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Finish fine-tuning and confirm the result through evaluation.
> - Call save_pretrained on both the model and tokenizer.
> - Weights config and tokenizer files all save together consistently.
> - The fine-tuned model is loadable anytime with from_pretrained ready to reuse.

### 4.2 Internal processing

When you call model.save_pretrained the library first writes config.json from model.config. It then collects the state dict and writes it with the safetensors library. If the total size is above max_shard_size it splits the weights into several shard files and writes an index. tokenizer.save_pretrained then writes its own files. On the way back from_pretrained reads config.json first to pick the right class and build an empty model. It then fills the weights from the safetensors files and checks that every expected tensor was found.

![Finishing fine-tuning and confirming the result through evaluation calling save_pretrained on both the model and tokenizer weights config and tokenizer files all saved together consistently fine-tuned model loadable anytime with from_pretrained ready to reuse](../images/saving-loading-models/1785939778190-639834716.png)

*This flow is exactly the practical process behind correctly saving and later reloading a fine-tuned model.*

### 4.3 Data flow

The data flows in one direction during saving. Trained tensors in memory go to safetensors files on disk and settings in model.config go to config.json. During loading the same files flow back into a fresh Python object. Because the label names live inside config.json your reloaded model still prints positive and negative instead of LABEL_0 and LABEL_1. This only works if you set id2label before training.

![Why save_pretrained matters for a fine-tuned model including bundling model and tokenizer together avoiding a mismatch later producing a standard repository format ready to push to the Hub and letting a fine-tuned model be loaded exactly like any other Hugging Face model](../images/saving-loading-models/1785939779888-251850883.png)

*Recognizing these benefits together is exactly what a developer needs to see why save_pretrained is the standard correct way to preserve a fine-tuned result.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fine-tuned model needing to survive beyond the current session has save_pretrained write model config and tokenizer together consistently. A standard repository format gets produced ready to share or deploy letting the fine-tuned model be loaded anytime with from_pretrained with no retraining needed.

![A fine-tuned model needing to survive beyond the current session save_pretrained writing model config and tokenizer together consistently standard repository format produced ready to share or deploy fine-tuned model loaded anytime with from_pretrained no retraining needed](../images/saving-loading-models/1785939781528-534736326.png)

*This end-to-end view is exactly how saving and loading fits into completing a real fine-tuning project from raw model to a permanently preserved result.*

### 5.2 Component interaction

- Previous lessons in this module covered the Trainer API and TrainingArguments and evaluation. Saving is the last step of that flow.
- The PyTorch category covered saving and loading a state_dict in the Model Saving & Deployment module. This lesson applies the same idea to the Hugging Face format.
- The next module is PEFT & Fine-Tuning where adapters are saved with the same save_pretrained call but write only the small adapter weights.

### 5.3 Scalability considerations

Small models such as DistilBERT fit in one file of about 250 MB. A 7B parameter model in bfloat16 needs about 14 GB. Transformers splits weights larger than max_shard_size into shards so uploads can resume and loading can stream one file at a time. You can choose a smaller shard size such as 2GB when a storage system or upload tool limits the file size.

### 5.4 Where it fits in production

In production the saved folder or Hub repository is the handoff between the training team and the serving team. Serving tools such as Text Generation Inference vLLM and Inference Endpoints all load models from this exact layout so a model saved correctly can move to deployment without conversion.

---

## 6. Examples

### 6.1 Beginner example

Train with the Trainer and save the best model at the end. Trainer writes checkpoints during training and save_model writes the final folder including the tokenizer because it was passed as processing_class.

```python
from transformers import AutoModelForSequenceClassification, AutoTokenizer, Trainer, TrainingArguments

tokenizer = AutoTokenizer.from_pretrained("distilbert-base-uncased")
model = AutoModelForSequenceClassification.from_pretrained("distilbert-base-uncased", num_labels=2)

args = TrainingArguments(
    output_dir="checkpoints",
    eval_strategy="epoch",
    save_strategy="epoch",
    save_total_limit=2,
    load_best_model_at_end=True,
    metric_for_best_model="eval_loss",
)

trainer = Trainer(
    model=model,
    args=args,
    train_dataset=train_ds,
    eval_dataset=eval_ds,
    processing_class=tokenizer,
)

trainer.train()
trainer.save_model("final-model")
```

Here train_ds and eval_ds are tokenized datasets from the Datasets module. save_total_limit keeps only the two most recent checkpoints plus the best one so the disk does not fill up. If training stops halfway you can continue from the latest checkpoint with trainer.train(resume_from_checkpoint=True).

### 6.2 Intermediate example

Upload the saved model to a private Hub repository and load it from anywhere with the repository id.

```python
from transformers import AutoModelForSequenceClassification, AutoTokenizer

model = AutoModelForSequenceClassification.from_pretrained("final-model")
tokenizer = AutoTokenizer.from_pretrained("final-model")

model.push_to_hub("your-username/review-sentiment", private=True)
tokenizer.push_to_hub("your-username/review-sentiment", private=True)

teammate_model = AutoModelForSequenceClassification.from_pretrained("your-username/review-sentiment")
```

You need to log in first with hf auth login or set the HF_TOKEN environment variable. Anyone with access to the private repository can now load the model with one line.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce team fine-tunes a review classifier every month on fresh data. Each run saves to a new folder with save_pretrained and pushes to a private Hub repository with a revision tag such as 2026-11. The serving team pins that revision in deployment. If the new model performs worse in production they roll back by loading the previous revision with from_pretrained(repo_id, revision="2026-10").

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that saves a model and tokenizer then reloads them and proves the round trip worked. In a real project the model would be your fine-tuned model. Here a fresh DistilBERT with a new two label head stands in for it.

```python
import os
import torch
from transformers import AutoModelForSequenceClassification, AutoTokenizer

BASE = "distilbert-base-uncased"
SAVE_DIR = "./sentiment-model"

def save_fine_tuned_model(model, tokenizer, path):
    model.save_pretrained(path)
    tokenizer.save_pretrained(path)

def load_fine_tuned_model(path):
    model = AutoModelForSequenceClassification.from_pretrained(path)
    tokenizer = AutoTokenizer.from_pretrained(path)
    model.eval()
    return model, tokenizer

if __name__ == "__main__":
    tokenizer = AutoTokenizer.from_pretrained(BASE)
    model = AutoModelForSequenceClassification.from_pretrained(
        BASE,
        num_labels=2,
        id2label={0: "negative", 1: "positive"},
        label2id={"negative": 0, "positive": 1},
    )
    model.eval()

    save_fine_tuned_model(model, tokenizer, SAVE_DIR)
    print(sorted(os.listdir(SAVE_DIR)))

    reloaded_model, reloaded_tokenizer = load_fine_tuned_model(SAVE_DIR)
    text = "The delivery came on time and the food was hot"
    with torch.no_grad():
        before = model(**tokenizer(text, return_tensors="pt")).logits
        after = reloaded_model(**reloaded_tokenizer(text, return_tensors="pt")).logits
    print("Same predictions:", torch.allclose(before, after))
    print("Labels:", reloaded_model.config.id2label)
```

Output:

```text
['config.json', 'model.safetensors', 'tokenizer.json', 'tokenizer_config.json']
Same predictions: True
Labels: {0: 'negative', 1: 'positive'}
```

### 7.2 Code explanation

- save_pretrained on both model and tokenizer writes four files into one folder which is a complete repository.
- id2label and label2id are stored in config.json so the reloaded model keeps readable label names.
- model.eval() turns off dropout so two forward passes on the same input give the same logits.
- torch.allclose compares the logits before and after reloading and True proves the weights came back unchanged.
- Transformers prints a warning that the classifier head is newly initialised. That is expected here because the head has not been trained yet.

### 7.3 Best coding practices

- Save the model and its matching tokenizer into the same folder.
- Set id2label and label2id before training so predictions show real label names after reloading.
- Pass the tokenizer to the Trainer as processing_class so trainer.save_model writes it too.
- Load with dtype=torch.bfloat16 or float16 on a GPU to halve memory when full precision is not needed.
- Use push_to_hub with private=True for team models and pin a revision in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers provides save_pretrained and from_pretrained on every model tokenizer and processor.
- safetensors is the file format and library that stores the weights safely without pickle.
- huggingface_hub powers push_to_hub and the hf command line tool for login upload and download.
- Accelerate adds save_state and load_state for full training state in custom training loops.

### 8.2 Frameworks

Serving frameworks such as vLLM and Text Generation Inference load models directly from this folder layout or a Hub repository id. Optimum can export the same folder to ONNX for faster CPU inference.

### 8.3 Tools

The Hub web page of a repository shows every file and its size so you can check that config.json the weights and the tokenizer files are all present. The hf download command fetches a repository into the local cache for offline use.

### 8.4 When to use each

Use save_pretrained and from_pretrained for any final Hugging Face model. Use Trainer checkpoints when you may need to resume training because they also store optimizer and scheduler state. Use push_to_hub when other people or machines need the model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One call per object writes a complete folder that from_pretrained can load with no extra code.
- Weights are stored as safetensors which cannot run hidden code when loaded.
- The same layout works locally on the Hub and in serving tools.

### 9.2 Drawbacks

- A large fine-tuned model needs a lot of disk space and upload bandwidth.
- A final saved model does not include optimizer state so it cannot resume training on its own.
- Forgetting to save the tokenizer is an easy mistake that breaks reloading later.

### 9.3 Trade-offs

Saving only the final model is small and clean but cannot resume training. Saving full Trainer checkpoints can resume but each one can be two to three times the size of the model because of the optimizer state. Most teams keep a few checkpoints during training and one final save_pretrained folder for deployment.

### 9.4 Common mistakes

- Saving only the model and forgetting the tokenizer.
- Saving the model and tokenizer to two different folders.
- Not setting id2label so the reloaded model returns LABEL_0 and LABEL_1.
- Loading an old .bin file from an unknown source which uses pickle and can run code.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always saves model and tokenizer together using the exact same path treating this as a non-negotiable standard.

### 10.2 Optimization techniques

Load weights in bfloat16 or float16 with the dtype argument to halve memory on a GPU. For very large models pass device_map="auto" so Accelerate spreads the layers across available devices while loading.

### 10.3 Performance recommendations

Test the saved folder in a fresh Python process with from_pretrained and compare a few predictions with the original before you delete the training machine.

---

## 11. Real Company Usage

### 11.1 Meta Llama

Meta publishes its Llama models on the Hugging Face Hub in this exact layout. A Llama 3 8B repository holds config.json and generation_config.json and the tokenizer files and the weights split into several safetensors shards with an index file.

Netflix saves fine-tuned models using save_pretrained for reliable consistent reuse.

### 11.2 Mistral AI

Mistral AI releases open weight models such as Mistral 7B on the Hub so developers can load them with one from_pretrained call.

Uber saves fine-tuned models using save_pretrained for reliable consistent reuse.

### 11.3 Google Gemma

Google distributes the open Gemma model family on the Hub in the same format so the same loading code works for Gemma Llama and Mistral.

Airbnb saves fine-tuned models using save_pretrained for reliable consistent reuse.

### 11.4 Safetensors security audit

In 2023 Hugging Face EleutherAI and Stability AI commissioned an external security audit of safetensors. After it the format became the default for saving in Transformers because it cannot execute code during loading.

Spotify saves fine-tuned models using save_pretrained for reliable consistent reuse.

Stripe saves fine-tuned models using save_pretrained for reliable consistent reuse.

Amazon saves fine-tuned models using save_pretrained for reliable consistent reuse.

### 11.5 Production architecture

A typical production architecture saves every fine-tuned model with save_pretrained often pushing to a private Hub repository as the standard handoff point to deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a small review sentiment model then save it reload it in a fresh process and push it to a private Hub repository.

### 12.2 Step-by-step implementation

1. Load distilbert-base-uncased and its tokenizer with id2label set to negative and positive.
2. Fine-tune it with the Trainer for one epoch with save_strategy set to epoch.
3. Call trainer.save_model on a final folder and list the files written.
4. Open a new Python process and reload with from_pretrained.
5. Compare predictions on five sample reviews with the original model.
6. Push the folder to a private Hub repository and load it again by repository id.

### 12.3 Production-ready approach

A production-ready approach names each saved model with its date or data version and records evaluation scores next to it. It pushes to a private repository and pins a revision in deployment so rollbacks are one line.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is OSError saying the tokenizer cannot be found because only the model was saved. Another is a size mismatch error for classifier.weight when the new num_labels differs from the saved head. Pass ignore_mismatched_sizes=True only when you really want a fresh head.

### 13.2 Debugging techniques

When reloading fails list the folder and confirm config.json the safetensors weights and the tokenizer files are all there. If predictions differ after reloading check that both models are in eval mode and use the same dtype.

### 13.3 Monitoring

Monitor which fine-tuned model version is currently deployed keeping a clear record tied to its saved repository.

### 13.4 Logging

Log the exact save path and evaluation results associated with a saved fine-tuned model supporting a clear traceable history.

### 13.5 Security

Prefer safetensors files and avoid loading pickle based .bin or .pt files from sources you do not trust because torch.load on them can run arbitrary code. Be careful with trust_remote_code=True which runs Python from the repository. Keep models trained on private data in private repositories and never commit your HF_TOKEN to Git.

### 13.6 Cost optimization

Set save_total_limit so old checkpoints are deleted and storage does not grow forever. Saving the final model in bfloat16 halves its size compared with float32.

---

## 14. Summary

### 14.1 Key takeaways

- model.save_pretrained writes config.json and safetensors weights and tokenizer.save_pretrained writes the tokenizer files.
- from_pretrained rebuilds the model from that folder or a Hub repository id.
- Trainer checkpoints can resume training while a final saved folder is for inference and sharing.

### 14.2 Important points to remember

- Save the model and its tokenizer into the same folder.
- Set id2label before training so label names survive reloading.
- Test reloading in a fresh process before deleting anything.
- The next module covers PEFT & Fine-Tuning which trains large models efficiently with small adapters.

### 14.3 Quick revision

save_pretrained and from_pretrained preserve a fine-tuned model in the standard Hugging Face format with config weights and tokenizer together. Trainer checkpoints add resume support and push_to_hub shares the result. The next module covers PEFT & Fine-Tuning which trains large models efficiently with small adapters.

