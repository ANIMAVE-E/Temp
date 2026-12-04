# Elliptic Envelope

*AI Engineer › Machine Learning Fundamentals › Anomaly Detection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/elliptic-envelope

The previous lesson covered Local Outlier Factor which judges each point against its own neighbourhood. This final lesson of the module covers Elliptic Envelope which fits one global ellipse around data that is roughly Gaussian.

![An ellipse fit around a normal data region assumed to be Gaussian with points outside it treated as anomalies](../images/elliptic-envelope/1785842134913-332306323.png)

*This is exactly what elliptic envelope does: it fits an elliptical boundary around normally distributed data to catch anomalies outside it.*

---

## 1. Introduction

### 1.1 What is it?

Elliptic Envelope assumes that normal data comes from a single multivariate Gaussian distribution. It estimates the centre and the covariance of that distribution and flags points whose Mahalanobis distance from the centre is too large. Every point at the same Mahalanobis distance lies on the same ellipse which gives the method its name.

The key detail is that the centre and covariance are estimated robustly with the Minimum Covariance Determinant (MCD) method of Rousseeuw. MCD looks for the subset of points whose covariance has the smallest determinant and uses only that subset. Ordinary mean and covariance would be dragged toward the outliers and would hide them.

### 1.2 Why does it exist?

When normal data really is one oval shaped cloud a method built on that assumption is simple and accurate and easy to explain. It also catches points that break the correlation between features which per feature checks such as the Z-Score Method miss.

### 1.3 Why should you learn it?

Elliptic Envelope completes this module with a statistical model based approach. It connects the covariance ideas from Module 3 with anomaly detection and shows why robust statistics matter when data contains outliers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of the crowd at a cricket ground watching from the stands. Most people sit in one oval shaped block. Draw a smooth oval fence around the main block and anyone standing well outside it such as a person on the pitch is unusual. The fence is drawn using the people who are clearly inside so a few wanderers cannot push it outward.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A boiler's temperature and pressure rise and fall together. A reading of 68 °C at 112 bar has normal values for each sensor on its own but breaks their usual relationship. Elliptic Envelope models that relationship and flags the reading.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a covariance aware method teams would check each sensor against its own range and miss readings where the sensors disagree with each other which is often the first sign of a fault.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Elliptic envelope | The ellipse of points at the chosen Mahalanobis distance from the robust centre |
| Gaussian assumption | Normal data is assumed to follow one multivariate normal distribution |
| Mahalanobis distance | Distance from the centre measured in units of the data's spread and correlation |
| Minimum Covariance Determinant | A robust way to estimate centre and covariance that ignores the most outlying points |
| support_fraction | The share of points MCD uses for its estimate. By default scikit-learn picks about (n + p + 1) / 2 points |

### 3.2 Fundamental principles

The Mahalanobis distance is d(x) = sqrt((x − μ)ᵀ Σ⁻¹ (x − μ)) where μ is the centre and Σ the covariance. It stretches and rotates the data so that the Gaussian cloud becomes a round ball and then measures ordinary distance. For Gaussian data the squared distance follows a chi squared distribution which is how a cutoff can be turned into a probability.

![Assuming normal data forms a rough oval shape fitting an ellipse around the bulk of the data with points outside that ellipse being anomalies](../images/elliptic-envelope/1785749450832-214024173.png)

*This ellipse-fitting process is exactly how Elliptic Envelope identifies which points genuinely stand apart from the normal pattern.*

### 3.3 Important components

- The Gaussian assumption behind the whole method.
- The robust MCD estimate of centre and covariance.
- The Mahalanobis distance of each point from that centre.
- contamination which sets the share of training points treated as outliers and so fixes the cutoff.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check that normal data looks like one roughly oval cloud using histograms and pair plots.
> - Fit EllipticEnvelope which runs MCD to get a robust centre and covariance.
> - Compute the Mahalanobis distance of every point.
> - Set the cutoff from contamination so that share of training points falls outside.
> - Flag new points whose distance is beyond the cutoff.

### 4.2 Internal processing

