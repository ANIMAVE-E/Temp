# Min-Max Scaling

*AI Engineer › Machine Learning Fundamentals › Feature Scaling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/min-max-scaling

The previous lesson covered robust scaling for data with outliers. This lesson returns to min-max scaling the formula behind feature-wise normalization and looks closely at how it works and where it breaks.

![Raw values rescaled into a fixed zero to one range](../images/min-max-scaling/1785841577705-754901421.png)

*This is exactly what min max scaling does: it compresses every value into a fixed range typically zero to one.*

---

## 1. Introduction

### 1.1 What is it?

Min-max scaling rescales a feature linearly so its training minimum maps to the lower end of a target range and its training maximum maps to the upper end. For the default range of zero to one the formula is x' = (x − min) / (max − min). For any range a to b it becomes x' = a + (x − min) × (b − a) / (max − min).

### 1.2 Why does it exist?

Some models and systems need inputs inside a known range. Min-max scaling gives an exact and predictable linear mapping into that range which makes it easy to reason about and easy to reverse.

### 1.3 Why should you learn it?

Knowing the exact formula helps you explain odd scaled values in production such as a value of 1.2 or −0.2. It also lets you choose a custom range when a model needs one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Converting marks of 36 out of 50 into a percentage gives 72. That is min-max scaling with a minimum of 0 and a maximum of 50 mapped to a range of 0 to 100. Min-max scaling applies the same simple formula to any numeric feature using the minimum and maximum seen in training data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training an image generator uses a tanh output layer that produces values between −1 and 1. Its training images must therefore be scaled to exactly −1 to 1 as well. MinMaxScaler(feature_range=(-1, 1)) or the simple formula pixel / 127.5 − 1 does exactly that.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding the exact formula teams get surprised when new data goes outside the training range or when a constant column turns into all zeros. Knowing the formula turns these surprises into expected behaviour.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Min-max formula | (x − min) / (max − min) for the default zero to one range |
| Feature range | The target output range (a b). Zero to one by default and customisable |
| Linear scaling | A change that keeps the relative spacing and order of values |
| clip | A MinMaxScaler option that forces transformed values to stay inside the feature range |
| inverse_transform | Maps scaled values back to the original units |

### 3.2 Fundamental principles

Min-max scaling is a linear transformation. The order of values and the ratios of the gaps between them are preserved exactly. Only the location and size of the scale change. That also means it cannot fix skew: a long tail stays a long tail.

![A raw value minus the minimum divided by the maximum minus minimum resulting in a value between zero and one](../images/min-max-scaling/1785741873016-913825346.png)

*This three-step calculation is the complete formula behind min-max scaling.*

### 3.3 Important components

- The minimum and maximum of each column learned from the training data. MinMaxScaler stores them in data_min_ and data_max_.
- The chosen target range which is zero to one unless you set feature_range.
- The fitted scaler that must be reused on validation and test and live data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Find the minimum and maximum of a feature in the training data.
> - Subtract the minimum from every value.
> - Divide the result by the range the maximum minus the minimum.
> - Multiply and shift if a target range other than zero to one is needed.

### 4.2 Internal processing

![A default range of zero to one and a custom range of negative one to one both being options for MinMaxScaler](../images/min-max-scaling/1785741874433-234893154.png)

*This flexibility to customize the output range is one of the most useful features of min-max scaling.*

### 4.3 Data flow

With test scores between 40 and 90 the range is 50. A score of 55 becomes (55 − 40) / 50 = 0.3 and a score of 75 becomes 0.7. For a target range of −1 to 1 the same 55 becomes −1 + 0.3 × 2 = −0.4.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers linear range scaling. The next lesson covers a non-linear scaling technique specifically used for skewed data.

![This lesson covering linear range scaling with the next lesson covering non-linear scaling for skewed data](../images/min-max-scaling/1785741876270-176392790.png)

*Min-max scaling preserves the original shape of the data. The next lesson shifts to a technique that actually changes that shape.*

### 5.2 Component interaction

- Min-max scaling is the formula behind the column-wise normalization covered earlier in this module.
- It is even more sensitive to outliers than standardization because the minimum and maximum are the most extreme values. The robust scaling lesson covered the fix.
- Activation functions in the Deep Learning course matter here. A tanh output produces values between −1 and 1 so targets for such a layer are scaled to that range.

### 5.3 Scalability considerations

Min-max scaling needs only the minimum and maximum of each column and MinMaxScaler supports partial_fit for data that arrives in batches.

### 5.4 Where it fits in production

Production systems save the fitted minimum and maximum from training and apply the same formula to every new record. Values beyond the training range produce results outside the target range unless clipping is enabled.

---

