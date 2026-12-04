# Figure Customization

*AI Engineer › Data Cleaning & Data Visualization › Matplotlib* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/figure-customization

The previous lesson covered subplots arranging several charts together in one figure. This lesson closes out the Matplotlib module with figure customization deliberately polishing a chart's colors fonts and sizing rather than leaving it at default settings.

![A chart with default colors fonts and sizing refined by figure customization deliberately resulting in a polished chart ready for a real audience or publication](../images/figure-customization/1785928686659-114978444.png)

*This is exactly what figure customization does: deliberately refining every visual detail so a chart is ready for a real audience.*

---

## 1. Introduction

### 1.1 What is it?

Figure customization deliberately refines a chart's colors fonts sizing and labeling moving beyond a library's default settings toward something polished.

### 1.2 Why does it exist?

Figure customization exists because default chart settings are rarely optimized for a specific audience or publication context and small deliberate refinements make a real difference in clarity and professionalism.

### 1.3 Why should you learn it?

The Visualization Fundamentals module covered best practices such as clear labels and honest scales. This lesson applies those principles through Matplotlib's actual customization tools.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A photograph straight out of the camera often benefits from small adjustments like cropping and color correction before it's ready to publish. Figure customization gives a chart that same deliberate final polish.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's charts looked unprofessional in a client presentation because they were left at Matplotlib's plain default styling. A few deliberate customizations like colors and font sizing made the same charts look polished.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Subplots covered in the previous lesson organize several charts together. Figure customization ensures each individual chart and the figure as a whole actually looks polished once combined.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Color palette | The specific set of colors chosen for a chart's elements |
| Figure size | The overall dimensions of the chart in inches set with figsize |
| DPI | Dots per inch. Pixel size equals figure size in inches times DPI |
| rcParams | Matplotlib's dictionary of default settings such as font size and line width and colours |
| Style sheet | A named set of rcParams applied in one call with plt.style.use |

### 3.2 Fundamental principles

A default look is whatever a library's standard settings happen to produce. A customized look instead has colors fonts and sizing deliberately refined for the audience.

![Default look being whatever a library standard settings happen to produce compared with customized look having colors fonts and sizing deliberately refined for the audience](../images/figure-customization/1785928688641-403761690.png)

*This comparison shows exactly what figure customization adds: deliberate refinement instead of accepting whatever defaults a library provides.*

### 3.3 Important components

- Color choices selecting a palette that communicates clearly and looks professional.
- Font settings ensuring text is readable at the chart's final display size.
- Figure dimensions and resolution matching the chart to its intended final context.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a chart using default settings.
> - Adjust colors fonts and sizing deliberately for clarity.
> - Add or refine titles labels and legends as needed.
> - The chart looks polished and ready for a real audience.

### 4.2 Internal processing

Every Matplotlib default comes from a dictionary called rcParams. When you create a figure each element reads its starting look from there. Out of the box font.size is 10 points and figure.figsize is 6.4 by 4.8 inches and figure.dpi is 100. You can override a setting for one element with an argument such as fontsize=14. You can override it for a block of code with plt.rc_context or for the whole session with plt.style.use. The saved image size in pixels is the figure size in inches multiplied by the DPI so a 6 by 4 inch figure at 150 DPI becomes 900 by 600 pixels.

![Starting with a chart using default settings adjusting colors fonts and sizing deliberately for clarity adding or refining titles labels and legends as needed chart looking polished and ready for a real audience](../images/figure-customization/1785928690277-433564911.png)

*This flow is exactly the practical process behind refining a chart from default to polished.*

### 4.3 Data flow

Three groups of settings matter most. The colour palette should communicate clearly and stay readable for colour blind viewers. Font size and weight must stay readable at the chart's final display size. Figure size and resolution must fit where the chart will finally appear such as a slide or a phone screen or a printed page.

![Common figure customization elements including color palette choosing colors that communicate clearly and look good font size and style ensuring text is readable and figure size and resolution fitting the chart final display context](../images/figure-customization/1785928691995-208218007.png)

*Recognizing these elements together is exactly what a developer needs to polish a chart's final appearance.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A chart meant for a real audience or publication starts from library defaults and has its colours and fonts and sizing refined deliberately. Titles and labels and legends are then added or improved so the chart is ready to share with confidence.

![A chart needing to look polished for a real audience or publication colors fonts and sizing deliberately refined from library defaults titles labels and legends added or improved chart looking polished and ready to share confidently](../images/figure-customization/1785928693601-638579127.png)

*This end-to-end view is exactly how figure customization fits into a real chart needing to look polished for an audience.*

### 5.2 Component interaction

