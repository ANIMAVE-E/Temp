# Loss Function

*AI Engineer › Statistics & Probability › Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/loss-function

A loss function is a specific kind of objective function the one used throughout machine learning to measure exactly how wrong a model prediction is compared to the true answer. Where the previous lesson covered objective functions in their most general form spanning maximization goals like reward alongside minimization goals like cost this lesson narrows the focus to the machine learning specific case a number that is almost always meant to be pushed down toward zero.

![A prediction and a true label feeding into a loss function that produces a single error score to minimize](../images/loss-function/1785439731267-979444135.png)

*A loss function turns a prediction and a true value into one error score*

---

## 1. Loss Function as a Special Case of Objective Function

Every loss function is an objective function but not every objective function is a loss function. A loss function specifically compares a model prediction against a known true value and outputs a single number representing the size of the mistake. Because it measures a mistake a loss function is defined so that lower is always better unlike a general objective function which might just as easily be framed as something to maximize.

This narrower definition is precisely why the word loss almost never appears attached to a reward signal in reinforcement learning or an accuracy score in a report those are objective functions describing something desirable being maximized while loss specifically describes an undesirable error being minimized.

> **A quick vocabulary check**
> 
> Objective function is the umbrella term from the previous lesson. Loss function is the specific error measuring member of that family used almost everywhere in supervised machine learning training loops.

---

## 2. The General Shape of a Loss Function

A loss function takes two inputs the value a model actually predicted and the true value that was supposed to be predicted and produces one output a nonnegative number describing the size of the mistake. When the prediction matches the true value exactly a well designed loss function returns zero and the value grows larger the further the prediction drifts from the truth.

```python
def loss(prediction, true_value):
    error = abs(prediction - true_value)   # the simplest measure of difference
    return error                           # 0 when perfect, larger for bigger mistakes

print(loss(7, 7))    # 0
print(loss(9, 7))    # 2
print(loss(2, 7))    # 5

```

Across an entire training set the loss is usually computed per example and then averaged giving a single number that summarizes how the model is doing across every example seen so far not just one.

| Component | Meaning |
|---|---|
| Prediction | What the model currently outputs for an input |
| True value | The known correct answer for that input |
| Per example loss | How wrong that single prediction was |
| Average loss | The single training loss number reported for the whole batch |

---

## 3. Why Loss Functions Are Almost Always Minimized

A loss function measures wrongness and there is no version of wrongness that anyone wants more of. This is why unlike the general objective function from the previous lesson which could be framed either way loss is essentially always something to push toward zero. Training a model is the search for parameter values weights that make this single loss number as small as possible across the training data.

- Loss near zero means predictions are close to the true values.
- Large loss means predictions are far from the true values.
- Training success is judged by whether loss reliably decreases over time.

---

## 4. Mean Squared Error and the Mean

Mean squared error MSE computes the average of the squared difference between each prediction and its true value. Squaring the difference makes every error positive and makes larger errors count disproportionately more a prediction that is off by 10 contributes 100 times more to the loss than a prediction that is off by 1.

```python
import numpy as np

def mse(y_true, y_pred):
    y_true = np.array(y_true)
    y_pred = np.array(y_pred)
    return np.mean((y_true - y_pred) ** 2)

print(round(mse([3, 5, 2], [2, 5, 4]), 4))   # 1.6667, errors 1 0 2 squared are 1 0 4

```

> **Why MSE is tied to the mean**
> 
> The value that minimizes the average squared distance to a set of numbers is exactly their mean the topic covered in the statistics module. This is not a coincidence MSE is built directly on the same squared distance idea that defines the mean that is why a model trained to minimize MSE effectively learns to predict something like a conditional mean of the target given the input.

---

## 5. Mean Absolute Error and the Median

Mean absolute error MAE computes the average of the plain unsquared absolute difference between each prediction and its true value. Every unit of error counts the same amount toward the total a prediction off by 10 contributes exactly 10 times more than a prediction off by 1 not 100 times more as with MSE.

```python
import numpy as np

def mae(y_true, y_pred):
    y_true = np.array(y_true)
    y_pred = np.array(y_pred)
    return np.mean(np.abs(y_true - y_pred))

print(mae([3, 5, 2], [2, 5, 4]))   # 1.0, errors 1 0 2 average to 1

```

