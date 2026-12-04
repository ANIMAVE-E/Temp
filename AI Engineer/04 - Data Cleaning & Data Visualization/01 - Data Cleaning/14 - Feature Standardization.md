# Feature Standardization

*AI Engineer › Data Cleaning & Data Visualization › Data Cleaning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/feature-standardization

The previous lesson covered handling null and NaN values the technical side of missing data. This lesson covers feature standardization putting numeric features that were measured on very different scales onto one comparable scale.

![Numeric features measured on very different scales put onto one comparable scale by feature standardization resulting in features ready for techniques that assume comparable magnitudes](../images/feature-standardization/1785927045878-80516175.png)

*This is exactly what feature standardization does: rescaling numeric features so they share a genuinely comparable scale.*

---

## 1. Introduction

### 1.1 What is it?

Feature standardization rescales numeric features that were measured on very different scales so they become comparable. The most common form is the z-score. You subtract the column mean from every value and divide by the column standard deviation. After that every feature has a mean of 0 and a standard deviation of 1. A value of 2 then means two standard deviations above average whatever the original unit was.

### 1.2 Why does it exist?

It exists because many algorithms compare features by their raw size. A distance based model sees a gap of 10,000 rupees in salary as far bigger than a gap of 20 years in age. Without rescaling the feature with the biggest numbers dominates the result even when it is not the most important one.

### 1.3 Why should you learn it?

You met the z-score formula briefly in the NumPy and Pandas course. Here you learn when to use it and how to apply it safely in a cleaning workflow. It matters again later in the Machine Learning Fundamentals course where models such as k nearest neighbours and k-means and logistic regression depend on comparable feature scales.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine comparing two people by height in centimetres and monthly income in rupees. Heights differ by about 20. Incomes differ by about 20,000. If you simply add up the differences the income gap swamps the height gap. Standardizing both turns each difference into "how many standard deviations apart" so both features get a fair say.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team ran k-means clustering on customers using annual income in rupees and a purchase rate between 0 and 1. The clusters split almost purely by income because those numbers were thousands of times larger. After standardizing both features the clusters also reflected how often customers bought.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Handling null and NaN values covered in the previous lesson ensures every value is present. Feature standardization instead ensures those present values are on a scale that's actually fair and comparable across features.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Formula | Meaning |
|---|---|---|
| Z-score standardization | (x - mean) / std | Gives a mean of 0 and a standard deviation of 1 |
| Min-max scaling | (x - min) / (max - min) | Squeezes values into a fixed range usually 0 to 1 |
| Robust scaling | (x - median) / IQR | Uses the median and interquartile range so a few outliers barely move it |

### 3.2 Fundamental principles

A raw scale has one feature in the thousands and another between 0 and 1. A standardized scale puts every feature in the same units of spread. Standardizing does not change the shape of a distribution. A skewed feature stays skewed. It only shifts and stretches the numbers.

Not every model needs this. Models that use distances or gradients care about scale. These include k nearest neighbours and k-means and SVMs and PCA and linear or logistic regression with regularisation and neural networks. Tree based models such as decision trees and random forests and gradient boosting split on one feature at a time. Rescaling a feature does not change where its splits fall so these models usually do not need it.

![Raw scale having one feature in the thousands and another between zero and one compared with standardized scale having every feature rescaled to a comparable range](../images/feature-standardization/1785927048811-999478898.png)

*This comparison shows exactly why standardization matters: without it features on different scales aren't genuinely comparable.*

### 3.3 Important components

- The original scale how a feature is naturally measured before any rescaling.
- A standardization method the specific formula used to rescale it.
- The resulting standardized feature now on a scale comparable to the others.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check the scale and spread of every numeric feature.
> - Choose a standardization method suited to the data.
> - Apply that method consistently to every feature.
> - Features now share a comparable scale.

### 4.2 Internal processing

You check the scale and spread of every numeric feature choose a standardization method suited to the data apply it consistently and the features then share a comparable scale.

