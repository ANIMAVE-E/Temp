# What is Deep Learning?

*AI Engineer › Deep Learning Fundamentals › Introduction to Deep Learning* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/what-is-deep-learning

The entire classical machine learning course you just completed relied on carefully engineering features by hand using techniques from Modules 4 through 9. Deep Learning takes a fundamentally different approach: building models that learn their own useful features directly from raw data.

![Raw data passing through many stacked layers that learn their own representation](../images/what-is-deep-learning/1785842762555-409070177.png)

*This is exactly what deep learning is: a model with many stacked layers that learns its own useful representation of the data.*

---

## 1. Introduction

### 1.1 What is it?

Deep Learning is a branch of machine learning that uses neural networks with many layers to automatically learn useful patterns and features directly from raw data rather than relying on features engineered by hand.

A neural network is a stack of simple steps. Each step called a layer takes a list of numbers and multiplies it by a table of learned weights and adds a bias and then applies a simple non linear function. The output becomes the input of the next layer. One layer can only draw simple boundaries. Many layers stacked together can represent very complex patterns. Deep just means the network has several such layers between input and output.

The big shift from classical machine learning is who designs the features. In the classical course you decided that a house price model needs area and number of rooms and a distance to the metro. In deep learning you give the network the raw pixels or characters or audio samples and the training process discovers useful features by itself.

### 1.2 Why does it exist?

Deep Learning exists because some problems like recognizing objects in images or understanding natural language involve patterns too complex and subtle for the manual feature engineering techniques from the classical machine learning course to capture well.

### 1.3 Why should you learn it?

Deep learning powers most of today's AI systems from image recognition and speech to large language models. Understanding it builds directly on the evaluation and training and tuning ideas from the classical machine learning course. Train and test splits and overfitting and metrics all still apply.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Teaching a child to recognize a cat by pointing at hundreds of cats letting them naturally figure out the pattern themselves works far better than trying to write down an exact rulebook defining exactly what a cat looks like. Deep Learning lets a model learn this same way directly from many examples.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank wants to read the amount written on cheques automatically. Hand designing features for every writing style is extremely hard. This is a real early success of deep learning: in the 1990s a convolutional network built by Yann LeCun's team at AT&T Bell Labs read handwritten digits on cheques and was used to process a large share of cheques in the United States.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Deep Learning tasks like image recognition or language understanding would remain stuck relying on manually engineered features that struggle to capture the subtle complex patterns these problems actually involve.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Neural network | A model made of connected layers loosely inspired by how brain neurons connect |
| Deep | Refers to having many layers stacked together rather than just one or two |
| Representation learning | A model automatically learning useful features from raw data rather than relying on manual engineering |
| Raw data | Input data in its most basic form like pixel values or plain text before any manual feature engineering |

### 3.2 Fundamental principles

A deep learning model stacks many layers. Each layer learns patterns built on top of the simpler patterns found by the layer before it. In an image model early layers respond to edges and colour blobs and middle layers to textures and parts like eyes or wheels and late layers to whole objects. Training adjusts all layers together so these features emerge from the data instead of being written by hand.

![Raw input like an image going through layer 1 learning simple patterns layer 2 combining them into complex patterns and a final layer making the prediction](../images/what-is-deep-learning/1785735409358-43018179.png)

*Each layer in a deep network builds progressively more sophisticated understanding on top of the layer before it.*

### 3.3 Important components

- Raw input data like images text or audio fed directly into the network without manual feature engineering.
- Multiple stacked layers each learning increasingly complex patterns.
- A final output layer producing the actual prediction similar in purpose to the models from the classical machine learning course.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Feed raw data directly into the network without the manual feature engineering used in the classical machine learning course.
> - Let the network's early layers learn simple patterns like edges in an image.
> - Let later layers combine these simple patterns into increasingly complex ones like shapes or objects.
> - Use the final layer's output as the prediction evaluated using metrics similar to those from the classical machine learning course.

### 4.2 Internal processing

A network learns by repeating one loop many times. It makes a prediction for a batch of examples. A loss function measures how wrong those predictions are. Backpropagation works out how much each weight contributed to that error and an optimizer nudges every weight a little in the direction that lowers the loss. Later modules cover each of these pieces in depth.

![Classical ML performance plateauing with more data compared against Deep Learning performance continuing to improve with scale given enough data and compute](../images/what-is-deep-learning/1785735410859-641560246.png)

*One of Deep Learning's defining traits is that its performance often keeps improving as more data and computation become available unlike many classical models.*

### 4.3 Data flow

Data flows forward through the network's layers transforming step by step from raw input into increasingly abstract useful representations ending in a final prediction.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This introductory lesson sets the stage for the whole deep learning course. Neural Network Fundamentals in the next module covers the building blocks of these layered models: neurons and layers and weights and biases and forward propagation.

![Raw data source of images text or audio flowing into a data pipeline then a neural network of stacked layers from Module 2 onward then a training loop with optimizer and loss from Modules 4 and 5 ending in a trained model ready for deployment in Module 28](../images/what-is-deep-learning/1785735412259-519340655.png)

