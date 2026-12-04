# Animations

*AI Engineer › Data Cleaning & Data Visualization › Plotly* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/animations

The previous lesson covered maps placing data on real geography. This lesson covers animations the final Plotly topic that split data into frames by time or step and play them in sequence turning change over time into visible motion.

![Data split into frames by time or step animation playing each frame in sequence resulting in change over time visible as motion](../images/animations/1785929834676-372661888.png)

*This is exactly what a chart animation does: splitting data by time and playing it back so change becomes visible motion.*

---

## 1. Introduction

### 1.1 What is it?

A chart animation splits data into frames by time or step then plays those frames in sequence with play pause and slider controls turning change over time into visible motion.

### 1.2 Why does it exist?

An animation exists because a static chart shows only one final view of change over time. Playing frames in sequence lets a viewer watch how a pattern actually developed not just where it ended up.

### 1.3 Why should you learn it?

This closes out the Plotly module adding motion on top of the interactive charts dashboards 3D plots and maps covered earlier in this module. For AI engineers animation is also a handy teaching and debugging tool. You can watch a loss curve fall epoch by epoch or watch a decision boundary move during training which a single final chart cannot show.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A time-lapse video of a city growing over decades shows the process of change not just a before and after photo. A chart animation gives data that same sense of watching change actually happen.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team presenting yearly sales growth kept using a single static line chart that stakeholders found hard to follow year by year. An animated chart playing one year per frame made the growth story far easier to follow and remember in the presentation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A static time series chart covered later in this category shows a whole history at once. An animation instead reveals that same history frame by frame useful whenever the process of change itself is the point being made.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Frame | One snapshot of the chart at a specific time or step |
| Play control | The button starting automatic playback through frames |
| Slider | A draggable control letting a viewer jump to any specific frame |
| animation_frame | The Plotly Express column whose values become the frames such as year or month |
| animation_group | The column that tells Plotly which point in one frame is the same object in the next frame so it can glide smoothly |
| Transition | The short tween between two frames controlled by a duration in milliseconds |

### 3.2 Fundamental principles

A static time series chart covered later in this category shows the whole history in one fixed view. An animation instead plays each time step as its own frame in sequence.

In Plotly Express you build an animation with two parameters. animation_frame splits the rows into frames. animation_group links rows across frames so that the bubble for India in 1952 becomes the bubble for India in 1957 and slides to its new place. Without animation_group Plotly matches points only by their position in each frame and they can jump between objects when the row order changes.

![A static time series chart covered later showing whole history in one fixed view compared with animation playing each time step as its own frame in sequence](../images/animations/1785929836387-803062146.png)

*This comparison shows exactly what animation adds: watching change unfold frame by frame instead of seeing only the final combined view.*

### 3.3 Important components

- Frames each a snapshot of the data at one time step.
- Play and pause controls starting or stopping automatic playback.
- A slider letting a viewer jump directly to any specific frame.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split data into frames by time or step.
> - Draw each frame as its own chart state.
> - Add play pause and a slider to move between frames.
> - The viewer presses play or drags the slider.
> - Change over time becomes visible as motion.

### 4.2 Internal processing

Plotly Express groups the rows by the animation_frame column. The first group becomes the figure's starting data and every group is stored in figure.frames as its own set of traces. It also adds a slider with one step per frame and an updatemenus play and pause button. Pressing play tells plotly.js to call animate on each frame in turn with a set frame duration and transition duration. All frames live inside the HTML file so playback runs in the browser without Python.

![Splitting data into frames by time or step drawing each frame as its own chart state adding play pause and a slider to move between frames viewer pressing play or dragging the slider change over time becomes visible as motion](../images/animations/1785929838024-653177763.png)

*This flow is exactly the practical process behind turning a time-based dataset into a playable animation.*

### 4.3 Data flow

Data flows from one long DataFrame with a time column into many frames. Each frame is a full copy of the traces for that time step so the file grows with frames times points. The reasons to use an animation over a static time series chart follow from this: it shows change happening and not just the end result and it grabs attention in a presentation or demo and it lets a viewer pause on any interesting frame directly.

