# Interactive Dashboards

*AI Engineer › Data Cleaning & Data Visualization › Dashboarding* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/interactive-dashboards

The previous lesson covered a single interactive chart with zoom and hover. This lesson covers interactive dashboards that combine several linked charts and filters into one page so changing one filter updates every chart at once.

![Several separate interactive charts dashboard combining them into one linked view resulting in filtering one chart updating the others too](../images/interactive-dashboards/1785929580515-329119693.png)

*This is exactly what an interactive dashboard does: linking several charts so they respond together as one view.*

---

## 1. Introduction

### 1.1 What is it?

An interactive dashboard is a page combining several charts and controls like dropdowns or date pickers where changing one filter updates every linked chart on the page at once.

### 1.2 Why does it exist?

An interactive dashboard exists because a real question often needs several related charts together not just one. Linking them means a viewer explores one consistent view instead of juggling separate charts.

### 1.3 Why should you learn it?

This builds directly on the interactive chart covered in the previous lesson combining several of them into one connected page. Here you will build dashboards with Plotly alone as a single HTML file. The Dash lesson in the Dashboarding module later takes the same idea further with Python code that reruns on every filter change.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car dashboard shows speed fuel and temperature together on one panel all updating live as you drive. An interactive dashboard gives data that same combined live view across several charts.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A sales team had five separate charts that each needed manual filtering to match a chosen date range wasting time and risking mismatched views. An interactive dashboard linked one date filter across all five keeping every chart consistent automatically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> An interactive chart covered in the previous lesson answers one question at a time. A dashboard extends that same interactivity across several charts together useful whenever related questions need answering side by side.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Panel | One chart or control placed on the dashboard page |
| Linked filter | A shared control like a date range that updates every connected chart |
| Layout | How panels are arranged and sized across the page |

### 3.2 Fundamental principles

A single interactive chart covered earlier answers one view for one question. An interactive dashboard instead combines several linked charts answering many questions at once.

Plotly can link charts in two ways without any server. Shared axes link zoom so that zooming the time range on one panel zooms every panel that shares that axis. Dropdown menus and buttons set with updatemenus link filters so that choosing one option changes which traces are visible in every panel. Both run purely in the browser inside one HTML file. When a filter must run a fresh database query you need a framework with a Python backend such as Dash or Streamlit.

![A single interactive chart covered earlier being one view for one question compared with interactive dashboard combining several linked charts answering many questions at once](../images/interactive-dashboards/1785929582440-412969859.png)

*This comparison shows exactly what a dashboard adds: several connected views instead of one isolated chart.*

### 3.3 Important components

- Panels each holding one chart or control on the page.
- Linked filters applying one selection across every connected chart.
- Layout arranging panels so related charts sit together clearly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Lay out several charts and controls on one page.
> - Link a shared filter like a date range across all charts.
> - A user changes a filter or clicks a chart element.
> - Every linked chart updates to reflect the new selection.
> - The dashboard reflects one consistent filtered view everywhere.

### 4.2 Internal processing

make_subplots creates one figure with a grid of panels and each panel has its own x and y axis named x and x2 and so on. Passing shared_xaxes tells Plotly to set the matches property so that one axis follows another. A dropdown made with updatemenus holds a list of buttons. Each button carries the arguments for a Plotly update call such as a list of True and False values for the visible property of every trace. When a viewer picks an option plotly.js applies that update to the whole figure at once so every panel changes together.

![Laying out several charts and controls on one page linking a shared filter like a date range across all charts user changes a filter or clicks a chart element every linked chart updates to reflect the new selection dashboard reflects one consistent filtered view everywhere](../images/interactive-dashboards/1785929584111-526433078.png)

*This flow is exactly the practical process behind building a linked interactive dashboard.*

### 4.3 Data flow

Data flows from one DataFrame into several traces and each trace is placed in a panel. Filters do not touch the DataFrame again. They only switch traces on or off or change the visible axis range in the browser. That is why the reasons to use a dashboard over several separate charts are so strong: one shared filter updates every chart together and several related questions are answered from one page and a team keeps looking at the same consistent view.

