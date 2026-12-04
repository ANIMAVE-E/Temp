# Types of Deep Learning Problems

*AI Engineer › Deep Learning Fundamentals › Introduction to Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/types-of-deep-learning-problems

The previous lesson covered the general deep learning workflow. This final lesson of the module covers the specific types of problems that workflow gets applied to since the type of problem shapes nearly every design decision that follows.

![Deep learning problems branching into classification regression and generation](../images/types-of-deep-learning-problems/1785842771029-400890919.png)

*These are exactly the broad categories of problems deep learning models are built to solve.*

---

## 1. Introduction

### 1.1 What is it?

This lesson sorts deep learning problems into a few broad types. Classification picks a category. Regression predicts a number. Generation creates new content such as text or images. Sequence problems deal with data where order matters such as sentences or sensor readings over time. A few other shapes of output such as ranking and object detection are built from these same pieces.

### 1.2 Why does it exist?

Different problems need different output layers and different loss functions. A spam filter must answer spam or not spam while a price model must output a rupee amount. This lesson gives you a simple way to place any new problem into the right category before you design the network.

### 1.3 Why should you learn it?

Identifying a problem's type is the first step in any project. It decides how many numbers the last layer outputs. It decides which loss function you train with. It also decides which metric you report such as accuracy for classification or mean absolute error for regression.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Deciding whether an email is spam is a classification problem predicting tomorrow's temperature is a regression problem and writing a new email draft is a generation problem. Each needs a completely different kind of model output.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team starting a new project wants to correctly identify which category their problem falls into before choosing an architecture since picking the wrong category leads to wasted effort down the line.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without correctly categorizing a problem first a team risks building a network with the wrong output structure entirely requiring a costly redesign later.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning | Typical output and loss |
|---|---|---|
| Binary classification | Choosing between two categories such as spam or not spam | 1 raw score with BCEWithLogitsLoss (sigmoid turns it into a probability) |
| Multi-class classification | Choosing exactly one of many categories such as crop disease type | One raw score per class with CrossEntropyLoss (softmax turns scores into probabilities) |
| Multi-label classification | Choosing any number of tags at once such as genres of a film | One raw score per tag with BCEWithLogitsLoss |
| Regression | Predicting a continuous number such as a price or temperature | 1 number per target with MSELoss or L1Loss |
| Generation | Creating new content such as text images or audio | Usually built as repeated classification over a vocabulary or as predicting pixel or noise values |
| Sequence problem | Input or output whose order matters such as a sentence | One prediction per position or one prediction for the whole sequence |

### 3.2 Fundamental principles

Look at the output first. If the answer is a label the problem is classification. If the answer is a quantity it is regression. If the answer is new content it is generation. If order matters across the input or output it is also a sequence problem. These types overlap. A language model like GPT is a generation model but each step is a multi-class classification over its vocabulary of tokens.

A small rule helps here. Never decide the type from the input. A photo can feed a classifier (which disease) a regressor (how many kilograms of mangoes) or a generator (a caption). The output decides the type.

![Classification asking which category something belongs to regression asking what number something should be generation creating something new and original sequence problems understanding order and context over time with choosing the right problem type guiding every later design decision](../images/types-of-deep-learning-problems/1785756172515-573655821.png)

*Correctly identifying which of these categories a problem falls into is the essential first step of any project.*

### 3.3 Important components

- Classification problems that predict a discrete label. They come in binary multi-class and multi-label forms.
- Regression problems that predict one or more continuous values such as price demand or a bounding box position.
- Generation problems that create new content. Most text generators produce one token at a time.
- Sequence problems where the order of the data carries meaning such as speech text or time series.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Examine what kind of output the problem actually needs.
> - Match that output to one of the broad problem type categories.
> - Choose a network design and loss function suited to that category.
> - Proceed through the rest of the deep learning workflow with this foundation in place.

### 4.2 Internal processing

The problem type decides the final layer and the loss. For multi-class classification the last layer outputs one raw score (called a logit) per class. Softmax turns those scores into probabilities that add up to 1. In PyTorch you do not put softmax inside the model during training because CrossEntropyLoss applies it internally to the raw scores. For regression the last layer is a plain linear output with no activation so it can produce any number.

