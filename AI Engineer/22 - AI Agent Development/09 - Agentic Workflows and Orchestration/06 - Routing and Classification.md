# Routing and Classification

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-routing-and-classification

Many workflows begin with one question. What kind of input is this? A complaint about a broken pipe goes to one team and a complaint about a pothole goes to another. The step that answers this question is a classifier. The step that sends the input onward is a router. Together they form the front door of a workflow. If the front door sends work to the wrong room then every later step is wasted.

![A routing workflow. A complaint is split into separate issues. Each issue is classified by an LLM using closed labels. When the label is valid and confident the issue goes to a department queue for water or drainage or roads or lights or garbage. When it is not the issue goes to a help desk person](../images/aad-routing-and-classification/overview.png)

*Every issue gets one label from a fixed list. Anything unclear goes to a person instead of a guess.*

The lesson **Routing Pattern** in **Agent Reasoning Patterns** introduced routing as a reasoning pattern. This lesson treats the router as a workflow step that has to be designed and measured. You will learn how to design the labels and handle messages with two issues. You will also measure a router with a test set and a confusion table.

---

## 1. Understanding Routing in Workflows

These words come up whenever a workflow sorts its inputs.

- **Classifier:** A step that gives an input a label. It can be rules or a small model or an LLM.
- **Router:** The step that sends the input to the handler for its label.
- **Closed label set:** A fixed list of labels. The classifier may only answer with one of them.
- **Fallback route:** Where an input goes when the label is invalid or the confidence is low.
- **Multi issue input:** One message that raises more than one problem and needs more than one route.
- **Labelled test set:** Past inputs with the correct label written by people who know the work.
- **Confusion table:** A count of which true labels were sent to which wrong routes.
- **Recall:** Out of all inputs that truly belong to a route the share that the router sent there.

> 💡 **Think of It Like This**
> 
> Think of the sorting hall at the head post office in Tiruchirappalli. Every letter goes into a bag by its PIN code. The list of bags is fixed and nobody invents a new bag for one letter.
> 
> A letter with a smudged PIN does not go into the nearest bag. It goes to a desk where a clerk reads the full address. Every week an inspector picks some bags and counts how many letters were put in the wrong one.
> 
> **The PIN code bags are the closed list of labels. A clerk's desk is the fallback route. And the inspector's count works like the test set and the confusion table.**

---

## 2. A Real Story: The Complaint That Bounced

Tiruchirappalli has grown fast around its old centre near the Rockfort. Complaints about water and drains and roads reach the city through a phone line and an app and WhatsApp.

### 2.1 The Setup

The grievance cell at the city corporation received about 1,200 complaints a day. Each one had to reach one of five department queues. A developer named Divya Rajendran added an LLM step that read each complaint and wrote the department name.

### 2.2 What Went Wrong

The prompt asked for the department but did not fix the list. The model wrote Water Dept and PWD and Sanitation and many other names. About 6 percent of complaints did not match any queue and sat in a list nobody watched. A complaint about a dark street and uncollected garbage reached only the streetlight team. The garbage stayed for two more weeks.

The worst case came after the monsoon rains. Complaints about rain water standing on roads kept going to the roads team. The roads team sent them to drainage by hand and some went back again. One resident in Thillai Nagar waited nine days. Nobody could say how often this happened because nobody had measured the router.

![Comparison of two routers. The free text router sent 6 percent of complaints to a queue nobody watched and sent two issue complaints to one department and bounced rain water complaints between roads and drainage with nobody knowing the error rate. The measured router used five labels with definitions and split complaints with two issues and sent low confidence ones to a person and ran a 400 complaint test set after every change](../images/aad-routing-and-classification/free-vs-measured.png)

*The model did not change. Knowing where it went wrong let the team fix the definitions instead of guessing.*

### 2.3 Building a Router That Can Be Measured

Divya worked with two engineers from the departments for a week.

> 💡 **Step by Step**
> 
> - The label list was fixed to five departments plus help desk. The model had to return one of them as JSON.
> - Each label got a written definition with a boundary rule. Standing rain water belongs to drainage even when it is on a road.
> - Complaints that named two problems were split into two tickets before classification.
> - Any label outside the list or with confidence below 0.6 went to a person at the help desk.
> - The engineers labelled 400 past complaints by hand. The router was run on them after every prompt change.
> - A confusion table showed which departments were mixed up. The definitions were fixed where the table pointed.

---

## 3. Designing the Label Set

A router is only as good as its list of labels. Most routing errors start with labels that overlap or are never defined.

| Label | Definition | Boundary Rule |
|---|---|---|
| water | Drinking water supply and pressure and pipes | Dirty tap water is water even when it smells of sewage |
| drainage | Drains and sewage and manholes and standing rain water | Water standing on a road is drainage and not roads |
| roads | Potholes and road damage and speed breakers | A road dug up for a pipe goes to the team that dug it |
| streetlight | Lamps and poles and dark streets | Fallen live wires are an emergency and go to the help desk |
| garbage | Collection and bins and dumping | Overflowing bins are garbage and not drainage |