![Checking the scale and spread of every numeric feature choosing a standardization method suited to the data applying that method consistently to every feature features now sharing a comparable scale](../images/feature-standardization/1785927051114-260815819.png)

*This flow is exactly the practical process behind putting numeric features on a comparable scale.*

### 4.3 Data flow

The three common methods each fit a different situation. Z-score standardization is the default for most scale sensitive models. Min-max scaling suits cases that need a fixed range such as pixel values between 0 and 1. Robust scaling suits features with strong outliers because the median and IQR ignore a few extreme values.

![Common standardization methods including z-score standardization centering around zero with unit spread min-max scaling rescaling every value into a fixed range and robust scaling using the median and IQR to resist outliers](../images/feature-standardization/1785927054533-896159332.png)

*Recognizing these methods together is exactly what a developer needs to choose the right standardization approach.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset with numeric features on very different scales has a standardization method chosen and applied to every feature. Every feature is rescaled to a comparable range leaving the dataset ready for techniques that assume comparable feature magnitudes.

![A dataset with numeric features on very different scales standardization method chosen and applied to every feature every feature rescaled to a comparable range dataset ready for techniques that assume comparable feature magnitudes](../images/feature-standardization/1785927056406-277024016.png)

*This end-to-end view is exactly how feature standardization fits into a real dataset with features on very different scales.*

### 5.2 Component interaction

- The next lesson covers data validation checking that every value follows the rules the data is supposed to follow.
- It returns later in the Machine Learning Fundamentals course which has full lessons on standardization and min-max scaling and robust scaling.
- It also connects to PCA visualization and clustering visualization covered later in this course both of which depend on features being on a comparable scale.

### 5.3 Scalability considerations

Compute the mean and standard deviation once on the training data and save them. Every later batch is transformed with those saved numbers. Recomputing them on each new batch makes the same raw value turn into a different scaled value from one day to the next.

### 5.4 Where it fits in production

Production machine learning pipelines standardize features as a defined preprocessing step applying the same saved parameters consistently to every new prediction.

---

## 6. Examples

### 6.1 Beginner example

Applying z-score standardization to a single numeric column and checking its new mean and standard deviation.

```python
import pandas as pd

ages = pd.Series([22, 25, 31, 40, 52], name="age")
z = (ages - ages.mean()) / ages.std()

print(z.round(3).tolist())
print("mean:", round(z.mean(), 6))
print("std:", round(z.std(), 6))

```

Output:

```text
[-0.985, -0.739, -0.246, 0.492, 1.477]
mean: 0.0
std: 1.0
```

The scaled ages have a mean of 0 and a standard deviation of 1. The order of people does not change. Only the units do.

### 6.2 Intermediate example

Standardizing a training set and a test set the correct way. The scaler learns its numbers from the training rows only and then reuses them.

```python
import pandas as pd
from sklearn.preprocessing import StandardScaler

train = pd.DataFrame({"income": [30000, 45000, 60000, 75000], "rate": [0.1, 0.3, 0.5, 0.7]})
test = pd.DataFrame({"income": [90000], "rate": [0.2]})

scaler = StandardScaler()
train_scaled = scaler.fit_transform(train)
test_scaled = scaler.transform(test)

print("learned means:", scaler.mean_.tolist())
print("learned stds:", scaler.scale_.round(2).tolist())
print("test row scaled:", test_scaled.round(3).tolist())

```

Output:

```text
learned means: [52500.0, 0.4]
learned stds: [16770.51, 0.22]
test row scaled: [[2.236, -0.894]]
```

fit_transform learns the mean and standard deviation from the training rows and scales them. transform only applies those saved numbers. The test income of 90,000 becomes about 2.24 because it sits far above the training mean. That is correct. Fitting the scaler on the test row as well would leak test information into training.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer segmentation job standardizes income and age and purchase frequency before k-means. The fitted scaler is saved next to the model. Each month new customers are scaled with that same saved scaler and assigned to the existing segments so a customer is never moved just because the monthly averages changed.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a z-score implementation in pandas next to scikit-learn's StandardScaler. Look closely at the numbers because they do not match.

