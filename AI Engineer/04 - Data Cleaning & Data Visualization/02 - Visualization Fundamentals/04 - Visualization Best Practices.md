# Visualization Best Practices

*AI Engineer › Data Cleaning & Data Visualization › Visualization Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/visualization-best-practices

The previous lesson covered data storytelling arranging visualizations into a clear narrative. This lesson closes out the Visualization Fundamentals module by pulling together everything learned into a practical set of best practices for building any chart.

![Everything learned across this visualization fundamentals module pulled together by visualization best practices into one practical checklist resulting in every future chart approached clearly and effectively](../images/visualization-best-practices/1785927916924-69020874.png)

*This is exactly what this lesson does: pulling together every principle from this module into one practical reliable checklist for building charts.*

---

## 1. Introduction

### 1.1 What is it?

This lesson summarizes visualization best practices from throughout this module giving you a practical checklist for building any chart clearly and honestly.

### 1.2 Why does it exist?

This exists because it's easy to remember individual principles like choosing the right chart but harder to consistently apply all of them together on every real chart you build.

### 1.3 Why should you learn it?

This connects to why data visualization matters choosing the right chart and data storytelling all covered earlier in this module tying them into a single memorable set of practices.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A well-edited photograph cropped and adjusted deliberately rather than left exactly as the camera captured it communicates far more effectively. Visualization best practices give a chart that same deliberate thoughtful polish.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's charts varied wildly in quality and clarity depending on who built them since there was no shared standard. Adopting a consistent set of visualization best practices made every chart regardless of author clear and trustworthy.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Data storytelling covered in the previous lesson arranges charts into a narrative. Best practices instead ensure each individual chart within that narrative is itself clear honest and well-crafted.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chart clutter | Unnecessary visual elements that distract from the core message |
| Misleading scale | An axis or scale manipulated in a way that distorts the true pattern |
| Accessibility | Designing a chart to be understandable to the widest reasonable audience |

### 3.2 Fundamental principles

Default chart settings are whatever a library produces without extra thought. A best-practice chart instead is deliberately refined for genuine clarity and honesty.

![Default chart settings being whatever a library produces without extra thought compared with a best-practice chart being deliberately refined for genuine clarity and honesty](../images/visualization-best-practices/1785927918862-443519679.png)

*This comparison shows exactly what best practices add: deliberate refinement instead of accepting whatever a library defaults to.*

### 3.3 Important components

- Clarity ensuring only elements that support the core message remain.
- Honesty ensuring scales and axes represent the data truthfully.
- Accessibility making the chart understandable to a genuinely broad audience.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from the question the chart needs to answer.
> - Choose a chart type and design that genuinely fits it.
> - Refine labels colors and clutter for genuine clarity.
> - The chart communicates its intended insight honestly and clearly.

### 4.2 Internal processing

In practice this becomes a short checklist you run on every chart. The title states the finding. Both axes are labelled with units. Bars start at zero and are sorted when the category order means nothing. Values are labelled directly where a legend would make the reader look back and forth. Colours are safe for colour blind readers because about 1 in 12 men has some colour vision deficiency. 3D effects and decorative extras are removed. The data source is noted for anything shared outside the team.

![Starting from the question the chart needs to answer choosing a chart type and design that genuinely fits it refining labels colors and clutter for genuine clarity chart communicating its intended insight honestly and clearly](../images/visualization-best-practices/1785927920392-809920750.png)

*This flow is exactly the practical process best practices recommend pulling together everything covered in this module.*

### 4.3 Data flow

Three principles sit under that checklist. Clarity means removing anything that does not support the core message. Honesty means never stretching a scale or axis so the picture shows more or less than the numbers. Accessibility means the chart still works for colour blind readers and on a small phone screen.

![Core visualization principles including clarity removing anything that does not support the core message honesty never distorting a scale or axis to mislead the viewer and accessibility making charts understandable to the widest reasonable audience](../images/visualization-best-practices/1785927921970-893030566.png)

*Recognizing these principles together is exactly what a developer needs to build genuinely effective trustworthy charts.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A team wanting every chart it produces to communicate clearly and honestly applies best practices consistently from chart choice through final polish. Charts are approached the same reliable thoughtful way every time so every visualization the team produces communicates effectively and honestly.

![A team wanting every chart it produces to communicate clearly and honestly best practices applied consistently from chart choice through final polish charts approached the same reliable thoughtful way every time every visualization the team produces communicating effectively and honestly](../images/visualization-best-practices/1785927923522-478674807.png)

*This end-to-end view is exactly how visualization best practices fit into a real team wanting consistently clear honest charts.*

### 5.2 Component interaction

