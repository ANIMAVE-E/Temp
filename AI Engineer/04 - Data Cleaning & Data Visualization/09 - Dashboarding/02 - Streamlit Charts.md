# Streamlit Charts

*AI Engineer › Data Cleaning & Data Visualization › Dashboarding* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/streamlit-charts

The previous lesson covered Dash building a dashboard with explicit layout and callbacks. This lesson covers Streamlit that turns a plain Python script into a live interactive dashboard automatically rerunning top to bottom on every user interaction with no callback code needed.

![Plain Python script with a chart and a widget Streamlit running it top to bottom as a live web app resulting in interactive dashboard built without any layout or callback code](../images/streamlit-charts/1785931278861-86819074.png)

*This is exactly what Streamlit does: turning an ordinary script into a live interactive dashboard with none of the usual layout or callback code.*

---

## 1. Introduction

### 1.1 What is it?

Streamlit is an open source Python framework that turns a plain script into a web app. Every st call such as st.slider or st.line_chart draws something on the page. Whenever a user changes a widget Streamlit reruns the whole script from top to bottom with the new value so you do not have to write callback functions for most apps.

### 1.2 Why does it exist?

Streamlit exists because building even a simple interactive dashboard in Dash requires an explicit layout tree and callback functions. Streamlit removes that overhead. You write ordinary top to bottom Python and the page follows the order of your code.

### 1.3 Why should you learn it?

This builds directly on Dash covered in the previous lesson offering a much faster simpler alternative for building an interactive dashboard. It is also one of the most common ways AI engineers share a model or an LLM chat prototype with teammates, so the chart and caching patterns in this lesson come up again later in the course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A whiteboard sketch communicates an idea quickly without needing a polished final drawing. Streamlit gives a data scientist that same fast low-effort way to communicate an idea as a working dashboard.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A data scientist needed to share an early model exploration with a manager quickly but building a full Dash app would have taken a day of extra setup work. A Streamlit script written in twenty minutes gave the manager the same interactive exploration with almost no extra code.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dash covered in the previous lesson requires an explicit layout and callback functions. Streamlit instead reruns a plain script top to bottom on every interaction useful whenever speed and simplicity matter more than fine-grained control.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Widget | An interactive control like st.slider or st.selectbox that returns its current value straight into a Python variable |
| Rerun | Streamlit re executing the entire script from top to bottom after an interaction |
| Built in chart | Quick chart commands such as st.line_chart, st.bar_chart, st.area_chart, st.scatter_chart and st.map that take a DataFrame directly |
| Cache | st.cache_data for data like DataFrames and st.cache_resource for shared objects like a model or database connection so reruns skip slow work |
| Session state | st.session_state a dictionary that remembers values across reruns for one browser session |
| Fragment | A function decorated with st.fragment that reruns on its own without rerunning the full script |

### 3.2 Fundamental principles

Dash covered earlier requires an explicit layout and callback functions. Streamlit instead reruns the whole script top to bottom on every interaction. A widget call both draws the control and returns its value, so the next line of code can use that value right away. Layout is still possible through st.sidebar, st.columns and st.tabs but it is written in the same top to bottom flow.

![Dash covered earlier requiring explicit layout and callback functions compared with Streamlit rerunning the script top to bottom on every interaction](../images/streamlit-charts/1785931280744-994110852.png)

*This comparison shows exactly what Streamlit simplifies: no explicit layout or callback wiring just a script that reruns automatically.*

### 3.3 Important components

- Widgets like sliders, select boxes and multiselects placed directly inline in the script.
- Chart commands. Built in ones like st.line_chart for quick plots and st.plotly_chart, st.altair_chart or st.pyplot to show charts made with other libraries.
- The automatic rerun replacing the need for explicit callback functions.
- Caching and session state for keeping slow results and user values across reruns.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write a plain Python script with chart and widget calls.
> - Streamlit runs the whole script top to bottom once loaded.
> - A user interacts with a widget like a slider.
> - Streamlit reruns the entire script with the new widget value.
> - The updated chart appears instantly without manual callback code.

### 4.2 Internal processing

When you run streamlit run app.py a Tornado web server starts and opens a WebSocket to the browser. On each rerun Streamlit executes your script and sends every element it draws to the browser as a small message. The browser compares them with what is on screen and updates only what changed, which is why a rerun feels smooth instead of reloading the page. If a user moves a slider while a rerun is still in progress Streamlit stops that run and starts again with the newest value.