> **Why MAE is tied to the median**
> 
> The value that minimizes the average absolute distance to a set of numbers is exactly their median also covered in the statistics module. A model trained to minimize MAE is therefore effectively learning to predict something like a conditional median that is far less sensitive to extreme outlier values than the mean is.

---

## 6. Comparing MSE and MAE

Because MSE squares every error it punishes large mistakes heavily and pushes a model hard to avoid them that is useful when big errors are truly much worse than small ones. Because MAE treats every unit of error equally it is far more robust to a handful of extreme outliers in the data since one wildly wrong prediction cannot dominate the total loss the way it would under MSE.

| Property | MSE | MAE |
|---|---|---|
| Sensitivity to outliers | High squares the error | Lower linear in the error |
| Tied to statistic | Mean | Median |
| Push when the error is already small | Gets gentler as the error shrinks | Same strength until the error is zero which can make training jumpy |
| Common use | Regression with roughly clean data | Regression with noisy outliers present |

---

### 6.1 A Blended Option: Huber Loss

Huber loss behaves like MSE for small errors and like MAE for large errors switching between the two at a chosen threshold called delta. Errors smaller than delta are squared (and halved) while larger errors grow only linearly. This keeps the gentle behaviour of MSE near zero while limiting how much a single extreme outlier can dominate training. PyTorch provides it as `nn.HuberLoss` and scikit-learn uses it in `HuberRegressor`.

```python
import numpy as np

def huber(y_true, y_pred, delta=1.0):
    error = np.abs(np.array(y_true) - np.array(y_pred))
    small = 0.5 * error ** 2
    large = delta * (error - 0.5 * delta)
    return np.mean(np.where(error <= delta, small, large))

y_true = [20, 22, 19, 35]
y_pred = [21, 22, 20, 25]
print(huber(y_true, y_pred))   # 2.625, the error of 10 counts as 9.5 instead of 100 under MSE

```

---

## 7. Cross Entropy Loss for Classification

MSE and MAE both compare two numbers directly that works naturally for regression tasks that predict a continuous quantity. Classification tasks instead predict a probability distribution over classes and the standard loss function there is cross entropy covered in full detail in the information theory module cross entropy lesson that measures how far a predicted probability distribution sits from the true one.

The short version worth repeating here is that cross entropy penalizes a confident wrong prediction far more heavily than a mildly wrong one. That pushes a classifier toward well calibrated probabilities rather than merely correct top guesses. If you skipped the cross entropy lesson in the information theory module go back to it for the full derivation.

```python
import numpy as np

def binary_cross_entropy(y_true, y_pred):
    return -(y_true * np.log(y_pred) + (1 - y_true) * np.log(1 - y_pred))

print(round(binary_cross_entropy(1, 0.9), 4))   # 0.1054 small loss, confident and correct
print(round(binary_cross_entropy(1, 0.1), 4))   # 2.3026 large loss, confident and wrong

```

---

### 7.1 Categorical Cross Entropy for Multiple Classes

When there are more than two classes categorical cross entropy generalizes the binary form comparing a full predicted probability vector against a one hot true label vector across every class at once. It reduces to plain binary cross entropy exactly when there are only two classes to choose between.

---

## 8. Choosing a Loss Function for the Task

The loss function must match the shape of the prediction task. Regression tasks predicting a continuous number typically use MSE MAE or Huber loss. Classification tasks predicting a category typically use cross entropy in its binary or multiclass form. Ranking tasks object detection and other specialized problems often use their own tailored loss functions built from these same underlying ideas.

| Task type | Typical loss function |
|---|---|
| Regression clean data | Mean squared error |
| Regression outliers present | Mean absolute error or Huber loss |
| Binary classification | Binary cross entropy |
| Multiclass classification | Categorical cross entropy |

> **Matching the loss to the real cost of a mistake**
> 
> A medical screening model and a product recommendation model can both be framed as binary classification yet the real world cost of a false negative versus a false positive is wildly different between them a good loss function design should reflect that asymmetry rather than treating every mistake as equally costly by default.

---

## 9. How the Choice of Loss Function Shapes What a Model Learns

