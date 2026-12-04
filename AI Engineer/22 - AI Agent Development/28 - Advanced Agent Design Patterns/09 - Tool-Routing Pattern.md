# Tool-Routing Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-routing-pattern

An agent with three tools rarely picks the wrong one. An agent with forty tools often does. Every tool description goes into the prompt so the prompt grows long and costly. Similar names such as booking_create and booking_lookup confuse the model. A guest who says find my booking may end up with a new booking. **The tool routing pattern** adds a step before the model chooses. The request is matched against a catalogue of tool descriptions. Only the few best matches are shown to the model. The model then picks one from a short list. The catalogue itself is written with care so names are distinct and descriptions use the words users actually say.

![A guest request is used to search the tool catalogue. A shortlist of three tools is made. The model picks one of three. The chosen tool is called](../images/aad-tool-routing-pattern/overview.png)

*Shrink the choice before the model chooses.*

This lesson covers how to build a tool catalogue and how to shortlist tools. It also covers how to measure tool choice. A Python example then routes ten guest requests to sixteen homestay tools with and without a shortlist.

---

## 1. Understanding Tool Routing

These words describe choosing among many tools.

- **Tool catalogue:** The full list of tools with names and descriptions.
- **Shortlist:** The few tools shown to the model for one request.
- **Tool retrieval:** Finding the best matching tools for a request.
- **Top k:** How many tools go on the shortlist.
- **Tool selection accuracy:** The share of requests where the correct tool is picked.
- **Look alike tools:** Tools with similar names that are easy to confuse.

> 💡 **Think of It Like This**
> 
> Think of the reception at a homestay in Ranikhet with a big cupboard of forms. Booking forms and cancellation forms and taxi slips and meal slips and complaint forms.
> 
> A new helper handed the whole cupboard grabs the first form with booking on it. The owner instead keeps a list that says which three forms fit each kind of request. Now the helper looks at those three only.
> 
> **The cupboard is the tool catalogue. The owner's list makes the shortlist. Picking from three is the final choice.**

---

## 2. A Real Story: Find Became Create

Ranikhet is a hill cantonment town in Almora district of Uttarakhand. Its pine forests and golf course and views of the Himalaya draw many visitors.

### 2.1 The Setup

A network of homestays in Ranikhet ran a chat agent for guests. It had sixteen tools for bookings and refunds and taxis and meals and bills. Coordinator Deepak Bisht wanted guests served at any hour. Developer Pooja Joshi put every tool description in the prompt of every call.

### 2.2 What Went Wrong

A guest wrote find my booking under the name Bisht. The model called booking_create and made a second booking for the same dates. Other guests asking for dinner got a room availability answer.

One family was charged twice before staff noticed. Each message also carried nearly two thousand tokens of tool descriptions.

![Sixteen tools were in every prompt. The model skimmed tool names. Find my booking called the create tool. There was a duplicate booking and a double charge](../images/aad-tool-routing-pattern/wrong.png)

*A long tool list led to look alike mistakes.*

### 2.3 Shortlisting Tools

Pooja added a routing step before the model chose.

> 💡 **Step by Step**
> 
> - Every tool description was rewritten with words guests use.
> - Each request was matched against the descriptions and names.
> - The top three matches formed the shortlist.
> - The model saw only those three tools.
> - Wrong picks found in logs led to better descriptions.
> - Tool choice was measured on a fixed set of requests each week.

---

## 3. Building the Catalogue

Routing is only as good as the catalogue it searches.

![A tool catalogue has clear distinct names and descriptions with user words and groups and tags and example requests](../images/aad-tool-routing-pattern/catalogue.png)

*Good descriptions make good matches.*

| Weak Description | Better Description |
|---|---|
| Refund API | Where is my refund money after a cancelled stay |
| Booking tool | Find a booking by guest name or booking id |
| Taxi | Book a taxi from Kathgodam station or Haldwani |
| Food | Order meals to the room from the kitchen |

> **Golden Rule**
> 
> Write tool descriptions in the words users say. A description that matches how guests ask is worth more than any clever routing code.

---

## 4. Ways to Shortlist

