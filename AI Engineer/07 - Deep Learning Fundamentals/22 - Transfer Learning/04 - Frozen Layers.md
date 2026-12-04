# Frozen Layers

*AI Engineer › Deep Learning Fundamentals › Transfer Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/frozen-layers

The previous lesson covered full fine-tuning where every weight of a pretrained model keeps training. This lesson covers frozen layers. You choose exactly which layers stay fixed and which ones learn the new task.

![Early layers frozen and unchanged while only later layers are actually trained](../images/frozen-layers/1785843949954-557256447.png)

*This is exactly what frozen layers are: parts of a pretrained model deliberately kept unchanged during fine-tuning.*

---

## 1. Introduction

### 1.1 What is it?

Frozen layers are parts of a pretrained model that are kept fixed during fine-tuning while the remaining layers continue training on the new task.

### 1.2 Why does it exist?

Freezing layers exists because early layers of a pretrained model usually learn general features that transfer well so leaving them untouched saves compute and helps prevent overfitting.

### 1.3 Why should you learn it?

Understanding frozen layers gives you finer control over fine-tuning letting you balance training speed compute cost and task performance.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A musician who already mastered reading sheet music does not need to relearn that skill when picking up a new instrument. They only need to practice the new instrument-specific techniques. Frozen layers work the same way keeping already-learned general skills fixed while training only what is new.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has limited compute and a small dataset making full fine-tuning risky and slow. Freezing most of a pretrained model and training only its final layers gives a faster more stable way to adapt it to their task.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the option to freeze layers every fine-tuning run would need to update all weights wasting compute on general features that were already learned well during pretraining.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Frozen layer | A layer whose weights do not update during training |
| Trainable layer | A layer whose weights continue to update during training |
| requires_grad | The PyTorch flag on each parameter. Setting it to False tells autograd not to compute a gradient for that parameter |
| Partial fine-tuning | Fine-tuning where only some layers are trainable and others are frozen |
| Linear probing | The extreme case where the whole pretrained body is frozen and only a new head is trained. The frozen body acts as a fixed feature extractor |
| Gradual unfreezing | Training first with most layers frozen and then unfreezing more layers from the top down in later stages |

### 3.2 Fundamental principles

Layers in a deep network learn features in a rough order. In an image model the first layers detect edges and textures and the last layers detect whole objects. In BERT the lower layers capture word pieces and syntax and the upper layers capture meaning closer to the pretraining task. General features transfer well to new tasks and task specific ones transfer less well. So the usual choice is to freeze the early layers and train the later layers and the new head. Both parts still form one model and every input passes through all of it.

![Early layers frozen keeping general features unchanged later layers trainable adapting to the new task and both forming one combined model trained together](../images/frozen-layers/1785773708383-888178294.png)

*This split between frozen and trainable layers is the central idea behind this entire lesson.*

### 3.3 Important components

- A pretrained model covered in an earlier lesson providing the layers to freeze or train.
- A freezing strategy deciding how many and which layers stay fixed.
- An optimizer that only updates the trainable layers' weights.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a pretrained model as the starting point.
> - Mark the early layers as frozen so their weights will not update.
> - Leave the later layers trainable ready to adapt to the new task.
> - Train the model updating only the trainable layers.

### 4.2 Internal processing

Setting requires_grad to False on a parameter tells PyTorch autograd not to compute its gradient at all. So the frozen weight never receives a gradient and the optimiser has nothing to apply. When all the frozen layers sit at the bottom of the network the backward pass stops at the lowest trainable layer. Nothing below it needs a gradient. This is where the real compute and memory saving comes from. Gradients only pass through a frozen layer when there is a trainable layer below it that still needs them. One more detail matters for image models. BatchNorm layers keep running averages that update in training mode even when their weights are frozen. To freeze them completely also put those layers in eval mode.

![Input data flowing through frozen layers with no weight updates during training then trainable layers with weights updating normally producing the task output](../images/frozen-layers/1785773709861-375718785.png)

*This flow shows exactly how gradients pass through without changing the frozen part of the model.*

### 4.3 Data flow

In the forward pass data flows through the whole model. Frozen and trainable layers alike transform it. In the backward pass gradients flow from the loss down to the lowest trainable layer only. Only the trainable layers learn from the data.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers freezing some layers while training others. The next lesson covers domain adaptation adapting a model to a shifted data distribution.

![This lesson covering freezing some layers while training others and the next lesson covering adapting a model to a shifted data distribution](../images/frozen-layers/1785773711194-424746267.png)

*These two techniques often work together since a frozen backbone can also help stabilize adaptation to a new data distribution.*

### 5.2 Component interaction

- Frozen layers build directly on full fine-tuning from the previous lesson. Freezing nothing is full fine-tuning and freezing the whole body is linear probing.
- Domain adaptation covered next can also use a frozen backbone as its foundation.
- Parameter efficient fine-tuning later in this module goes one step further. It freezes the entire pretrained model and trains small new modules added inside it.

### 5.3 Scalability considerations