A model never sees the real world goal directly it only ever sees the loss function score computed from its predictions. Whatever the loss function rewards with a lower score is exactly what the model will drift toward during training echoing the same lesson from the objective function chapter an optimizer faithfully pursues precisely what it is told to minimize.

Swapping MSE for MAE on the same dataset can noticeably change the fitted model since MSE trained models bend toward avoiding a few very large errors while MAE trained models are comparatively indifferent to a handful of outliers treating them the same as any other mistake of similar absolute size.

> **A concrete illustration**
> 
> Given housing price data with a few extremely expensive mansions mixed in with ordinary homes an MSE trained model will distort its predictions for ordinary homes somewhat in order to reduce the enormous squared error on the mansions while an MAE trained model will largely ignore the mansions as a small number of equally weighted outliers.

- MSE trained models lean toward predicting something close to a conditional mean sensitive to outliers.
- MAE trained models lean toward predicting something close to a conditional median robust to outliers.
- Cross entropy trained classifiers lean toward well calibrated probabilities not just correct top guesses.

---

## 10. Loss Function Versus Evaluation Metric

The loss function used during training is not always the same as the metric reported to describe final performance. A classifier is commonly trained against cross entropy since it is smooth and differentiable but reported afterward using accuracy or F1 score since those are easier for a human to interpret even though they cannot be used directly to guide gradient based training.

This split exists because a good training signal and a good reporting number often have different requirements a training loss needs to be differentiable and to provide useful gradient information at every point while a reporting metric needs mainly to be interpretable and aligned with business goals.

---

## 11. Regularization Terms Added to a Loss Function

In practice the loss function minimized during training is often the raw prediction error loss plus an extra penalty term called a regularization term that discourages overly large model weights. This combined loss still fits the exact same shape as a plain loss function one number to minimize it simply bundles in an additional preference for simpler models alongside the preference for accurate ones.

```python
import numpy as np

def mse(y_true, y_pred):
    y_true = np.array(y_true)
    y_pred = np.array(y_pred)
    return np.mean((y_true - y_pred) ** 2)

def regularized_loss(y_true, y_pred, weights, alpha=0.01):
    data_loss = mse(y_true, y_pred)
    penalty = alpha * np.sum(np.array(weights) ** 2)   # L2 regularization term
    return data_loss + penalty

y_true = [3, 5, 2]
y_pred = [2, 5, 4]
print(round(regularized_loss(y_true, y_pred, weights=[0.5, -1.0]), 4))   # 1.6792
print(round(regularized_loss(y_true, y_pred, weights=[5.0, -10.0]), 4))  # 2.9167, same predictions but larger weights cost more

```

This penalty term is exactly why a regularized model sometimes accepts a slightly higher raw prediction error in exchange for meaningfully simpler more generalizable weights the combined loss is still what gets minimized and simplicity is now genuinely part of what counts as a good score.

---

## 12. Loss Functions in Code Frameworks

Deep learning frameworks ship a standard library of ready to use loss functions so practitioners rarely need to implement MSE or cross entropy from scratch in production code. Note the argument order in PyTorch is prediction first and target second. For classification prefer `BCEWithLogitsLoss` and `CrossEntropyLoss` which take raw model scores and are more numerically stable than applying sigmoid or softmax yourself and then using `BCELoss`.

```python
import torch
import torch.nn as nn

mse_loss = nn.MSELoss()
mae_loss = nn.L1Loss()
huber_loss = nn.HuberLoss(delta=1.0)
bce_loss = nn.BCEWithLogitsLoss()   # takes raw scores and applies the sigmoid itself
ce_loss = nn.CrossEntropyLoss()     # takes raw scores and applies softmax itself

y_true = torch.tensor([20.0, 22.0, 19.0, 35.0])
y_pred = torch.tensor([21.0, 22.0, 20.0, 25.0])
print(mse_loss(y_pred, y_true))     # tensor(25.5000)
print(mae_loss(y_pred, y_true))     # tensor(3.)
print(huber_loss(y_pred, y_true))   # tensor(2.6250)

```

Reaching for a custom handwritten loss function is usually reserved for genuinely nonstandard tasks ranking structured prediction or a business specific tradeoff between error types where none of the standard library options faithfully capture what good actually means for that particular problem.

---

## 13. Worked Example: Computing MSE and MAE by Hand

