# 3D Plots

*AI Engineer › Data Cleaning & Data Visualization › Plotly* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/3d-plots

The previous lesson covered interactive dashboards linking several charts together. This lesson covers 3D plots that add a third axis so three related variables can be explored together in one rotatable view.

![Three related numeric columns 3D plot placing them on x y and z axes resulting in shape and clusters visible in three dimensions](../images/3d-plots/1785929667763-403204759.png)

*This is exactly what a 3D plot does: giving three related variables their own axis so their combined shape becomes visible.*

---

## 1. Introduction

### 1.1 What is it?

A 3D plot places three numeric variables on an x y and z axis plotting each row as a point or surface in three-dimensional space that a viewer can rotate and zoom to explore.

### 1.2 Why does it exist?

A 3D plot exists because some relationships genuinely involve three variables together and a flat 2D scatter plot can only show two at once. Adding a third axis reveals structure a 2D view would hide.

### 1.3 Why should you learn it?

This builds directly on the scatter plot covered in the Matplotlib module extending it from two dimensions into three using Plotly's interactivity. For AI engineers 3D plots show up in two places again and again. One is a 3D scatter of data after it has been reduced to three components which you will meet in the PCA and t-SNE lessons later. The other is a loss surface that shows how a model's error changes as two weights change.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A sculpture looks different from every angle and walking around it reveals shape a single photo never could. A 3D plot gives data that same rotatable all-angle view.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An analyst comparing customer age spending and visit frequency in a 2D scatter plot kept needing a third chart to show the missing variable. A 3D plot placed all three on one rotatable chart revealing a customer cluster that only appeared when all three dimensions were viewed together.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The scatter plot covered in the Matplotlib module compares two variables. A 3D plot extends that same idea to three variables useful whenever a third dimension genuinely changes how the data should be read.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Z axis | The third axis added on top of the usual x and y axes |
| Rotation | Dragging the chart to view it from a different angle |
| Surface plot | A 3D plot showing a continuous surface instead of individual points |
| Meshgrid | A pair of 2D arrays holding every x and y combination so a z value can be computed for each one |
| Camera | The starting viewpoint of a 3D chart set with scene_camera in Plotly or view_init in Matplotlib |

### 3.2 Fundamental principles

A 2D scatter plot covered earlier shows only two variables at once. A 3D plot instead shows three variables at once rotatable in space.

There are two main kinds. A 3D scatter plot draws one point per row and is used for data you already have such as three columns of a table. A 3D surface plot draws a smooth sheet over a grid and is used when z is a function of x and y such as a loss value for every pair of weights. In Plotly Express the first is px.scatter_3d. The second is go.Surface which needs z as a 2D array.

![A 2D scatter plot covered earlier showing only two variables at once compared with 3D plot showing three variables at once rotatable in space](../images/3d-plots/1785929669636-439496664.png)

*This comparison shows exactly what a 3D plot adds: a third variable and the ability to rotate around it.*

### 3.3 Important components

- The z axis adding a third numeric dimension alongside x and y.
- Rotation and zoom controls letting a viewer find the clearest angle.
- Points or a surface representing individual rows or a continuous relationship.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take three numeric columns from a dataset.
> - Map them to x y and z axes.
> - Plot each row as a point or surface in three dimensions.
> - The viewer rotates and zooms to explore the shape.
> - Patterns like clusters are visible from any angle.

### 4.2 Internal processing

Plotly places 3D traces inside a scene instead of the usual 2D axes. A scene has its own xaxis and yaxis and zaxis and a camera. In the browser plotly.js draws the scene with WebGL which uses the graphics card so rotation stays smooth for a few thousand points. A screen is still flat so depth is shown only through perspective and shading. That is why rotating matters: a cluster that looks merged from one angle can split cleanly from another.

![Taking three numeric columns from a dataset mapping them to x y and z axes plotting each row as a point or surface in three dimensions viewer rotating and zooming to explore the shape patterns like clusters visible from any angle](../images/3d-plots/1785929671260-816594216.png)

*This flow is exactly the practical process behind building and exploring a 3D plot.*

### 4.3 Data flow