![Why use a dashboard over several separate charts including one shared filter updating every chart together answering several related questions from one page and keeping a team looking at the same consistent view](../images/interactive-dashboards/1785929585769-582016764.png)

*Recognizing these benefits together is exactly what a developer needs to see why a dashboard is worth building once several related charts exist.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Several related questions needing one combined view have charts and controls laid out together on one page. Shared filters link across every chart letting a team explore one consistent filtered view together.

![Several related questions needing one combined view charts and controls laid out together on one page shared filters linked across every chart on the page team exploring one consistent filtered view together](../images/interactive-dashboards/1785929587457-422425210.png)

*This end-to-end view is exactly how an interactive dashboard fits into a real team workflow needing several related answers at once.*

### 5.2 Component interaction

- The next lesson covers 3D plots adding a third dimension to explore data visually.
- This builds directly on the interactive chart covered in the previous lesson.
- It also connects to Dash and Streamlit covered in the Dashboarding module that are frameworks built specifically for creating dashboards like this.

### 5.3 Scalability considerations

A dashboard scales well with a handful of well-organized panels though too many charts on one page becomes overwhelming and slow to load.

### 5.4 Where it fits in production

Production teams use dashboards as the main way stakeholders check key metrics daily rather than requesting individual charts repeatedly.

---

## 6. Examples

### 6.1 Beginner example

Combining two interactive charts on one page with a shared date axis. Both panels share the x axis and a range slider sits under the bottom panel. Dragging the slider or zooming either chart changes the dates in both.

```python
import pandas as pd
import plotly.graph_objects as go
from plotly.subplots import make_subplots

days = pd.date_range("2026-01-01", periods=60, freq="D")
traffic = pd.DataFrame({
    "day": days,
    "visits": [1000 + 15 * i for i in range(60)],
    "signups": [40 + i // 2 for i in range(60)],
})

figure = make_subplots(rows=2, cols=1, shared_xaxes=True,
                       subplot_titles=("Visits", "Sign ups"), vertical_spacing=0.1)
figure.add_trace(go.Scatter(x=traffic["day"], y=traffic["visits"], name="Visits"), row=1, col=1)
figure.add_trace(go.Bar(x=traffic["day"], y=traffic["signups"], name="Sign ups"), row=2, col=1)
figure.update_xaxes(rangeslider_visible=True, row=2, col=1)
figure.update_layout(title_text="Website traffic", height=600)
figure.write_html("traffic_dashboard.html", include_plotlyjs="cdn")

print("Top x axis follows:", figure.layout.xaxis.matches)
print("Range slider on bottom axis:", figure.layout.xaxis2.rangeslider.visible)

# Output
# Top x axis follows: x2
# Range slider on bottom axis: True
```

The matches value x2 says the top axis follows the bottom axis so the two panels always show the same dates. This is the simplest linked filter you can build and it needs no extra code beyond shared_xaxes.

### 6.2 Intermediate example

Building a dashboard with a dropdown filter where selecting a region updates both the revenue chart and the orders chart. Each region gets one trace in each panel. Every button holds a visibility list with one entry per trace.