A small regression model predicts house prices in lakhs for three houses. The true prices are 50 65 40 and the model predicted 55 60 45. Compute both MSE and MAE for these three predictions by hand.

| House | True price | Predicted price | Absolute error | Squared error |
|---|---|---|---|---|
| 1 | 50 | 55 | 5 | 25 |
| 2 | 65 | 60 | 5 | 25 |
| 3 | 40 | 45 | 5 | 25 |

```python
import numpy as np

def mse(y_true, y_pred):
    y_true = np.array(y_true)
    y_pred = np.array(y_pred)
    return np.mean((y_true - y_pred) ** 2)

def mae(y_true, y_pred):
    y_true = np.array(y_true)
    y_pred = np.array(y_pred)
    return np.mean(np.abs(y_true - y_pred))

true_prices = [50, 65, 40]
predicted = [55, 60, 45]
print(mae(true_prices, predicted))   # 5.0 from (5 + 5 + 5) / 3
print(mse(true_prices, predicted))   # 25.0 from (25 + 25 + 25) / 3

```

In this particular example every error happens to be exactly 5 so MAE comes out to 5 while MSE comes out to 25 illustrating directly how squaring inflates the reported loss value even when the underlying mistakes are identical in absolute size.

---

## 14. Common Mistakes

- Using MSE on data with extreme outliers and being surprised the fitted model bends heavily toward them.
- Feeding raw unnormalized logits into a loss function that expects already normalized probabilities or the reverse.
- Treating the loss value as directly comparable across two different datasets or two different loss functions when the numeric scale is not the same.
- Forgetting that a lower training loss does not automatically mean better real world performance especially once overfitting sets in.
- Picking a loss function by habit rather than by matching it to the actual shape of the prediction task and the cost of different kinds of mistakes.

A related trap worth calling out on its own comparing MSE from one experiment against MAE from another as if they measure the same thing they are on entirely different numeric scales and are not a fair basis for choosing between two models.

Another easy slip evaluating a classification model purely on training loss while ignoring a held out validation set a steadily falling training loss alongside a rising validation loss is the classic signature of overfitting not genuine improvement.

---

## 15. Practice: Compute Loss for a Small Dataset

A weather model predicts tomorrow temperature in celsius for four days. True temperatures are 20 22 19 35 and predicted temperatures are 21 22 20 25. Notice the fourth day has a much larger error than the rest a genuine outlier.

```python
true_temps = [20, 22, 19, 35]
predicted_temps = [21, 22, 20, 25]

# TODO: compute mae(true_temps, predicted_temps)
# TODO: compute mse(true_temps, predicted_temps)
# Compare how much the single outlier on day 4 changes each result
```

Check your answers. MAE is (1 + 0 + 1 + 10) divided by 4 which is 3.0. MSE is (1 + 0 + 1 + 100) divided by 4 which is 25.5. The single large error on day four contributes 100 of the 102 total squared error while it contributes only 10 of the 12 total absolute error. That is the outlier sensitivity difference covered earlier in this lesson.

As a follow up exercise replace the true temperature for day four with 26 instead of 35 which removes the outlier and recompute both losses. Both now come out at 0.75 so MSE falls from 25.5 while MAE falls only from 3.0 because it was the squared outlier term dominating MSE in the first place.

> **Looking ahead in this module**
> 
> The next lesson steps back to look at the overall shape of loss functions and objective functions as landscapes convex functions with one single bowl shaped minimum versus non convex functions with several dips and bumps that directly determines what kind of optimization guarantee gradient descent can offer.

---

## Key Takeaway

A loss function is the machine learning specific objective function that measures how wrong a prediction is against a known true value and it is almost always meant to be minimized. MSE ties back to the mean and punishes large errors heavily MAE ties back to the median and treats every error proportionately and cross entropy covered fully in the information theory module handles the classification case by comparing probability distributions.

The choice of loss function is not a minor implementation detail it directly determines what a trained model ends up optimizing toward that is precisely why the next lessons in this module covering gradient descent and its variants matter so much they are the machinery that actually searches for the parameters minimizing whichever loss function has been chosen here.

The pattern from the previous lesson repeats here in a more specific form defining the loss function precisely MSE MAE or cross entropy is a design decision made before training even starts and the search algorithm that follows can only ever be as good as the number it is handed to optimize.