![Writing a plain Python script with chart and widget calls Streamlit running the whole script top to bottom once loaded user interacting with a widget like a slider Streamlit rerunning the entire script with the new widget value updated chart appearing instantly without manual callback code](../images/streamlit-charts/1785931282239-26443473.png)

*This flow is exactly the practical process behind how Streamlit turns a script into a live dashboard.*

### 4.3 Data flow

In the example below the data flows like this. load_data returns a DataFrame and st.cache_data keeps it after the first run. The multiselect and slider in the sidebar return a list of regions and a number. The script filters the DataFrame with them, calculates totals for st.metric and builds a Plotly bar chart. Every widget change repeats this exact path from the top with the new values.

![Why use Streamlit over writing a full Dash app including needing far less code for a simple interactive dashboard no explicit callback functions to write or manage and being extremely fast to prototype and share an initial idea](../images/streamlit-charts/1785931284309-458027310.png)

*Recognizing these benefits together is exactly what a developer needs to see why Streamlit is often the faster choice for a quick shareable dashboard.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A data scientist needing a quick shareable dashboard prototype writes a plain script with chart and widget calls inline. Streamlit runs and reruns the script automatically on every interaction giving a working dashboard shared in minutes not days.

![A data scientist needing a quick shareable dashboard prototype plain script written with chart and widget calls inline Streamlit running and rerunning the script automatically on every interaction working dashboard shared in minutes not days](../images/streamlit-charts/1785931285799-131460586.png)

*This end-to-end view is exactly how Streamlit fits into a real fast-moving data science workflow.*

### 5.2 Component interaction

- The next lesson covers Gradio charts building a quick demo interface for a machine learning model.
- This builds directly on Dash covered in the previous lesson offering a simpler alternative.
- It also connects to interactive charts covered in the Plotly module that Streamlit commonly embeds directly inside its scripts.

### 5.3 Scalability considerations

Each browser tab gets its own session and its own run of the script, so a hundred users mean a hundred script runs on every interaction. Keep scripts light, cache data with st.cache_data and load models once with st.cache_resource. Use st.fragment so a widget reruns only the part of the page that depends on it.

### 5.4 Where it fits in production

Data science teams use Streamlit for internal tools, model demos and LLM chat prototypes built with st.chat_message and st.chat_input. Some apps stay in Streamlit for years while others are rebuilt in Dash or a full frontend once they need fine grained control.

---

## 6. Examples

### 6.1 Beginner example

Building a simple Streamlit script with one slider and two built in charts. The slider controls how many days of data are drawn. Save it as basic.py and run streamlit run basic.py.

```python
import numpy as np
import pandas as pd
import streamlit as st

st.title("Built in charts")

points = st.slider("Number of days", min_value=10, max_value=100, value=30)

rng = np.random.default_rng(0)
data = pd.DataFrame(
    rng.normal(size=(points, 2)).cumsum(axis=0),
    columns=["Model A", "Model B"],
)

st.line_chart(data)
st.bar_chart(data.tail(5))
st.write("Rows plotted:", len(data))
```

st.line_chart and st.bar_chart take the DataFrame directly and use its index for the x axis and every column as a series. There is no figure object to build. When you need more control switch to st.plotly_chart or st.altair_chart with your own figure.

### 6.2 Intermediate example

Using Streamlit's cache to stop a slow loader from running on every rerun. time.sleep stands in for a slow database query.

```python
import time

import pandas as pd
import streamlit as st


@st.cache_data(ttl=600)
def load_sales():
    time.sleep(2)
    return pd.DataFrame({
        "city": ["Delhi", "Mumbai", "Bengaluru", "Chennai", "Kolkata"],
        "orders": [520, 610, 700, 380, 300],
    })


sales = load_sales()
city = st.selectbox("City", sales["city"])
st.metric("Orders", int(sales.loc[sales["city"] == city, "orders"].iloc[0]))
st.bar_chart(sales, x="city", y="orders")
```

The first run waits two seconds. Every later change of the city box is instant because load_sales returns the cached DataFrame. ttl set to 600 makes the cache expire after ten minutes so fresh data is loaded again. Older tutorials use st.cache which has been removed from current Streamlit.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data scientist shares a Streamlit app exploring a new model's predictions with a product manager the same afternoon it was built letting the manager interactively adjust inputs and see results without waiting for a formal dashboard project.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete Streamlit dashboard with sidebar filters, metrics, a Plotly chart and a table. Save it as app.py and run streamlit run app.py. Running it with plain python app.py does not start the web app.