![Why use an animation over a static time series chart including showing change happening not just the end result grabbing attention in a presentation or demo and letting a viewer pause on any interesting frame directly](../images/animations/1785929839662-302805204.png)

*Recognizing these benefits together is exactly what a developer needs to see why animation earns its place for the right kind of time-based story.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Time-based data needing to show change happening visually has data split into frames with play pause and slider controls added. Each frame renders as its own chart state in sequence letting a viewer watch or scrub through change over time as motion.

![Time-based data needing to show change happening visually data split into frames and play pause slider controls added each frame rendered as its own chart state in sequence viewer watching or scrubbing through change over time as motion](../images/animations/1785929841204-660692842.png)

*This end-to-end view is exactly how animation fits into a real presentation or dashboard needing to show change happening.*

### 5.2 Component interaction

- The next lesson starts the Statistical Visualization module with distribution analysis which looks at how the values of one variable are spread.
- This closes out the Plotly module following interactive charts interactive dashboards 3D plots and maps.
- It also connects to trend analysis covered in the Time Series Visualization module that sometimes benefits from an animated view of change over time.

### 5.3 Scalability considerations

An animation scales well to a moderate number of frames though a very large number of frames or points per frame can make playback feel slow.

### 5.4 Where it fits in production

Presentations and demos use animated charts to make a change-over-time story memorable less often used in routine daily dashboards where a static chart is faster to read.

---

## 6. Examples

### 6.1 Beginner example

Building the classic animated bubble chart of income against life expectancy using the gapminder dataset that ships inside Plotly so no download is needed. Each bubble is a country and its size is population. log_x spreads out the poorer countries and fixed ranges keep the axes still.

```python
import plotly.express as px

gapminder = px.data.gapminder()
asia = gapminder[gapminder["continent"] == "Asia"]

figure = px.scatter(
    asia, x="gdpPercap", y="lifeExp", size="pop", color="country",
    hover_name="country", animation_frame="year", animation_group="country",
    log_x=True, size_max=50, range_x=[300, 120000], range_y=[25, 90],
    title="Asia: income and life expectancy 1952 to 2007",
)
figure.update_layout(showlegend=False)
figure.write_html("asia_gapminder.html", include_plotlyjs="cdn")

print("Frames:", len(figure.frames))
print("First and last frame:", figure.frames[0].name, figure.frames[-1].name)
india = asia[asia["country"] == "India"][["year", "lifeExp"]]
print(india[india["year"].isin([1952, 2007])].to_string(index=False))

# Output
# Frames: 12
# First and last frame: 1952 2007
#  year  lifeExp
#  1952   37.373
#  2007   64.698
```

There are twelve frames because the data has one row per country every five years from 1952 to 2007. Press play and watch India's bubble climb from a life expectancy of about 37 years to about 65 years. animation_group set to country keeps each bubble attached to the same country across frames.

### 6.2 Intermediate example

Building an animated bar chart where several cities race each other as their user counts change. Each month is a frame. range_x stays fixed so bars grow against a stable axis and the play button's frame duration is raised to one second so viewers can read each month.

```python
import pandas as pd
import plotly.express as px

users = pd.DataFrame({
    "month": ["2026-01"] * 4 + ["2026-02"] * 4 + ["2026-03"] * 4,
    "city": ["Pune", "Jaipur", "Indore", "Kochi"] * 3,
    "users": [120, 90, 60, 40, 150, 140, 95, 70, 170, 210, 160, 110],
})
users = users.sort_values(["month", "users"])

figure = px.bar(
    users, x="users", y="city", orientation="h", color="city",
    animation_frame="month", animation_group="city", range_x=[0, 250],
    title="New users by city",
)
figure.layout.updatemenus[0].buttons[0].args[1]["frame"]["duration"] = 1000
figure.write_html("city_race.html", include_plotlyjs="cdn")

print("Frames:", [frame.name for frame in figure.frames])
leader = users.loc[users.groupby("month")["users"].idxmax(), ["month", "city"]]
print(leader.to_string(index=False))

# Output
# Frames: ['2026-01', '2026-02', '2026-03']
#   month   city
# 2026-01   Pune
# 2026-02   Pune
# 2026-03 Jaipur
```

