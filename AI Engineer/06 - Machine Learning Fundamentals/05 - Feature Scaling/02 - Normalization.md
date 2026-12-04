# Normalization

*AI Engineer › Machine Learning Fundamentals › Feature Scaling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/normalization

The previous lesson covered standardization which centers data around the mean. This lesson covers normalization: squeezing values into a fixed predictable range or a fixed length.

![A raw feature vector rescaled to a consistent range](../images/normalization/1785841574090-492646283.png)

*This is exactly what normalization does: it rescales feature values into a consistent comparable range.*

---

## 1. Introduction

### 1.1 What is it?

In everyday machine learning talk normalization usually means rescaling a numeric feature so every value falls within a fixed range most commonly zero to one. The formula is x' = (x − min) / (max − min). The word is also used for a second idea: scaling each row of data so the row vector has length one. scikit-learn calls that Normalizer. This lesson covers both meanings so you can tell which one people mean.

### 1.2 Why does it exist?

Some inputs are naturally bounded and some models work best when inputs live in a known small range. Image pixels run from 0 to 255 and are usually divided by 255. Text and embedding vectors are often normalized to length one so that comparisons depend on direction and not on document length.

### 1.3 Why should you learn it?

You will meet normalization constantly in computer vision and in vector search. It is also the default choice when a feature must stay non-negative or bounded. The Min-Max Scaling lesson later in this module goes deeper into the formula and its edge cases.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Marks out of 50 in one test and out of 80 in another cannot be compared directly. Converting both into a fraction of the maximum puts them on the same zero to one scale. Normalization does the same thing for any numeric feature.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a product photo classifier for an e-commerce app receives images as 8-bit pixels from 0 to 255. Large raw inputs make the early layers of a neural network produce large activations and gradients. Dividing every pixel by 255 gives inputs between zero and one that train far more smoothly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without normalization some models receive inputs far outside the range they handle well. Activations like sigmoid and tanh saturate on large inputs and similarity scores between documents end up dominated by document length instead of content.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Normalization | Rescaling values into a fixed range such as zero to one. The term is also used for scaling rows to unit length |
| Min-max scaling | The most common feature-wise normalization: (x − min) / (max − min) |
| MinMaxScaler | The scikit-learn class for min-max scaling of each column |
| MaxAbsScaler | Divides each column by its largest absolute value giving a range of −1 to 1 and keeping zeros as zeros |
| Normalizer | Scales each row (sample) to unit length using the L2 or L1 norm |

### 3.2 Fundamental principles

Feature-wise normalization uses the minimum and maximum of each column to map every value proportionally into the chosen range. Row-wise normalization works across a single row instead. It divides the row by its length so every sample has length one. The first changes columns and needs to be fitted. The second changes rows and learns nothing from the training data.

![Raw values from 18 to 90 having a min-max formula applied to become scaled values between 0 and 1](../images/normalization/1785741726934-395482358.png)

*This is exactly how min-max normalization maps any raw range into a clean predictable zero-to-one scale.*

### 3.3 Important components

- The minimum value which maps to zero after min-max normalization.
- The maximum value which maps to one after min-max normalization.
- The fitted scaler holding those training values which must be reused on new data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide which kind of normalization you need: per column into a range or per row to unit length.
> - Split your data into training and test sets first.
> - Fit a MinMaxScaler on the training data only. Normalizer has nothing to learn but is still placed in the same Pipeline.
> - Transform both training and test data with the same fitted object and train your model.

### 4.2 Internal processing

![Normalization giving a fixed zero to one range and standardization giving a mean of zero with no fixed range both being options when choosing the right scaler](../images/normalization/1785741728304-77021877.png)

*Choosing between these two common techniques depends on what a specific algorithm or use case actually expects.*

### 4.3 Data flow

Take ages 18 and 70 as the training minimum and maximum. An age of 47 becomes (47 − 18) / (70 − 18) = 29 / 52 ≈ 0.558. An age of 18 becomes 0 and an age of 70 becomes 1. Every value keeps its relative position and only the scale changes.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers range-based scaling that is easily distorted by extreme values. The next lesson covers a scaling technique designed to handle outliers well.

![This lesson covering scaling assuming no extreme outliers with the next lesson covering scaling that handles outliers well](../images/normalization/1785741729828-392930158.png)

*Normalization can be badly distorted by a single extreme outlier exactly the problem the next lesson addresses.*

### 5.2 Component interaction

- Normalization must be fit only on training data just like standardization in the previous lesson.
- Neural networks in the Deep Learning course commonly receive pixel inputs divided by 255 or normalized per channel.
- A single extreme value stretches the min-max range and squashes everything else. The Outlier Detection lesson in the NumPy and Pandas course and the next lesson on Robust Scaling deal with this.