```python
import pandas as pd
import plotly.express as px
import streamlit as st

st.set_page_config(page_title="Sales Dashboard", layout="wide")
st.title("Sales Dashboard")


@st.cache_data
def load_data():
    return pd.DataFrame({
        "month": ["Jan", "Feb", "Mar", "Apr", "May"] * 2,
        "region": ["North"] * 5 + ["South"] * 5,
        "sales": [1000, 1200, 900, 1500, 1700, 800, 950, 1100, 1300, 1250],
    })


data = load_data()

with st.sidebar:
    regions = st.multiselect("Regions", ["North", "South"], default=["North", "South"])
    min_sales = st.slider("Minimum sales to show", 0, 2000, 0, step=100)

filtered = data[data["region"].isin(regions) & (data["sales"] >= min_sales)]

left, right = st.columns(2)
left.metric("Total sales", f"{filtered['sales'].sum():,}")
left.metric("Months shown", filtered["month"].nunique())

figure = px.bar(filtered, x="month", y="sales", color="region", barmode="group", title="Monthly Sales")
right.plotly_chart(figure)

st.dataframe(filtered, hide_index=True)
```

Streamlit ships a headless testing tool called AppTest that runs the script and lets you change widgets from code. Save this next to app.py and run it with python.

```python
from streamlit.testing.v1 import AppTest

at = AppTest.from_file("app.py").run()
print("Total sales:", at.metric[0].value)

at.slider[0].set_value(1200).run()
print("After slider:", at.metric[0].value, "| months:", at.metric[1].value)

at.multiselect[0].set_value(["South"]).run()
print("South only:", at.metric[0].value)
print("Errors:", len(at.exception))

# Output
# Total sales: 11,700
# After slider: 6,950 | months: 3
# South only: 2,550
# Errors: 0
```

### 7.2 Code explanation

- st.set_page_config must be the first Streamlit call. layout set to wide uses the full browser width.
- load_data is wrapped in st.cache_data so the DataFrame is built once and reused on every rerun.
- Widgets inside with st.sidebar appear in the left panel. Each widget returns its current value straight into a variable that the filter on the next line uses.
- st.columns splits the page in two. The left column shows two st.metric cards and the right column shows the Plotly chart through st.plotly_chart.
- AppTest changes the slider to 1200 and then the regions to South only. The totals 6,950 and 2,550 match the rows that pass the filters, which proves the rerun logic works.

### 7.3 Best coding practices

- Use st.cache_data for any expensive data loading and st.cache_resource for models or database connections to avoid repeating them on every rerun.
- Keep a Streamlit script's logic simple and linear since it is designed to be read and rerun top to bottom.
- Start with built in charts for quick looks and move to st.plotly_chart or st.altair_chart when you need custom colours, hover text or grouped bars.
- Write AppTest checks for important filters so a change in one widget does not silently break the numbers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Streamlit the core framework providing widgets, built in charts, caching and the automatic rerun model.
- Plotly, Altair, Matplotlib and PyDeck all shown inside Streamlit through st.plotly_chart, st.altair_chart, st.pyplot and st.pydeck_chart.
- Community components that add things like interactive grids and extra input widgets.

### 8.2 Frameworks

Streamlit apps are usually organised as one main script plus a pages folder for a multipage app. st.session_state holds per user values and widget callbacks through on_change exist for cases where you do need to react to a single change.

### 8.3 Tools

Streamlit Community Cloud hosts public apps straight from a GitHub repository for free. Streamlit in Snowflake runs apps next to data in a Snowflake account. Any Docker host can also run streamlit run app.py behind a reverse proxy.

### 8.4 When to use each

Use Streamlit for a fast prototype or internal tool and Dash when fine-grained control over layout and callback behavior is genuinely needed.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Streamlit needs far less code than Dash for a simple interactive dashboard.
- It is extremely fast to prototype and share an initial idea often within minutes.

### 9.2 Drawbacks

- Rerunning the entire script on every interaction can feel slow for heavy computations without caching.
- Streamlit offers less fine-grained control over layout and behavior than Dash.

### 9.3 Trade-offs

Streamlit trades some of Dash's fine-grained control for dramatically faster simpler development.

### 9.4 Common mistakes

- Loading a large dataset without caching making the app noticeably slow on every rerun.
- Writing complex non-linear logic that fights against Streamlit's simple top-to-bottom rerun model.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses Streamlit's caching feature for any expensive computation and keeps scripts simple and linear.

### 10.2 Optimization techniques

Cache data loading and heavy computation explicitly avoiding repeated work on every widget interaction.

### 10.3 Performance recommendations