```python
import pandas as pd
from sklearn.preprocessing import StandardScaler


def standardize(series):
    return (series - series.mean()) / series.std()


if __name__ == "__main__":
    data = pd.DataFrame({
        "income": [30000, 45000, 60000, 75000],
        "purchase_rate": [0.1, 0.3, 0.5, 0.7],
    })

    by_hand = data.apply(standardize)
    print("pandas std (ddof=1):")
    print(by_hand.round(4))

    sk = pd.DataFrame(StandardScaler().fit_transform(data), columns=data.columns)
    print("\nStandardScaler (ddof=0):")
    print(sk.round(4))

    by_hand_ddof0 = (data - data.mean()) / data.std(ddof=0)
    print("\nSame as scikit-learn:", bool((by_hand_ddof0.round(8) == sk.round(8)).all().all()))
```

Output:

```text
pandas std (ddof=1):
   income  purchase_rate
0 -1.1619        -1.1619
1 -0.3873        -0.3873
2  0.3873         0.3873
3  1.1619         1.1619

StandardScaler (ddof=0):
   income  purchase_rate
0 -1.3416        -1.3416
1 -0.4472        -0.4472
2  0.4472         0.4472
3  1.3416         1.3416

Same as scikit-learn: True

```

### 7.2 Code explanation

- standardize subtracts the mean and divides by the standard deviation so each column is centred at 0 with unit spread.
- pandas std uses ddof=1 by default which is the sample standard deviation. StandardScaler uses ddof=0 which is the population standard deviation. On 4 rows this changes 1.1619 into 1.3416.
- Passing ddof=0 to pandas reproduces scikit-learn exactly. On large datasets the difference becomes tiny but the two must never be mixed between training and serving.
- Both features end with identical scaled values because each column here is evenly spaced. In real data the scaled columns will differ.

### 7.3 Best coding practices

- Fit the scaler on training data only then call transform on validation and test and live data.
- Use one implementation everywhere. If training used StandardScaler do not rebuild the formula by hand in the serving code.
- Use RobustScaler when a feature has strong outliers because a single extreme value inflates the mean and standard deviation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing StandardScaler and MinMaxScaler and RobustScaler with fit and transform methods that save the learned numbers.
- pandas providing mean and std and quantile for quick hand written scaling during analysis.
- PyTorch torchvision providing transforms.Normalize which standardizes each image channel with a fixed mean and standard deviation.

### 8.2 Frameworks

In scikit-learn a scaler is usually placed inside a Pipeline together with the model. The Pipeline then fits the scaler on training folds only during cross validation. Cleaning pipelines are covered later in this module.

### 8.3 Tools

A histogram or describe() of each feature shows its range and skew before you choose a method. Check the minimum and maximum and the gap between the mean and the median.

### 8.4 When to use each

Use z-score standardization as the default for scale sensitive models. It does not require normally distributed data. Use min-max scaling when you need a bounded range. Use robust scaling when outliers are a real concern. Skip scaling for tree based models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Feature standardization ensures every feature contributes fairly to techniques sensitive to scale.
- It is a standard well-understood preprocessing step supported by essentially every machine learning library.

### 9.2 Drawbacks

- Parameters computed on the wrong data such as the full dataset including the test set leak information into training.
- Z-score and min-max scaling are both pulled around by outliers. One extreme value can squash all other values into a narrow band.
- Scaled values lose their original units which makes them harder to explain to business users.

### 9.3 Trade-offs

Feature standardization adds one preprocessing step and one saved object to manage. In return scale sensitive models treat every feature fairly and often train faster.

### 9.4 Common mistakes

- Fitting the scaler on the full dataset before splitting into train and test.
- Using z-score scaling on a feature with heavy outliers without trying a robust alternative.
- Scaling the target column or an ID column by accident along with the real features.
- Mixing pandas std with ddof=1 in one place and StandardScaler with ddof=0 in another.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to fit scalers on training data only and save them with the model. In scikit-learn this usually means one Pipeline object saved with joblib.

