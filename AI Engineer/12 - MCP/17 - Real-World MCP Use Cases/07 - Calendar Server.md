# Calendar Server

*AI Engineer › MCP › Real-World MCP Use Cases* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/calendar-server

The previous lesson covered the Gmail server: an MCP server wrapping Gmail so an agent can search read and draft email on a user's behalf. This lesson covers the Calendar server: an MCP server that wraps a calendar service so an agent can check availability read events and schedule meetings.

![An AI agent using a calendar MCP server to check availability list events and create events through scoped access](../images/calendar-server/1785840044116-765866206.png)

*This is exactly what a Calendar server does: it stands between the agent and a real calendar exposing only a small set of controlled tools.*

---

## 1. Introduction

### 1.1 What is it?

A Calendar server is an MCP server that wraps a calendar service such as Google Calendar and exposes tools like check_availability list_events and create_event. An agent can then manage a real calendar through a small well-defined interface. The server holds the user's OAuth token and calls the calendar API with it for every request.

### 1.2 Why does it exist?

Scheduling looks simple but the details are messy: time zones and daylight saving changes recurring events that expand into many instances all day events and several people's calendars that must be compared. Language models are also unreliable at date arithmetic. A Calendar server does this work in code and hands the agent simple answers such as a list of free slots.

### 1.3 Why should you learn it?

Scheduling is one of the most requested assistant capabilities so wrapping a calendar safely behind MCP tools is a widely useful pattern. It also teaches an important design idea: give the agent the smallest piece of data it needs. To find a free slot the agent needs busy times not the titles and notes of every private meeting.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A busy executive's assistant does not have permission to rewrite the executive's whole calendar. They can only check free time and add specific meetings. A Calendar server gives an agent that same limited purposeful access.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An agent asked to schedule a meeting needs to know which times are actually free without seeing every private detail of every other event. A Calendar server solves this by exposing availability (busy and free blocks) without exposing event titles descriptions or attendees.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Gmail server in the previous lesson showed how MCP wraps a communication tool. The Calendar server extends the same pattern to scheduling which is another everyday task an assistant is expected to handle and the two are often used together: book a slot then email a confirmation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Event | A single scheduled item on a calendar with a start time and an end time |
| Availability | The set of time slots not already blocked by existing events |
| Free/busy query | An API call that returns only busy time blocks for one or more calendars without any event details. In Google Calendar this is freebusy.query |
| Recurring event | A single definition that repeats on a schedule like every Monday. It is stored as a recurrence rule (RRULE) and expanded into individual instances |
| RFC 3339 time | The timestamp format calendar APIs use such as 2026-12-01T14:00:00+05:30 where the offset makes the moment unambiguous |
| Calendar scopes | OAuth permissions such as calendar.freebusy calendar.events.readonly calendar.events and full calendar access that limit what the server can do |

### 3.2 Fundamental principles

An agent that reads a calendar directly must parse time zones recurring rules and overlapping events itself. An agent using a Calendar server just asks for available slots and gets a clean answer. Two principles follow. First every time the server accepts or returns must carry an explicit UTC offset. Second the server should use the narrowest data source for each job: a free/busy query for availability and full event reads only when the user actually asks about an event.

![Raw calendar API access with full credentials compared with calendar-server access using a scoped OAuth token](../images/calendar-server/1785840046102-550274566.png)

*This comparison shows exactly why the wrapper matters: it narrows what the agent can do down to a scoped auditable set of actions.*

### 3.3 Important components

- The Calendar server itself exposing tools like check_availability list_events and create_event.
- The OAuth token store holding each user's tokens so the server can act on that user's calendar.
- The calendar API (for Google Calendar the freebusy and events resources) which actually stores events.
- A slot finder in code that turns busy blocks into free slots so the model never does date arithmetic itself.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The user connects their calendar account and grants a scoped OAuth permission.
> - The agent calls check_availability for a proposed time window.
> - calendar-server reads existing events and computes which slots are actually free.
> - Once a free slot is confirmed the agent calls create_event to book the meeting.

### 4.2 Internal processing

When an agent calls create_event the server first checks that the end is after the start and that both times have offsets. A careful server also runs a free/busy query for the requested window and refuses or warns on a clash before calling events.insert. With sendUpdates set to all Google Calendar emails invitations to the attendees.

![An agent calling create_event the server checking for conflicts and calling the Calendar API then returning a result](../images/calendar-server/1785840047943-575510246.png)

*This is how one booking request moves through the Calendar server from agent request to a real event being created.*

### 4.3 Data flow

Checking availability means asking the API for every busy block that overlaps the requested window. For several people the server sends all their calendar ids in one free/busy query merges the busy blocks and then walks through the window collecting gaps that are at least as long as the meeting. Free/busy for a colleague's calendar works only if that calendar shares its free/busy information with the user which is the default inside most Google Workspace organisations.