### 5.3 Scalability considerations

Min-max normalization needs only the minimum and maximum of each column. MinMaxScaler also supports partial_fit for data that arrives in batches. Row-wise Normalizer works row by row and needs no fitting pass at all.

### 5.4 Where it fits in production

Production systems save the fitted normalization scaler from training and apply it to every new record. Values outside the training range will land outside zero to one unless you clip them.

---

## 6. Examples

### 6.1 Beginner example

Normalize the pixels of a tiny grayscale image so every value falls between zero and one.

```python
import numpy as np

image = np.array([
    [0, 64, 128],
    [191, 230, 255],
], dtype=np.uint8)

normalized = image.astype(np.float32) / 255.0

print("Raw pixels:")
print(image)
print("Normalized pixels:")
print(normalized.round(3))
print("Range:", float(normalized.min()), "to", float(normalized.max()))

# Output:
# Raw pixels:
# [[  0  64 128]
#  [191 230 255]]
# Normalized pixels:
# [[0.    0.251 0.502]
#  [0.749 0.902 1.   ]]
# Range: 0.0 to 1.0
```

Pixel scaling does not need a fitted scaler because the possible range 0 to 255 is known in advance. Converting to float first is a good habit. Integer division or integer tensors elsewhere in a pipeline would silently truncate every value to 0 or 1.

### 6.2 Intermediate example

Use row-wise normalization on word counts and MaxAbsScaler on a column that has negative values.

```python
import numpy as np
from sklearn.preprocessing import MaxAbsScaler, Normalizer

word_counts = np.array([
    [3, 0, 1],
    [30, 0, 10],
    [0, 4, 4],
])

row_normalized = Normalizer(norm="l2").fit_transform(word_counts)
print("Row-wise L2 normalized:")
print(row_normalized.round(3))
print("Row lengths:", np.linalg.norm(row_normalized, axis=1).round(3))

profit = np.array([[-200.0], [50.0], [400.0]])
print("MaxAbsScaler on profit:", MaxAbsScaler().fit_transform(profit).ravel().tolist())

# Output:
# Row-wise L2 normalized:
# [[0.949 0.    0.316]
#  [0.949 0.    0.316]
#  [0.    0.707 0.707]]
# Row lengths: [1. 1. 1.]
# MaxAbsScaler on profit: [-0.5, 0.125, 1.0]
```

The first two documents have very different lengths but the same word proportions. After L2 normalization their rows are identical so a dot product between rows becomes cosine similarity. MaxAbsScaler divides by the largest absolute value which is 400 here. It keeps the sign and keeps zeros as zeros which makes it the usual choice for sparse data.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Computer vision pipelines first rescale pixels to zero to one and then often standardize each colour channel. PyTorch's torchvision does exactly this for ImageNet pretrained models: ToTensor maps 0 to 255 into 0 to 1 and Normalize then subtracts a per-channel mean and divides by a per-channel standard deviation.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that fits min-max normalization on training data only and applies it to unseen test rows.

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import MinMaxScaler

data = pd.DataFrame({
    "age": [18, 25, 34, 45, 52, 61, 29, 38, 47, 70]
})

X_train, X_test = train_test_split(data, test_size=0.3, random_state=42)

scaler = MinMaxScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

print("Learned min and max:", scaler.data_min_.tolist(), scaler.data_max_.tolist())
print("Train range after scaling:", X_train_scaled.min(), X_train_scaled.max())
print("Test ages:", X_test["age"].tolist())
print("Test scaled:", X_test_scaled.ravel().round(3).tolist())