Several methods can pick the top few tools.

| Method | How | Good For |
|---|---|---|
| Word match | Overlap of words with descriptions | Small catalogues |
| Embedding search | Nearest descriptions by meaning | Large catalogues |
| Groups first | Pick a group then tools inside it | Many related tools |
| Router model | A small model names the group | Free text requests |

Whatever the method the shortlist reaches the model the same way. Only the schemas of the shortlisted tools go in the `tools` list of the model call. The rest of the catalogue is never sent. Keep an escape route for a bad shortlist. A small extra tool such as `none_of_these` lets the model say no tool fits. The router then retries with a larger k or hands the request to a person. Some model providers now offer a built in tool search where most tools are marked to load only when searched. The idea is the same as this lesson.

---

## 5. Measuring Tool Choice

Tool routing must be tested like any other part.

- **Labelled requests:** A fixed set of requests with the right tool.
- **Shortlist recall:** The share of requests whose correct tool makes the top k.
- **Final accuracy:** The share of requests that end with the correct call.
- **Look alike pairs:** Track confusions between similar tools.
- **Cost:** Tokens spent on tool descriptions per call.

---

## 6. Tool Routing in Python

This example has sixteen homestay tools and ten labelled guest requests. The flat picker stands in for a model facing the full list. It skims tool names and takes the best name match. The routed picker scores each tool on words in its name and description. It keeps the top three and picks the best of those. A final pass improves one weak description and measures again.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Word matching stands in for an embedding search and token counts are rough.

```python
import re

TOOLS = {
    "booking_create": "create a new room booking for guest dates",
    "booking_cancel": "cancel an existing room booking and start refund",
    "booking_lookup": "find a booking by guest name or booking id",
    "room_availability": "check which rooms are free on given dates",
    "price_quote": "give the price for a room and dates with taxes",
    "refund_status": "check the status of a refund already started",
    "taxi_book": "book a taxi from kathgodam station or haldwani",
    "taxi_fare": "estimate taxi fare between two places",
    "weather_today": "weather forecast for ranikhet today and tomorrow",
    "trek_info": "routes and timings for treks like chaubatia and jhoola devi",
    "meal_order": "order meals to the room from the kitchen",
    "meal_menu": "show the kitchen menu with prices",
    "invoice_send": "email the bill or invoice to the guest",
    "complaint_file": "record a complaint about room or service",
    "wifi_help": "help with wifi password or slow internet",
    "checkout_time": "late checkout request and checkout rules",
}
TOKENS_PER_TOOL = 120

REQUESTS = [
    ("Is any room free from 12 to 14 December", "room_availability"),
    ("Please cancel my booking HB-221", "booking_cancel"),
    ("Where is my refund for the cancelled stay", "refund_status"),
    ("Book a taxi from Kathgodam station on Friday", "taxi_book"),
    ("How much is the taxi fare to Almora", "taxi_fare"),
    ("Send me the invoice for my stay", "invoice_send"),
    ("What time is checkout and can I leave late", "checkout_time"),
    ("Show me the menu", "meal_menu"),
    ("Can I order dinner to room 4", "meal_order"),
    ("Find my booking under the name Bisht", "booking_lookup"),
]

STOP = {"a", "an", "the", "is", "to", "for", "my", "me", "i", "can", "on", "of", "or", "and", "any", "from", "under", "what", "how", "much", "where", "please", "show", "in"}


def words(text):
    return {w for w in re.findall(r"[a-z]+", text.lower()) if w not in STOP}


def flat_pick(request):
    w = words(request)
    return max(TOOLS, key=lambda n: len(w & set(n.split("_"))))


def shortlist(request, k=3):
    w = words(request)
    scored = sorted(TOOLS, key=lambda n: (-len(w & (words(TOOLS[n]) | set(n.split("_")))), n))
    return scored[:k]


def routed_pick(request):
    cands = shortlist(request)
    w = words(request)
    return max(cands, key=lambda n: len(w & (words(TOOLS[n]) | set(n.split("_"))))), cands


def score_all():
    return sum(routed_pick(req)[0] == want for req, want in REQUESTS)


def main():
    flat_ok = routed_ok = 0
    for req, want in REQUESTS:
        f = flat_pick(req)
        r, cands = routed_pick(req)
        flat_ok += f == want
        routed_ok += r == want
        print(f"{req:<44} flat {f:<17} routed {r:<17} {'ok' if r == want else 'WRONG'}")
    n = len(REQUESTS)
    print()
    print(f"flat: model sees {len(TOOLS)} tools  about {len(TOOLS) * TOKENS_PER_TOOL} tokens  correct {flat_ok}/{n}")
    print(f"routed: model sees 3 tools  about {3 * TOKENS_PER_TOOL} tokens  correct {routed_ok}/{n}")
    TOOLS["refund_status"] = "where is my refund money after a cancelled stay and refund status"
    print(f"routed after a clearer refund_status description: correct {score_all()}/{n}")


main()
```