Good label sets share a few habits.

- **Fixed list:** The model picks from the list and cannot invent names.
- **Boundary rules:** Each label says which close cases belong to it and which do not.
- **A safe label:** There is always a help desk or unclear label for inputs that fit nowhere.
- **Few labels per step:** Past about fifteen labels split routing into two stages. First the broad group and then the exact team.

> **Golden Rule**
> 
> Write a boundary rule for every pair of labels that people themselves mix up. If the staff argue about a case the router will get it wrong too.

---

## 4. Structured Output and the Fallback

The classifier should return JSON with a label and a confidence. Most model APIs now offer structured output where a JSON schema can declare the label field as an enum of the allowed routes. That stops invented names at the source. Code still checks the result before anything is routed because a schema cannot judge whether the label is right.

- **Validate the label:** Anything outside the closed list goes to the fallback route.
- **Use a confidence threshold:** Below the threshold the input goes to a person.
- **Tune the threshold on data:** A confidence written by the model is not a true probability. Pick the threshold by checking the test set at different values.
- **Other signs of doubt:** Two votes that disagree as in **Parallel Workflow Pattern** are often a better signal than one number.

Splitting comes before classification. A complaint about a dark street and uncollected garbage becomes two tickets. Each ticket keeps a link to the original message so both teams can see the full complaint.

---

## 5. Measuring the Router

A router that has never been measured is a guess. Measurement turns it into something you can improve.

![A measurement loop. A labelled test set is run through the router. The results go into a confusion table with recall per route. The team fixes definitions and examples and runs the router again](../images/aad-routing-and-classification/measure-loop.png)

*Run the test set after every change. The confusion table tells you which definition to fix next.*

Each part of the loop has a job.

- **Labelled test set:** A few hundred real inputs with labels from people who do the work. Include the hard cases on purpose.
- **Confusion table:** Shows which true routes are sent where. Drainage sent to roads was the biggest cell in the story.
- **Recall per route:** A low number for one route shows exactly which definition needs work.
- **Cost of each mistake:** Not every mistake costs the same. A broken live wire sent to garbage is far worse than a pothole sent to drainage.
- **Route mix over time:** Watch the share of each route every week. A sudden change often means the inputs or the classifier have shifted.

---

## 6. Build and Measure a Router in Python

This example routes ten real style complaints. It splits complaints that raise two issues and validates each label. Low confidence goes to the help desk. It then scores the router against the correct labels and prints a confusion table and recall per route.

### 6.1 The Full Code

The code needs only Python 3.9 or newer. The classifier is a scripted stand in for an LLM so it runs without an API key.

```python
import json
import re
from collections import Counter

ROUTES = {
    "water": ["water supply", "tap", "pipe", "low pressure"],
    "drainage": ["drain", "sewage", "manhole", "overflow"],
    "roads": ["pothole", "road", "speed breaker"],
    "streetlight": ["street light", "lamp"],
    "garbage": ["garbage", "waste", "bin"],
}
FALLBACK = "help_desk"
MIN_CONFIDENCE = 0.6

TEST_SET = [
    ("No water supply in Srirangam ward 3 since Monday", ["water"]),
    ("Rain water standing on the road for three days near Thillai Nagar", ["drainage"]),
    ("Street light not working near Rockfort and garbage not collected for a week", ["streetlight", "garbage"]),
    ("Big pothole near the Central bus stand", ["roads"]),
    ("Sewage overflow from the manhole in front of the school", ["drainage"]),
    ("Garbage bin overflowing at the Gandhi Market", ["garbage"]),
    ("Low pressure in the tap every morning", ["water"]),
    ("Something is wrong near the bus stand", [FALLBACK]),
    ("Dirty water from the tap smells like sewage", ["water"]),
    ("Drain water entering houses after the road was dug up", ["drainage"]),
]


def llm_classify(clause):
    text = clause.lower()
    hits = {r: sum(k in text for k in words) for r, words in ROUTES.items()}
    ranked = sorted(hits.items(), key=lambda x: -x[1])
    (best, top), (_, second) = ranked[0], ranked[1]
    if top == 0:
        return json.dumps({"route": "unclear", "confidence": 0.2})
    confidence = 0.5 if top == second else min(0.95, 0.6 + 0.15 * (top - second))
    return json.dumps({"route": best, "confidence": round(confidence, 2)})


def route(message):
    tickets = []
    for clause in re.split(r" and (?=\w+ not )", message):
        raw = json.loads(llm_classify(clause))
        label, conf = raw.get("route"), raw.get("confidence", 0)
        if label not in ROUTES or conf < MIN_CONFIDENCE:
            label = FALLBACK
        tickets.append((label, conf))
    return tickets


confusion = Counter()
right = wrong = desk = 0
for message, gold in TEST_SET:
    tickets = route(message)
    got = [t[0] for t in tickets]
    if got == gold:
        mark, right = "ok", right + 1
    elif got == [FALLBACK]:
        mark, desk = "to people", desk + 1
    else:
        mark, wrong = "WRONG", wrong + 1
        for g, p in zip(gold, got):
            confusion[(g, p)] += 1
    shown = " + ".join(f"{label} {conf}" for label, conf in tickets)
    print(f"  {mark:<9} {shown:<34} {message}")

print()
print(f"right route {right}   wrong route {wrong}   sent to the help desk {desk}   of {len(TEST_SET)}")
print()
print("Mistakes by true route")
for (g, p), n in confusion.items():
    print(f"  true {g} sent to {p}: {n}")
print()
print("Recall per route")
for r in ROUTES:
    total = sum(r in gold for _, gold in TEST_SET)
    hit = sum(r in gold and r in [t[0] for t in route(m)] for m, gold in TEST_SET)
    print(f"  {r:<12} {hit} of {total}")
```