### 4.3 Data flow

The target data you collect must match the type. Classification needs a label for every example. Regression needs a measured number. Next token generation needs only raw text because each next word is its own label. This choice flows into how you store labels how you build batches and which metric your dashboards show.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The problem type defines the shape of the output that output shape determines the final layer and loss function and everything downstream in the model design follows from this one initial choice.

![The problem type defining the shape of the output output shape determining the final layer and loss function and everything downstream following from this one choice](../images/types-of-deep-learning-problems/1785756174382-809174573.png)

*This single early decision cascades through every later design choice in a deep learning project.*

### 5.2 Component interaction

- This categorisation is step one of the deep learning workflow covered in the previous lesson where you define the problem before collecting data.
- It extends the classification versus regression split you met in the Machine Learning Fundamentals course. Deep learning adds generation and sequence problems at large scale.
- This closes the Introduction to Deep Learning module. The next module starts with biological and artificial neurons and then builds up to full networks.

### 5.3 Scalability considerations

Problem type affects cost. A classifier with a few classes has a tiny output layer. A language model has an output layer as wide as its vocabulary which is often 30,000 to 200,000 tokens. Generation also runs the model again for every new token so serving cost grows with output length.

### 5.4 Where it fits in production

In production the problem type also shapes the serving code. A classifier returns a label and a confidence. A regressor returns a number and often a range. A generator streams tokens and needs limits on length and content.

---

## 6. Examples

### 6.1 Beginner example

Before building anything look at the target column. If it holds text labels you have classification. If it holds measured numbers you have regression. This small plain Python script makes that check for four common problems.

```python
problems = {
    "House price in lakh": [45.5, 72.0, 38.25, 120.0],
    "Email is spam": ["spam", "not spam", "spam", "not spam"],
    "Crop disease from leaf photo": ["healthy", "rust", "blight", "healthy"],
    "Tomorrow's max temperature": [31.2, 33.8, 29.5, 35.1],
}


def guess_type(targets):
    if all(isinstance(t, str) for t in targets):
        classes = len(set(targets))
        if classes == 2:
            return "binary classification"
        return f"multi-class classification ({classes} classes seen)"
    return "regression"


for name, targets in problems.items():
    print(f"{name:30} -> {guess_type(targets)}")

```

```text
House price in lakh            -> regression
Email is spam                  -> binary classification
Crop disease from leaf photo   -> multi-class classification (3 classes seen)
Tomorrow's max temperature     -> regression
```

Real projects need more care. A rating from 1 to 5 stored as numbers could be treated as regression or as five classes. Choose based on what the business needs from the prediction.

### 6.2 Intermediate example

Next word prediction is a sequence problem and a generation problem. Underneath it is multi-class classification repeated at every position. The model outputs one score per word in the vocabulary at each position and the target is simply the next token in the text.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

vocab_size = 1000
batch_size, seq_len = 2, 5

token_ids = torch.randint(0, vocab_size, (batch_size, seq_len))
inputs = token_ids[:, :-1]
next_tokens = token_ids[:, 1:]

model = nn.Sequential(nn.Embedding(vocab_size, 32), nn.Linear(32, vocab_size))
logits = model(inputs)

loss = nn.CrossEntropyLoss()(logits.reshape(-1, vocab_size), next_tokens.reshape(-1))

print("Input shape:", tuple(inputs.shape))
print("Logits shape:", tuple(logits.shape))
print("Targets shape:", tuple(next_tokens.shape))
print(f"Untrained loss: {loss.item():.2f} (log of 1000 is {torch.log(torch.tensor(1000.0)).item():.2f})")