Pune leads for two months and then Jaipur overtakes it in March. That moment of overtaking is exactly the story an animation tells better than a static chart. The updatemenus line shows that the play button is just a Plotly button whose arguments you can edit.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A product team builds an animated chart for a quarterly review showing user growth across regions month by month making the story of which region grew fastest far more memorable than a static end-of-quarter number.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of building an animated Plotly scatter plot across time steps.

```python
import plotly.express as px
import pandas as pd

# A simplified illustration of an animated scatter plot across time steps

def build_animated_chart(df):
    figure = px.scatter(
        df, x="spending", y="visits", animation_frame="month", animation_group="segment",
        color="segment", size="spending", range_x=[0, 1000], range_y=[0, 30],
    )
    return figure

if __name__ == "__main__":
    data = pd.DataFrame({
        "month": ["Jan", "Jan", "Feb", "Feb", "Mar", "Mar"],
        "spending": [200, 800, 300, 850, 400, 900],
        "visits": [5, 20, 6, 21, 8, 23],
        "segment": ["young", "loyal", "young", "loyal", "young", "loyal"],
    })

    figure = build_animated_chart(data)
    figure.write_html("animated_chart.html")
    print("Frames:", [frame.name for frame in figure.frames])
    print("Animated chart saved as HTML, ready to play through each month in a browser.")

# Output
# Frames: ['Jan', 'Feb', 'Mar']
# Animated chart saved as HTML, ready to play through each month in a browser.
```

### 7.2 Code explanation

- The animation_frame parameter tells Plotly which column defines each frame here the month. The printed frame names come straight from that column.
- animation_group set to segment makes the young and loyal bubbles glide to their new positions instead of being redrawn.
- range_x and range_y fix the axes so the chart does not jump around as frames change.
- Running this file produces an HTML page with play pause and slider controls ready to use in a browser.

### 7.3 Best coding practices

- Fix the axis ranges explicitly so frames stay visually consistent while playing.
- Keep the number of frames reasonable since too many can make playback feel slow or overwhelming.
- Set animation_group whenever the same objects appear in every frame.
- Sort or order the frame column on purpose. Plotly plays frames in the order the values first appear in the data so pass category_orders for text labels like month names.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Plotly providing the animation_frame parameter for building animated charts directly.
- Matplotlib providing a lower-level FuncAnimation tool for building animations exported as GIF or MP4 files.

FuncAnimation calls your drawing function once per frame and saves the result. This small example animates a training loss curve and saves it as a GIF with the Pillow writer that comes with Matplotlib's dependencies. MP4 output needs ffmpeg installed on the machine.

```python
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.animation import FuncAnimation, PillowWriter

steps = np.arange(30)
loss = 2.5 * np.exp(-steps / 8) + 0.1

fig, ax = plt.subplots()
line, = ax.plot([], [], marker="o")
ax.set_xlim(0, 30)
ax.set_ylim(0, 3)
ax.set_xlabel("Epoch")
ax.set_ylabel("Training loss")

def draw(frame):
    line.set_data(steps[: frame + 1], loss[: frame + 1])
    return (line,)

animation = FuncAnimation(fig, draw, frames=len(steps), interval=100)
animation.save("loss.gif", writer=PillowWriter(fps=10))
print("Saved", len(steps), "frames, final loss", round(loss[-1], 3))

# Output
# Saved 30 frames, final loss 0.167
```

### 8.2 Frameworks

Presentation tools and data storytelling tools such as Flourish commonly offer animated charts like bar chart races to make change-over-time data more memorable to an audience.

### 8.3 Tools

Data journalism outlets commonly use animated charts to tell a clear story about how a trend developed over time.

### 8.4 When to use each

Use an animation when the process of change itself is the story and a static time series chart when a viewer just needs to scan the full history quickly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An animation shows change happening not just a fixed end result making a story more memorable.
- It grabs attention effectively in a presentation or demo setting.

### 9.2 Drawbacks