## 6. Examples

### 6.1 Beginner example

Implement the formula by hand on a column of test scores and map it to both zero to one and −1 to 1.

```python
import numpy as np

scores = np.array([40, 55, 60, 75, 90], dtype=float)

x_min, x_max = scores.min(), scores.max()
scaled = (scores - x_min) / (x_max - x_min)

print("Min:", x_min, "Max:", x_max, "Range:", x_max - x_min)
print("Scaled:", scaled.round(2).tolist())

a, b = -1, 1
custom = a + scaled * (b - a)
print("Scaled to -1..1:", custom.round(2).tolist())

# Output:
# Min: 40.0 Max: 90.0 Range: 50.0
# Scaled: [0.0, 0.3, 0.4, 0.7, 1.0]
# Scaled to -1..1: [-1.0, -0.4, -0.2, 0.4, 1.0]
```

The manual results match what MinMaxScaler produces. The second line uses the general formula a + scaled × (b − a) with a = −1 and b = 1.

### 6.2 Intermediate example

Handle new values that fall outside the training range using clip and reverse the scaling with inverse_transform.

```python
import numpy as np
from sklearn.preprocessing import MinMaxScaler

train_scores = np.array([[40], [55], [60], [75], [90]], dtype=float)
new_scores = np.array([[30], [65], [100]], dtype=float)

plain = MinMaxScaler().fit(train_scores)
clipped = MinMaxScaler(clip=True).fit(train_scores)

print("Without clip:", plain.transform(new_scores).ravel().round(2).tolist())
print("With clip=True:", clipped.transform(new_scores).ravel().round(2).tolist())
print("Back to raw:", plain.inverse_transform([[0.5]]).ravel().tolist())

# Output:
# Without clip: [-0.2, 0.5, 1.2]
# With clip=True: [0.0, 0.5, 1.0]
# Back to raw: [65.0]
```

Without clipping a score of 30 becomes −0.2 and a score of 100 becomes 1.2 because both lie outside the training range of 40 to 90. Setting clip=True forces them to 0 and 1. Clipping hides information so use it only when a downstream model truly cannot accept values outside the range. inverse_transform turns 0.5 back into 65 which is handy for explaining scaled values to stakeholders.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Generative image models with a tanh output layer train on images scaled to −1 to 1. The DCGAN paper by Radford and colleagues states that its only preprocessing was scaling training images to the range of the tanh activation. Custom range min-max scaling is exactly that step.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that fits a custom range on training data and applies it to test rows. It also shows what happens to a constant column.

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import MinMaxScaler

data = pd.DataFrame({
    "exam_score": [40, 55, 60, 75, 90, 68, 82, 47],
    "attendance_pct": [62, 70, 88, 91, 97, 75, 85, 66],
    "batch": [2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024],
})

X_train, X_test = train_test_split(data, test_size=0.25, random_state=1)

scaler = MinMaxScaler(feature_range=(-1, 1)).set_output(transform="pandas")
train_scaled = scaler.fit_transform(X_train)
test_scaled = scaler.transform(X_test)

print("Learned min:", scaler.data_min_.tolist())
print("Learned max:", scaler.data_max_.tolist())
print(train_scaled.round(2))
print(test_scaled.round(2))