```

```text
Input shape: (2, 4)
Logits shape: (2, 4, 1000)
Targets shape: (2, 4)
Untrained loss: 7.04 (log of 1000 is 6.91)
```

The logits have one extra dimension of size 1000 because every position gets a full score vector. An untrained model guesses almost uniformly so its loss sits near log(1000). Training pushes it down.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A single food delivery app can use all the types at once. Fraud checks on orders are binary classification. Delivery time estimates are regression. Ranking restaurants on the home screen is a ranking problem built on predicted scores. Auto written replies in customer support chat are generation. Each needs a different final layer loss and metric even though all are deep learning.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example showing three output types side by side. The hidden layers are identical. Only the final layer size and the loss function change.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
x = torch.randn(4, 10)

classification_model = nn.Sequential(
    nn.Linear(10, 16), nn.ReLU(), nn.Linear(16, 3)
)
classification_loss = nn.CrossEntropyLoss()
class_labels = torch.tensor([0, 2, 1, 2])

binary_model = nn.Sequential(
    nn.Linear(10, 16), nn.ReLU(), nn.Linear(16, 1)
)
binary_loss = nn.BCEWithLogitsLoss()
binary_labels = torch.tensor([[1.0], [0.0], [0.0], [1.0]])

regression_model = nn.Sequential(
    nn.Linear(10, 16), nn.ReLU(), nn.Linear(16, 1)
)
regression_loss = nn.MSELoss()
regression_targets = torch.tensor([[2.5], [0.3], [1.8], [4.0]])

class_scores = classification_model(x)
print("Multi-class output:", tuple(class_scores.shape))
print("Row sums after softmax:", [round(v, 3) for v in torch.softmax(class_scores, dim=1).sum(dim=1).tolist()])
print("Multi-class loss:", round(classification_loss(class_scores, class_labels).item(), 4))

binary_scores = binary_model(x)
print("Binary output:", tuple(binary_scores.shape))
print("Binary loss:", round(binary_loss(binary_scores, binary_labels).item(), 4))

values = regression_model(x)
print("Regression output:", tuple(values.shape))
print("Regression loss:", round(regression_loss(values, regression_targets).item(), 4))

```

```text
Multi-class output: (4, 3)
Row sums after softmax: [1.0, 1.0, 1.0, 1.0]
Multi-class loss: 1.1555
Binary output: (4, 1)
Binary loss: 0.7487
Regression output: (4, 1)
Regression loss: 6.9271
```

### 7.2 Code explanation

- The multi-class model outputs 3 raw scores per example. CrossEntropyLoss takes these raw scores and integer class labels such as 0 1 or 2.
- Softmax is applied only when you want readable probabilities. Each row then sums to 1.
- The binary model outputs 1 raw score per example. BCEWithLogitsLoss applies the sigmoid inside the loss which is more numerically stable than a separate sigmoid layer.
- The regression model outputs 1 unrestricted number paired with mean squared error. It has no activation on the last layer so it can output any value.
- You will study each of these loss functions in detail in the Loss Functions module.

### 7.3 Best coding practices

- Match the final layer's output size and the loss function to the problem type.
- Feed raw scores (logits) to CrossEntropyLoss and BCEWithLogitsLoss. Do not add softmax or sigmoid inside the model for training.
- Check the shape and dtype of targets. CrossEntropyLoss expects integer class indices while MSELoss expects float values with the same shape as the output.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides CrossEntropyLoss BCEWithLogitsLoss and MSELoss for the three most common output types. Keras offers the same idea with different names.
- Hugging Face Transformers has task specific model classes such as AutoModelForSequenceClassification AutoModelForTokenClassification and AutoModelForCausalLM. The class name tells you the problem type.

### 8.2 Frameworks

Frameworks attach a task head to a shared body. The body learns features. The head is the small final part that matches the problem type. Changing the problem often means changing only the head.

### 8.3 Tools

The Hugging Face Hub lets you filter models by task such as text classification image classification or text generation. This is the fastest way to find a pretrained model for your problem type.

### 8.4 When to use each

Use classification when the answer is a fixed set of labels. Use regression when the answer is a measured quantity. Use generation when the answer is open ended content. When the data is ordered such as text audio or time series pick a sequence aware architecture which later modules cover.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides immediate clarity on what kind of network output and loss function a project needs.
- Helps quickly narrow down which techniques and architectures are actually relevant.

### 9.2 Drawbacks

- Some real problems combine types. Object detection predicts a class (classification) and box coordinates (regression) for each object.
- Categorisation alone does not solve the problem. It only fixes the output layer loss and metric.

### 9.3 Trade-offs

Clear categories give quick decisions about outputs and losses. The cost is that some problems sit between types. An ordinal rating from 1 to 5 can be modelled as regression (keeps order) or classification (allows uneven gaps). Try the simpler option first and compare on a validation set.