![Data genuinely looking like a bell-shaped cluster working well with Elliptic Envelope and data with an unusual irregular shape needing LOF or Isolation Forest instead](../images/elliptic-envelope/1785749452246-506474393.png)

*This is exactly the key decision point for choosing Elliptic Envelope versus the other techniques covered in this module.*

### 4.3 Data flow

Rows go into MCD which returns a robust centre and covariance. Each row's Mahalanobis distance is computed from them and compared with the cutoff to give a −1 or 1 label. Feature scaling is not needed because the Mahalanobis distance already accounts for the scale of each feature.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered finding data points that do not belong using the Z-Score Method and Isolation Forest and One-Class SVM and Local Outlier Factor and Elliptic Envelope. The next module moves to a different idea: combining several models for better predictions through ensemble learning.

![This module covering identifying data points that do not belong with the next module covering combining multiple models for better results](../images/elliptic-envelope/1785749453903-112941226.png)

*Having thoroughly covered anomaly detection the course now moves into a broader look at combining models building on the ensemble ideas already introduced with Random Forest and boosting.*

### 5.2 Component interaction

- Elliptic Envelope builds on covariance from Covariance Analysis in Module 3 and on the Gaussian ideas behind Gaussian Mixture Models in Module 12.
- It is the global model based alternative to the local and tree based methods earlier in this module.
- Ensemble Learning in the next module formalises the model combination ideas already seen in Random Forest and boosting.

### 5.3 Scalability considerations

MCD in scikit-learn uses the FAST-MCD algorithm and handles many thousands of rows quickly in a few dimensions. It degrades in high dimensions because the covariance matrix has p² entries to estimate. scikit-learn's guide advises keeping the number of rows well above the square of the number of features.

### 5.4 Where it fits in production

Production systems use Elliptic Envelope for low dimensional and well understood signals such as a few correlated sensors on a stable process.

---

## 6. Examples

### 6.1 Beginner example

Fit Elliptic Envelope to correlated temperature and pressure readings and check four new readings.

```python
import numpy as np
import pandas as pd
from sklearn.covariance import EllipticEnvelope

rng = np.random.default_rng(0)
temperature = rng.normal(60, 5, 300)
pressure = 2 * temperature + rng.normal(0, 3, 300)
readings = pd.DataFrame({"temperature": temperature, "pressure": pressure})

model = EllipticEnvelope(contamination=0.01, random_state=42)
model.fit(readings)

new = pd.DataFrame({
    "temperature": [61.0, 70.0, 55.0, 68.0],
    "pressure": [123.0, 139.0, 109.0, 112.0],
})
new["mahalanobis"] = np.sqrt(model.mahalanobis(new[["temperature", "pressure"]])).round(2)
new["label"] = model.predict(new[["temperature", "pressure"]])
print(new.to_string(index=False))
print("Temperature range in training:", round(temperature.min(), 1), "to", round(temperature.max(), 1))
print("Pressure range in training:", round(pressure.min(), 1), "to", round(pressure.max(), 1))
```

Output:

```text
 temperature  pressure  mahalanobis  label
        61.0     123.0         0.40      1
        70.0     139.0         2.01      1
        55.0     109.0         1.03      1
        68.0     112.0         8.74     -1
Temperature range in training: 44.5 to 75.3
Pressure range in training: 85.5 to 150.2
```

The last reading has a temperature of 68 and a pressure of 112. Both are well inside their training ranges yet the Mahalanobis distance is 8.74 because pressure is usually about twice the temperature. model.mahalanobis returns squared distances so the code takes the square root.

### 6.2 Intermediate example

Fit Elliptic Envelope and Isolation Forest on two separate clusters and test a point in the empty gap between them.