- This completes the Matplotlib module. The next module covers Seaborn a library for building statistically polished charts faster.
- This builds directly on visualization best practices covered in the previous module.
- It also connects to subplots covered in the previous lesson since customization applies to a full figure of combined charts as well as a single one.

### 5.3 Scalability considerations

Defining a reusable style configuration once applied consistently across every chart scales cleanly and keeps a whole set of visualizations looking cohesive.

### 5.4 Where it fits in production

Production dashboards and reports apply a consistent customized style across every chart reinforcing a professional recognizable visual identity.

---

## 6. Examples

### 6.1 Beginner example

Changing a chart's default colour to one brand colour and increasing font sizes for readability. ax.spines[["top", "right"]] hides two borders in one call and bbox_inches="tight" trims extra white space when saving.

```python
import matplotlib.pyplot as plt

cities = ["Pune", "Indore", "Jaipur"]
orders = [420, 310, 275]

fig, ax = plt.subplots(figsize=(6, 4))
ax.bar(cities, orders, color="#0F766E")
ax.set_title("Orders by city", fontsize=16, fontweight="bold")
ax.set_ylabel("Orders", fontsize=12)
ax.tick_params(labelsize=11)
ax.spines[["top", "right"]].set_visible(False)
fig.savefig("orders_by_city.png", dpi=200, bbox_inches="tight")
plt.close(fig)
print("saved with brand colour #0F766E and larger fonts")

```

Output:

```text
saved with brand colour #0F766E and larger fonts

```

### 6.2 Intermediate example

Defining a reusable team style as a dictionary and applying it to two different charts with plt.rc_context. The settings apply only inside the with block so the global defaults come back afterwards. The second printed line shows font.size back at its default of 10.

```python
import matplotlib.pyplot as plt
from cycler import cycler

TEAM_STYLE = {
    "figure.figsize": (6, 4),
    "font.size": 11,
    "axes.titlesize": 14,
    "axes.titleweight": "bold",
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.prop_cycle": cycler(color=["#2563EB", "#F59E0B", "#10B981"]),
}

with plt.rc_context(TEAM_STYLE):
    fig1, ax1 = plt.subplots()
    ax1.plot([1, 2, 3, 4], [10, 14, 13, 18], label="Web")
    ax1.plot([1, 2, 3, 4], [6, 9, 11, 12], label="App")
    ax1.set_title("Weekly signups")
    ax1.legend()

    fig2, ax2 = plt.subplots()
    ax2.bar(["Free", "Pro"], [820, 140])
    ax2.set_title("Users by plan")

print(fig1.get_size_inches(), ax1.title.get_fontsize(), ax2.spines["top"].get_visible())
print(plt.rcParams["font.size"])
plt.close("all")

```

Output:

```text
[6. 4.] 14.0 False
10.0

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company keeps one shared Matplotlib style file with its brand colours and fonts. Every chart generated for its reports and dashboards loads that file first so all charts look consistent without anyone styling them by hand.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete function that customizes a bar chart and then checks the real pixel size of the saved images.

```python
import matplotlib.pyplot as plt


def build_customized_chart(categories, values, title):
    fig, ax = plt.subplots(figsize=(6, 4), dpi=150)
    ax.bar(categories, values, color="#2563EB", edgecolor="#1D4ED8")
    ax.set_title(title, fontsize=14, fontweight="bold")
    ax.set_ylabel("Value", fontsize=11)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    return fig


if __name__ == "__main__":
    categories = ["A", "B", "C"]
    values = [40, 55, 30]

    fig = build_customized_chart(categories, values, "Customized Category Comparison")
    fig.savefig("customized_chart.png")
    fig.savefig("customized_chart_print.png", dpi=300)
    plt.close(fig)

    print(plt.imread("customized_chart.png").shape)
    print(plt.imread("customized_chart_print.png").shape)

```

Output (image height and width in pixels and the four RGBA channels):

```text
(600, 900, 4)
(1200, 1800, 4)