Freezing more layers reduces compute and memory needs during training. Frozen weights need no gradients and no optimiser state. With Adam the optimiser keeps two extra values per trainable weight. So freezing 90 percent of a model also removes 90 percent of that optimiser memory. Pass only the trainable parameters to the optimiser to get this saving.

### 5.4 Where it fits in production

Production teams often freeze most of a large pretrained model and train only the final layers keeping fine-tuning fast and affordable.

---

## 6. Examples

### 6.1 Beginner example

Freezing all layers except the final classification layer. This small PyTorch network shows exactly what freezing does. After one training step the frozen first layer has no gradient and has not changed. The head has changed.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(
    nn.Linear(8, 16), nn.ReLU(),
    nn.Linear(16, 16), nn.ReLU(),
    nn.Linear(16, 3),
)

for param in model[:4].parameters():
    param.requires_grad = False

before = model[0].weight.clone()
head_before = model[4].weight.clone()

optimizer = torch.optim.SGD([p for p in model.parameters() if p.requires_grad], lr=0.1)
x = torch.randn(32, 8)
y = torch.randint(0, 3, (32,))
loss = nn.functional.cross_entropy(model(x), y)
loss.backward()
optimizer.step()

print("first layer grad:", model[0].weight.grad)
print("first layer changed:", not torch.equal(before, model[0].weight))
print("head changed:", not torch.equal(head_before, model[4].weight))
trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
total = sum(p.numel() for p in model.parameters())
print(f"trainable {trainable} of {total} parameters")
```

Output:

```text
first layer grad: None
first layer changed: False
head changed: True
trainable 51 of 467 parameters
```

The same pattern applies to an image model such as a ResNet. You freeze the convolutional body and replace the final fully connected layer with a new one sized for your categories.

### 6.2 Intermediate example

Gradual unfreezing of a language model. You start by training only the head. Then you unfreeze the top encoder layers in stages while watching validation accuracy. This helper unfreezes the top k layers of BERT and prints how many parameters would train at each stage.

```python
from transformers import AutoModelForSequenceClassification

model = AutoModelForSequenceClassification.from_pretrained("google-bert/bert-base-uncased", num_labels=2)

def unfreeze_top(model, k):
    for param in model.bert.parameters():
        param.requires_grad = False
    layers = model.bert.encoder.layer
    for layer in layers[len(layers) - k:]:
        for param in layer.parameters():
            param.requires_grad = True
    for param in model.bert.pooler.parameters():
        param.requires_grad = True
    for param in model.classifier.parameters():
        param.requires_grad = True

for k in [0, 2, 6, 12]:
    unfreeze_top(model, k)
    trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
    print(f"top {k:2d} layers trainable -> {trainable / 1e6:6.2f}M trainable parameters")
```

Output:

```text
top  0 layers trainable ->   0.59M trainable parameters
top  2 layers trainable ->  14.77M trainable parameters
top  6 layers trainable ->  43.12M trainable parameters
top 12 layers trainable ->  85.65M trainable parameters
```

Each BERT encoder layer holds about 7.1 million weights. Even with all 12 layers unfrozen the token embeddings of about 23.8 million weights stay frozen here. That is a common and safe choice for small datasets. Gradual unfreezing was popularised by the ULMFiT paper by Howard and Ruder in 2018.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common recipe for a small labelled dataset is to train only the head for one epoch and then unfreeze the top few layers with a lower learning rate. The Keras transfer learning guide describes this two stage approach for image models.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that freezes all of BERT except its last encoder layer its pooler and the new classifier head. It then prints how much of the model will train.

```python
from transformers import AutoModelForSequenceClassification

model = AutoModelForSequenceClassification.from_pretrained("google-bert/bert-base-uncased", num_labels=2)

trainable_prefixes = ("bert.encoder.layer.11.", "bert.pooler.", "classifier.")
for name, param in model.named_parameters():
    param.requires_grad = name.startswith(trainable_prefixes)