### 9.4 Common mistakes

- Using MSELoss on class indices so the model wrongly treats class 2 as being twice class 1.
- Putting a softmax layer before CrossEntropyLoss which applies softmax twice and slows learning.
- Using multi-class softmax for a multi-label problem which forces tags to compete when an item can have several tags.

---

## 10. Best Practices

### 10.1 Industry standards

Write down the output format before any network design work. State the type the label format and the metric in one line such as multi-class classification with 12 crop diseases measured by macro F1.

### 10.2 Optimization techniques

Match the final layer and loss function precisely to the identified problem type from the very start. Pick the loss that matches the metric you care about. For example MAE (L1Loss) is less sensitive to outliers than MSE for regression.

### 10.3 Performance recommendations

For problems that blend types such as detection use one shared body with two heads and add the two losses together. Keep separate models only when the tasks share little input information.

---

## 11. Real Company Usage

### 11.1 Gmail spam filtering

Google has written publicly that Gmail uses machine learning including TensorFlow models to classify spam. In 2019 it reported that TensorFlow helped block around 100 million extra spam messages a day. This is binary classification at very large scale.

### 11.2 GPT language models

OpenAI's GPT papers describe language models trained to predict the next token in text. This is generation built from multi-class classification over a vocabulary at every position exactly like the intermediate example above.

### 11.3 Google Translate

In 2016 Google moved Google Translate to its neural machine translation system described in a public research paper. Translation is a sequence to sequence problem where an input sentence becomes an output sentence of a different length.

### 11.4 Netflix recommendations

The Netflix Technology Blog describes how its home page rows are personalised by models that score and rank titles for each member. Ranking is built on predicted scores and is a good example of a problem that is not purely classification or regression.

### 11.5 Production architecture

Production systems are designed around the output. The type decides the serving response format the metric on the dashboard and how labels are collected for retraining.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Pick five real problems such as UPI fraud detection crop price prediction and support reply drafting. Identify each type and build the matching output layer and loss in PyTorch.

### 12.2 Step-by-step implementation

1. List five real problems. Write the exact output each needs such as a label a number or a sentence.
2. Label each one as binary multi-class multi-label regression generation or a mix.
3. For each write a tiny nn.Sequential with the right final layer size and the right loss. Pass random inputs and targets through it to confirm the shapes work.
4. Mark any problem that needs two heads such as detection and explain how you would combine the losses.

### 12.3 Production-ready approach

A production ready approach records the problem type label format loss and metric in the project design note at kickoff. Every later change to the model can then be checked against it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using the wrong loss for the type. MSELoss on class indices trains but gives poor results. CrossEntropyLoss with float one hot targets of the wrong shape raises a shape or dtype error.

### 13.2 Debugging techniques

If training behaves strangely print the output shape the target shape and the target dtype for one batch. Then confirm the loss function matches the problem type.

### 13.3 Monitoring

Monitor the metric that fits the type. Track accuracy or F1 and the class balance of predictions for classification. Track error and the spread of predicted values for regression. Track length refusals and user ratings for generation.

### 13.4 Logging

Log the raw prediction and the final decision separately. For a classifier store the probabilities and the chosen label so you can later tune the decision threshold without retraining.

### 13.5 Security

Generation models need extra care because they can produce harmful or leaked content. Classifiers can be fooled by inputs crafted to flip their label. Later Security and AI Safety modules cover these risks.

### 13.6 Cost optimization

Picking the right type early avoids retraining a whole model. When a smaller model such as a classifier can answer the question do not reach for a large generator.

---

## 14. Summary

### 14.1 Key takeaways

- Deep learning problems broadly fall into classification regression generation and sequence categories and they often combine.
- The problem type decides the final layer size the loss function and the metric.
- Text generation is next token classification repeated at every position.

### 14.2 Important points to remember

- Decide the type from the output not the input.
- Feed raw logits to CrossEntropyLoss and BCEWithLogitsLoss.
- Use two heads for problems that mix types such as object detection.

### 14.3 Quick revision

Look at what the model must output. A label means classification. A quantity means regression. New content means generation. Ordered data adds a sequence view. This closes the Introduction to Deep Learning module. The next module starts with biological and artificial neurons the building block of every neural network.

