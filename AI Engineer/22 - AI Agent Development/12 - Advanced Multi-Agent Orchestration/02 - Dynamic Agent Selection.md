# Dynamic Agent Selection

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-dynamic-agent-selection

A supervisor with three workers can list them all in its prompt. A system with twenty or fifty agents cannot. The list becomes long and the descriptions start to look alike. Some agents are down for maintenance. Others are only for certain users. **Dynamic agent selection** chooses which agent handles a request while the system runs. It matches the request against short agent cards and drops agents that are unhealthy or not allowed. It picks the best remaining match only if the match is strong enough. When nothing fits it falls back to a safe default instead of guessing.

![A question is matched against agent cards. The matches are filtered by health and permission. If the best score is above a threshold the best agent handles it. If not a general agent replies and books a callback](../images/aad-dynamic-agent-selection/overview.png)

*Match then filter then check the score. A weak match goes to the fallback.*

This lesson covers agent cards and the ways to score a match. It then covers filters and thresholds and learning from outcomes. A Python example then routes four questions for a growers cooperative with a fixed route and with dynamic selection.

---

## 1. Understanding Dynamic Selection

These words describe how a system chooses among many agents.

- **Agent pool:** All the agents a system can send work to.
- **Agent card:** A short record of what an agent does and its users and whether it is healthy.
- **Match score:** How well a request fits an agent's card.
- **Health check:** A test that the agent is running and answering.
- **Permission filter:** A rule that drops agents the user may not use.
- **Threshold:** The lowest score that counts as a real match.
- **Fallback:** What happens when no agent passes such as a general reply and a callback.

> 💡 **Think of It Like This**
> 
> Think of a broker at the flower market near Nagercoil. A buyer asks for 20 kg of jasmine. The broker knows each seller and what they grow. He checks who has jasmine today and skips the ones who only sell to wholesale buyers.
> 
> If nobody has enough jasmine he does not send the buyer to a rose seller. He notes the buyer's number and calls back when a load arrives.
> 
> **Knowing each seller is the agent card. Checking who has jasmine today is the health check and skipping wholesale only sellers is the permission filter. The callback is the fallback.**

---

## 2. A Real Story: The Claim Nobody Received

Nagercoil lies in Kanyakumari district where many families grow rubber and coconut. Strong winds before the monsoon can bring down whole rows of trees.

### 2.1 The Setup

A growers cooperative in Nagercoil ran a helpline with six agents for prices and disease and insurance and loans and weather. Secretary Murugan Pillai wanted every question routed to the right desk. Developer Anitha Jebakumar used a fixed route. The best keyword match always won.

### 2.2 What Went Wrong

After a night of strong wind many farmers wrote about fallen coconut trees and crop insurance claims. The insurance agent was down for an update that day. The fixed route kept sending claims to it and every call failed with a short sorry message. Nobody logged a callback.

Crop loss from such events had to be reported within 72 hours. Several farmers missed that window. In the same week a visitor who was not a member asked about loans and got the cooperative's member loan rates.

![A crop insurance claim follows a fixed route to the insurance agent. The agent is down and the call fails so the 72 hour window is missed](../images/aad-dynamic-agent-selection/failed-claim.png)

*The route was right on paper. The agent at the end of it was not available.*

### 2.3 Choosing Agents at Run Time

Anitha replaced the fixed route with dynamic selection.

> 💡 **Step by Step**
> 
> - Each agent got a card with its skills and examples and a members only flag.
> - A health check ran every minute and marked agents up or down on their cards.
> - Each question was scored against all cards and the strongest matches were kept.
> - Agents that were down or not allowed for the user were skipped.
> - If no agent passed the threshold a general agent replied and booked a callback.

---

## 3. Matching a Request to Agents

Selection starts with a good description of each agent and a way to score requests against it.

![An agent card holds skills and examples and health status and who may use it and cost and speed](../images/aad-dynamic-agent-selection/agent-card.png)

*A card is short. It holds what selection needs and nothing more.*

| Scoring Method | How It Works | Good For |
|---|---|---|
| Keywords | Count words shared with the card | Small pools with clear words |
| Embeddings | Compare the meaning of the request and the card | Large pools and varied wording |
| Router model | A small model reads the cards and picks one | Requests that need some judgement |