# Output:
# Learned min: [40.0, 62.0, 2024.0]
# Learned max: [90.0, 97.0, 2024.0]
#    exam_score  attendance_pct  batch
# 1       -0.40           -0.54   -1.0
# 6        0.68            0.31   -1.0
# 0       -1.00           -1.00   -1.0
# 4        1.00            1.00   -1.0
# 3        0.40            0.66   -1.0
# 5        0.12           -0.26   -1.0
#    exam_score  attendance_pct  batch
# 7       -0.72           -0.77   -1.0
# 2       -0.20            0.49   -1.0
```

### 7.2 Code explanation

- feature_range=(-1, 1) maps each training minimum to −1 and each training maximum to 1.
- data_min_ and data_max_ show the learned bounds that will be reused on all future data.
- Test rows are scaled with the training bounds so their values lie inside the range only because they fall within the training minimum and maximum.
- The batch column is constant. Its range is zero so scikit-learn avoids dividing by zero and maps every value to the lower end of the range which is −1 here. A constant column carries no information and is usually dropped.

### 7.3 Best coding practices

- Choose a target range that matches what your downstream model or system expects.
- Always fit the scaler only on training data and never on the full dataset before splitting.
- Decide explicitly how to handle future values outside the training range: allow them or use clip=True.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn MinMaxScaler with a customisable feature_range and the clip option.
- NumPy for implementing the formula by hand when needed such as pixel / 255 or pixel / 127.5 − 1.

### 8.2 Frameworks

Deep learning code often applies fixed min-max formulas directly in the data pipeline because pixel ranges are known in advance. For tabular data a fitted MinMaxScaler inside a scikit-learn Pipeline is the usual choice.

### 8.3 Tools

In TensorFlow pipelines TensorFlow Transform provides tft.scale_to_0_1 and tft.scale_by_min_max which compute the minimum and maximum over the full training set and store them for serving.

### 8.4 When to use each

Use the default zero-to-one range for most cases and a custom range when a specific downstream algorithm requires it. The next lesson covers Log Transformation a non-linear scaling technique for skewed data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple and predictable and easy to customise for a specific target range.
- Preserves the order and relative spacing between data points.
- Exactly reversible with inverse_transform.

### 9.2 Drawbacks

- Highly sensitive to outliers because the bounds are the most extreme values.
- Does not change the underlying shape of a skewed distribution.
- New values outside the training range break the promised bounds unless clipped.

### 9.3 Trade-offs

Min-max scaling offers a simple and exact range mapping. But it trades away robustness to outliers unlike the robust scaling covered earlier.

### 9.4 Common mistakes

- Using min-max scaling on data with outliers without checking whether robust scaling would be more appropriate.
- Assuming production values will always stay between zero and one.
- Forgetting to check what input range a specific downstream model actually expects.

---

## 10. Best Practices

### 10.1 Industry standards

Check the expected input range of your downstream algorithm before configuring MinMaxScaler.

### 10.2 Optimization techniques

Combine min-max scaling with an outlier check switching to robust scaling if outliers are present.

### 10.3 Performance recommendations

Bundle min-max scaling into a Pipeline alongside the model so cross-validation refits it on each fold and production reuses exactly the same bounds.

---

## 11. Real Company Usage

### 11.1 Google Machine Learning Crash Course

Google's Machine Learning Crash Course describes linear scaling to a standard range such as 0 to 1 or −1 to 1 and recommends it when bounds are stable and there are few outliers.

### 11.2 TensorFlow Transform

TensorFlow Transform offers tft.scale_to_0_1 and tft.scale_by_min_max. Both compute the minimum and maximum in a full pass over training data and freeze them for serving.

### 11.3 DCGAN image preprocessing

The 2015 DCGAN paper scaled training images to −1 to 1 to match the tanh output of its generator. This custom range pattern is still standard in many image generation codebases.

### 11.4 Pixel scaling in Keras examples

The official Keras MNIST examples divide pixel values by 255 which is min-max scaling with the known bounds 0 and 255.

### 11.5 Amazon SageMaker Data Wrangler

Amazon SageMaker Data Wrangler offers a min max scaler in its Scale values transform for numeric columns.

### 11.6 Azure Automated ML

Microsoft's Azure Machine Learning automated ML includes MinMaxScaler among the scalers it tries while searching for the best pipeline.

### 11.7 Production architecture

Production pipelines store the exact fitted min-max bounds used during training and apply them consistently to every new prediction.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply min-max scaling to a real dataset using both the default and a customized target range.

### 12.2 Step-by-step implementation

1. Load a dataset with a numeric feature suited to min-max scaling.
2. Split it into training and test sets and fit MinMaxScaler on the training set.
3. Scale with the default range and with feature_range=(-1, 1) and compare.
4. Add a few out-of-range rows and compare clip=False with clip=True.

### 12.3 Production-ready approach

A production-ready approach saves the fitted min-max bounds and reuses them consistently for every new prediction request.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting that new production data outside the original training range will scale outside the intended zero-to-one bounds.

### 13.2 Debugging techniques

If scaled production values fall outside the expected range check whether new data exceeds the original training minimum or maximum.

### 13.3 Monitoring

Monitor incoming production values for anything outside the original training minimum and maximum.

### 13.4 Logging

Log the fitted minimum and maximum bounds used by the scaler for easier debugging later.

### 13.5 Security

Min-max scaling has no special security concerns. Store the fitted bounds with the model artefact and load it only from trusted storage.

### 13.6 Cost optimization

Min-max scaling is computationally very cheap adding negligible cost to a production pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Min-max scaling linearly rescales a feature into a chosen target range.
- It is simple predictable and fully customizable.
- It shares the same outlier sensitivity as standardization.

### 14.2 Important points to remember

- Check what input range your downstream algorithm actually expects.
- Consider robust scaling instead if outliers are present.
- New production data outside the original training range will scale outside the intended bounds.

### 14.3 Quick revision

Min-max scaling linearly rescales a feature into a chosen target range using a simple exact formula. The next lesson covers Log Transformation a non-linear scaling technique for skewed data.

