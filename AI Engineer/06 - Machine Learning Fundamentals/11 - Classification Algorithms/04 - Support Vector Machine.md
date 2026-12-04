# Support Vector Machine

*AI Engineer › Machine Learning Fundamentals › Classification Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/support-vector-machine

The previous lesson covered Naive Bayes a fast probability-based approach. This lesson covers Support Vector Machine a fundamentally different margin-based approach to classification.

![Class A points and class B points separated by a maximum margin hyperplane](../images/support-vector-machine/1785841978626-67060090.png)

*This is exactly what a support vector machine does: it finds the hyperplane that separates two classes with the widest possible margin.*

---

## 1. Introduction

### 1.1 What is it?

A Support Vector Machine or SVM finds the boundary that separates classes with the widest possible margin making it more likely to generalize well to new data. In two dimensions the boundary is a line. In more dimensions it is a flat surface called a hyperplane. With a kernel the boundary can bend into curves and rings while the maths still works with a flat boundary in a hidden higher dimensional space.

### 1.2 Why does it exist?

Many possible boundaries could separate two classes in training data. Logistic regression picks the one that best fits the probabilities of all points. SVM instead cares only about the points nearest the boundary and pushes the boundary as far from them as it can. SVM exists specifically to find the one boundary most likely to generalize well when the classes are close together.

### 1.3 Why should you learn it?

SVM is a powerful well-established classification algorithm capable of handling both simple and genuinely complex non-linear decision boundaries. It works well on small and medium tabular datasets and on high dimensional data such as text features. Its ideas of margin and kernel and regularisation through C also appear across the rest of machine learning so the time spent here pays off later.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Drawing a fence between two groups of houses as far from both groups as possible rather than right up against one side gives more room for error and a more robust boundary. SVM applies this exact same widest-margin idea to classification.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a classification boundary that is not just accurate on the training data but genuinely robust to new slightly different examples. SVM's wide-margin approach directly addresses exactly this need.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without SVM teams might settle for a boundary that fits the training data well but sits too close to the edge leaving little room for genuinely new examples.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Margin | The space between the decision boundary and the closest data points |
| Support vectors | The specific data points closest to the boundary or inside the margin that define it |
| Soft margin | A margin that allows some points to sit inside it or on the wrong side so noisy data can still be handled |
| C | The penalty for margin violations. Small C gives a wider softer margin and large C fits the training data more tightly |
| Kernel trick | A technique letting SVM compare points as if they were mapped into a higher dimensional space without computing that mapping |
| gamma | For the RBF kernel how far the influence of one training point reaches. Large gamma gives a wiggly boundary |

### 3.2 Fundamental principles

SVM specifically searches for the boundary with the widest possible margin between the two classes using only the closest points called support vectors to define that boundary. Real data is rarely perfectly separable so scikit-learn's SVC uses a soft margin. It balances two goals: keep the margin wide and keep the total penalty for points inside the margin small. The parameter C sets that balance. Points far from the boundary have no effect at all so you could delete them and get the same model.

![Many possible lines that could separate classes with SVM picking the one with the widest margin meaning better generalization](../images/support-vector-machine/1785746729057-326826232.png)

*This wide-margin selection is exactly what makes SVM boundaries tend to generalize better than an arbitrarily chosen separating line.*

### 3.3 Important components

- The margin the space SVM tries to maximize between classes.
- Support vectors the specific closest points that define the boundary.
- The regularisation parameter C that decides how much margin violation is tolerated.
- The kernel allowing SVM to handle curved non-linear boundaries when needed. Common choices are linear and rbf and poly.
- Kernel parameters such as gamma for rbf and degree for poly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale your features since SVM is sensitive to feature scale.
> - Choose a kernel matching your data's shape linear or non-linear.
> - Fit the SVM model letting it find the widest-margin boundary.
> - Validate using cross-validation tuning key parameters as needed.

### 4.2 Internal processing

![Classes not separable in the original space mapped to a higher dimension using the kernel trick becoming separable there instead](../images/support-vector-machine/1785746730491-34943376.png)

*This kernel trick is exactly what lets SVM handle classes that cannot be separated by a simple straight line in their original form.*

### 4.3 Data flow

Scaled feature values pass through an optimization process that finds the widest-margin boundary optionally using a kernel to handle non-linear separations. At prediction time the model computes a score from the support vectors only. A positive score means one class and a negative score means the other. decision_function returns that score. Probabilities are not native to SVM. SVC(probability=True) fits an extra calibration step with internal cross-validation which makes training slower.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers geometric margin-based reasoning. The next lesson covers decision-based split-driven reasoning instead called Decision Trees.

![This lesson covering geometric margin-based reasoning with the next lesson covering decision-based split-driven reasoning](../images/support-vector-machine/1785746731911-775919511.png)

*SVM represents one powerful family of classification algorithms. The next lesson introduces the tree-based family for classification.*

### 5.2 Component interaction