- This completes the Visualization Fundamentals module. The next module covers Matplotlib the foundational Python library for building charts.
- This connects to why data visualization matters choosing the right chart and data storytelling all covered earlier in this module.
- It also connects to every chart-building library covered in the rest of this category applying these principles concretely in code.

### 5.3 Scalability considerations

A documented shared set of visualization best practices scales cleanly across a growing team keeping every chart consistent regardless of who builds it.

### 5.4 Where it fits in production

Production dashboards and reports benefit enormously from consistently applied best practices since a misleading or unclear chart in a widely viewed dashboard has real business consequences.

---

## 6. Examples

### 6.1 Beginner example

Here the same five numbers are drawn twice. The default version keeps the original order and makes the reader compare bar tops by eye. The refined version uses sorted horizontal bars with each value labelled. It also removes the top and right borders and puts the finding in the title.

```python
import matplotlib.pyplot as plt

cities = ["Pune", "Delhi", "Chennai", "Bengaluru", "Mumbai"]
orders = [310, 540, 280, 620, 590]

pairs = sorted(zip(orders, cities))
sorted_orders = [o for o, _ in pairs]
sorted_cities = [c for _, c in pairs]

fig, (before, after) = plt.subplots(1, 2, figsize=(11, 4))
before.bar(cities, orders)
before.set_title("Default")

bars = after.barh(sorted_cities, sorted_orders, color="#2563EB")
after.bar_label(bars, padding=3)
after.set_title("Bengaluru leads daily orders")
after.set_xlabel("Orders per day")
after.spines[["top", "right"]].set_visible(False)
after.tick_params(left=False)
fig.tight_layout()
fig.savefig("before_after.png")
print("Sorted order:", sorted_cities[::-1])

```

```text
Sorted order: ['Bengaluru', 'Mumbai', 'Delhi', 'Pune', 'Chennai']

```

### 6.2 Intermediate example

A bar's length encodes its value so the axis must start at zero. Two teams with 98 and 99.5 percent uptime differ by only 1.5 percent. Starting the axis at 97.5 makes one bar look four times taller than the other.

```python
import matplotlib.pyplot as plt

teams = ["Team A", "Team B"]
uptime = [98.0, 99.5]

fig, (truncated, honest) = plt.subplots(1, 2, figsize=(9, 4))
truncated.bar(teams, uptime)
truncated.set_ylim(97.5, 100)
truncated.set_title("Truncated axis (misleading)")
honest.bar(teams, uptime)
honest.set_ylim(0, 100)
honest.set_title("Zero baseline (honest)")
for ax in (truncated, honest):
    ax.set_ylabel("Uptime (%)")
fig.tight_layout()
fig.savefig("axis_honesty.png")

real_ratio = uptime[1] / uptime[0]
drawn_ratio = (uptime[1] - 97.5) / (uptime[0] - 97.5)
print(f"Real difference: {real_ratio:.3f}x")
print(f"Bar heights on the truncated chart: {drawn_ratio:.1f}x")

```

```text
Real difference: 1.015x
Bar heights on the truncated chart: 4.0x

```

This rule is about bars. A line chart encodes values by position and slope so a line chart of uptime or share prices can use a narrower range as long as the axis labels make that obvious.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company maintains a shared visualization style guide covering color labeling and honesty standards ensuring every chart across its dashboards and reports meets the same reliable bar for clarity and trustworthiness.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small helper that applies these best practices to a bar chart.

```python
import matplotlib.pyplot as plt


def build_clear_chart(categories, values, title, ylabel):
    fig, ax = plt.subplots()
    bars = ax.bar(categories, values, color="#2563EB")
    ax.bar_label(bars, padding=3)
    ax.set_title(title)
    ax.set_ylabel(ylabel)
    ax.set_ylim(0, max(values) * 1.15)
    ax.spines[["top", "right"]].set_visible(False)
    return fig


if __name__ == "__main__":
    fig = build_clear_chart(["North", "South", "West"], [40, 55, 30],
                            "South region leads new signups", "New signups (thousands)")
    fig.savefig("clear_chart.png")
    print("Chart saved as clear_chart.png following clarity and honesty best practices.")

```

```text
Chart saved as clear_chart.png following clarity and honesty best practices.

```

### 7.2 Code explanation

- bar_label writes each value above its bar so the reader does not need to estimate heights against the axis.
- set_ylim starts the axis at zero for honesty and adds 15 percent headroom so the labels fit.
- spines for top and right are hidden because those two borders add clutter without adding information.
- The title states the finding and the y label includes the unit.

### 7.3 Best coding practices

- Start the value axis at zero for bar and area charts. A line chart may use a narrower range when the change matters more than the size but the range must be visible on the axis.
- Remove any chart element that does not directly support understanding the core message.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Matplotlib covered in the next module providing fine-grained control needed to apply these best practices.
- Seaborn covered later in this category offering visually polished defaults that already follow many best practices.

