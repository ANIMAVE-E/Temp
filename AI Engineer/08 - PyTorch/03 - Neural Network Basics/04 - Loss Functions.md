# Loss Functions

*AI Engineer › PyTorch › Neural Network Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/loss-functions

The previous lesson covered activation functions adding non-linearity to a model. This lesson covers loss functions that turn the gap between a model's prediction and the real correct answer into a single number that training can actually optimize.

![Model's prediction and the real correct answer loss function turning the gap between them into a single number resulting in number autograd can use to compute gradients from](../images/loss-functions/1785933815273-89788396.png)

*This is exactly what a loss function does: turning the difference between a prediction and reality into one precise number that training can act on.*

---

## 1. Introduction

### 1.1 What is it?

A loss function computes a single number measuring how far off a model's predictions are from the correct answers. Lower is better and zero means a perfect match. Because the number is built from differentiable tensor operations autograd can compute the gradient of the loss with respect to every weight.

### 1.2 Why does it exist?

Loss functions exist because training needs a precise differentiable number to work with not a vague sense of whether a prediction looks reasonable. That number tells the model exactly how wrong it currently is.

### 1.3 Why should you learn it?

The torch.nn lesson gave you models and the activation functions lesson made them non-linear. The loss is the piece that tells training which direction is better. It connects a model's raw predictions to loss.backward() from the Autograd module and the optimizers in the next lesson. Picking the wrong loss is one of the most common reasons a model trains without errors but never gets good.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A dart player needs to know exactly how far their throw missed the bullseye not just whether it looked roughly okay to adjust their next throw effectively. A loss function gives a model that same precise miss distance to learn from.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early prototype tried to train a model by only checking whether predictions were roughly reasonable with no precise numeric measure of error and training never actually converged. Introducing a proper loss function gave the model an exact number to reduce and training started working immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Activation functions covered in the previous lesson shape how a model computes its prediction. A loss function instead measures how good that prediction actually is the essential signal automatic differentiation covered in the Autograd module needs to compute useful gradients.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Ground truth | The real correct answer a prediction is compared against. Also called the target or label |
| Mean squared error (MSE) | The average of (prediction - target) squared. nn.MSELoss. Used for regression |
| Mean absolute error (L1) | The average of the absolute difference. nn.L1Loss. Less affected by outliers than MSE |
| Huber loss | Squared error for small errors and absolute error for large ones. nn.HuberLoss |
| Logits | Raw unbounded scores from the last linear layer before any sigmoid or softmax |
| Cross-entropy loss | -log of the probability the model gave to the correct class. nn.CrossEntropyLoss takes logits and class indices |
| Binary cross-entropy | Cross-entropy for a single yes or no output. nn.BCEWithLogitsLoss takes logits and 0 or 1 targets |
| Reduction | How per example losses are combined. The default is mean and the options are mean sum and none |

### 3.2 Fundamental principles

Training can only improve something it can measure as a number. A loss function takes a batch of predictions and targets and reduces them to one scalar. Regression losses look at the distance between numbers. MSE squares each error so an error of 6 counts 36 times more than an error of 1. Classification losses look at probabilities. Cross-entropy is -log(p) where p is the probability given to the correct class so p = 0.9 costs 0.105 while p = 0.1 costs 2.303. Confident wrong answers are punished hardest.

![Eyeballing whether a prediction looks right being vague and not usable by training compared with loss function being one precise differentiable number for every prediction](../images/loss-functions/1785933819340-564828932.png)

*This comparison shows exactly why a loss function is essential: training needs a precise differentiable signal not a vague impression.*

### 3.3 Important components

- The prediction the model's current output for a given input.
- The ground truth the known correct answer the prediction is compared against.
- The loss value the single number summarizing how far apart they are.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model produces a prediction for a given input.
> - Compare the prediction against the known correct answer.
> - The loss function computes a single number measuring the gap.
> - The loss value flows into backward for gradient computation.

### 4.2 Internal processing

nn.CrossEntropyLoss does not need you to apply softmax. Internally it computes log_softmax on the logits and then picks out the value for the correct class which is more numerically stable than taking the log of a softmax yourself. nn.BCEWithLogitsLoss does the same for sigmoid. Each loss first computes a value per example and then applies the reduction which by default is the mean over the batch. The result is a tensor with shape () that remembers how it was computed so loss.backward() can run.

![Model producing a prediction for a given input comparing the prediction against the known correct answer loss function computing a single number measuring the gap loss value flows into backward for gradient computation](../images/loss-functions/1785933821478-859789771.png)

*This flow is exactly the practical process behind computing and using a loss value during training.*

### 4.3 Data flow

Data flows forward from inputs through the model to logits or predictions and then into the loss together with the targets. Gradients flow the other way. loss.backward() starts from the scalar loss and fills .grad on every parameter that contributed. Because the default reduction is a mean the size of the gradient does not grow just because the batch is bigger.

![Why loss functions matter so much for training including giving autograd a single number to compute gradients from different functions suiting different problems like regression or classification and directly shaping what the model actually learns to optimize](../images/loss-functions/1785933823435-535048815.png)

*Recognizing these benefits together is exactly what a developer needs to see why choosing the right loss function is one of the most important modeling decisions.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training step needing to measure prediction quality applies a loss function to the prediction and correct answer. The resulting loss value passes into backward for gradient computation letting an optimizer use those gradients to improve the model's weights.

![A training step needing to measure prediction quality loss function applied to prediction and correct answer resulting loss value passed into backward for gradient computation optimizer uses those gradients to improve the model's weights](../images/loss-functions/1785933825250-567332956.png)

*This end-to-end view is exactly how a loss function fits into a real training step connecting predictions all the way to weight updates.*

### 5.2 Component interaction

- The next lesson covers optimizers which read the gradients produced from the loss and update the weights.
- This builds on activation functions from the previous lesson. The final layer usually has no activation because the loss applies sigmoid or softmax internally.
- It also connects to backpropagation covered in the Autograd module that computes gradients starting directly from a loss function's output.

### 5.3 Scalability considerations

Loss functions are cheap compared with the model itself because they work on the final outputs only. With the default mean reduction the loss value stays on the same scale for any batch size. With reduction='sum' it grows with the batch which changes the effective learning rate.

### 5.4 Where it fits in production

Every production training run relies on a carefully chosen loss function matched to the specific type of problem like regression classification or ranking.

---

## 6. Examples

### 6.1 Beginner example

Compare three regression losses on four predictions where the last one is far off. MSE is pulled up a lot by the single big error while L1 and Huber are much less affected.

```python
import torch
import torch.nn as nn

prediction = torch.tensor([2.5, 3.0, 4.5, 10.0])
target = torch.tensor([3.0, 3.0, 4.0, 4.0])

errors = prediction - target
print("errors:", errors.tolist())
print("MSE by hand:", round((errors ** 2).mean().item(), 4))
print("nn.MSELoss: ", round(nn.MSELoss()(prediction, target).item(), 4))
print("nn.L1Loss:  ", round(nn.L1Loss()(prediction, target).item(), 4))
print("nn.HuberLoss:", round(nn.HuberLoss(delta=1.0)(prediction, target).item(), 4))
```

```text
errors: [-0.5, 0.0, 0.5, 6.0]
MSE by hand: 9.125
nn.MSELoss:  9.125
nn.L1Loss:   1.75
nn.HuberLoss: 1.4375
```

The squared error of 6 is 36 and it dominates the MSE of 9.125. L1 is just the average distance 1.75. Huber treats the small errors like MSE and the big one like L1.

### 6.2 Intermediate example

Cross-entropy for a classifier with three classes. The model gives logits and the labels are class indices. The code checks the loss against -log of the probability given to the true class and shows what happens if you wrongly apply softmax before the loss.

```python
import torch
import torch.nn as nn

logits = torch.tensor([[2.0, 0.5, -1.0],
                       [0.1, 0.2, 3.0]])
labels = torch.tensor([0, 2])

loss_fn = nn.CrossEntropyLoss()
loss = loss_fn(logits, labels)

probs = torch.softmax(logits, dim=1)
by_hand = -torch.log(probs[torch.arange(2), labels]).mean()

print("probabilities:", [[round(p, 3) for p in row] for row in probs.tolist()])
print("CrossEntropyLoss:", round(loss.item(), 4))
print("by hand -log(p of true class):", round(by_hand.item(), 4))

wrong = loss_fn(torch.softmax(logits, dim=1), labels)
print("softmax applied twice:", round(wrong.item(), 4))

binary_logits = torch.tensor([1.5, -0.5])
binary_targets = torch.tensor([1.0, 0.0])
print("BCEWithLogitsLoss:", round(nn.BCEWithLogitsLoss()(binary_logits, binary_targets).item(), 4))
```

```text
probabilities: [[0.786, 0.175, 0.039], [0.049, 0.054, 0.896]]
CrossEntropyLoss: 0.1755
by hand -log(p of true class): 0.1755
softmax applied twice: 0.6611
BCEWithLogitsLoss: 0.3377
```

Applying softmax twice squashes the probabilities towards each other so the loss is much larger and the gradients become weak. Always pass raw logits.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fraud detection model outputs one logit per transaction and is trained with nn.BCEWithLogitsLoss. Fraud is rare so the team sets pos_weight to make each missed fraud case count more in the loss. At serving time they apply torch.sigmoid to the logit to get a probability and pick a threshold.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that runs a small model on three examples. It computes the MSE loss and calls backward so you can see the gradients the loss produces.

```python
import torch
import torch.nn as nn

def compute_loss(model, loss_fn, x, y):
    prediction = model(x)
    return loss_fn(prediction, y)

if __name__ == "__main__":
    torch.manual_seed(0)
    model = nn.Linear(2, 1)
    loss_fn = nn.MSELoss()

    x = torch.tensor([[1.0, 2.0], [2.0, 1.0], [3.0, 3.0]])
    y = torch.tensor([[5.0], [4.0], [9.0]])

    loss = compute_loss(model, loss_fn, x, y)
    print("Loss before backward:", round(loss.item(), 4))
    print("Loss shape:", tuple(loss.shape))

    loss.backward()
    print("Weight gradient:", [round(g, 4) for g in model.weight.grad[0].tolist()])
    print("Bias gradient:", round(model.bias.grad.item(), 4))
```

```text
Loss before backward: 37.5456
Loss shape: ()
Weight gradient: [-25.7565, -26.1668]
Bias gradient: -11.6678
```

### 7.2 Code explanation

- nn.MSELoss() creates the loss once. Calling it with prediction and target returns a scalar tensor with shape ().
- The targets have shape (3, 1) to match the model's output shape exactly.
- loss.backward() fills model.weight.grad and model.bias.grad. Negative gradients mean increasing those weights would lower the loss.
- The optimizer in the next lesson uses exactly these gradients to update the weights.

### 7.3 Best coding practices

- Choose the loss for the problem type. MSE or Huber for regression. CrossEntropyLoss for one label out of many classes. BCEWithLogitsLoss for yes or no and multi label.
- Pass logits not probabilities to CrossEntropyLoss and BCEWithLogitsLoss.
- CrossEntropyLoss targets are class indices with dtype torch.long and shape (batch,). BCEWithLogitsLoss targets are floats with the same shape as the logits.
- Check that prediction and target shapes match exactly for regression losses.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torch.nn provides MSELoss L1Loss HuberLoss CrossEntropyLoss BCEWithLogitsLoss NLLLoss and more.
- torch.nn.functional offers the same losses as functions such as F.mse_loss and F.cross_entropy.
- Hugging Face Transformers models compute a cross-entropy loss for you when you pass labels and return it as outputs.loss.

### 8.2 Frameworks

Every training loop covered in the Training Pipeline module computes a loss value at each step driving the entire learning process.

### 8.3 Tools

TensorBoard and Weights & Biases plot the loss curve as training runs. Even a plain print of the average loss every epoch is enough to spot a model that is not learning.

### 8.4 When to use each

Use MSE for a continuous number when errors are roughly normal. Use L1 or Huber when the data has outliers. Use CrossEntropyLoss when each example has exactly one class. Use BCEWithLogitsLoss for a single yes or no output or when an example can have several labels at once.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A loss function gives autograd a single precise number to compute gradients from.
- Different loss functions suit different problems letting the same overall training process apply broadly.

### 9.2 Drawbacks

- Choosing the wrong loss function for a problem type can prevent a model from learning effectively.
- Some loss functions are sensitive to outliers that can distort training if not accounted for.

### 9.3 Trade-offs

MSE gives smooth strong gradients but lets outliers dominate. L1 is robust to outliers but its gradient has the same size for every error which can make the final fine tuning slow. Huber sits between the two at the cost of one extra setting called delta.

### 9.4 Common mistakes

- Using mean squared error for a classification problem where cross-entropy would be a far better fit.
- Passing a (batch, 1) prediction and a (batch,) target to MSELoss which broadcasts to (batch, batch) and gives a wrong loss with only a warning.
- Applying softmax before nn.CrossEntropyLoss or sigmoid before nn.BCEWithLogitsLoss.
- Passing float labels to CrossEntropyLoss when you meant class indices.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to train on logits with the built in numerically stable losses and to report a separate business metric such as accuracy or F1. The loss is what the model optimises but it is not always the number stakeholders care about.

### 10.2 Optimization techniques

For imbalanced classes pass weight to CrossEntropyLoss or pos_weight to BCEWithLogitsLoss so rare classes count more. For noisy regression targets switch from MSE to HuberLoss. CrossEntropyLoss also has a label_smoothing argument that can reduce overconfidence.

### 10.3 Performance recommendations

Call loss.item() only when you log since it forces the GPU to sync with the CPU. Accumulating the running loss as a tensor and converting once per epoch keeps the GPU busy.

---

## 11. Real Company Usage

### 11.1 OpenAI

GPT style language models are trained with cross-entropy over the next token. The GPT-2 and GPT-3 papers report results as loss or perplexity which is the exponential of that cross-entropy.

### 11.2 Meta

Meta's RetinaNet paper introduced focal loss which scales down cross-entropy for easy examples so object detectors focus on hard ones. torchvision ships it as torchvision.ops.sigmoid_focal_loss.

### 11.3 Google

The Inception v3 paper from Google introduced label smoothing for image classification. PyTorch exposes it as the label_smoothing argument of nn.CrossEntropyLoss.

### 11.4 Hugging Face

Transformers models return outputs.loss when you pass labels. For classification heads it is cross-entropy and for regression heads it is MSE chosen from the model config.

### 11.5 OpenAI CLIP

CLIP trains image and text encoders with a contrastive loss that is a symmetric cross-entropy over the similarity matrix of a batch.

### 11.6 Detection models

Faster R-CNN in torchvision uses smooth L1 which is a form of Huber loss for its bounding box regression and cross-entropy for the class of each box.

### 11.7 Production architecture

A typical production setup records which loss and settings such as class weights were used for each model in its training config. The loss is tracked during training and a business metric is tracked on validation data.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that compares MSE L1 and Huber on regression data with an outlier and compares CrossEntropyLoss on confident correct and confident wrong predictions.

### 12.2 Step-by-step implementation

1. Create ten regression targets and predictions and then change one prediction to be far off.
2. Compute MSELoss L1Loss and HuberLoss before and after the outlier and see which one jumps the most.
3. Create logits for a three class problem where the model is confidently right and another set where it is confidently wrong.
4. Compute CrossEntropyLoss for both and confirm it equals -log of the probability of the true class.

### 12.3 Production-ready approach

A production-ready approach chooses loss functions matched carefully to the problem type logs loss values consistently and considers robustness to outliers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common silent bug is a shape mismatch in a regression loss. A model returns shape (batch, 1) and the targets have shape (batch,). MSELoss broadcasts them into a (batch, batch) grid and returns a wrong number with only a UserWarning. The model below has perfect predictions but the loss is not zero.

```python
import torch
import torch.nn as nn

prediction = torch.tensor([[1.0], [2.0], [3.0]])
target = torch.tensor([1.0, 2.0, 3.0])

print("prediction shape:", tuple(prediction.shape), "target shape:", tuple(target.shape))
print("wrong loss:", round(nn.MSELoss()(prediction, target).item(), 4))
print("correct loss:", round(nn.MSELoss()(prediction.squeeze(1), target).item(), 4))
```

```text
prediction shape: (3, 1) target shape: (3,)
wrong loss: 1.3333
correct loss: 0.0
```

### 13.2 Debugging techniques

Print prediction.shape target.shape and target.dtype just before the loss. If the loss at the start of training looks wrong compare it with a known value. For CrossEntropyLoss with C classes a freshly initialised model should give about log(C) which is 2.30 for 10 classes.

### 13.3 Monitoring

Watch the training loss and the validation loss together. Both falling means learning. Training falling while validation rises means overfitting. A loss that becomes nan usually means a learning rate that is too high or a log of zero from computing probabilities by hand.

### 13.4 Logging

Log the average loss per epoch for training and validation along with the loss name and settings such as reduction and class weights. Without the settings two loss numbers from different runs cannot be compared.

### 13.5 Security

Do not log per example losses together with raw inputs from sensitive datasets. Very low loss on a specific record is a sign the model memorised it and membership inference attacks use exactly this signal to guess whether a person's data was in the training set.

### 13.6 Cost optimization

Run a short sanity check before a long training job. Confirm the starting loss is near the expected value and that it drops on a few batches. This catches a wrong loss or shape in minutes instead of after hours of GPU time.

---

## 14. Summary

### 14.1 Key takeaways

- A loss function turns the gap between a prediction and the correct answer into a single precise number.
- Different loss functions suit different problems like mean squared error for regression and cross-entropy for classification.
- Loss values feed directly into backward driving the entire training process.

### 14.2 Important points to remember

- Choose a loss function matched carefully to the problem type.
- Monitor loss values throughout training as the primary signal of learning progress.
- The next lesson covers optimizers which use the gradients of this loss to update the model's weights.

### 14.3 Quick revision

A loss function turns the gap between a model's predictions and the correct answers into a single number that autograd can differentiate. Use MSE L1 or Huber for regression and cross-entropy on logits for classification. The next lesson covers optimizers which use the gradients of this loss to update the model's weights.

