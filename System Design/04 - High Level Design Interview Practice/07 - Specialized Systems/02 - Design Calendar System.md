# Design Calendar System

*High Level Design Interview Practice › Specialized Systems*

Difficulty: **Medium** · Asked: **Medium** · Companies: Google, Microsoft, Apple · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-calendar-system

## 1. Problem Statement

Design a calendar system, the system that lets a user book events, invite other attendees, and set up recurring meetings, while guaranteeing that a calendar never silently double-books the same time slot and that a recurring series with an individually modified occurrence still displays correctly, indefinitely. This problem is a genuine departure from most of this project's systems, its hard core is not throughput or fan-out, it is a purely algorithmic question, how do you check whether a new interval overlaps any of thousands of existing ones without scanning them all, and how do you represent a meeting that repeats every week forever without storing every single one of those occurrences as its own row.The two techniques that make this both correct and efficient are interval overlap detection using each calendar's own sorted structure of non-overlapping events, and recurrence expansion, storing a compact rule plus a sparse list of exceptions rather than materializing every occurrence up front.

---

## 2. Functional Requirements

A user should be able to create an event with a start and end time and invite other attendees. A new booking should be rejected if it overlaps an existing event on the same calendar. A user should be able to create a recurring event, such as a weekly meeting, and later reschedule or cancel one individual occurrence without affecting the rest of the series. A user should be able to check another user's free or busy status, and find a common free slot across multiple attendees.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are what make this genuinely different from most systems in this project.

![No double booking, correct recurring events, fast conflict and free busy checks, calendar privacy, and correctness across time zones](../images/design-calendar-system/1785229748022-617066380.png)

No double booking means two overlapping bookings must never both succeed, even when submitted at nearly the same instant. Correct recurring events means a weekly meeting with one rescheduled occurrence has to display correctly forever, not as a rough approximation that quietly drifts wrong over time. Fast conflict and free busy checks mean checking a new event against thousands of existing ones cannot mean scanning them one at a time. Calendar privacy means a coworker checking your availability should learn that you are busy without necessarily learning what the private event actually is. And correctness across time zones means the exact same event has to show the correct local time to attendees who are physically in different time zones.

---

## 4. Clarifying Questions

- What recurrence patterns need to be supported, simple fixed intervals, or a fuller rule set like specific weekdays and month-end dates?
- Should a modified occurrence of a recurring series be visible to other attendees immediately, or only after they refresh?
- Is fine-grained privacy, showing busy-only versus full event details depending on the viewer, required, or is a single visibility setting per calendar sufficient?
- How far into the future should a recurring series be expandable, indefinitely, or up to some bounded horizon?
- Should free-busy lookups support an arbitrarily large number of attendees at once, or is there a practical limit?

---

## 5. Assumptions & Constraints

This design assumes each calendar independently guarantees its own events never overlap, and treats a fixed-interval recurrence rule, plus a sparse set of per-occurrence exceptions, as sufficient to represent recurring events without needing a fuller natural-language rule engine. Recurring events are expanded lazily, computed for whatever date range is actually being viewed or queried, rather than materialized in full up front, since a series with no end date could otherwise represent an unbounded number of rows. Calendar privacy is assumed to support at least a busy-only visibility level for non-invited viewers, covered in section 21.

---

## 6. Capacity Estimation

A calendar platform at real scale might serve hundreds of millions of individual calendars, each typically holding a few thousand events including recurring series. A single recurring series can represent many thousands of individual occurrences over its lifetime without ever storing each one as its own row, since only the rule and its exceptions are persisted. At peak, tens of thousands of conflict checks and free-busy lookups might be issued per second across the platform, each expected to complete quickly regardless of how many existing events a given calendar holds.

![Hundreds of millions of calendars, a few thousand events per typical calendar, a single recurring series representing thousands of occurrences without individual storage, and tens of thousands of conflict and free-busy checks per second at peak](../images/design-calendar-system/1785229749697-706770692.png)

---

## 7. High-Level Architecture