- An animation is slower to read precisely than a static chart since a viewer must watch or scrub through it.
- Too many frames or points per frame can make playback feel sluggish.

### 9.3 Trade-offs

An animation trades the instant full-picture readability of a static chart for a more memorable story-driven view of change.

### 9.4 Common mistakes

- Using an animation in a routine dashboard where a viewer just needs a quick static read of the current state.
- Leaving axis ranges unfixed making the chart jump around distractingly between frames.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves animated charts for presentations and stories about change using static charts for routine dashboards viewers scan quickly.

### 10.2 Optimization techniques

Fix axis ranges and keep the frame count reasonable ensuring smooth focused playback.

### 10.3 Performance recommendations

Provide a slider alongside play controls letting a viewer jump directly to a specific frame of interest rather than only watching sequentially.

---

## 11. Real Company Usage

### 11.1 Gapminder

Hans Rosling's Gapminder Foundation made the animated bubble chart famous in his 2006 TED talk The best stats you've ever seen. The example in 6.1 uses the same dataset.

### 11.2 Plotly documentation

The Plotly animations documentation uses the gapminder bubble chart as its main example and explains frames and sliders and transitions in detail.

### 11.3 Flourish bar chart races

Flourish offers a bar chart race template that newsrooms and creators use to show rankings changing over time. Its popularity made the format widely known on social media.

### 11.4 Climate spiral

Climate scientist Ed Hawkins created the climate spiral in 2016 which animates global temperature month by month. NASA has published its own versions of the animation.

### 11.5 Our World in Data

Many Our World in Data charts have a play button on their timeline that animates a map or chart year by year.

### 11.6 Training visualisations in ML

ML teachers and researchers often animate gradient descent paths or decision boundaries across epochs to show how a model learns. The FuncAnimation example above is a small version of this idea.

### 11.7 Production architecture

A typical production architecture generates animated charts for scheduled reports and presentations rather than for routine always-on operational dashboards.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating an animated scatter plot showing a metric changing across a few time steps.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with a time step column and two numeric metric columns.
2. Write a function building an animated scatter plot with fixed axis ranges using Plotly.
3. Save the chart as an HTML file and play through the frames in a browser.
4. Discuss whether the animation tells a clearer story than the same data shown as one static chart.

### 12.3 Production-ready approach

A production-ready approach fixes axis ranges keeps frame count reasonable and reserves animation for presentations where the change story genuinely matters.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is leaving axis ranges unfixed causing the chart to jump and rescale distractingly as frames change. Another is frames playing in the wrong order such as Mar before Jan because the rows were not sorted. Pass category_orders with the month list or sort the DataFrame by date before plotting.

### 13.2 Debugging techniques

When an animation looks jumpy or hard to follow check whether axis ranges are fixed and whether the frame count is reasonable. Print [f.name for f in figure.frames] to confirm the frame order and check that every frame has the same groups. A group missing from one frame makes its bubble vanish for that step.

### 13.3 Monitoring

Monitor how long an animated chart takes to load since a large number of frames or points can slow initial rendering.

### 13.4 Logging

Log the number of frames and points used to generate each animation supporting debugging of slow or jumpy playback.

### 13.5 Security

Ensure an animated chart built from sensitive time-based data respects appropriate access controls before being shared.

### 13.6 Cost optimization

Reserve animated charts for presentations where they add real value since they take more effort to build and review than a static chart.

---

## 14. Summary

### 14.1 Key takeaways

- An animation splits data into frames and plays them in sequence turning change over time into motion.
- It works best for presentations and stories where the process of change itself matters.
- Fixed axis ranges and a reasonable frame count keep playback smooth and clear.

### 14.2 Important points to remember

- Use animation for stories about change and static charts for routine quick-read dashboards.
- Fix axis ranges so frames stay visually consistent.
- The next module covers Statistical Visualization quantifying relationships with correlation and outlier charts.

### 14.3 Quick revision

An animation plays a chart frame by frame across time steps turning change over time into visible motion for a memorable story. The next module covers Statistical Visualization quantifying relationships with correlation and outlier charts.