```python
import pandas as pd
import plotly.graph_objects as go
from plotly.subplots import make_subplots

sales = pd.DataFrame({
    "month": ["Jan", "Feb", "Mar", "Apr"] * 2,
    "region": ["North"] * 4 + ["South"] * 4,
    "revenue": [10, 12, 9, 15, 8, 9, 11, 13],
    "orders": [120, 140, 100, 180, 90, 95, 130, 150],
})
regions = list(sales["region"].unique())

figure = make_subplots(rows=1, cols=2, subplot_titles=("Revenue in lakh", "Orders"))
for region in regions:
    part = sales[sales["region"] == region]
    visible = region == regions[0]
    figure.add_trace(go.Scatter(x=part["month"], y=part["revenue"], name=f"{region} revenue", visible=visible), row=1, col=1)
    figure.add_trace(go.Bar(x=part["month"], y=part["orders"], name=f"{region} orders", visible=visible), row=1, col=2)

buttons = []
for region in regions:
    visibility = [trace.name.startswith(region) for trace in figure.data]
    buttons.append({"label": region, "method": "update", "args": [{"visible": visibility}]})

figure.update_layout(updatemenus=[{"buttons": buttons, "x": 0, "y": 1.2}],
                     title_text="Sales by region")
figure.write_html("region_dashboard.html", include_plotlyjs="cdn")

for button in buttons:
    print(button["label"], button["args"][0]["visible"])

# Output
# North [True, True, False, False]
# South [False, False, True, True]
```

Choosing North shows the first two traces and hides the rest. Because both panels read from the same visibility list they can never show different regions. That is exactly the consistency problem a dashboard is meant to solve.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An operations team checks a live dashboard each morning showing order volume delivery times and customer complaints together all filtered by the same region selector spotting a regional slowdown in seconds instead of checking three separate reports.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of combining two linked Plotly charts using subplots. shared_xaxes set to all makes both panels zoom and pan together.

```python
import plotly.graph_objects as go
from plotly.subplots import make_subplots
import pandas as pd

# A simplified illustration of a small linked dashboard using subplots

def build_dashboard(df):
    figure = make_subplots(rows=1, cols=2, subplot_titles=("Revenue", "Orders"), shared_xaxes="all")
    figure.add_trace(go.Scatter(x=df["month"], y=df["revenue"], name="Revenue"), row=1, col=1)
    figure.add_trace(go.Bar(x=df["month"], y=df["orders"], name="Orders"), row=1, col=2)
    figure.update_layout(title_text="Monthly Overview Dashboard")
    return figure

if __name__ == "__main__":
    data = pd.DataFrame({
        "month": ["Jan", "Feb", "Mar", "Apr"],
        "revenue": [10000, 12000, 9000, 15000],
        "orders": [120, 140, 100, 180],
    })

    figure = build_dashboard(data)
    figure.write_html("dashboard.html")
    print("Panels:", len(figure.data))
    print("Right x axis follows:", figure.layout.xaxis2.matches)
    print("Dashboard saved as HTML, showing revenue and orders together on one page.")

# Output
# Panels: 2
# Right x axis follows: x
# Dashboard saved as HTML, showing revenue and orders together on one page.
```

### 7.2 Code explanation

- make_subplots arranges two charts side by side on one shared figure and shared_xaxes links their x axes.
- Each add_trace call places one chart a line and a bar chart into its own panel using row and col.
- The printed matches value x shows that the right panel's axis follows the left one so zooming either chart zooms both.
- Running this file produces one HTML page with both charts viewable and interactive together.

### 7.3 Best coding practices

- Group only genuinely related charts on one dashboard keeping the page focused and easy to read.
- Give every panel a clear subplot title so a viewer understands each chart without extra explanation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Plotly providing subplots shared axes and dropdown menus that combine into a simple linked dashboard.
- Dash and Streamlit covered in the Dashboarding module providing full frameworks for building richer app-like dashboards with Python callbacks.

### 8.2 Frameworks

Business intelligence tools like Tableau and Power BI and Apache Superset also build interactive dashboards often without writing code directly. They connect to a database and apply each filter as a new query.

### 8.3 Tools

Grafana is widely used for live engineering dashboards over metrics databases. Its time range picker applies to every panel on the page which is the same linked filter idea as in this lesson.

### 8.4 When to use each

Use a Plotly HTML dashboard when the data is small and fixed and must be shared as one file. Use Dash or Streamlit when filters must query fresh data. Use a BI tool when business users need to build and change dashboards themselves. Use a single chart when one specific question is being answered once.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A dashboard lets one shared filter update every linked chart together keeping views consistent.
- It answers several related questions from a single page reducing the need for separate individual charts.