A new booking request passes through a conflict checker, which consults that calendar's own sorted, non-overlapping event structure before the event is durably stored and attendees notified. Viewing a date range instead goes through a recurrence expander, which reads each recurring event's rule and any exceptions and produces the concrete occurrences that actually fall within that range. A separate free-busy service reuses the same underlying event data to find common availability across multiple attendees at once.

![A new booking is checked for overlap against a calendar's own sorted event structure before being stored; viewing a range instead expands recurring rules and exceptions into concrete occurrences, and a free-busy service finds common gaps across attendees](../images/design-calendar-system/1785229751354-389778291.png)

### 7.1 Interval Overlap Detection

Because a single calendar's own events are guaranteed to never overlap each other, checking whether a new event conflicts only requires comparing it against its immediate neighbors, by start time, in that calendar's sorted structure, not scanning every existing event on the calendar.

![A new event is compared only against its immediately preceding and following existing events by start time, since a calendar's own events are guaranteed to never already overlap each other](../images/design-calendar-system/1785229752941-664049208.png)

### 7.2 Recurrence Expansion

A recurring event is stored as a compact rule, its frequency, interval, and total occurrence count, rather than as individual rows for every occurrence. Expanding it for a given date range generates the base occurrence dates from the rule, then applies any exceptions, an occurrence moved to a different date, or cancelled outright, on top of that base list.

![A recurrence rule generates a base list of occurrence dates, and any exceptions for a specific occurrence override it, either moving that occurrence to a different date or cancelling it entirely](../images/design-calendar-system/1785229754572-292284310.png)

### 7.3 Free Busy Lookup

Finding a common meeting slot across several attendees reuses each attendee's own already-sorted busy intervals, merging them together and treating whatever time remains uncovered by any of them as everyone's shared free time.

![Every attendee's busy intervals are merged together, and the gaps left over are the time slots genuinely free for all of them at once](../images/design-calendar-system/1785229756075-19402135.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Calendar API | Accepts booking, query, and free-busy requests | A single, validated entry point for every calendar operation | Scales horizontally, stateless |
| Conflict Checker | Checks a new event against a calendar's existing, non-overlapping events | Enforces the no-double-booking guarantee efficiently | Partitioned by calendar id, an interval check per calendar |
| Event Store | Durably holds every calendar's concrete, non-recurring events | The authoritative record a conflict check and free-busy lookup both read from | Partitioned by calendar id |
| Recurrence Expander | Turns a recurrence rule and its exceptions into concrete occurrences for a queried range | Avoids ever having to store every occurrence of an indefinitely repeating event | Stateless, scales with query volume |
| Free Busy Service | Merges multiple attendees' busy intervals to find common availability | A meeting needs a slot that works for everyone invited, not just the organizer | Scales with the number of attendees per lookup |
| Notification Queue | Delivers reminders and invites when an event is created, changed, or cancelled | Attendees need to be informed asynchronously, without blocking the booking itself | Scales with event-change volume |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /calendars/:calendarId/events | POST | Book a new event, rejected if it conflicts with an existing one |
| /calendars/:calendarId/events | GET | Fetch concrete occurrences, including expanded recurring events, for a date range |
| /freebusy | POST | Find common free time slots across a list of attendee calendars |

The events-fetch endpoint deliberately returns already-expanded, concrete occurrences rather than raw recurrence rules, so a client never has to reimplement recurrence expansion or exception handling itself.

---

## 10. Database Design

![Calendar, Event, an optional RecurrenceRule per event, and RecurrenceException recording an individual occurrence's override or cancellation](../images/design-calendar-system/1785396015436-285050736.png)

Keeping RecurrenceException as its own sparse table, rather than a field on Event, is exactly what makes an indefinitely repeating series with a handful of modified occurrences cheap to store, only the actual exceptions need a row at all.

---

## 11. Data Modeling Decisions

Event times are stored in UTC internally, converted to a viewer's local time zone only at display time, which is what keeps a single event correct and unambiguous regardless of how many different time zones its attendees are actually in. A recurrence rule's occurrence count or end date bounds how far it can ever be expanded, ensuring a query for a date range always resolves to a finite, cheap computation rather than an open-ended one.

---

## 12. High-Level Data Flow

### 12.1 Book Flow

![A new event is checked for a conflict, stored once clear, and its attendees notified](../images/design-calendar-system/1785229759176-564859032.png)

### 12.2 Recurrence Query Flow

![Viewing a date range expands each recurring event's rule and applies any exceptions to produce the concrete occurrences actually falling within it](../images/design-calendar-system/1785229760815-570134928.png)

---

## 13. Detailed Workflows

The happy path for booking is the book flow above, a clean interval check followed by storage and notification. The workflow worth walking through separately is viewing a recurring series with a modified occurrence, the expander first generates the rule's base occurrence dates, then checks each one against the exception table, substituting an overridden date or skipping a cancelled occurrence entirely, so what the user sees is always the true, currently-intended schedule rather than the original, unmodified rule alone.

---

## 14. Caching Strategy

![A user's already-expanded occurrences for a commonly viewed date range, such as the current week, are cached, and recomputed only when the underlying rule or an exception actually changes](../images/design-calendar-system/1785229762507-727405516.png)

Expanding a recurring series is a small but real computation, and the same date range, such as this week or this month, is viewed repeatedly by the same user, making it a natural, high-value caching target invalidated on any change to the rule or its exceptions.

---

## 15. Message Queues & Async Processing

![A created, updated, or cancelled event is placed on a notification queue, consumed by workers that deliver reminders and invites to every affected attendee](../images/design-calendar-system/1785229764088-384080563.png)

Queuing notifications keeps the booking API's own response fast, an attendee list of any size can be notified asynchronously without the person actually creating the event waiting on every single delivery.

---

## 16. Load Balancing Strategy

![A request is routed to a calendar partition by hashing the calendar owner's user id, so every operation on one calendar is always handled consistently by the same partition](../images/design-calendar-system/1785229765724-415432894.png)

This keeps a single calendar's conflict checks strictly local to one partition, avoiding any need for cross-partition coordination on what is otherwise a latency-sensitive, correctness-critical write path.

---

## 17. Scaling Strategy

![Rising conflict-check latency or partition load triggers adding more calendar partitions](../images/design-calendar-system/1785396016274-590058280.png)

Because each calendar's conflict checking is entirely self-contained, scaling out is simply a matter of spreading more calendars across more partitions, with no coordination needed between different users' independent calendars.

---

## 18. Database Scaling

The event store is partitioned by calendar id and replicated for durability, since a lost or duplicated booking is a genuine, disruptive failure for whoever relies on their calendar being accurate. Recurrence rules and exceptions are comparatively small and read far more often than written, scaling easily alongside the event store they annotate.

---

## 19. Consistency & Availability

![A user's own calendar stays strongly consistent, a conflict check and insert happen atomically; another attendee's view of your free-busy status is eventually consistent, with a brief propagation delay](../images/design-calendar-system/1785229769148-824619836.png)

This split mirrors the digital wallet design's own consistency split, the state a correctness guarantee directly depends on, no double booking, is strongly consistent, while a secondary, display-oriented view of that same state can tolerate a small, ordinary amount of lag.

---

## 20. Reliability & Fault Tolerance

![Two booking requests racing for the same calendar at nearly the same instant are resolved correctly because the conflict check and the insert happen as a single atomic operation per calendar](../images/design-calendar-system/1785229770747-71808095.png)

This atomicity is the entire basis of the no-double-booking guarantee, without it, two requests could both read a clear calendar state, both pass their own conflict check, and both then insert, silently double-booking a slot that any single request handled in isolation would have correctly rejected.

---

## 21. Security Considerations

![A coworker checking your availability sees only a busy marker with no event details, unless they are actually an invited participant of that event, in which case they see it in full](../images/design-calendar-system/1785229772350-810930736.png)

Calendar privacy is this design's defining concern, distinct from every other category's security angle in this project, availability itself needs to be shareable enough for scheduling to work at all, while the actual content of a private event must stay visible only to its genuine participants.

---

## 22. Monitoring & Observability

Conflict-check latency per calendar partition is the clearest signal that the interval-overlap approach is holding up as calendars grow larger. Recurrence expansion time for unusually long-running or frequently-viewed series is worth watching too, since an unbounded or pathological rule could otherwise silently become expensive to expand repeatedly.

---

## 23. Bottlenecks & Single Points of Failure

![One extremely large recurring series expanded repeatedly for every view, a free-busy check across an unusually large number of attendees at once, and a calendar partition holding an unusually popular shared calendar](../images/design-calendar-system/1785229774070-359511198.png)

The first of these is directly mitigated by the caching strategy in section 14, expanding a series once for a commonly viewed range and reusing that result rather than recomputing it on every single view.

---

## 24. Trade-Offs

| Approach | Storage for a long recurring series | Conflict check cost | Where it breaks down |
|---|---|---|---|
| Rule plus sparse exceptions, expanded lazily | Constant, independent of how many occurrences exist | Only against expanded occurrences actually within the queried range | Requires the expansion logic itself to be correct and efficient |
| Materialize every occurrence as its own row upfront | Grows without bound for an indefinitely repeating series | Simple, a plain row scan | Storage and write cost become unbounded for a never-ending series |
| No recurrence support, every occurrence created manually | Bounded, but entirely manual | Simple | Unacceptable user experience for anything that genuinely repeats regularly |

> Storing a compact rule plus sparse exceptions and expanding lazily is the right default because a recurring event's true information content is small, a pattern plus a handful of real changes, and materializing every future occurrence up front pays a storage and write cost the underlying information never actually demanded.

---

## 25. Cost Optimization

Lazy recurrence expansion, worked out in section 7.2, is the largest storage cost optimization in this design, avoiding ever materializing an indefinitely repeating series in full. Caching commonly viewed date ranges' expanded occurrences avoids repeating that same, real computation for every single view of an unchanged week or month.

---

## 26. Edge Cases

- A new event's time exactly abuts an existing event's end time with no gap, correctly accepted as non-overlapping rather than rejected.
- One occurrence of a long-running recurring series is rescheduled to a date that itself would conflict with another existing event, correctly rejected by the same conflict check any ordinary booking goes through.
- A free-busy lookup includes an attendee whose calendar is entirely empty for the queried range, correctly treated as fully available rather than causing an error.
- Two booking requests for the exact same open slot on one calendar arrive at nearly the same instant, correctly resolved so only one of them succeeds.

---

## 27. Production Considerations

A change to the recurrence expansion logic needs careful testing against a wide range of real rule-and-exception combinations, not just simple, unmodified series, since a subtle bug here could silently show an incorrect schedule to users relying on it. Changes to the conflict-checking logic deserve the same caution as the digital wallet's balance logic, since a bug there directly risks the no-double-booking guarantee the entire product depends on.

---

## 28. Future Improvements

A fuller recurrence rule set, supporting patterns like every second Tuesday, or the last weekday of a month, would cover real-world scheduling needs a simple fixed-interval rule cannot express. Smart scheduling suggestions, proposing likely-good meeting times based on attendees' historical patterns rather than only their raw free-busy data, would extend the free-busy service into a more proactive scheduling assistant.

---

## 29. Follow-Up Questions

- How would you extend the recurrence rule model to support patterns like every second Tuesday of the month?
- How would you design fine-grained privacy so a viewer sees exactly the right level of detail for a given event?
- How would you handle a free-busy lookup across an unusually large number of attendees efficiently?

---

## 30. Final Architecture Diagram

![The complete system: bookings are conflict-checked and stored per calendar, recurring events are expanded lazily from rules and exceptions, and a free-busy service finds common availability across attendees, with changes notified asynchronously, all watched by monitoring](../images/design-calendar-system/1785229775861-158592907.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of interval-overlap conflict detection and recurrence expansion with exceptions, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a conflicting booking correctly rejected, a non-conflicting booking correctly accepted into the exact gap between two existing events, and a recurring series correctly expanded with one occurrence moved and another cancelled.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Calendar calendar = new Calendar();

        // Two existing events: 9:00-10:00 (540-600) and 10:30-11:30 (630-690), minutes since midnight.
        System.out.println("Add 540-600: " + calendar.addEvent(540, 600));
        System.out.println("Add 630-690: " + calendar.addEvent(630, 690));

        // A conflicting booking: 9:30-10:15 (570-615) overlaps the first event.
        System.out.println("Add 570-615 (should conflict): " + calendar.addEvent(570, 615));

        // A booking that fits exactly in the gap: 10:00-10:30 (600-630).
        System.out.println("Add 600-630 (should succeed): " + calendar.addEvent(600, 630));

        System.out.println("Final calendar events, in order: " + calendar.allEventsSorted());

        // Recurrence: a weekly series starting day 0, every 7 days, 4 occurrences.
        RecurrenceRule rule = new RecurrenceRule(0, 7, 4);
        RecurrenceExpander expander = new RecurrenceExpander();

        Map<Integer, Long> overrides = new HashMap<>();
        overrides.put(2, 16L); // the 3rd occurrence (index 2, originally day 14) is moved to day 16
        Set<Integer> cancelled = new HashSet<>();
        cancelled.add(1); // the 2nd occurrence (index 1, day 7) is cancelled

        List<Long> occurrences = expander.expand(rule, overrides, cancelled);
        System.out.println("Expanded occurrences (base 0,7,14,21 with index1 cancelled, index2 moved to 16): " + occurrences);
    }
}

// One concrete, non-recurring event on a calendar.
class Event {
    long start;
    long end;

    Event(long start, long end) {
        this.start = start;
        this.end = end;
    }
}

// A single calendar's non-overlapping events, sorted by start time, supporting
// an efficient conflict check against only the immediately adjacent neighbors.
class Calendar {
    private final TreeMap<Long, Event> eventsByStart = new TreeMap<>();

    // Returns true if the given interval overlaps an existing event.
    boolean hasConflict(long start, long end) {
        Map.Entry<Long, Event> before = eventsByStart.floorEntry(start); // the event starting at or before this new start
        if (before != null && before.getValue().end > start) {
            return true; // the preceding event ends after this new event starts: overlap
        }
        Map.Entry<Long, Event> after = eventsByStart.ceilingEntry(start); // the event starting at or after this new start
        if (after != null && after.getKey() < end) {
            return true; // the following event starts before this new event ends: overlap
        }
        return false;
    }

    // Adds the event only if it does not conflict; returns whether it was added.
    boolean addEvent(long start, long end) {
        if (hasConflict(start, end)) {
            return false;
        }
        eventsByStart.put(start, new Event(start, end));
        return true;
    }

    List<String> allEventsSorted() {
        List<String> result = new ArrayList<>();
        for (Event event : eventsByStart.values()) {
            result.add(event.start + "-" + event.end);
        }
        return result;
    }
}

// A compact, fixed-interval recurrence rule: a start day, an interval in days
// between occurrences, and a total occurrence count.
class RecurrenceRule {
    long startDay;
    long intervalDays;
    int occurrenceCount;

    RecurrenceRule(long startDay, long intervalDays, int occurrenceCount) {
        this.startDay = startDay;
        this.intervalDays = intervalDays;
        this.occurrenceCount = occurrenceCount;
    }
}

// Expands a recurrence rule into concrete occurrence days, applying any
// per-occurrence overrides (moved dates) or cancellations on top of the base schedule.
class RecurrenceExpander {
    List<Long> expand(RecurrenceRule rule, Map<Integer, Long> overrides, Set<Integer> cancelled) {
        List<Long> result = new ArrayList<>();
        for (int i = 0; i < rule.occurrenceCount; i++) {
            if (cancelled.contains(i)) {
                continue; // this occurrence is cancelled entirely; skip it
            }
            long day = overrides.containsKey(i) ? overrides.get(i) : (rule.startDay + i * rule.intervalDays);
            result.add(day);
        }
        return result;
    }
}
```

**python**

```python
class Event:
    # One concrete, non-recurring event on a calendar.
    def __init__(self, start, end):
        self.start = start
        self.end = end


class Calendar:
    # A single calendar's non-overlapping events, sorted by start time,
    # supporting an efficient conflict check against only the immediately
    # adjacent neighbors, since this calendar's own events never already overlap.
    def __init__(self):
        self.events_by_start = {}  # start time -> Event
        self.sorted_starts = []  # kept sorted, used for neighbor lookups

    def _floor_start(self, start):
        # The largest existing start time that is <= the given start.
        candidates = [s for s in self.sorted_starts if s <= start]
        return max(candidates) if candidates else None

    def _ceiling_start(self, start):
        # The smallest existing start time that is >= the given start.
        candidates = [s for s in self.sorted_starts if s >= start]
        return min(candidates) if candidates else None

    def has_conflict(self, start, end):
        before_start = self._floor_start(start)
        if before_start is not None and self.events_by_start[before_start].end > start:
            return True  # the preceding event ends after this new event starts: overlap
        after_start = self._ceiling_start(start)
        if after_start is not None and after_start < end:
            return True  # the following event starts before this new event ends: overlap
        return False

    def add_event(self, start, end):
        if self.has_conflict(start, end):
            return False
        self.events_by_start[start] = Event(start, end)
        self.sorted_starts.append(start)
        self.sorted_starts.sort()
        return True

    def all_events_sorted(self):
        return [f"{self.events_by_start[s].start}-{self.events_by_start[s].end}" for s in self.sorted_starts]


class RecurrenceRule:
    # A compact, fixed-interval recurrence rule: a start day, an interval in
    # days between occurrences, and a total occurrence count.
    def __init__(self, start_day, interval_days, occurrence_count):
        self.start_day = start_day
        self.interval_days = interval_days
        self.occurrence_count = occurrence_count


class RecurrenceExpander:
    # Expands a recurrence rule into concrete occurrence days, applying any
    # per-occurrence overrides (moved dates) or cancellations on top of the base schedule.
    def expand(self, rule, overrides, cancelled):
        result = []
        for i in range(rule.occurrence_count):
            if i in cancelled:
                continue  # this occurrence is cancelled entirely; skip it
            day = overrides.get(i, rule.start_day + i * rule.interval_days)
            result.append(day)
        return result


def main():
    calendar = Calendar()

    # Two existing events: 9:00-10:00 (540-600) and 10:30-11:30 (630-690), minutes since midnight.
    print("Add 540-600:", calendar.add_event(540, 600))
    print("Add 630-690:", calendar.add_event(630, 690))

    # A conflicting booking: 9:30-10:15 (570-615) overlaps the first event.
    print("Add 570-615 (should conflict):", calendar.add_event(570, 615))

    # A booking that fits exactly in the gap: 10:00-10:30 (600-630).
    print("Add 600-630 (should succeed):", calendar.add_event(600, 630))

    print("Final calendar events, in order:", calendar.all_events_sorted())

    # Recurrence: a weekly series starting day 0, every 7 days, 4 occurrences.
    rule = RecurrenceRule(0, 7, 4)
    expander = RecurrenceExpander()

    overrides = {2: 16}  # the 3rd occurrence (index 2, originally day 14) is moved to day 16
    cancelled = {1}  # the 2nd occurrence (index 1, day 7) is cancelled

    occurrences = expander.expand(rule, overrides, cancelled)
    print("Expanded occurrences (base 0,7,14,21 with index1 cancelled, index2 moved to 16):", occurrences)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <set>
#include <vector>
#include <string>
using namespace std;

// One concrete, non-recurring event on a calendar.
struct Event {
    long start;
    long end;
};

// A single calendar's non-overlapping events, sorted by start time,
// supporting an efficient conflict check against only the immediately
// adjacent neighbors, since this calendar's own events never already overlap.
class Calendar {
public:
    bool hasConflict(long start, long end) {
        auto before = eventsByStart.upper_bound(start);
        if (before != eventsByStart.begin()) {
            --before; // the event starting at or before this new start
            if (before->second.end > start) {
                return true; // the preceding event ends after this new event starts: overlap
            }
        }
        auto after = eventsByStart.lower_bound(start); // the event starting at or after this new start
        if (after != eventsByStart.end() && after->first < end) {
            return true; // the following event starts before this new event ends: overlap
        }
        return false;
    }

    bool addEvent(long start, long end) {
        if (hasConflict(start, end)) {
            return false;
        }
        eventsByStart[start] = Event{start, end};
        return true;
    }

    vector<string> allEventsSorted() {
        vector<string> result;
        for (const auto& entry : eventsByStart) {
            result.push_back(to_string(entry.second.start) + "-" + to_string(entry.second.end));
        }
        return result;
    }

private:
    map<long, Event> eventsByStart; // sorted by start time
};

// A compact, fixed-interval recurrence rule: a start day, an interval in days
// between occurrences, and a total occurrence count.
struct RecurrenceRule {
    long startDay;
    long intervalDays;
    int occurrenceCount;
};

// Expands a recurrence rule into concrete occurrence days, applying any
// per-occurrence overrides (moved dates) or cancellations on top of the base schedule.
class RecurrenceExpander {
public:
    vector<long> expand(const RecurrenceRule& rule, const map<int, long>& overrides, const set<int>& cancelled) {
        vector<long> result;
        for (int i = 0; i < rule.occurrenceCount; i++) {
            if (cancelled.count(i)) {
                continue; // this occurrence is cancelled entirely; skip it
            }
            auto it = overrides.find(i);
            long day = (it != overrides.end()) ? it->second : (rule.startDay + (long)i * rule.intervalDays);
            result.push_back(day);
        }
        return result;
    }
};

int main() {
    Calendar calendar;

    // Two existing events: 9:00-10:00 (540-600) and 10:30-11:30 (630-690), minutes since midnight.
    cout << "Add 540-600: " << (calendar.addEvent(540, 600) ? "true" : "false") << endl;
    cout << "Add 630-690: " << (calendar.addEvent(630, 690) ? "true" : "false") << endl;

    // A conflicting booking: 9:30-10:15 (570-615) overlaps the first event.
    cout << "Add 570-615 (should conflict): " << (calendar.addEvent(570, 615) ? "true" : "false") << endl;

    // A booking that fits exactly in the gap: 10:00-10:30 (600-630).
    cout << "Add 600-630 (should succeed): " << (calendar.addEvent(600, 630) ? "true" : "false") << endl;

    cout << "Final calendar events, in order: ";
    for (const auto& e : calendar.allEventsSorted()) cout << e << " ";
    cout << endl;

    // Recurrence: a weekly series starting day 0, every 7 days, 4 occurrences.
    RecurrenceRule rule{0, 7, 4};
    RecurrenceExpander expander;

    map<int, long> overrides = { {2, 16} }; // the 3rd occurrence (index 2, originally day 14) is moved to day 16
    set<int> cancelled = { 1 }; // the 2nd occurrence (index 1, day 7) is cancelled

    vector<long> occurrences = expander.expand(rule, overrides, cancelled);
    cout << "Expanded occurrences (base 0,7,14,21 with index1 cancelled, index2 moved to 16): ";
    for (long d : occurrences) cout << d << " ";
    cout << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: per-calendar interval-overlap conflict checking, lazy recurrence expansion from rules and exceptions, and a free-busy service merging attendees' busy intervals.
- Capacity: hundreds of millions of calendars, a few thousand events per typical calendar, and tens of thousands of conflict and free-busy checks per second at peak.
- The core techniques: efficient interval overlap detection against sorted, non-overlapping events, and recurrence expansion with sparse exceptions, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a calendar-partitioned event store alongside a comparatively small, sparse recurrence rule and exception store.
- End-to-end workflows: a normal booking flow and a recurrence expansion query, both traced as sequence diagrams.
- Consistency: a strongly consistent, atomic conflict-check-and-insert per calendar, paired with an eventually consistent shared free-busy view.
- Trade-offs: lazy rule-plus-exception expansion versus materializing every occurrence upfront versus no recurrence support at all, compared directly on storage cost and where each breaks down.