*This end-to-end system architecture shows how every piece covered across this course fits together into one working pipeline.*

### 5.2 Component interaction

- Raw data sources like images or text feed directly into the network.
- Multiple layers of neurons process and transform this data progressively.
- Evaluation techniques conceptually similar to Modules 16 and 17 from the classical machine learning course measure how well the final predictions perform.

### 5.3 Scalability considerations

Deep learning models usually need much more data and computation than classical models. Training runs on GPUs because the core work is large matrix multiplications that GPUs do in parallel. A model that trains in seconds on a laptop CPU for a toy dataset can need days on many GPUs for real image or language data.

### 5.4 Where it fits in production

Deep Learning powers production systems ranging from image recognition and speech assistants to the large language models covered later in this course.

---

## 6. Examples

### 6.1 Beginner example

First see the classical way. The points below sit in two rings one inside the other. Logistic regression draws a straight line so on raw x and y it does no better than guessing. Add one hand made feature the distance from the centre and the same model becomes perfect. That hand made feature is classical feature engineering.

```python
import numpy as np
from sklearn.datasets import make_circles
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split

X, y = make_circles(n_samples=1000, noise=0.1, factor=0.4, random_state=42)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

raw = LogisticRegression().fit(X_train, y_train)
print("raw x and y:", round(raw.score(X_test, y_test), 3))


def radius_feature(points):
    return np.sqrt(points[:, 0] ** 2 + points[:, 1] ** 2).reshape(-1, 1)


engineered = LogisticRegression().fit(radius_feature(X_train), y_train)
print("hand made radius feature:", round(engineered.score(radius_feature(X_test), y_test), 3))

```

Output:

```text
raw x and y: 0.47
hand made radius feature: 1.0
```

### 6.2 Intermediate example

Now let a small neural network see only the raw x and y. Its hidden layers learn a curved boundary by themselves with no radius feature supplied. The full code is in section 7.1 and it reaches 1.0 test accuracy on the same split where raw logistic regression got 0.47. On two rings a person can easily spot the right feature. On a 224 by 224 photo with 150,528 pixel values nobody can so learning features is the only practical route.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Modern voice assistants use deep learning to understand spoken language directly from raw audio a task where manually engineering features as done throughout the classical machine learning course would be extremely difficult.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete PyTorch example. It trains logistic regression and a small neural network on the same raw two rings data. Do not worry about every line yet. Each piece such as layers and activations and loss and optimizers gets its own lesson later in this course.

```python
import torch
from torch import nn
from sklearn.datasets import make_circles
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split

torch.manual_seed(42)

X, y = make_circles(n_samples=1000, noise=0.1, factor=0.4, random_state=42)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

linear = LogisticRegression().fit(X_train, y_train)
print("logistic regression accuracy:", round(linear.score(X_test, y_test), 3))

X_train_t = torch.tensor(X_train, dtype=torch.float32)
y_train_t = torch.tensor(y_train, dtype=torch.float32).unsqueeze(1)
X_test_t = torch.tensor(X_test, dtype=torch.float32)

model = nn.Sequential(
    nn.Linear(2, 16),
    nn.ReLU(),
    nn.Linear(16, 16),
    nn.ReLU(),
    nn.Linear(16, 1),
)
loss_fn = nn.BCEWithLogitsLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)

for epoch in range(300):
    optimizer.zero_grad()
    loss = loss_fn(model(X_train_t), y_train_t)
    loss.backward()
    optimizer.step()

with torch.no_grad():
    pred = (model(X_test_t) > 0).int().squeeze(1).numpy()
print("neural network accuracy:", round(float((pred == y_test).mean()), 3))

```

Output:

```text
logistic regression accuracy: 0.47
neural network accuracy: 1.0
```

### 7.2 Code explanation

- nn.Sequential stacks layers in order. nn.Linear is a layer of weights and biases and nn.ReLU is the non linear function between layers. Without it the stack would collapse into one straight line boundary.
- The network gets only raw x and y. Its 16 unit hidden layers learn the curved features that the radius feature gave logistic regression by hand.
- BCEWithLogitsLoss measures the error for a yes or no prediction and Adam is the optimizer that updates the weights. The loop runs 300 training steps.
- torch.manual_seed and random_state fix the randomness so the result is the same on every run.
- Accuracy on a held out test set is the same evaluation idea from the classical course.

### 7.3 Best coding practices

- Start with a simple network structure adding complexity only as genuinely needed for your specific problem.
- Remember that deep learning models typically need more data than the classical models from the previous course to perform well.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch the most widely used deep learning framework in research and now very common in industry. This course uses it for code.
- TensorFlow with Keras another major framework. Keras 3 can also run on top of PyTorch or JAX.
- JAX from Google used for large scale research and training.
- Hugging Face Transformers which provides thousands of pretrained models on top of these frameworks.

### 8.2 Frameworks