# Output:
# Learned min and max: [18.0] [70.0]
# Train range after scaling: 0.0 1.0
# Test ages: [47, 25, 61]
# Test scaled: [0.558, 0.135, 0.827]
```

### 7.2 Code explanation

- fit_transform learns the training minimum 18 and maximum 70 and applies the scaling in one step.
- transform applies those same learned bounds to the test data. An age of 47 becomes 0.558.
- The training data's scaled minimum and maximum are exactly zero and one. Test values only stay inside that range if they fall within the training range.

### 7.3 Best coding practices

- Always fit the scaler only on training data and never on the full dataset before splitting.
- Check for extreme outliers before normalizing since they can squash the remaining values together.
- Use MaxAbsScaler for sparse matrices because MinMaxScaler shifts zeros away from zero and destroys sparsity.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn MinMaxScaler and MaxAbsScaler for column-wise normalization and Normalizer for row-wise normalization.
- torchvision transforms and Hugging Face image processors which rescale pixel values automatically.

### 8.2 Frameworks

PyTorch and TensorFlow data pipelines include normalization steps for images. Hugging Face image processors have a do_rescale option with rescale_factor 1/255 followed by an optional per-channel do_normalize step.

### 8.3 Tools

Vector databases used for semantic search often normalize embeddings to unit length so that a fast dot product gives the same ranking as cosine similarity.

### 8.4 When to use each

Use min-max normalization when a model or a downstream system expects a bounded range. Use Normalizer when comparing samples by direction such as text vectors or embeddings. The next lesson covers Robust Scaling a technique that handles outliers well.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces a clean predictable bounded range of values.
- Keeps zero meaningful for non-negative data and works well for pixels and bounded scores.
- Row-wise normalization removes the effect of document or vector length.

### 9.2 Drawbacks

- A single extreme outlier can compress the rest of the normalized values into a narrow band.
- New values outside the training minimum and maximum produce results below zero or above one.
- Like standardization it does not change the shape of a skewed distribution.

### 9.3 Trade-offs

Normalization gives a clean fixed range that many models and systems expect. But it trades away robustness against extreme outliers because the minimum and maximum are themselves the most extreme values.

### 9.4 Common mistakes

- Applying normalization without first checking for extreme outliers.
- Fitting a new scaler on production data instead of reusing the one fit during training.
- Confusing MinMaxScaler (per column) with Normalizer (per row) because both are called normalization.

---

## 10. Best Practices

### 10.1 Industry standards

Check for outliers before choosing normalization over a more outlier-resistant scaling technique.

### 10.2 Optimization techniques

Bundle normalization into a Pipeline alongside the model to keep behavior consistent automatically.

### 10.3 Performance recommendations

Use normalization when the input range is known or must be bounded such as pixels or percentages. For general tabular features fed into distance-based or linear models standardization is the more common default but both usually work well when there are no big outliers.

---

## 11. Real Company Usage

### 11.1 Google Machine Learning Crash Course

Google's Machine Learning Crash Course teaches linear scaling (min-max style) as one of its main numerical data techniques and recommends it when a feature is roughly uniform with few outliers.

### 11.2 PyTorch torchvision

torchvision's ToTensor transform converts 0 to 255 pixel values into floats between zero and one. ImageNet pretrained models are then used with Normalize(mean=[0.485, 0.456, 0.406] std=[0.229, 0.224, 0.225]).

### 11.3 Hugging Face image processors

Vision models on the Hugging Face Hub ship an image processor configuration with do_rescale and rescale_factor set to 1/255 so the same pixel normalization runs during training and inference.

### 11.4 Keras MNIST examples

The official Keras examples for MNIST divide pixel values by 255 before training. It is one of the first preprocessing steps most deep learning learners ever write.

### 11.5 Amazon SageMaker Data Wrangler

Amazon SageMaker Data Wrangler offers min-max and max absolute scaling as built-in options in its Scale values transform for numeric columns.

### 11.6 Embedding search

Many retrieval systems store unit length embeddings. With L2 normalized vectors the dot product equals cosine similarity which lets a vector database use faster inner product search.

### 11.7 Production architecture

Production pipelines store the exact fitted normalization bounds used during training and apply them consistently to every new prediction.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Normalize a real dataset correctly fitting the scaler only on the training set.

### 12.2 Step-by-step implementation

1. Load a dataset with a numeric feature suited to normalization.
2. Split the data into training and test sets.
3. Fit a MinMaxScaler only on the training set.
4. Apply the fitted scaler to both training and test sets.

### 12.3 Production-ready approach

A production-ready approach saves the fitted normalization scaler and reuses it consistently for every new prediction request.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is normalizing data that contains an extreme outlier. One bulk order of 5 lakh rupees among normal orders of a few thousand pushes almost every scaled value close to zero.

### 13.2 Debugging techniques

If normalized values look strangely compressed check for extreme outliers in the original feature.

### 13.3 Monitoring

Monitor incoming production values for anything outside the original training minimum and maximum.

### 13.4 Logging

Log the fitted minimum and maximum values used for normalization making later debugging easier.

### 13.5 Security

Normalization itself has no special security concerns. The saved scaler is part of the model artefact so version it with the model and load it only from trusted storage.

### 13.6 Cost optimization

Normalization is computationally cheap adding negligible cost to a production pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Normalization rescales a feature into a fixed range commonly zero to one.
- It is especially common for neural networks and image data.
- Extreme outliers can badly distort normalization results.

### 14.2 Important points to remember

- Check for outliers before applying normalization.
- Fit the scaler only on training data.
- Save and reuse the fitted scaler consistently in production.

### 14.3 Quick revision

Normalization rescales a feature into a fixed range commonly zero to one well suited to algorithms like neural networks. The next lesson covers Robust Scaling a technique specifically designed to handle outliers well.