### 9.2 Drawbacks

- A dashboard with too many panels becomes cluttered and overwhelming to read.
- Linking many charts together can slow down loading and interaction compared to a single simple chart.

### 9.3 Trade-offs

A dashboard trades the simplicity of one isolated chart for the added value of several consistent linked views on one page.

### 9.4 Common mistakes

- Placing unrelated charts together on one dashboard confusing rather than clarifying the analysis.
- Forgetting to link a shared filter leaving charts showing inconsistent mismatched views.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice groups only genuinely related charts on one dashboard and keeps shared filters clearly visible at the top of the page.

### 10.2 Optimization techniques

Limit the number of panels on one dashboard and load heavier charts lazily if the page has many of them.

### 10.3 Performance recommendations

Test a dashboard with a filter set to different values confirming every linked chart updates correctly and consistently.

---

## 11. Real Company Usage

### 11.1 Grafana

Grafana is an open source dashboard tool used by many engineering teams for server and application metrics. One time picker at the top controls the time range of every panel.

### 11.2 Apache Superset

Apache Superset was started at Airbnb and is now an Apache Software Foundation project. Its dashboards let one filter box apply to many charts at once.

### 11.3 Tableau and Power BI

Tableau and Microsoft Power BI are the most common commercial BI tools. Both let a filter or a click on one chart filter every other chart on the same dashboard.

### 11.4 Kibana

Kibana from Elastic builds dashboards over logs and search data. Its filter bar and time picker apply to all visualizations on the dashboard.

### 11.5 Looker Studio

Google Looker Studio is a free tool for dashboards over Google Sheets and BigQuery and other sources. Date range and dropdown controls filter every chart on the page.

### 11.6 Dash

Dash is the open source framework from the makers of Plotly for building dashboards in pure Python. It is the first lesson of the Dashboarding module.

### 11.7 Production architecture

A typical production architecture serves a dashboard backed by a live data query refreshing linked charts automatically as new data arrives.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a two-panel dashboard combining a line chart and a bar chart.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with a time column and two numeric metric columns.
2. Write a function building a two-panel dashboard using Plotly subplots.
3. Save the dashboard as an HTML file and open it in a browser to explore both charts.
4. Discuss what a shared filter like a date range would need to update across both panels.

### 12.3 Production-ready approach

A production-ready approach groups only related panels links shared filters properly and keeps the overall page focused rather than overloaded.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a filter that updates one chart but not another leaving the dashboard showing inconsistent data across panels. With Plotly updatemenus this happens when the visibility list is shorter or longer than the number of traces or is built in a different order than the traces were added.

### 13.2 Debugging techniques

When a dashboard looks inconsistent check that every panel is actually reading from the same shared filter value. For a Plotly figure print the trace names with [t.name for t in figure.data] and compare that order with each button's visibility list.

### 13.3 Monitoring

Monitor how long a dashboard takes to load and update since too many panels or too much data can slow it noticeably.

### 13.4 Logging

Log which filters and panels are used most often guiding which parts of the dashboard are worth improving first.

### 13.5 Security

Ensure a dashboard showing sensitive metrics is only accessible to appropriately authorized viewers.

### 13.6 Cost optimization

A shared dashboard reduces the need for analysts to build and maintain many separate one-off charts for the same recurring questions.

---

## 14. Summary

### 14.1 Key takeaways

- An interactive dashboard combines several linked charts and filters into one page.
- A shared filter updates every connected chart together keeping the view consistent.
- It works best for a handful of genuinely related charts not an overloaded page of unrelated ones.

### 14.2 Important points to remember

- Group only related charts together and keep shared filters clearly visible.
- Test that every linked chart updates correctly when a filter changes.
- The next lesson covers 3D plots adding a third dimension to explore data visually.

### 14.3 Quick revision

An interactive dashboard links several charts together so one shared filter updates them all answering several related questions from a single page. The next lesson covers 3D plots adding a third dimension to explore data visually.