### 6.2 What You Will See

Save the file as tool_routing.py and run `python tool_routing.py`.

```text
Is any room free from 12 to 14 December      flat room_availability routed room_availability ok
Please cancel my booking HB-221              flat booking_cancel    routed booking_cancel    ok
Where is my refund for the cancelled stay    flat refund_status     routed booking_cancel    WRONG
Book a taxi from Kathgodam station on Friday flat taxi_book         routed taxi_book         ok
How much is the taxi fare to Almora          flat taxi_fare         routed taxi_fare         ok
Send me the invoice for my stay              flat invoice_send      routed invoice_send      ok
What time is checkout and can I leave late   flat checkout_time     routed checkout_time     ok
Show me the menu                             flat meal_menu         routed meal_menu         ok
Can I order dinner to room 4                 flat room_availability routed meal_order        ok
Find my booking under the name Bisht         flat booking_create    routed booking_lookup    ok

flat: model sees 16 tools  about 1920 tokens  correct 8/10
routed: model sees 3 tools  about 360 tokens  correct 9/10
routed after a clearer refund_status description: correct 10/10
```

### 6.3 How the Code Works

1. **TOOLS.** The catalogue of sixteen tools with descriptions.
2. **words.** Turns text into useful lowercase words without filler.
3. **flat_pick.** Matches only tool names as a skimming model would.
4. **shortlist.** Ranks tools by words shared with name and description and keeps three.
5. **routed_pick.** Picks the best tool from the shortlist.

Look at the flat picks. Find my booking went to booking_create and order dinner went to room_availability. The routed picker got both right while showing three tools instead of sixteen. It still sent the refund question to booking_cancel because cancelled matched cancel. One clearer description for refund_status brought it to ten out of ten.

### 6.4 Try These Changes Yourself

1. Set the shortlist to one tool and count mistakes.
2. Add a booking_modify tool and see which requests it steals.
3. Print whether the right tool was in the shortlist for each request.

---

## 7. Common Mistakes

These mistakes make tool choice worse as tools grow.

### 7.1 Mistakes Teams Make

- Putting every tool in every prompt.
- Look alike names with thin descriptions.
- Descriptions in developer words and not user words.
- A shortlist so small the right tool is often missing.
- No labelled set to measure tool choice.
- Fixing routing code when the description is the real problem.

> **Golden Rule**
> 
> Measure whether the right tool is in the shortlist. If it is missing the model never had a chance to pick it.

---

## 8. Interview Questions

These questions check whether you understand tool routing.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why do many tools cause mistakes? | Long prompts and look alike names confuse the model. |
| What is a shortlist? | The few best matching tools shown for one request. |
| How can tools be shortlisted? | Word match or embedding search or groups first. |
| What makes a good tool description? | Clear distinct wording that uses user words. |
| What is shortlist recall? | How often the right tool is in the top k. |
| What else improves with routing? | Fewer tokens per call. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Shortlist tools before the model picks.
- Write descriptions in user words.
- Keep names distinct.
- Measure recall and accuracy.
- Fix descriptions from wrong picks.

### 9.2 What Comes Next

Large jobs may need managers of managers. The next lesson **Hierarchical Agent Pattern** covers agents arranged in levels.