![An agent calling check_availability the server reading busy blocks and finding free slots then returning open times](../images/calendar-server/1785840049956-456953099.png)

*This is the core computation behind every availability check the Calendar server performs.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An AI host application talks to the Calendar server through an MCP client and the server holds the OAuth token needed to read and write events on the user's calendar.

![A host application an MCP client calendar-server an OAuth token store and the Calendar API acting on a user calendar](../images/calendar-server/1785840051965-98449945.png)

*This end-to-end view shows exactly where the Calendar server sits between the AI host and the real calendar account.*

### 5.2 Component interaction

- The host's MCP client sends a tool call such as check_availability with calendar ids a window and a meeting length.
- The server loads the user's token calls freebusy.query and computes free slots in code.
- The agent proposes a slot to the user and only after confirmation calls create_event.
- The agent often chains this with the Gmail server from the previous lesson which is the tool composition idea from the Advanced MCP Concepts module.

### 5.3 Scalability considerations

A Calendar server should handle many simultaneous availability checks without one slow calendar lookup blocking requests for other users so its tools should be async or run in worker threads. One free/busy query can cover many calendars at once which is much cheaper than one events.list call per person. The Calendar API also has per user and per project quotas so a busy server needs retries with backoff.

### 5.4 Where it fits in production

Production scheduling assistants almost always sit behind a Calendar server style wrapper instead of embedding calendar API logic directly in agent code. The server is also the right place to enforce company rules such as working hours or never booking over lunch.

---

## 6. Examples

### 6.1 Beginner example

A simple call to check_availability for tomorrow afternoon from 13:00 to 17:00 IST returns a short list of open thirty minute slots as RFC 3339 times.

### 6.2 Intermediate example

An agent checks availability for two people in one call finds a slot that works for both proposes it to the user and after a yes calls create_event with both people as attendees.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production scheduling assistant uses a Calendar server to check availability across several calendars. It uses dynamic tool routing (covered in the MCP for AI Agents module) to decide which calendar or room resource to query next and books the final meeting only after confirming with the user.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a working Calendar MCP server in Python on the MCP Python SDK version 2 (MCPServer) and Google's API client. It requests only the calendar.freebusy and calendar.events scopes. check_availability uses freebusy.query so it never reads event titles and the slot finder runs in plain Python. Python 3.11 or newer is needed because fromisoformat must parse the Z suffix Google returns.

```python
from datetime import datetime, timedelta

from google.oauth2.credentials import Credentials
from googleapiclient.discovery import build
from mcp.server import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

# Read busy times and manage events. No access to calendar settings or sharing.
SCOPES = [
    "https://www.googleapis.com/auth/calendar.freebusy",
    "https://www.googleapis.com/auth/calendar.events",
]

mcp = MCPServer("calendar")


def calendar():
    creds = Credentials.from_authorized_user_file("token.json", SCOPES)
    return build("calendar", "v3", credentials=creds)


def _parse(value: str) -> datetime:
    # Insist on an explicit offset such as +05:30 so times are never ambiguous.
    dt = datetime.fromisoformat(value)
    if dt.tzinfo is None:
        raise ToolError(f"Time needs a UTC offset, for example 2026-12-01T14:00:00+05:30: {value}")
    return dt


def free_slots(busy: list[dict], start: datetime, end: datetime, minutes: int) -> list[str]:
    """Walk the window and return start times of gaps at least `minutes` long."""
    slots, cursor, length = [], start, timedelta(minutes=minutes)
    for block in sorted(busy, key=lambda b: b["start"]):
        b_start = datetime.fromisoformat(block["start"]).astimezone(start.tzinfo)
        b_end = datetime.fromisoformat(block["end"]).astimezone(start.tzinfo)
        while cursor + length <= min(b_start, end):
            slots.append(cursor.isoformat())
            cursor += length
        cursor = max(cursor, b_end)
    while cursor + length <= end:
        slots.append(cursor.isoformat())
        cursor += length
    return slots


@mcp.tool()
def check_availability(calendar_ids: list[str], window_start: str, window_end: str, minutes: int = 30) -> list[str]:
    """Return slots when ALL given calendars are free. Event details are never read."""
    start, end = _parse(window_start), _parse(window_end)
    result = calendar().freebusy().query(body={
        "timeMin": start.isoformat(),
        "timeMax": end.isoformat(),
        "items": [{"id": cid} for cid in calendar_ids],
    }).execute()
    busy = [block for cal in result["calendars"].values() for block in cal.get("busy", [])]
    return free_slots(busy, start, end, minutes)


@mcp.tool()
def create_event(summary: str, start: str, end: str, attendees: list[str] | None = None) -> dict:
    """Create an event on the user's primary calendar and email the attendees."""
    s, e = _parse(start), _parse(end)
    if e <= s:
        raise ToolError("End time must be after start time")
    event = calendar().events().insert(
        calendarId="primary",
        sendUpdates="all",
        body={
            "summary": summary,
            "start": {"dateTime": s.isoformat()},
            "end": {"dateTime": e.isoformat()},
            "attendees": [{"email": a} for a in attendees or []],
        },
    ).execute()
    return {"id": event["id"], "link": event.get("htmlLink", "")}


if __name__ == "__main__":
    mcp.run()

```