### 6.2 What You Will See

Save the file as `complaint_router.py` and run `python complaint_router.py`.

```text
  ok        water 0.75                         No water supply in Srirangam ward 3 since Monday
  WRONG     roads 0.75                         Rain water standing on the road for three days near Thillai Nagar
  ok        streetlight 0.75 + garbage 0.75    Street light not working near Rockfort and garbage not collected for a week
  ok        roads 0.75                         Big pothole near the Central bus stand
  ok        drainage 0.95                      Sewage overflow from the manhole in front of the school
  ok        garbage 0.75                       Garbage bin overflowing at the Gandhi Market
  ok        water 0.9                          Low pressure in the tap every morning
  ok        help_desk 0.2                      Something is wrong near the bus stand
  to people help_desk 0.5                      Dirty water from the tap smells like sewage
  to people help_desk 0.5                      Drain water entering houses after the road was dug up

right route 7   wrong route 1   sent to the help desk 2   of 10

Mistakes by true route
  true drainage sent to roads: 1

Recall per route
  water        2 of 3
  drainage     1 of 3
  roads        1 of 1
  streetlight  1 of 1
  garbage      2 of 2
```

### 6.3 How the Code Works

1. **ROUTES.** The five allowed routes with the words that the stand in model searches.
2. **llm_classify.** Returns JSON with one label and a confidence. A tie gives 0.5 and no match gives the label unclear.
3. **route.** Splits a complaint that raises two issues. It then validates each label against the list and the threshold. Anything that fails becomes help_desk.
4. **TEST_SET.** Ten complaints with the correct routes as staff would label them.
5. **The scoring loop.** Counts right and wrong and help desk results. Wrong ones go into the confusion counter.
6. **Recall per route.** Shows drainage at 1 of 3. That is the route whose definition needs work first.

Look at the rain water complaint. The router sent it to roads with a confidence of 0.75. A high confidence did not make it right. Only the test set showed the mistake.

### 6.4 Try These Changes Yourself

1. Add the phrase rain water to the drainage words and run the test set again.
2. Lower `MIN_CONFIDENCE` to 0.5 and see what happens to the two help desk complaints.
3. Add three more test complaints about drains and check whether the drainage recall holds up.

---

## 7. Common Mistakes

Routers fail quietly because a wrong route still looks like a normal result.

### 7.1 Mistakes Teams Make

- Letting the model write any label instead of choosing from a fixed list.
- Sending a two issue message to one route and losing the second issue.
- Trusting the model's confidence without checking it against labelled data.
- Having no fallback route so unclear inputs are forced into the nearest label.
- Measuring only overall accuracy and missing one route with poor recall.
- Changing the prompt without running the test set again.

> **Golden Rule**
> 
> Never change a router prompt without running the labelled test set before and after. A fix for one route often breaks another.

---

## 8. Interview Questions

These questions check whether you can build a router that can be trusted.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why use a closed label set? | So every output matches a real route and nothing lands in an unknown queue. |
| What is a boundary rule? | A line in a label definition that settles a case close to another label. |
| What should happen to a low confidence label? | It goes to a fallback route such as a person. |
| Is the model's confidence a probability? | No. Set the threshold by testing it on labelled data. |
| What does a confusion table show? | Which true labels were sent to which wrong routes and how often. |
| How do you handle a message with two issues? | Split it into two tickets and route each one with a link to the original. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The router is the front door of a workflow and its mistakes waste every later step.
- Give the classifier a fixed list of labels with definitions and boundary rules.
- Validate every label and send low confidence inputs to a person.
- Split messages with two issues before routing them.
- Measure the router with a labelled test set and a confusion table after every change.

### 9.2 What Comes Next

Some jobs are too large for one handler. The next lesson **Orchestrator-Worker Pattern** shows how a planner splits a job into parts and hands them to workers.