Data flows from three numeric columns into one scatter3d trace per colour group or from a meshgrid into a single surface trace. The trace goes into the scene and the scene into the HTML file. The reasons to use a 3D plot over a 2D scatter plot follow from this: it shows a relationship among three variables at once and it reveals structure hidden in a flat 2D view and it lets a viewer rotate to find the clearest angle.

![Why use a 3D plot over a 2D scatter plot including showing a relationship among three variables at once revealing structure hidden in a flat 2D view and letting a viewer rotate to find the clearest angle](../images/3d-plots/1785929672920-400143120.png)

*Recognizing these benefits together is exactly what a developer needs to see why a 3D plot earns its added complexity when three variables genuinely matter together.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset with three related variables needing joint exploration has values mapped to x y and z axes in three-dimensional space. Points or a surface are rendered and made rotatable letting structure like clusters or trends become visible from multiple angles.

![A dataset with three related variables needing joint exploration values mapped to x y and z axes in three-dimensional space points or surface rendered and made rotatable by the viewer structure like clusters or trends visible from multiple angles](../images/3d-plots/1785929674423-706725003.png)

*This end-to-end view is exactly how a 3D plot fits into a real analysis needing joint exploration of three related variables.*

### 5.2 Component interaction

- The next lesson covers maps placing data points directly onto a geographic view.
- This builds directly on the scatter plot covered in the Matplotlib module.
- It also connects to clustering visualization covered later in this category that sometimes uses a 3D view to show cluster separation.

### 5.3 Scalability considerations

A 3D plot scales to a moderate number of points though too many points create visual clutter that rotation alone cannot fully resolve.

### 5.4 Where it fits in production

Data science teams use 3D plots for exploratory analysis when three variables genuinely need joint inspection less often for final polished reports.

---

## 6. Examples

### 6.1 Beginner example

Building a 3D scatter plot of three iris measurements coloured by species. The data ships with scikit-learn so nothing is downloaded.

```python
import plotly.express as px
from sklearn.datasets import load_iris

iris = load_iris(as_frame=True).frame
iris["species"] = iris["target"].map({0: "setosa", 1: "versicolor", 2: "virginica"})

figure = px.scatter_3d(
    iris,
    x="petal length (cm)",
    y="petal width (cm)",
    z="sepal length (cm)",
    color="species",
    opacity=0.8,
    title="Iris flowers in three dimensions",
)
figure.update_traces(marker_size=4)
figure.write_html("iris_3d.html", include_plotlyjs="cdn")

print("Traces:", [trace.name for trace in figure.data])
print("Points per trace:", [len(trace.x) for trace in figure.data])

# Output
# Traces: ['setosa', 'versicolor', 'virginica']
# Points per trace: [50, 50, 50]
```

Plotly Express created one trace per species with fifty flowers each. Rotate the chart and you will see setosa sitting far away from the other two in every direction while versicolor and virginica touch along one edge. Making markers smaller with marker_size and slightly transparent with opacity keeps overlapping points readable.

### 6.2 Intermediate example

Drawing a surface instead of points. Here z is the loss of a simple model for every pair of weights w1 and w2. This bowl shape is what gradient descent walks down when it trains a model. scene_camera sets a sensible starting angle so the viewer does not begin from a flat side view.

```python
import numpy as np
import plotly.graph_objects as go

w1 = np.linspace(-3, 3, 61)
w2 = np.linspace(-3, 3, 61)
W1, W2 = np.meshgrid(w1, w2)
loss = W1 ** 2 + 2 * W2 ** 2

figure = go.Figure(go.Surface(x=W1, y=W2, z=loss, colorscale="Viridis"))
figure.update_layout(
    title="Loss surface of a two weight model",
    scene={"xaxis_title": "w1", "yaxis_title": "w2", "zaxis_title": "loss"},
    scene_camera={"eye": {"x": 1.6, "y": 1.6, "z": 0.9}},
)
figure.write_html("loss_surface.html", include_plotlyjs="cdn")

row, col = np.unravel_index(loss.argmin(), loss.shape)
print("Grid shape:", loss.shape)
print("Lowest loss", loss.min(), "at w1 =", W1[row, col], "and w2 =", W2[row, col])

# Output
# Grid shape: (61, 61)
# Lowest loss 0.0 at w1 = 0.0 and w2 = 0.0
```