- SVM shares the same feature scaling requirement covered for Support Vector Regression in Module 10.
- Its kernel concept directly parallels the kernel idea in Support Vector Regression adapted here for classification.
- For more than two classes SVC trains one model for every pair of classes which is called one-vs-one.
- Decision Trees covered next introduce a genuinely different split-based approach to classification that needs no scaling.

### 5.3 Scalability considerations

SVM can become slow to train on very large datasets similar to Support Vector Regression covered in the previous module. Kernel SVC training time grows somewhere between the square and the cube of the number of rows so it is comfortable up to tens of thousands of rows and painful beyond that. For large datasets with a linear boundary LinearSVC or SGDClassifier with hinge loss scale to millions of rows.

### 5.4 Where it fits in production

Production systems commonly use SVM for moderately sized datasets where its strong generalization and non-linear flexibility genuinely add value.

---

## 6. Examples

### 6.1 Beginner example

Fit a linear SVM on two overlapping groups and see how C changes the number of support vectors.

```python
from sklearn.datasets import make_blobs
from sklearn.svm import SVC

X, y = make_blobs(n_samples=200, centers=2, cluster_std=1.2, random_state=4)

for C in [0.01, 1, 100]:
    model = SVC(kernel="linear", C=C).fit(X, y)
    print(f"C={C:<5} support vectors={model.n_support_.sum():3d} "
          f"train accuracy={model.score(X, y):.3f}")
```

With C=0.01 the margin is very soft and wide so 85 points sit on or inside it and all become support vectors. With C=1 only 32 points are support vectors and with C=100 there are 30. Training accuracy hardly changes here at 0.945 and 0.935 and 0.940. A larger C does not always mean a better model. It means the boundary listens more to individual points which can overfit noisy data.

### 6.2 Intermediate example

Compare kernels on two rings of points where one class sits inside the other.

```python
from sklearn.datasets import make_circles
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

X, y = make_circles(n_samples=600, noise=0.1, factor=0.5, random_state=0)
X_train, X_test, y_train, y_test = train_test_split(X, y, random_state=0)

for kernel in ["linear", "poly", "rbf"]:
    model = make_pipeline(StandardScaler(), SVC(kernel=kernel))
    model.fit(X_train, y_train)
    print(f"{kernel:<6} test accuracy={model.score(X_test, y_test):.3f}")
```

The linear kernel scores 0.520 which is close to guessing because no straight line can separate a ring from its centre. The poly kernel scores only 0.600 because its default settings use degree 3 with no constant term which builds only cubic terms. Setting degree=2 lifts it to 0.980. The rbf kernel scores 0.973 out of the box which is why rbf is the usual first choice for non-linear data.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Before deep learning took over many vision systems used hand built features with a linear SVM on top. The well known HOG pedestrian detector by Dalal and Triggs in 2005 used exactly this design. Today SVMs are still a solid choice for small and medium tabular datasets and for text classification on TF-IDF features where linear SVMs are fast and accurate.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example on scikit-learn's breast cancer dataset. Scaling and the SVM sit in one Pipeline and GridSearchCV tunes C and gamma together using only the training data.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.metrics import classification_report
from sklearn.model_selection import GridSearchCV, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, stratify=y, random_state=0
)

pipe = Pipeline([
    ("scale", StandardScaler()),
    ("svm", SVC(kernel="rbf")),
])
grid = GridSearchCV(
    pipe,
    param_grid={"svm__C": [0.1, 1, 10, 100], "svm__gamma": ["scale", 0.01, 0.1]},
    cv=5,
)
grid.fit(X_train, y_train)