Use session state deliberately when a value genuinely needs to persist across reruns rather than resetting each time.

On a heavy page you can go further with st.fragment. In this example only the function marked with st.fragment reruns when its slider moves and the rest of the script is left alone.

```python
import pandas as pd
import streamlit as st


@st.cache_data
def load_orders():
    return pd.DataFrame({"day": range(1, 31), "orders": [100 + d * 3 for d in range(30)]})


st.title("Orders report")
orders = load_orders()


@st.fragment
def zoom_chart():
    days = st.slider("Last N days", 5, 30, 10)
    st.line_chart(orders.tail(days), x="day", y="orders")


zoom_chart()
st.caption("Moving the slider reruns only the chart above, not the whole script.")
```

---

## 11. Real Company Usage

### 11.1 Snowflake

Snowflake acquired Streamlit in 2022 and now offers Streamlit in Snowflake so teams can build apps that query warehouse tables without moving the data out.

### 11.2 Streamlit Community Cloud

Streamlit runs a free hosting service where anyone can deploy a public app from a GitHub repository. Thousands of demo apps and portfolios are hosted there.

### 11.3 Streamlit app gallery

The official Streamlit gallery lists community apps across finance, science, education and machine learning with links to their source code. It is a good place to copy real layout patterns.

### 11.4 LLM chat prototypes

Streamlit added st.chat_message, st.chat_input and st.write_stream for chat apps. LLM framework tutorials such as those from LangChain and LlamaIndex often use Streamlit as the quickest front end for a chatbot.

### 11.5 Hugging Face Spaces

Hugging Face Spaces can host Streamlit apps so researchers can publish an interactive demo next to a model or dataset.

### 11.6 Internal data tools

Analytics teams commonly use Streamlit for internal tools such as KPI dashboards, data quality checkers and model monitoring pages because a single analyst can build and maintain them in Python.

### 11.7 Production architecture

A typical production setup runs the app in a container with streamlit run app.py, puts it behind a reverse proxy with company login, stores secrets in .streamlit/secrets.toml or environment variables and caches every query.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small Streamlit dashboard with sidebar filters, metrics and two charts for a sample sales dataset.

### 12.2 Step-by-step implementation

1. Create a sample DataFrame with month, region and sales columns and load it through a function marked with st.cache_data.
2. Add a multiselect for regions and a slider for minimum sales inside st.sidebar.
3. Show total sales with st.metric, a built in st.bar_chart and a Plotly grouped bar chart with st.plotly_chart.
4. Run it with streamlit run app.py and check that every chart changes when a filter moves.
5. Write an AppTest script that sets the slider and checks the total.

### 12.3 Production-ready approach

A production-ready approach caches expensive computation keeps script logic simple and linear and uses session state deliberately where needed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is loading a large dataset or a model inside the main script body without caching, making every single interaction noticeably slow. Another is creating two identical widgets with the same label and no key, which raises a StreamlitDuplicateElementId error. Give each one a unique key argument.

### 13.2 Debugging techniques

When a Streamlit app feels sluggish check whether expensive operations are wrapped in st.cache_data or st.cache_resource. Use AppTest to reproduce a bug from code and look at the terminal where streamlit run is running for full tracebacks.

### 13.3 Monitoring

Monitor how long a Streamlit app takes to rerun after an interaction since that directly affects how responsive it feels.

### 13.4 Logging

Log errors and slow operations within a Streamlit script supporting debugging of an app that feels unresponsive.

### 13.5 Security

Ensure a publicly shared Streamlit app does not expose sensitive data or credentials. Keep keys in st.secrets or environment variables, never in the script, and remember that a Community Cloud app from a public repository is visible to anyone with the link.

### 13.6 Cost optimization

Streamlit's speed of development saves significant engineering time for prototypes that would otherwise need a full dashboard build.

---

## 14. Summary

### 14.1 Key takeaways

- Streamlit turns a plain Python script into a live dashboard by rerunning it top to bottom on every interaction.
- It needs far less code than Dash making it ideal for fast prototypes and internal tools.
- Caching expensive operations is essential for keeping a Streamlit app responsive.

### 14.2 Important points to remember

- Cache expensive data loading and computation explicitly.
- Keep script logic simple and linear to fit Streamlit's rerun model.
- The next lesson covers Gradio charts building a quick demo interface for a machine learning model.

### 14.3 Quick revision

Streamlit turns a plain script into a live interactive dashboard by rerunning it automatically on every interaction with no layout or callback code needed. The next lesson covers Gradio charts building a quick demo interface for a machine learning model.