np.meshgrid builds the 61 by 61 grid of every w1 and w2 pair and the loss is computed for each one. The lowest point of the bowl is at w1 equal to zero and w2 equal to zero. The bowl is steeper along w2 because its weight in the formula is two which you can see by rotating the surface.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data scientist exploring customer segments builds a 3D scatter plot of age spending and visit frequency rotating it to confirm that a suspected cluster genuinely separates in three dimensions rather than being an artifact of a single 2D view.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of building an interactive 3D scatter plot with Plotly for a small customer table with two segments.

```python
import plotly.express as px
import pandas as pd

# A simplified illustration of an interactive 3D scatter plot

def build_3d_scatter(df, color_column):
    figure = px.scatter_3d(df, x="age", y="spending", z="visits", color=color_column)
    return figure

if __name__ == "__main__":
    data = pd.DataFrame({
        "age": [25, 30, 45, 50, 22, 28, 47, 52],
        "spending": [200, 250, 800, 850, 180, 240, 820, 900],
        "visits": [5, 6, 20, 22, 4, 7, 19, 24],
        "segment": ["young", "young", "loyal", "loyal", "young", "young", "loyal", "loyal"],
    })

    figure = build_3d_scatter(data, color_column="segment")
    figure.write_html("3d_scatter.html")
    print("Trace types:", [trace.type for trace in figure.data])
    print("3D scatter plot saved as HTML, ready to rotate and explore in a browser.")

# Output
# Trace types: ['scatter3d', 'scatter3d']
# 3D scatter plot saved as HTML, ready to rotate and explore in a browser.
```

### 7.2 Code explanation

- scatter_3d maps three columns to x y and z plotting each row as a point in three-dimensional space.
- The color parameter shades points by a category and creates one scatter3d trace per segment which is why two trace types are printed.
- Running this file produces an HTML file a reader can open and rotate freely in a browser. Scroll to zoom and drag to rotate.

### 7.3 Best coding practices

- Only use a 3D plot when a third variable genuinely changes the analysis not just because it looks impressive.
- Color points by a meaningful category to help a viewer read structure while rotating the chart.
- Label all three axes with scene xaxis_title and yaxis_title and zaxis_title since the default column names are easy to lose while rotating.
- Never put a 3D chart in a printed report without also showing the key 2D view since a single still angle can hide what matters.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Plotly providing scatter_3d and go.Surface and go.Mesh3d with built-in rotation and zoom.
- Matplotlib providing a lower-level static mplot3d toolkit for 3D charts.

For a static image Matplotlib draws the same loss surface with a 3D projection. view_init sets the elevation and angle of the fixed camera.

```python
import matplotlib.pyplot as plt
import numpy as np

x = np.linspace(-3, 3, 40)
y = np.linspace(-3, 3, 40)
X, Y = np.meshgrid(x, y)
Z = X ** 2 + 2 * Y ** 2

fig = plt.figure(figsize=(6, 5))
ax = fig.add_subplot(projection="3d")
ax.plot_surface(X, Y, Z, cmap="viridis")
ax.view_init(elev=30, azim=45)
ax.set_xlabel("w1")
ax.set_ylabel("w2")
ax.set_zlabel("loss")
fig.savefig("loss_surface.png")
print(type(ax).__name__)

# Output
# Axes3D
```

### 8.2 Frameworks

Scientific and engineering visualization tools commonly use 3D plots for physical or spatial data with a genuine third dimension.

### 8.3 Tools

Exploratory notebooks use 3D scatter plots to sanity-check whether a suspected cluster or pattern holds up across three dimensions at once.

### 8.4 When to use each

Use a 3D plot when three variables genuinely need joint exploration and a 2D scatter plot or pair plot when two variables at a time is enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A 3D plot shows a relationship among three variables at once something a 2D chart cannot do directly.
- Rotation lets a viewer find the angle that reveals structure most clearly.

### 9.2 Drawbacks