trainable = sum(p.numel() for p in model.parameters() if p.requires_grad)
total = sum(p.numel() for p in model.parameters())
print(f"Trainable parameters: {trainable:,} of {total:,} ({100 * trainable / total:.1f}%)")
```

Output:

```text
Trainable parameters: 7,680,002 of 109,483,778 (7.0%)
```

### 7.2 Code explanation

- Setting requires_grad to False freezes a parameter so autograd computes no gradient for it and the optimiser never changes it.
- The names come from model.named_parameters(). Print them once to see the real layer names before writing freezing rules. Matching on a full prefix like bert.encoder.layer.11. avoids accidental matches.
- The last encoder layer the pooler and the classifier stay trainable. That is only 7 percent of the weights.
- When you build the optimiser pass only parameters with requires_grad set to True so no optimiser memory is spent on frozen weights.

### 7.3 Best coding practices

- Verify which parameters are trainable before starting a long training run avoiding wasted compute.
- Start by freezing more layers then unfreeze additional ones if performance still needs improvement.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing the requires_grad flag used to freeze individual parameters.
- Hugging Face Transformers offering pretrained models whose layers can be selectively frozen.

### 8.2 Frameworks

Most deep learning frameworks support freezing individual layers or parameter groups directly without needing custom training loops.

### 8.3 Tools

Model summary tools such as torchinfo print each layer with its parameter count and whether it is trainable. That makes it easy to check a freezing strategy before a long run.

### 8.4 When to use each

Freeze more layers when data is limited or compute is tight. Unfreeze more layers when there is enough data and compute to support fuller fine-tuning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reduces compute and memory needs by updating fewer weights.
- Helps prevent overfitting on small task-specific datasets by preserving general pretrained features.

### 9.2 Drawbacks

- Freezing too many layers can limit how well the model adapts to a very different task.
- Choosing which layers to freeze requires experimentation and adds complexity.

### 9.3 Trade-offs

Freezing more layers saves compute but may limit adaptation. Freezing fewer layers allows more adaptation but costs more compute similar to the full fine-tuning covered in the previous lesson.

### 9.4 Common mistakes

- Forgetting to verify that frozen layers actually have requires_grad set to False.
- Freezing layers that are actually critical for the new task hurting performance unnecessarily.

---

## 10. Best Practices

### 10.1 Industry standards

A common industry practice starts by freezing most layers then gradually unfreezes more if performance needs improvement.

### 10.2 Optimization techniques

Try freezing different numbers of layers and compare validation performance to find the right balance for a specific task.

### 10.3 Performance recommendations

Keep early layers frozen when the new task is similar to the original pretraining task since those general features usually transfer well.

---

## 11. Real Company Usage

### 11.1 Google

Google's TensorFlow and Keras transfer learning guides teach the freeze then fine-tune recipe. They freeze a pretrained base such as an ImageNet model and train a new head first. Then they unfreeze the base with a very low learning rate.

### 11.2 fast.ai

The fast.ai library and the ULMFiT paper made gradual unfreezing popular. The fast.ai fine_tune method trains only the head with the body frozen for one epoch and then unfreezes the whole model.

### 11.3 Meta

Meta's DINOv2 image models are released to be used largely frozen. Their paper reports strong results with a frozen backbone and only a linear layer trained on top.

### 11.4 OpenAI

OpenAI's CLIP paper evaluated its image encoder with linear probes. The whole pretrained model stayed frozen and only a logistic regression classifier was trained on its features.

### 11.5 Hugging Face

Hugging Face Transformers gives every parameter a requires_grad flag and some models add helpers. Wav2Vec2 speech models for example have a freeze_feature_encoder method that freezes the convolutional audio encoder during fine-tuning.

### 11.6 Practical pattern

Across teams a common pattern is to freeze the body for very small datasets and to unfreeze more layers as labelled data grows.

### 11.7 Production architecture

A typical production pipeline freezes most of a large pretrained model and trains only a small final portion keeping fine-tuning fast and affordable.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune an image classifier by freezing all layers except the final classification head.

### 12.2 Step-by-step implementation

1. Load a pretrained image classification model.
2. Freeze all layers except the final classification head.
3. Train only the classification head on a new smaller set of image categories.
4. Compare training time and accuracy against full fine-tuning.

### 12.3 Production-ready approach

A production-ready approach documents exactly which layers are frozen for each deployed model making future updates and audits easier.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a freezing rule that matches too much or too little. For example checking whether 'layer.1' is in a name also matches layer.10 and layer.11. Another is freezing BatchNorm weights while the layers stay in training mode so their running statistics keep changing. Remember that calling model.train() switches them back to training mode. A third is freezing the head by accident with a broad rule so nothing learns and the loss stays flat.

### 13.2 Debugging techniques

Print the trainable parameter count before training starts to confirm the freezing strategy matches expectations.

### 13.3 Monitoring

Monitor training speed and memory usage that should drop noticeably compared to full fine-tuning when more layers are frozen.

### 13.4 Logging

Log which specific layers were frozen for each training run making results easier to compare and reproduce.

### 13.5 Security

Review any newly trainable layers for exposure to sensitive training data since these layers change the most during fine-tuning.

### 13.6 Cost optimization

Freezing more layers directly reduces training compute and memory costs making this one of the simplest ways to control fine-tuning expenses.

---

## 14. Summary

### 14.1 Key takeaways

- Frozen layers keep certain weights fixed during fine-tuning while others continue to update.
- Freezing more layers saves compute and helps prevent overfitting on small datasets.
- The right freezing strategy depends on how similar the new task is to the original pretraining task.

### 14.2 Important points to remember

- Frozen parameters get no gradient at all and backpropagation stops at the lowest trainable layer.
- Freezing the whole body and training only a head is called linear probing.
- The next lesson covers domain adaptation adapting a model to a shifted data distribution.

### 14.3 Quick revision

Frozen layers keep selected parts of a pretrained model fixed during fine-tuning saving compute while still allowing other layers to adapt. The next lesson covers domain adaptation that handles the case where a model faces a data distribution different from what it originally learned.