This is the same idea as choosing tools from a long list. Cards play the part of tool descriptions. Keep a shortlist of the top few matches so filters have something to fall back on. The A2A (Agent2Agent) protocol uses the same name for a JSON document each agent publishes with its skills and endpoint. Cards you write today map well onto that standard later.

Word matching breaks when a farmer writes "trees fell down so how do I claim" without the word insurance. Embeddings compare meaning instead. The sketch below encodes each card once at startup and scores every question by cosine similarity. It uses the small all-MiniLM-L6-v2 model from sentence-transformers. It runs on a laptop CPU.

```python
from sentence_transformers import SentenceTransformer, util

CARDS = {
    "rubber_price": "Today's market rate for rubber sheets of RSS grades",
    "crop_insurance": "File or track a crop insurance claim after wind or flood loss",
    "weather": "Rain and wind forecast and cyclone alerts for the district",
}
THRESHOLD = 0.35

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")
names = list(CARDS)
card_vectors = model.encode([CARDS[n] for n in names], normalize_embeddings=True)


def shortlist(question, k=3):
    q = model.encode(question, normalize_embeddings=True)
    scores = util.cos_sim(q, card_vectors)[0].tolist()
    ranked = sorted(zip(scores, names), reverse=True)[:k]
    return [(name, round(score, 2)) for score, name in ranked if score >= THRESHOLD]


print(shortlist("My coconut trees fell down last night. How do I claim?"))
print(shortlist("Hello there"))
```

It prints `[('crop_insurance', 0.4)]` for the claim and an empty list for the greeting. Cosine scores depend on the model. Pick the threshold by scoring a few hundred real past questions and checking where wrong matches start. Do not copy a number from another system.

---

## 4. Filters and Thresholds

A strong match is useless if the agent cannot or may not take the request.

- **Health:** Skip agents that failed their last health check.
- **Permission:** Skip agents the user is not allowed to reach.
- **Cost and speed:** Prefer a cheaper or faster agent when two match equally well.
- **Threshold:** Treat a weak best match as no match.
- **Fallback:** Reply with a general agent and record what the user needed so a person can follow up.

> **Golden Rule**
> 
> Never route to an agent you have not confirmed is healthy and allowed. A failed call should land on a fallback and never on the user.

---

## 5. Learning From Outcomes

Selection improves when you watch what happens after each choice.

- **Record the choice:** Log the request and the chosen agent and its score.
- **Record the result:** Note whether the user was helped or asked again.
- **Fix weak cards:** Requests that keep falling back point to a card that needs better examples.
- **Watch for drift:** A new kind of request may need a new agent or a wider card.

---

## 6. Select Agents in Python

This example routes four questions through a fixed route and through dynamic selection. One question needs a down agent and one comes from a visitor. The last is a greeting that fits no agent. Scoring uses shared words so the run needs no API key.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

THRESHOLD = 2
STOP = {"a", "an", "the", "for", "of", "to", "my", "is", "what", "i", "on", "in", "today", "and", "how", "do", "can", "get", "new"}

AGENTS = {
    "rubber_price": {"about": "rubber sheet price RSS grade market rate", "up": True, "members_only": False},
    "coconut_price": {"about": "coconut copra price market rate", "up": True, "members_only": False},
    "crop_insurance": {"about": "crop insurance claim loss coconut rubber banana", "up": False, "members_only": False},
    "crop_disease": {"about": "leaf disease spray pest coconut rubber", "up": True, "members_only": False},
    "member_loan": {"about": "loan tapping knife equipment repay member", "up": True, "members_only": True},
    "weather": {"about": "rain forecast wind cyclone", "up": True, "members_only": False},
}

QUESTIONS = [
    ("What is the rubber sheet price today?", "member"),
    ("Coconut trees fell in the wind and I want to file a crop insurance claim", "member"),
    ("Can I get a loan for a new tapping knife?", "visitor"),
    ("Hello there", "member"),
]


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def static_pick(question):
    return max(AGENTS, key=lambda a: len(words(question) & words(AGENTS[a]["about"])))


