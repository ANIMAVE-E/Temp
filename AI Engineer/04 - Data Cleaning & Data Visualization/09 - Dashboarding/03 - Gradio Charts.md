# Gradio Charts

*AI Engineer › Data Cleaning & Data Visualization › Dashboarding* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/gradio-charts

The previous lesson covered Streamlit a general-purpose dashboard scripting tool. This final lesson of the category covers Gradio that wraps a trained machine learning model in a ready-made input and output interface letting anyone try it live in a browser with no frontend code.

![A trained machine learning model in Python Gradio wrapping it in a ready-made input and output interface resulting in anyone able to try the model live in a browser](../images/gradio-charts/1785931372654-950716292.png)

*This is exactly what Gradio does: taking a trained model and giving it an instant ready-made interface anyone can try.*

---

## 1. Introduction

### 1.1 What is it?

Gradio is an open source Python library, now part of Hugging Face, that wraps a Python function such as a model's predict function in a ready made web interface. You choose input components like text boxes, sliders or image uploads and output components like labels or charts, and Gradio builds the page so anyone can try the model live in a browser.

### 1.2 Why does it exist?

Gradio exists because demoing a trained model usually needs a custom interface that takes real frontend effort. Gradio builds that interface automatically from just the model's input and output types.

### 1.3 Why should you learn it?

This closes out the Dashboarding module and the entire Data Cleaning & Data Visualization category. It builds on Streamlit covered in the previous lesson but is purpose built for demoing a model. Later in the course you will see Gradio again for LLM chat demos, so the components and chart outputs learned here carry forward.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A product prototype with a simple obvious button to press lets anyone try it immediately without instructions. Gradio gives a trained model that same immediately obvious try-it-yourself interface.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A machine learning team wanted quick honest feedback on a new image classifier from non-technical colleagues but building a custom upload interface would have taken days. A Gradio interface built in ten minutes let colleagues upload their own images and see live predictions immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Streamlit covered in the previous lesson is a general-purpose dashboard scripting tool. Gradio instead is a purpose-built input and output interface for a single model useful specifically when the goal is letting people try a model directly not building a broader dashboard.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Interface | The high level class gr.Interface that connects one function to its inputs and outputs and builds the whole page |
| Blocks | The lower level gr.Blocks API for custom layouts with rows, columns, buttons and several functions |
| Component | One input or output element like gr.Textbox, gr.Slider, gr.Image or gr.Label |
| Plot components | gr.LinePlot, gr.BarPlot and gr.ScatterPlot draw a pandas DataFrame directly. gr.Plot shows a Matplotlib or Plotly figure |
| Share link | A temporary public URL created with launch(share=True) that tunnels to the app running on your machine |

### 3.2 Fundamental principles

Streamlit covered earlier is general purpose dashboard scripting that reruns a whole script. Gradio instead is built around functions. Each event such as a button click calls one Python function with the values of its input components and puts the return values into its output components. For a model demo that maps perfectly onto input, predict and output.

![Streamlit covered earlier being general-purpose dashboard scripting compared with Gradio being a purpose-built input and output interface for a single model](../images/gradio-charts/1785931375036-211992986.png)

*This comparison shows exactly what Gradio focuses on: one model wrapped instantly rather than a broader general-purpose dashboard.*

### 3.3 Important components

- The interface connecting a model function to its automatically generated input and output.
- Components the specific input and output types like an image upload or a text label.
- The share link letting the interface be demoed publicly without a formal deployment.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a function that runs a trained model.
> - Define an input type like text image or slider.
> - Define an output type like text label or chart.
> - Gradio builds a ready-made interface connecting input to output.
> - A user tries the model live without writing any frontend code.

### 4.2 Internal processing

When you call launch Gradio starts a FastAPI server and serves a web page built from your components. When the user clicks Submit the browser sends the input values to the server, they join a queue, your function runs and the result is converted for each output component. A dict of class probabilities becomes bars in gr.Label and a DataFrame becomes a chart in gr.BarPlot. The same function is also exposed as an API that the gradio_client package can call from Python.

![Taking a function that runs a trained model defining an input type like text image or slider defining an output type like text label or chart Gradio building a ready-made interface connecting input to output user trying the model live without writing any frontend code](../images/gradio-charts/1785931377021-323676419.png)

*This flow is exactly the practical process behind wrapping a model with a Gradio interface.*

### 4.3 Data flow