- A 3D plot can be harder to read precisely than a 2D chart since depth is not always obvious on a flat screen.
- Too many points create clutter that even rotation cannot fully untangle.

### 9.3 Trade-offs

A 3D plot trades some precision and ease of reading for the ability to show three variables together in one view.

### 9.4 Common mistakes

- Using a 3D plot when a simpler 2D scatter plot or pair plot would communicate the same relationship more clearly.
- Plotting too many points producing a cluttered chart even after rotation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves 3D plots for cases where a third variable genuinely matters preferring simpler 2D charts otherwise.

### 10.2 Optimization techniques

Sample a large dataset before building a 3D plot keeping the chart responsive and readable while rotating.

### 10.3 Performance recommendations

Color points by a meaningful category and set a sensible default viewing angle helping a viewer read the chart quickly.

---

## 11. Real Company Usage

### 11.1 PCA plots in ML

Data scientists often reduce many features to three principal components with scikit-learn PCA and then draw a 3D scatter coloured by class. It is a common way to check whether classes separate before training a model.

### 11.2 Loss landscapes in deep learning research

The 2018 paper Visualizing the Loss Landscape of Neural Nets by Li and co authors used 3D surface plots to show why some network designs train more easily than others.

### 11.3 Embedding projector

The TensorFlow Embedding Projector at projector.tensorflow.org shows word and image embeddings as a rotatable 3D point cloud after PCA or t-SNE.

### 11.4 Engineering and science

Engineers and scientists plot terrain heights and temperature fields and other quantities that truly have three dimensions. These are the cases where a surface plot is most natural.

### 11.5 Geographic elevation data

Digital elevation data such as the NASA SRTM dataset stores a height value for every grid cell on the ground. Drawn as a surface it becomes a 3D terrain model.

### 11.6 Plotly documentation

The Plotly documentation has full galleries for 3D scatter and surface and mesh charts. It is the best reference for scene and camera settings used in this lesson.

### 11.7 Production architecture

A typical production architecture uses 3D plots inside exploratory notebooks before a chosen pair of dimensions moves on to a simpler final chart.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a 3D scatter plot colored by category for a sample dataset.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with three numeric columns and one category column.
2. Write a function building a 3D scatter plot colored by category using Plotly.
3. Save the chart as an HTML file and rotate it in a browser to look for cluster separation.
4. Discuss whether the third dimension genuinely revealed something a 2D scatter plot would have missed.

### 12.3 Production-ready approach

A production-ready approach uses 3D plots only when a third variable genuinely matters samples large datasets and colors points meaningfully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is plotting far too many points in 3D producing a cluttered chart no rotation angle can clearly read. Another is passing one dimensional columns to go.Surface. A surface needs z as a 2D grid so build it with np.meshgrid or a pivot table first or Plotly will show an empty scene.

### 13.2 Debugging techniques

When a 3D plot looks cluttered try sampling fewer points or coloring by a category to separate structure visually.

### 13.3 Monitoring

Monitor how responsive a 3D plot feels while rotating since a growing dataset can make interaction noticeably slower. Tens of thousands of points are usually fine with WebGL but hundreds of thousands start to lag on an ordinary laptop.

### 13.4 Logging

Log which three columns and how many rows were used to generate each 3D plot supporting reproducibility of the analysis.

### 13.5 Security

Ensure a 3D plot built from sensitive data respects appropriate access controls before being shared or exported.

### 13.6 Cost optimization

A 3D plot combines what would otherwise be several separate 2D comparisons into one chart saving review time.

---

## 14. Summary

### 14.1 Key takeaways

- A 3D plot adds a z axis showing three numeric variables at once in a rotatable view.
- It reveals structure like clusters that a flat 2D scatter plot can hide.
- It works best when a third variable genuinely matters and should be sampled to stay readable.

### 14.2 Important points to remember

- Only use a 3D plot when a third dimension genuinely changes the analysis.
- Color points meaningfully and sample large datasets to keep the chart readable.
- The next lesson covers maps placing data points directly onto a geographic view.

### 14.3 Quick revision

A 3D plot adds a third axis to a scatter plot letting a viewer rotate and explore three related variables at once. The next lesson covers maps placing data points directly onto a geographic view.