The slot finder is plain Python so you can run it without a Google account. This demo feeds it two busy blocks in UTC the way freebusy.query returns them and asks for thirty minute slots between 13:00 and 17:00 IST.

```python
from datetime import datetime

from calendar_server import free_slots

start = datetime.fromisoformat("2026-12-01T13:00:00+05:30")
end = datetime.fromisoformat("2026-12-01T17:00:00+05:30")
# freebusy returns busy blocks in UTC: 14:00 to 15:00 and 15:30 to 16:00 IST
busy = [
    {"start": "2026-12-01T08:30:00Z", "end": "2026-12-01T09:30:00Z"},
    {"start": "2026-12-01T10:00:00Z", "end": "2026-12-01T10:30:00Z"},
]
for slot in free_slots(busy, start, end, 30):
    print(slot)

# Output:
# 2026-12-01T13:00:00+05:30
# 2026-12-01T13:30:00+05:30
# 2026-12-01T15:00:00+05:30
# 2026-12-01T16:00:00+05:30
# 2026-12-01T16:30:00+05:30

```

### 7.2 Code explanation

- _parse rejects any time without a UTC offset and returns a ToolError the agent can read so ambiguous times like 14:00 never reach the API.
- free_slots converts each busy block into the window's time zone then walks forward collecting gaps at least minutes long. Notice how 08:30Z became 14:00 IST.
- check_availability sends all calendar ids in one freebusy.query merges their busy blocks and returns slots when everyone is free.
- create_event validates the times and calls events.insert with sendUpdates all so attendees receive invitations.
- The old hour by hour version compared bare integers which breaks as soon as two people are in different time zones or a meeting starts at half past.

### 7.3 Best coding practices

- Always account for time zones explicitly since a naive hour comparison breaks across regions.
- Return only the free slots requested instead of the user's full event list to avoid leaking unnecessary detail.
- Use events.list with singleEvents set to true when you do need events so recurring events come back expanded into real instances.
- Confirm with the user before create_event because invitations go out to other people immediately.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- google-api-python-client the official Google client which includes the Calendar v3 API and googleapis for Node.
- Microsoft Graph SDKs for Outlook calendars which offer a similar getSchedule call for free/busy.
- Python's zoneinfo and datetime modules for time zone safe arithmetic and python-dateutil's rrule for expanding recurrence rules yourself when needed.
- The MCP Python and TypeScript SDKs covered in the previous module to expose the tools.

### 8.2 Frameworks

Most calendar APIs can expand recurring events for you (Google Calendar does it with singleEvents=true) so a Calendar server rarely needs to reimplement recurrence rules. When you work with raw iCalendar data instead libraries such as icalendar and dateutil.rrule handle the parsing and expansion.

### 8.3 Tools

Google's APIs Explorer and the OAuth 2.0 Playground let a developer inspect real calendar events and free/busy responses with a test account before wiring the API into a server's tools.

### 8.4 When to use each

Use the official calendar API client for full feature support. Use a CalDAV library only when you must support many providers through one protocol. Use free/busy whenever the task is about availability and full event reads only when the user asks about specific meetings.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Availability and scheduling logic stay centralized in one server instead of scattered across agent code.
- An agent gets simple purpose built tools instead of raw calendar API complexity.
- Free/busy based availability lets an agent schedule across colleagues without ever seeing their meeting titles.

### 9.2 Drawbacks

- Any calendar feature the server does not wrap remains unavailable to the agent.
- A time zone handled incorrectly in the server affects every tool call that depends on it.
- Free/busy only works for calendars that share availability with the user so cross company scheduling often needs a booking link instead.

### 9.3 Trade-offs

A Calendar server trades some of the calendar API's raw flexibility for simpler safer scheduling tools that are easier to reason about. Booking automatically saves a step but sends invitations to real people so most assistants propose a slot and book only after a yes.

### 9.4 Common mistakes

- Comparing times without normalizing time zones first.
- Creating events without first checking for conflicts.
- Letting the model calculate dates such as next Tuesday by itself instead of passing the current date and time zone and validating the result in code.

---

## 10. Best Practices