In the iris example below four slider values go into predict as numbers. The function builds a one row DataFrame, asks the logistic regression model for class probabilities and returns two things. A dict of confidences goes to gr.Label and a small DataFrame of species and probability goes to gr.BarPlot, which draws it as a chart. Handling of rich inputs like images and audio works the same way. gr.Image hands your function a NumPy array and gr.Audio hands it a sample rate and an array.

![Why use Gradio over a general dashboard framework including being purpose-built specifically for demoing a model's input and output handling rich input types like images and audio automatically and being shareable instantly with a public link for feedback](../images/gradio-charts/1785931378666-825467672.png)

*Recognizing these benefits together is exactly what a developer needs to see why Gradio is the fastest path from a trained model to a working shareable demo.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model builder needing quick feedback on a trained model builds a Gradio interface wrapping the model's predict function. The interface shares via a public or internal link for testing letting stakeholders try the model directly and give immediate feedback.

![A model builder needing quick feedback on a trained model Gradio interface built wrapping the model's predict function interface shared via a public or internal link for testing stakeholders trying the model directly and giving immediate feedback](../images/gradio-charts/1785931380196-599942576.png)

*This end-to-end view is exactly how Gradio fits into a real machine learning development workflow needing fast honest feedback.*

### 5.2 Component interaction

- This closes out the Dashboarding module and the entire Data Cleaning & Data Visualization category.
- This builds on Streamlit covered in the previous lesson but purpose-built specifically for a single model's input and output.
- It also connects back to the confusion matrix and SHAP plots covered in the ML & AI Visualization module since a Gradio demo often displays those same evaluation charts as its output.

### 5.3 Scalability considerations

Gradio queues requests by default so a slow model does not get flooded. Use the concurrency_limit argument on an event or default_concurrency_limit in demo.queue to control how many run at once. For real production traffic teams usually serve the model behind a dedicated API and keep Gradio as the demo front end.

### 5.4 Where it fits in production

Machine learning teams use Gradio for quick model demos and stakeholder feedback sessions before a model moves on to a formal production deployment.

---

## 6. Examples

### 6.1 Beginner example

Building a simple Gradio interface wrapping a function that takes text and returns label confidences. gr.Label shows them as a small bar chart with the top class highlighted.

```python
import gradio as gr

POSITIVE = {"good", "great", "excellent", "happy", "love"}
NEGATIVE = {"bad", "poor", "terrible", "sad", "hate"}


def predict_sentiment(text):
    words = text.lower().split()
    pos = sum(word in POSITIVE for word in words)
    neg = sum(word in NEGATIVE for word in words)
    total = pos + neg
    if total == 0:
        return {"Positive": 0.5, "Negative": 0.5}
    return {"Positive": pos / total, "Negative": neg / total}


demo = gr.Interface(
    fn=predict_sentiment,
    inputs=gr.Textbox(label="Enter a sentence"),
    outputs=gr.Label(label="Predicted sentiment"),
    examples=["The food was great and the staff were happy", "Poor service and bad coffee"],
)

if __name__ == "__main__":
    demo.launch()
```

The word list model is only a stand in for a real classifier. The important part is the return value. A dict mapping each class to a probability is exactly what gr.Label expects. examples adds clickable sample inputs under the form so visitors know what to type.

### 6.2 Intermediate example

Returning a Matplotlib figure from a function. gr.Plot displays Matplotlib, Plotly, Altair and Bokeh figures. An image classifier demo works the same way with gr.Image as the input.

```python
import gradio as gr
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np


def plot_wave(frequency):
    x = np.linspace(0, 2 * np.pi, 200)
    fig, ax = plt.subplots(figsize=(5, 3))
    ax.plot(x, np.sin(frequency * x))
    ax.set_title(f"sin({frequency}x)")
    return fig


demo = gr.Interface(fn=plot_wave, inputs=gr.Slider(1, 10, value=2, step=1, label="Frequency"), outputs=gr.Plot())

if __name__ == "__main__":
    demo.launch()
```

Every time the slider changes and the user submits, plot_wave builds a fresh figure and Gradio displays it. Using the Agg backend keeps Matplotlib from trying to open a desktop window on the server.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A machine learning team shares a Gradio demo of a new image classifier with product stakeholders who upload their own sample images and immediately spot a category the model consistently gets wrong catching the issue before deployment.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete Gradio Blocks app for an iris classifier. Sliders feed a real scikit-learn model and the result is shown as a label, a probability bar chart and a scatter plot of the training data. Save it as app.py and run python app.py.

```python
import gradio as gr
import numpy as np
import pandas as pd
from sklearn.datasets import load_iris
from sklearn.decomposition import PCA
from sklearn.linear_model import LogisticRegression

iris = load_iris(as_frame=True)
X, y = iris.data, iris.target
names = list(iris.target_names)
model = LogisticRegression(max_iter=1000).fit(X, y)

points = pd.DataFrame(PCA(n_components=2).fit_transform(X), columns=["pc1", "pc2"])
points["species"] = [names[i] for i in y]


def predict(sepal_length, sepal_width, petal_length, petal_width):
    row = pd.DataFrame([[sepal_length, sepal_width, petal_length, petal_width]], columns=X.columns)
    probs = model.predict_proba(row)[0]
    confidences = {name: float(p) for name, p in zip(names, probs)}
    bars = pd.DataFrame({"species": names, "probability": np.round(probs, 3)})
    return confidences, bars


with gr.Blocks() as demo:
    gr.Markdown("## Iris classifier")
    with gr.Row():
        with gr.Column():
            sliders = [
                gr.Slider(4.0, 8.0, value=5.8, label="Sepal length (cm)"),
                gr.Slider(2.0, 4.5, value=3.0, label="Sepal width (cm)"),
                gr.Slider(1.0, 7.0, value=4.3, label="Petal length (cm)"),
                gr.Slider(0.1, 2.5, value=1.3, label="Petal width (cm)"),
            ]
            button = gr.Button("Predict")
        with gr.Column():
            label = gr.Label(label="Prediction")
            bar_plot = gr.BarPlot(x="species", y="probability", y_lim=[0, 1], label="Class probabilities")
    gr.ScatterPlot(points, x="pc1", y="pc2", color="species", label="Training data in PCA space")

    button.click(predict, inputs=sliders, outputs=[label, bar_plot])

if __name__ == "__main__":
    demo.launch()
```

Because predict is a plain function you can check it without a browser from a small script saved next to app.py.

```python
from app import predict

confidences, bars = predict(5.1, 3.5, 1.4, 0.2)
print(max(confidences, key=confidences.get))
print(bars.to_string(index=False))

# Output
# setosa
#    species  probability
#     setosa        0.982
# versicolor        0.018
#  virginica        0.000
```

### 7.2 Code explanation

- The model is trained once when the file loads, not inside predict, so each click only runs a fast predict_proba call.
- gr.Blocks with gr.Row and gr.Column places the sliders on the left and the results on the right. This is the layout control that gr.Interface does not give you.
- predict returns a dict for gr.Label and a DataFrame for gr.BarPlot. The BarPlot was created with x and y column names so Gradio knows which columns to draw.
- gr.ScatterPlot gets a DataFrame directly at build time so the training data in PCA space is drawn as soon as the page opens.
- button.click wires the event. Its inputs list becomes the four function arguments in order and the outputs list receives the two return values. launch blocks the script, so nothing after it runs until the server stops.

### 7.3 Best coding practices

- Choose input and output component types that genuinely match the model like gr.Image for an image classifier and gr.Label for class probabilities.
- Keep the wrapped prediction function fast and load the model once at the top of the file since a slow function makes the demo feel unresponsive.
- Return a pandas DataFrame for gr.LinePlot, gr.BarPlot and gr.ScatterPlot and a figure object for gr.Plot.
- Add examples so visitors can try the demo with one click.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Gradio the core library providing Interface, Blocks, ChatInterface and a wide range of input, output and plot components.
- gradio_client for calling any Gradio app from Python code as if it were an API.
- Hugging Face Spaces a common hosting platform specifically for sharing Gradio demos publicly.

### 8.2 Frameworks

gr.ChatInterface builds a full chat UI around a function that takes a message and history, which is why many open source LLM demos use Gradio. gr.Interface suits one function demos and gr.Blocks suits anything with custom layout or several steps.

### 8.3 Tools

Hugging Face Spaces runs a Gradio app from a repository that contains app.py and requirements.txt. Gradio apps can also be mounted inside an existing FastAPI app with gr.mount_gradio_app, which is useful when the FastAPI section of this course has you building a model API.

### 8.4 When to use each

Use Gradio when demoing a model's inputs and outputs or a chat model. Use Streamlit when you want a general dashboard written as a script. Use Dash when you need a larger multi page dashboard with precise control over which chart updates when.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gradio is purpose-built specifically for demoing a model's input and output needing very little code.
- It handles rich input types like images and audio automatically without custom frontend work.

### 9.2 Drawbacks

- Gradio is less suited to a broader multi chart business dashboard than Streamlit or Dash.
- A public share link if left open can expose a model to unintended or excessive usage. Anyone with the link can call your function and its API.
- The share link runs through your own machine so the demo stops when your laptop sleeps or the script ends.

### 9.3 Trade-offs

Gradio trades general dashboard flexibility for being the fastest simplest way to demo one specific model.

### 9.4 Common mistakes

- Using Gradio for a broader multi-chart dashboard need that Streamlit or Dash would handle better.
- Leaving a public share link open indefinitely exposing a model to unexpected traffic or misuse.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to use Gradio for quick model demos and feedback and host longer lived demos on Hugging Face Spaces or an internal server, moving to a proper serving setup once a model is finalised for production.

### 10.2 Optimization techniques

Keep the wrapped prediction function fast and lightweight since Gradio's responsiveness depends directly on it.

### 10.3 Performance recommendations

You cannot choose how long a share link lives. It is temporary and expires automatically after a limited time, currently about a week. For anything longer host the app properly and protect it with launch(auth=...) or a login in front of it.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Hugging Face acquired Gradio in December 2021 and Gradio is the default SDK for Hugging Face Spaces. Many model cards on the Hub link to a Gradio demo where you can try the model in the browser.

### 11.2 Stable Diffusion web UI

The widely used AUTOMATIC1111 Stable Diffusion web UI is built with Gradio. It shows how far Blocks can go with tabs, sliders, image outputs and galleries.

### 11.3 Local LLM interfaces

The open source text generation web UI by oobabooga for running local language models is also a Gradio app, built around chat and parameter controls.

### 11.4 Chatbot Arena

LMSYS built the early versions of Chatbot Arena, the public site where people compare two LLM answers side by side, on Gradio through its FastChat project.

### 11.5 Research paper demos

Many machine learning papers publish a Gradio demo on Spaces next to their code so reviewers and readers can test the model without installing anything.

### 11.6 Internal model reviews

ML teams commonly spin up a Gradio demo for internal reviews so product, support and domain experts can try a new model on their own examples and flag mistakes before launch.

### 11.7 Production architecture

A typical production architecture uses Gradio for an early demo and feedback stage with a proven model later moved to a dedicated scalable serving system.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small Gradio Blocks app that wraps a scikit-learn classifier and shows its prediction as a label and a probability chart.

### 12.2 Step-by-step implementation

1. Train a small classifier such as LogisticRegression on the iris or wine dataset at the top of the file.
2. Write a predict function that takes the feature values and returns a confidence dict and a DataFrame of probabilities.
3. Lay out sliders, a button, gr.Label and gr.BarPlot with gr.Blocks, gr.Row and gr.Column and wire them with button.click.
4. Add a gr.ScatterPlot of the training data and launch the app locally.
5. Call the running app from Python with gradio_client and compare with what the page shows.

### 12.3 Production-ready approach

A production-ready approach keeps the wrapped function fast chooses matched component types and controls access to any public share link.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is returning the wrong type for an output, for example a list instead of a dict for gr.Label or a figure for gr.BarPlot, which expects a DataFrame. Another is returning fewer values than there are output components.

### 13.2 Debugging techniques

When a Gradio interface displays incorrectly check that each returned value matches what its output component expects and that the number of returned values matches the outputs list. Errors appear in the terminal running the app, and launch(show_error=True) shows them in the browser too.

### 13.3 Monitoring

Monitor usage on a public Gradio share link watching for unexpected traffic that could signal misuse or unintended exposure.

### 13.4 Logging

Log inputs and predictions made through a Gradio demo supporting later review of feedback gathered during testing.

### 13.5 Security

Protect a shared Gradio app with launch(auth=(username, password)) or an auth function, avoid share links for sensitive models or data and remember the function is reachable as an API as well as through the page.

### 13.6 Cost optimization

A quick Gradio demo often catches a model issue early avoiding the larger cost of discovering it after a full production deployment.

---

## 14. Summary

### 14.1 Key takeaways

- Gradio wraps a trained model's function in a ready-made input and output interface needing very little code.
- It is purpose-built for demoing one model unlike the broader dashboard focus of Streamlit or Dash.
- A public share link should have appropriate access control to avoid unintended exposure.

### 14.2 Important points to remember

- Choose input and output components that genuinely match the wrapped model.
- Keep the wrapped prediction function fast for a responsive demo.
- This closes out the Dashboarding module and the entire Data Cleaning & Data Visualization category.

### 14.3 Quick revision

Gradio wraps a trained model in a ready-made input and output interface letting anyone try it live in a browser with no frontend code. This completes the Data Cleaning & Data Visualization category from cleaning raw data through every major visualization technique end to end.