Unlike scikit-learn the primary library used throughout the classical machine learning course deep learning relies on specialized frameworks like TensorFlow and PyTorch built specifically for training layered neural networks.

### 8.3 Tools

Cloud platforms commonly offer GPU-accelerated computing specifically to support the heavier computational demands of deep learning training.

### 8.4 When to use each

Consider deep learning when a problem involves complex patterns in raw data like images or audio or text that manual feature engineering struggles to capture. For tables of numbers such as sales or loan data gradient boosting from the classical course is often still as good or better. The next lesson explains why deep learning works so well on these raw data problems.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Automatically learns useful features directly from raw data removing the need for manual feature engineering.
- Often achieves state-of-the-art performance on complex tasks like image and language understanding.

### 9.2 Drawbacks

- Typically requires much more data and computational power than the classical models from the previous course.
- Models can be harder to interpret than some classical models though techniques exist to help similar in spirit to Module 22 of the classical machine learning course.

### 9.3 Trade-offs

Deep Learning trades the simplicity and lower data requirements of classical models for the ability to automatically learn far more complex patterns a worthwhile trade for problems where manual feature engineering genuinely struggles.

### 9.4 Common mistakes

- Reaching for Deep Learning on a simple small dataset where a classical model from the previous course would work just as well with far less complexity.
- Underestimating how much data and computation a deep learning model genuinely needs to perform well.

---

## 10. Best Practices

### 10.1 Industry standards

Choose Deep Learning specifically when working with complex high-dimensional raw data like images audio or text where classical feature engineering struggles.

### 10.2 Optimization techniques

Start with a simpler classical model from the previous course as a baseline before committing to the added complexity of deep learning.

### 10.3 Performance recommendations

Plan for the significant data and computational requirements deep learning models typically demand compared to classical approaches.

---

## 11. Real Company Usage

### 11.1 Google

Google switched Google Translate to its neural machine translation system GNMT in 2016 replacing the older phrase based system for many language pairs.

### 11.2 OpenAI

OpenAI's GPT models are deep transformer neural networks trained on large text datasets. The large language models covered later in this course are built on these same foundations.

### 11.3 Meta

Facebook AI Research published DeepFace in 2014 a deep network for face verification that came close to human level accuracy on the Labeled Faces in the Wild benchmark.

### 11.4 Netflix

Netflix researchers wrote Deep Learning for Recommender Systems: A Netflix Case Study (2021) describing where deep models helped their recommendations and where simpler models were enough.

### 11.5 Amazon

Amazon uses deep neural networks for Alexa speech recognition and language understanding as described in many Amazon Science publications.

### 11.6 Microsoft

Microsoft researchers reported in 2016 that their deep learning speech recognition system matched human transcription error rates on the Switchboard conversational speech benchmark.

### 11.7 Production architecture

In a mature production environment deep learning models handle the most complex pattern recognition tasks often working alongside the classical models covered in the previous course.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and train a simple neural network comparing its setup against a classical model from the previous course on the same problem.

### 12.2 Step-by-step implementation

1. Create the two rings dataset with make_circles from scikit-learn.
2. Train logistic regression on the raw features and note the test accuracy.
3. Add a hand made feature and train again.
4. Build and train a small PyTorch network on the raw features and compare all three results.
5. Try a network with no ReLU layers and see it fail like logistic regression.

### 12.3 Production-ready approach

A production-ready approach would carefully evaluate whether a problem genuinely needs deep learning's complexity or whether a simpler classical model would suffice with far less data and computation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying deep learning to a small simple dataset where it underperforms compared to a classical model due to insufficient data for the network to learn effectively.

### 13.2 Debugging techniques

If a deep learning model performs poorly check whether a classical model from the previous course achieves reasonable results helping isolate whether the deep learning approach itself is the right fit.

### 13.3 Monitoring

Monitoring practices from the classical machine learning course apply just as much to deployed deep learning models tracking both system health and prediction quality.

### 13.4 Logging

Log training progress and key decisions when building deep learning models since training runs can be significantly longer and more resource-intensive than classical models.

### 13.5 Security

Deep learning models carry the same general security considerations as classical models with additional concerns around protecting valuable large trained models.

### 13.6 Cost optimization

Carefully weigh whether a problem genuinely requires deep learning since the computational cost is typically much higher than the classical approaches from the previous course.

---

## 14. Summary

### 14.1 Key takeaways

- Deep Learning uses layered neural networks to automatically learn features directly from raw data.
- It excels at complex tasks like image and language understanding where manual feature engineering struggles.
- It typically requires significantly more data and computation than the classical models covered in the previous course.

### 14.2 Important points to remember

- Deep Learning is not always the right choice especially for small or simple datasets.
- Each layer in a network learns increasingly complex patterns built on the layer before it.
- Evaluation and monitoring principles from the classical machine learning course still apply.

### 14.3 Quick revision

Deep learning means layered neural networks that learn their own features from raw data and excel at tasks where hand made features struggle. The next lesson explains why deep learning works so well.