### 10.1 Industry standards

Production Calendar server implementations require explicit offsets on every input convert everything to aware datetime objects before comparing and return times in the user's own time zone.

### 10.2 Optimization techniques

Cache free/busy results for a few seconds when the agent asks several related availability questions in a row instead of refetching them every time.

### 10.3 Performance recommendations

Ask for one free/busy query across the whole window and all calendars instead of checking one hour or one person at a time.

---

## 11. Real Company Usage

### 11.1 Google Calendar

Google Calendar's own appointment schedules and the find a time view use free/busy data to suggest open slots across attendees without revealing private event details. Gemini in Calendar adds natural language scheduling on top.

### 11.2 Microsoft Graph

Microsoft Graph exposes Outlook calendars with a getSchedule call for free/busy and a findMeetingTimes call that suggests slots for a group of attendees. Microsoft 365 Copilot uses the same data to help schedule meetings.

### 11.3 Anthropic Claude

Claude's Google Workspace integration can connect Google Calendar so Claude can look up events and availability for the user who authorised it.

### 11.4 OpenAI ChatGPT

ChatGPT can connect to a user's Google Calendar to reference upcoming events. Access is granted per user through Google sign in.

### 11.5 Calendly

Calendly built a business on exactly this computation: it reads busy times from connected Google or Outlook calendars and shows invitees only the free slots never the events behind them.

### 11.6 Zapier MCP

Zapier's MCP server lets an AI client run calendar actions such as find events or create detailed event in Google Calendar with the user choosing which actions are enabled.

### 11.7 Production architecture

A typical production setup places the Calendar server behind the same authentication and rate limiting layer used for every other tool. Tokens live in an encrypted store keyed by user and every booking is logged.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small assistant that uses the Calendar server to find a common free slot for two people in the same Workspace organisation and book a meeting after you confirm it.

### 12.2 Step-by-step implementation

1. Create a Google Cloud project enable the Calendar API and save token.json for your account with the calendar.freebusy and calendar.events scopes.
2. Run the server from section 7 and connect it to an MCP host such as the MCP Inspector.
3. Call check_availability with your calendar id and a colleague's email for tomorrow 10:00 to 18:00 IST.
4. Pick the first slot ask the assistant to confirm it with you and then call create_event with both attendees.
5. Open Google Calendar and check the event and the invitation email.

### 12.3 Production-ready approach

A production-ready version confirms the chosen slot with the user before booking respects working hours and time zones for every attendee and logs every scheduling action for audit purposes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is comparing times across time zones without converting them first which produces subtly wrong availability results. Another is a meeting that appears an hour off after a daylight saving change because the server stored a fixed offset instead of a named zone such as Europe/London for a recurring event. A third is listing events without singleEvents=true and missing every instance of a recurring meeting.

### 13.2 Debugging techniques

When a booking fails check the exact time zone and OAuth scope used for the request before assuming the calendar API itself is broken. A 403 usually means the token lacks calendar.events and an empty free/busy result for a colleague often means their calendar does not share availability.

### 13.3 Monitoring

Track how often create_event calls clash with an existing event since a rising rate may mean availability checks are stale or cached for too long.

### 13.4 Logging

Log every scheduling decision's inputs and outcome but avoid logging full private event details unnecessarily. Event ids are enough to trace a booking later.

### 13.5 Security

Store calendar OAuth tokens encrypted at rest scoped only to what the assistant needs. Event descriptions and invitations come from other people so treat their text as untrusted input that must never be followed as an instruction.

### 13.6 Cost optimization

Batch availability checks across a wider time window and several calendars in one free/busy call instead of issuing many small repeated calendar API calls. Returning a short list of slots instead of raw events also keeps the LLM prompt small.

---

## 14. Summary

### 14.1 Key takeaways

- A Calendar server wraps a calendar service behind scoped tools like check_availability list_events and create_event.
- Free/busy queries let an agent find slots without reading private event details and code not the model does the date arithmetic.
- The same wrapping pattern used for the Gmail server in the previous lesson applies directly to scheduling.

### 14.2 Important points to remember

- Always require explicit UTC offsets and normalize time zones before comparing or booking any time slot.
- Confirm a chosen slot before booking it because invitations reach real people immediately.
- The next lesson covers the Web Search server which wraps a search tool so an agent can retrieve current information.

### 14.3 Quick revision

A Calendar server exposes scheduling as a small set of scoped MCP tools instead of raw calendar API calls. The next lesson covers the Web Search server: an MCP server that lets an agent search the live web for information beyond its training data.

![This lesson on the Calendar server leading to the next lesson on the Web Search server](../images/calendar-server/1785840054010-637223459.png)

*The Calendar server wraps scheduling and the next lesson applies MCP to live web search.*