def dynamic_pick(question, user):
    scored = sorted(((len(words(question) & words(a["about"])), name) for name, a in AGENTS.items()), reverse=True)
    notes = []
    for score, name in scored:
        agent = AGENTS[name]
        if score < THRESHOLD:
            break
        if not agent["up"]:
            notes.append(f"{name} is down")
            continue
        if agent["members_only"] and user != "member":
            notes.append(f"{name} is for members only")
            continue
        return name, score, notes
    return None, 0, notes


for question, user in QUESTIONS:
    print(f"Q ({user}): {question}")
    pick = static_pick(question)
    problem = ""
    if not AGENTS[pick]["up"]:
        problem = "  but it is down so the call fails"
    elif AGENTS[pick]["members_only"] and user != "member":
        problem = "  but a visitor gets member loan details"
    print(f"  static pick   {pick}{problem}")
    name, score, notes = dynamic_pick(question, user)
    for n in notes:
        print(f"  skipped       {n}")
    if name:
        print(f"  dynamic pick  {name} (score {score})")
    else:
        print("  dynamic pick  no healthy agent fits so the general agent replies and logs a callback")
    print()
```

### 6.2 What You Will See

Save the file as grower_router.py and run `python grower_router.py`.

```text
Q (member): What is the rubber sheet price today?
  static pick   rubber_price
  dynamic pick  rubber_price (score 3)

Q (member): Coconut trees fell in the wind and I want to file a crop insurance claim
  static pick   crop_insurance  but it is down so the call fails
  skipped       crop_insurance is down
  dynamic pick  no healthy agent fits so the general agent replies and logs a callback

Q (visitor): Can I get a loan for a new tapping knife?
  static pick   member_loan  but a visitor gets member loan details
  skipped       member_loan is for members only
  dynamic pick  no healthy agent fits so the general agent replies and logs a callback

Q (member): Hello there
  static pick   rubber_price
  dynamic pick  no healthy agent fits so the general agent replies and logs a callback
```

### 6.3 How the Code Works

1. **AGENTS.** Six agent cards with a description and a health flag and a members only flag.
2. **static_pick.** The fixed route. It takes the best word match and ignores health and permission.
3. **dynamic_pick.** Sorts agents by score and skips down agents and agents the user may not use. It stops below THRESHOLD.
4. **The loop.** Prints both picks and any agents skipped.

Look at the insurance claim. The fixed route sent it to a down agent so the call failed. Dynamic selection skipped that agent and handed the farmer to the general agent with a callback. The greeting shows the threshold at work. A greeting fits no card so nothing weak is chosen.

### 6.4 Try These Changes Yourself

1. Set crop_insurance back up and see the claim go to it.
2. Change the visitor to a member and see the loan agent chosen.
3. Add an agent for banana prices and ask about banana rates.

---

## 7. Common Mistakes

Selection mistakes send users to the wrong place or to nowhere.

### 7.1 Mistakes Teams Make

- Putting every agent in one long supervisor prompt.
- Routing to agents without checking their health.
- Ignoring who the user is when choosing an agent.
- Accepting the best match however weak it is.
- Failing with a short sorry message and no follow up.
- Never looking at which requests fall back.

> **Golden Rule**
> 
> Give every fallback a follow up. A callback turns a failed route into a delay instead of a loss.

---

## 8. Interview Questions

These questions check whether you can choose agents at run time.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is dynamic agent selection? | Choosing which agent handles a request while the system runs. |
| What is an agent card? | A short record of an agent's skills and health and allowed users. |
| How can a request be scored? | With keywords or embeddings or a small router model. |
| Why use a threshold? | So a weak best match is treated as no match. |
| What should filters check? | Health and permission and sometimes cost and speed. |
| What should a fallback do? | Reply safely and record the need for follow up. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Describe each agent with a short card.
- Score requests and keep a shortlist.
- Filter by health and permission.
- Treat weak matches as no match.
- Fall back safely and learn from what falls back.

### 9.2 What Comes Next

Choosing an agent is half the work. The next lesson **Delegating Tasks to Specialized Agents** covers sending it a task it can finish well.