### 8.2 Frameworks

Matplotlib style sheets and rcParams let a team set fonts and colours once and reuse them on every chart. Matplotlib also ships a tableau-colorblind10 style for colour blind friendly colours.

### 8.3 Tools

Colour blindness simulators such as Coblis or the vision deficiency emulation in Chrome DevTools show how a chart looks to readers with colour vision deficiency.

### 8.4 When to use each

Apply these best practices to every chart intended for a real audience scaling the level of formal review to match how widely the chart will be seen.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Following consistent best practices produces charts that communicate clearly and honestly.
- It builds trust with an audience who comes to expect reliable unbiased visualizations.

### 9.2 Drawbacks

- Applying every best practice formally adds a little extra time compared to a quick default chart.
- Some best practices like exact color accessibility standards require ongoing learning to apply well.

### 9.3 Trade-offs

Following visualization best practices trades a small amount of added polish time for genuinely clear honest and trustworthy charts.

### 9.4 Common mistakes

- Leaving a chart's default settings unchanged without considering whether they genuinely communicate clearly.
- Using a truncated or manipulated axis that visually exaggerates a difference beyond what the data actually shows.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice maintains a shared visualization style guide covering clarity honesty and accessibility standards applied consistently.

### 10.2 Optimization techniques

Review a chart's clutter labeling and scale deliberately before considering it finished rather than accepting the first draft.

### 10.3 Performance recommendations

Keep shared charts light. Save static charts as PNG at about 150 dpi for screens or as SVG for crisp line art. Aggregate before plotting instead of drawing more points than the image has pixels.

---

## 11. Real Company Usage

### 11.1 BBC

The BBC data journalism team published bbplot as an open source R package together with a public cookbook. Every chart made with it follows the same BBC style for fonts and colours and layout.

### 11.2 The Economist

In 2019 The Economist published an article reviewing several of its own past charts that were misleading or hard to read and showed corrected versions next to them.

### 11.3 Urban Institute

The Urban Institute publishes its Data Visualization Style Guide openly. It covers colours and fonts and rules for each chart type so every researcher produces consistent charts.

### 11.4 IBM

IBM's Carbon Design System includes public data visualization guidelines and an open source charts library that applies them.

### 11.5 Financial Times

The Financial Times graphics team created the Visual Vocabulary as a free guide to help journalists pick a chart that fits their data.

### 11.6 Matplotlib

Matplotlib 2.0 released in 2017 changed its default colormap from jet to viridis. Viridis changes evenly in brightness and stays readable for the most common forms of colour blindness.

### 11.7 Production architecture

A typical production architecture documents and enforces a shared set of visualization best practices applied consistently across every dashboard and report.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small chart then deliberately refine it according to the best practices covered in this lesson.

### 12.2 Step-by-step implementation

1. Build a simple chart using a library's default settings.
2. Identify at least three things about it that don't follow the clarity honesty or accessibility principles.
3. Refine the chart to address each of those issues.
4. Compare the before and after versions side by side.

### 12.3 Production-ready approach

A production-ready approach documents shared visualization standards reviews every chart against them and refines standards over time based on real feedback.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a chart that technically works but silently misleads viewers because its axis was truncated or manipulated.

### 13.2 Debugging techniques

When a bar chart comparison looks suspiciously dramatic check whether the value axis actually starts at zero. For a line chart check that any narrow axis range is clearly visible on the tick labels.

### 13.3 Monitoring

Monitor whether charts across a dashboard actually follow a team's shared visualization standards catching drift over time.

### 13.4 Logging

Log feedback on chart clarity from real viewers supporting ongoing refinement of visualization standards.

### 13.5 Security

Ensure charts don't inadvertently expose more granular sensitive data than intended even in service of visual clarity.

### 13.6 Cost optimization

A clear honest chart avoids the cost of a misled audience making a wrong decision based on a misleading visualization.

---

## 14. Summary

### 14.1 Key takeaways

- Visualization best practices tie together clarity honesty and accessibility into one practical checklist.
- Every chart deserves deliberate refinement not just a library's default settings.
- A shared documented standard keeps every chart across a team consistently trustworthy.

### 14.2 Important points to remember

- Start bar chart axes at zero and label any narrow range on a line chart clearly.
- Remove clutter that does not support the core message.
- This completes the Visualization Fundamentals module. The next module covers Matplotlib the foundational Python library for building charts.

### 14.3 Quick revision

Visualization best practices tie together clarity honesty and accessibility from throughout this module into one practical checklist for building any chart. This completes the Visualization Fundamentals module. The next module covers Matplotlib the foundational Python library for building charts.