print("Best parameters:", grid.best_params_)
print(f"Best CV accuracy: {grid.best_score_:.3f}")
best = grid.best_estimator_
print(f"Test accuracy: {best.score(X_test, y_test):.3f}")
print("Support vectors per class:", best.named_steps["svm"].n_support_)
print(classification_report(y_test, best.predict(X_test), target_names=["malignant", "benign"]))
```

The search picks C=1 with gamma='scale' and a best CV accuracy of 0.986. Test accuracy is 0.958. The final model keeps 56 support vectors for the malignant class and 48 for the benign class out of 426 training rows. The report shows precision and recall of 0.94 for malignant and 0.97 for benign.

### 7.2 Code explanation

- Features are scaled first since SVM is sensitive to differences in feature scale. Putting StandardScaler inside the Pipeline means it is refitted on each CV fold.
- The names svm__C and svm__gamma tell GridSearchCV which step and which parameter to tune.
- gamma='scale' is the scikit-learn default and sets gamma from the number of features and the variance of the data.
- n_support_ shows how many training points ended up defining the final decision boundary for each class.
- classification_report gives per-class precision and recall which matters more than accuracy in medical tasks.

### 7.3 Best coding practices

- Always scale features before training an SVM classifier.
- Tune C and gamma together on a log scale such as 0.1 and 1 and 10 and 100 using cross-validation.
- Use decision_function for ranking and threshold tuning instead of turning on probability=True unless you really need probabilities.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing SVC which is built on the LIBSVM library and LinearSVC which is built on LIBLINEAR.
- SGDClassifier with loss='hinge' for very large datasets that need a linear SVM trained in mini batches.
- StandardScaler required as a preprocessing step alongside SVM.

### 8.2 Frameworks

scikit-learn Pipelines can bundle scaling and SVM together keeping the whole process consistent.

### 8.3 Tools

Cross-validation tools covered in Module 18 help tune SVM's several parameters together reliably.

### 8.4 When to use each

Use SVC with an rbf kernel for moderately sized data with a genuinely complex or non-linear decision boundary. Use LinearSVC for high dimensional sparse data like text or when rows run into hundreds of thousands. The next lesson covers Decision Trees a split-based alternative approach.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tends to generalize well thanks to its wide-margin optimization.
- Can handle complex non-linear decision boundaries through different kernel choices.

### 9.2 Drawbacks

- Can become slow to train on very large datasets.
- Requires tuning several parameters together for the best results.
- Gives no probabilities by default and the optional calibration is slow.
- Hard to explain to business users since a kernel boundary has no simple rules.

### 9.3 Trade-offs

SVM offers strong generalization and non-linear flexibility. But it trades away the speed and simplicity of algorithms like logistic regression or Naive Bayes.

### 9.4 Common mistakes

- Forgetting to scale features before training an SVM classifier.
- Using a linear kernel on data that clearly needs a non-linear boundary.
- Setting a very large C and gamma together which memorises the training set.
- Fitting the scaler on all data before splitting which leaks test information.

---

## 10. Best Practices

### 10.1 Industry standards

Always scale features before training an SVM classifier.

### 10.2 Optimization techniques

Use cross-validation to jointly tune the kernel and regularization parameters.

### 10.3 Performance recommendations

Reserve SVM for moderately sized datasets since it can become impractically slow at very large scale.

---

## 11. Real Company Usage

### 11.1 AT&T Bell Labs

Corinna Cortes and Vladimir Vapnik published the soft margin SVM in their 1995 paper Support-Vector Networks while at AT&T Bell Labs. They tested it on handwritten digit recognition which was a key benchmark at the time.

### 11.2 National Taiwan University

LIBSVM and LIBLINEAR were built by Chih-Jen Lin's group at National Taiwan University. scikit-learn's SVC and LinearSVC wrap these libraries so most Python SVM code you write runs on them.

### 11.3 Computer vision and text

The HOG plus linear SVM pedestrian detector by Dalal and Triggs and Thorsten Joachims' 1998 work on SVMs for text categorisation are two widely cited real uses. Both showed that a linear SVM on good features can be very strong.

### 11.4 Production architecture

Production systems use SVM selectively for moderately sized datasets where its strong generalization genuinely justifies its added training cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit SVM models with different kernels on a real classification dataset and compare their performance.

### 12.2 Step-by-step implementation

1. Load a labeled classification dataset with numeric features.
2. Scale the features appropriately.
3. Fit SVM models with linear and RBF kernels.
4. Compare their accuracy and decision boundaries.

### 12.3 Production-ready approach

A production-ready approach saves the fitted scaler and SVM model together applying both consistently to every new incoming record.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is training SVM on unscaled features causing its distance-based calculations to behave unexpectedly. The breast cancer dataset shows how big the effect is.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

X, y = load_breast_cancer(return_X_y=True)
raw = cross_val_score(SVC(), X, y, cv=5).mean()
scaled = cross_val_score(make_pipeline(StandardScaler(), SVC()), X, y, cv=5).mean()
print(f"Unscaled SVC: {raw:.3f}")
print(f"Scaled SVC:   {scaled:.3f}")
```

Without scaling the SVC scores 0.912. With StandardScaler in a pipeline it scores 0.974. Large valued columns such as mean area dominate the distance calculation when features are not scaled.

### 13.2 Debugging techniques

If SVM predictions look poor check whether features were properly scaled and whether the chosen kernel matches the data's actual shape. Then look at n_support_. If almost every training row is a support vector the model is underfitting or C is too small. If training accuracy is near 1.0 but CV accuracy is low gamma or C is probably too large.

### 13.3 Monitoring

Monitor training time as data volume grows since SVM can become noticeably slower at larger scale.

### 13.4 Logging

Log the exact kernel and other parameters used for each SVM model version.

### 13.5 Security

A kernel SVM stores its support vectors which are real training rows inside the saved model file. If the training data is private such as patient records then the model file itself contains some of those records. Protect saved SVM models like the data they were trained on.

### 13.6 Cost optimization

Reserve SVM for moderately sized datasets considering a different algorithm at very large scale to control compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- SVM finds the classification boundary with the widest possible margin between classes.
- It can handle non-linear boundaries through different kernel choices.
- It can become slow to train on very large datasets.

### 14.2 Important points to remember

- Always scale features before applying SVM.
- Tune the kernel and regularization together using cross-validation.
- Reserve it for moderately sized datasets.

### 14.3 Quick revision

Support Vector Machine finds the widest-margin boundary between classes capable of handling non-linear relationships through kernel choices. The next lesson covers Decision Trees a split-based alternative approach.