```

### 7.2 Code explanation

- figsize=(6, 4) with dpi=150 gives a 900 by 600 pixel image. Saving again with dpi=300 doubles both sides to 1800 by 1200 for print.
- Custom colours and font settings replace the library's plain defaults with a deliberate look.
- Hiding the top and right spines removes borders that carry no information.
- plt.imread reads each saved PNG back so you can check its real pixel size.

### 7.3 Best coding practices

- Define a reusable style configuration once and apply it consistently across every chart your team produces.
- Set an appropriate DPI for the chart's intended final use: higher for print and lower for quick web display.
- Prefer colour blind friendly palettes such as tab10 or viridis and never rely on red versus green alone.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Matplotlib provides rcParams and plt.rc_context and plt.style.use for customization at every level.
- Matplotlib ships style sheets listed in plt.style.available. The old seaborn style names were renamed to seaborn-v0_8 names in Matplotlib 3.6 and the old names no longer load.

### 8.2 Frameworks

Seaborn covered in the next module provides visually polished defaults that already apply many of these customization principles out of the box.

### 8.3 Tools

A team can save its settings in a .mplstyle file and load it with plt.style.use("path/to/team.mplstyle") so every notebook and script shares one look.

### 8.4 When to use each

Customize a chart deliberately whenever it will be seen by a real audience and default settings are acceptable only for quick private exploratory work.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Figure customization produces charts that look professional and communicate clearly.
- A consistent reusable style keeps an entire set of visualizations looking cohesive.

### 9.2 Drawbacks

- Customizing every chart individually without a reusable style takes real repeated effort.
- Over-customizing with excessive decoration can distract from the actual data contradicting the clarity principle.

### 9.3 Trade-offs

Figure customization trades some added upfront effort for polished professional and consistent charts.

### 9.4 Common mistakes

- Leaving default settings unchanged for a chart intended for a real wider audience.
- Over-decorating a chart with unnecessary customization that distracts from the actual data.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines a reusable style configuration once and applies it consistently rather than customizing every chart individually from scratch.

### 10.2 Optimization techniques

Use Matplotlib style sheets or a shared configuration function to apply consistent customization efficiently across many charts.

### 10.3 Performance recommendations

Match figure resolution to its actual intended use avoiding unnecessarily high DPI for charts only ever viewed on screen.

---

## 11. Real Company Usage

### 11.1 The viridis default colormap

Matplotlib 2.0 changed its default colormap from jet to viridis. Viridis was designed to be perceptually uniform and to stay readable for common forms of colour blindness and in greyscale. It shows how much one default choice affects millions of charts.

### 11.2 Built in style sheets

Matplotlib ships styles such as ggplot and fivethirtyeight and bmh that imitate well known publication looks. They show how far rcParams alone can change a chart without touching any plotting code.

### 11.3 Journal figure requirements

Scientific journals commonly ask for figures at 300 DPI or more and at fixed column widths. Authors set figsize and dpi to match these rules before submitting instead of resizing images afterwards.

### 11.4 Shared team styles

Many data teams keep one .mplstyle file or a small style function in a shared package. Every chart in their reports then uses the same brand colours and fonts.

### 11.5 Production architecture

A typical production architecture defines a shared reusable chart style configuration applied automatically to every visualization generated across the company.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that customizes a default chart with deliberate colors fonts and sizing.

### 12.2 Step-by-step implementation

1. Build a simple chart using entirely default settings.
2. Identify at least three visual elements worth customizing like color font size or figure dimensions.
3. Refine the chart to address each of those elements deliberately.
4. Compare the default and customized versions side by side.

### 12.3 Production-ready approach

A production-ready approach defines a reusable style configuration once and applies it consistently across every chart a team produces.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a customized chart looking inconsistent with others because the customization was applied ad hoc rather than through a shared configuration. Another is a script that calls plt.style.use("seaborn") and now fails with an OSError because that old style name was removed. Use "seaborn-v0_8" or call sns.set_theme() from Seaborn instead.

### 13.2 Debugging techniques

When a set of charts looks visually inconsistent check whether they were customized individually rather than through one shared style configuration. Print plt.rcParams for the setting in question to see what value is actually active.

### 13.3 Monitoring

Monitor whether new charts added to a dashboard or report continue following the established shared customization standard.

### 13.4 Logging

Log which style configuration was applied to each generated chart supporting debugging of visual inconsistencies.

### 13.5 Security

Ensure customization like added annotations or labels doesn't inadvertently reveal more sensitive data than intended.

### 13.6 Cost optimization

A reusable style configuration avoids the repeated cost of manually customizing every new chart from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- Figure customization deliberately refines a chart's colors fonts and sizing beyond library defaults.
- A reusable style configuration keeps a whole set of charts looking cohesive.
- Deliberate customization not excessive decoration is what improves clarity.

### 14.2 Important points to remember

- Define a reusable style configuration rather than customizing every chart individually.
- Avoid over-decorating a chart at the expense of clarity.
- This completes the Matplotlib module. The next module covers Seaborn a library for building statistically polished charts faster.

### 14.3 Quick revision

Figure customization deliberately refines a chart's colors fonts and sizing beyond library defaults producing a polished result. This completes the Matplotlib module. The next module covers Seaborn a library for building statistically polished charts faster.