### 10.2 Optimization techniques

Choose the method for each feature based on its distribution. A ColumnTransformer lets you apply StandardScaler to some columns and RobustScaler to others in one step.

### 10.3 Performance recommendations

After scaling check that training features have a mean near 0 and a standard deviation near 1. Live data will drift a little from these numbers. A large drift is a warning sign.

---

## 11. Real Company Usage

### 11.1 scikit-learn

scikit-learn's StandardScaler stores the learned means in mean_ and the standard deviations in scale_. These attributes are what you save and reuse in production.

### 11.2 ImageNet models in PyTorch

Pretrained ImageNet models in torchvision expect each colour channel standardized with mean [0.485, 0.456, 0.406] and std [0.229, 0.224, 0.225]. These numbers were computed once on the training images and are reused for every new image. It is the same fit once and reuse rule at a very large scale.

### 11.3 Keras

The Keras Normalization layer learns the mean and variance through its adapt method and then stores them inside the model. The scaling travels with the saved model so serving code cannot forget it.

### 11.4 Apache Spark MLlib

Spark MLlib has its own StandardScaler for large datasets. It does not centre data by default because withMean is False. Many teams are surprised that the output is only divided by the standard deviation. Always check the defaults of each library.

### 11.5 Tree models such as XGBoost and LightGBM

Gradient boosted tree libraries such as XGBoost and LightGBM split one feature at a time so they do not need scaled inputs. Many tabular ML teams skip standardization for these models entirely.

### 11.6 Neural network layers

Batch normalization and layer normalization apply the same standardize idea to activations inside a network. You will meet them in the Deep Learning Fundamentals course.

### 11.7 Production architecture

A typical production architecture computes standardization parameters on training data saves them and applies them consistently to every new incoming record.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that compares k nearest neighbours accuracy with and without standardization on a dataset whose features have very different scales.

### 12.2 Step-by-step implementation

1. Load the wine dataset from sklearn.datasets and split it into train and test sets.
2. Train a KNeighborsClassifier on the raw features and note the test accuracy.
3. Put StandardScaler and the same classifier in a Pipeline and train again.
4. Compare the two accuracies and print the mean and std of each feature before and after scaling.

### 12.3 Production-ready approach

A production-ready approach puts the scaler and the model in one Pipeline. It fits the Pipeline on training data and saves it as a single file so training and serving always use the same numbers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model that looks fine in testing but behaves oddly in production because the serving code recomputed the mean and standard deviation on each live batch instead of loading the saved scaler.

### 13.2 Debugging techniques

When predictions look wrong in production scale one known training row with the serving code and with the saved scaler. If the two results differ the scaling step is the cause.

### 13.3 Monitoring

Monitor the distribution of standardized features in production watching for drift compared to what was seen during training.

### 13.4 Logging

Log the standardization parameters used supporting debugging of inconsistent behavior between training and production.

### 13.5 Security

Saved scikit-learn objects are usually pickle or joblib files. Loading a pickle can run arbitrary code. Only load scaler and model files from storage you control.

### 13.6 Cost optimization

Reusing saved standardization parameters avoids the cost of recomputing them unnecessarily on every new batch of data.

---

## 14. Summary

### 14.1 Key takeaways

- Feature standardization puts numeric features on one comparable scale. The z-score gives mean 0 and standard deviation 1.
- Distance and gradient based models need it. Tree based models usually do not.
- Fit scaling parameters on training data only and reuse the saved scaler everywhere.

### 14.2 Important points to remember

- Fit on train and transform on everything else.
- Use RobustScaler for features with strong outliers.
- The next lesson covers data validation checking that every value follows the rules the data is supposed to follow.

### 14.3 Quick revision

Feature standardization rescales numeric features from very different scales onto one fair comparable scale. The next lesson covers data validation checking that every value follows the rules the data is supposed to follow.