```python
import numpy as np
from sklearn.covariance import EllipticEnvelope
from sklearn.ensemble import IsolationForest

rng = np.random.default_rng(2)
cluster_a = rng.normal([0, 0], 0.5, size=(200, 2))
cluster_b = rng.normal([6, 6], 0.5, size=(200, 2))
gap_point = np.array([[3.0, 3.0]])
X = np.vstack([cluster_a, cluster_b, gap_point])

envelope = EllipticEnvelope(contamination=0.02, random_state=0).fit(X)
iforest = IsolationForest(contamination=0.02, random_state=0).fit(X)

print("Point in the empty gap flagged by Elliptic Envelope:", envelope.predict(gap_point)[0] == -1)
print("Point in the empty gap flagged by Isolation Forest:", iforest.predict(gap_point)[0] == -1)
```

Output:

```text
Point in the empty gap flagged by Elliptic Envelope: False
Point in the empty gap flagged by Isolation Forest: True
```

With two clusters the single ellipse has to cover both. The gap between them lies near the centre of that ellipse so Elliptic Envelope calls the gap point normal. Isolation Forest isolates it quickly. This is the main failure mode: one ellipse cannot describe data with several clusters or curved shapes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Statistical process control in manufacturing has long used Mahalanobis distance based charts such as Hotelling's T² to watch several correlated measurements at once. Elliptic Envelope is the robust machine learning version of the same idea.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example where 10 percent of the data is a tight group of outliers. It compares the robust MCD envelope with a plain covariance estimate and checks that scaling does not change the result.

```python
import numpy as np
from sklearn.covariance import EllipticEnvelope, EmpiricalCovariance
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(4)
normal = rng.multivariate_normal([50, 100], [[25, 40], [40, 100]], size=450)
outliers = rng.multivariate_normal([65, 85], [[4, 0], [0, 4]], size=50)
X = np.vstack([normal, outliers])
is_outlier = np.r_[np.zeros(450), np.ones(50)]

envelope = EllipticEnvelope(contamination=0.1, random_state=0).fit(X)
robust_flags = envelope.predict(X) == -1

plain = EmpiricalCovariance().fit(X)
plain_dist = plain.mahalanobis(X)
cutoff = np.quantile(plain_dist, 0.9)
plain_flags = plain_dist > cutoff

print("Robust MCD envelope caught:", int((robust_flags & (is_outlier == 1)).sum()), "of 50")
print("Plain covariance caught:", int((plain_flags & (is_outlier == 1)).sum()), "of 50")

scaled = StandardScaler().fit_transform(X)
scaled_flags = EllipticEnvelope(contamination=0.1, random_state=0).fit(scaled).predict(scaled) == -1
print("Same rows flagged after StandardScaler:", bool((scaled_flags == robust_flags).all()))
```

Output:

```text
Robust MCD envelope caught: 50 of 50
Plain covariance caught: 38 of 50
Same rows flagged after StandardScaler: True
```

### 7.2 Code explanation

- EllipticEnvelope fits MCD so the 50 outliers barely affect its centre and covariance. All 50 are flagged.
- EmpiricalCovariance uses every point. The outlier group pulls the mean and stretches the covariance toward itself so 12 of them now look normal. This is called masking.
- The last check fits the same model on standardised data and gets exactly the same flags because Mahalanobis distance does not depend on feature units.
- contamination=0.1 sets the cutoff so that 10 percent of training points fall outside.

### 7.3 Best coding practices

- Check the Gaussian assumption before choosing this method.
- Keep the number of features small and the number of rows large.
- Use decision_function or mahalanobis for ranking and contamination only to set the label cutoff.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: EllipticEnvelope for outlier detection and MinCovDet for the robust estimate on its own.
- scikit-learn: EmpiricalCovariance for the plain non robust estimate.
- SciPy: scipy.stats.chi2 to turn a squared Mahalanobis distance into a tail probability.
- pandas and seaborn: pair plots to check whether the data looks Gaussian.

### 8.2 Frameworks

scikit-learn Pipelines can wrap feature selection and EllipticEnvelope so the same columns are used in training and scoring. A scaler is optional because it does not change the result.

### 8.3 Tools

Histograms and pair plots from Module 3 show quickly whether the data is one oval cloud or several clusters.

### 8.4 When to use each

Use Elliptic Envelope when the data is low dimensional and roughly one Gaussian cloud. This closes Module 14 on Anomaly Detection. The next module moves into Ensemble Learning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple and fast for low dimensional data.
- Captures correlations between features so it catches points that break a relationship.
- Robust to a fair share of outliers in training data thanks to MCD.
- Its distance has a clear statistical meaning.

### 9.2 Drawbacks

- Fails when normal data has several clusters or curved shapes.
- Degrades in high dimensions where the covariance is hard to estimate.
- Heavy tailed data such as transaction amounts can produce many false alarms unless transformed first for example with a log.

### 9.3 Trade-offs

Elliptic Envelope is simple and interpretable when its Gaussian assumption holds but trades away the flexibility of LOF and Isolation Forest for irregular data.

### 9.4 Common mistakes

- Applying it to data with several clusters.
- Using plain mean and covariance instead of a robust estimate.
- Applying it to skewed features without a log or power transform from Module 5.

---

## 10. Best Practices

### 10.1 Industry standards

Transform skewed features toward a bell shape with a log or Yeo-Johnson transform before fitting.

### 10.2 Optimization techniques

If the data has a few known groups such as machine types fit one envelope per group instead of one for all.

### 10.3 Performance recommendations

Compare against Isolation Forest or LOF on a labelled sample when one is available.

---

## 11. Real Company Usage

### 11.1 Research origin

Peter Rousseeuw introduced the Minimum Covariance Determinant in 1984. Rousseeuw and Van Driessen published the FAST-MCD algorithm in Technometrics in 1999 which is what scikit-learn uses.

### 11.2 Process control

Multivariate statistical process control uses Hotelling's T² which is a Mahalanobis distance to monitor several correlated quality measurements on production lines.

### 11.3 Open source tooling

scikit-learn provides EllipticEnvelope and MinCovDet. R provides MCD through the robustbase package.

### 11.4 Production architecture

A typical setup fits one envelope per machine or product type on a clean reference period and scores new readings as they arrive. The Mahalanobis distance is shown on a chart with the cutoff line so operators can see how close a reading is to the limit.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply Elliptic Envelope to a real low dimensional sensor or measurement dataset and compare it with Isolation Forest.

### 12.2 Step-by-step implementation

1. Load a dataset with two to five numeric features.
2. Check each feature's histogram and the pair plots and transform skewed features.
3. Fit EllipticEnvelope and list the points with the largest Mahalanobis distance.
4. Fit Isolation Forest with the same contamination.
5. Compare the flags and explain where the Gaussian assumption helped or hurt.

### 12.3 Production-ready approach

A production ready approach checks the Gaussian assumption on each new training window and stores the robust centre and covariance and cutoff with the model version.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is fitting on data that mixes several regimes such as idle and full load. One ellipse then covers both and misses faults that fall between them.

### 13.2 Debugging techniques

If flags look wrong plot the data with the fitted ellipse for two features at a time and check whether the cloud is one oval or several.

### 13.3 Monitoring

Monitor the median Mahalanobis distance of new data. A steady rise means the process has drifted from the reference period.

### 13.4 Logging

Log contamination and the support_fraction and the training window and the fitted centre for each run.

### 13.5 Security

If someone can inject data into the training window they can shift the ellipse. MCD tolerates a fair share of bad points but training data should still come from a vetted period.

### 13.6 Cost optimization

Elliptic Envelope is cheap for a handful of features. Reduce dimensions before fitting if you have many features.

---

## 14. Summary

### 14.1 Key takeaways

- Elliptic Envelope flags points far from a robust Gaussian fit by Mahalanobis distance.
- It uses MCD so outliers in training data do not hide themselves.
- Feature scaling does not change the result.
- It fails on data with several clusters or curved shapes.

### 14.2 Important points to remember

- Check that data is one roughly Gaussian cloud.
- Keep features few and rows many.
- Transform skewed features first.

### 14.3 Quick revision

Elliptic Envelope fits a robust Gaussian ellipse and flags points far from it in Mahalanobis distance. It works well when that assumption holds. This closes Module 14 on Anomaly Detection. The next module moves into Ensemble Learning.

