# Design Gmail

*High Level Design Interview Practice › Media Streaming & Delivery*

Difficulty: **Hard** · Asked: **Medium** · Companies: Google, Microsoft, Yahoo · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-gmail

## 1. Problem Statement

Design an email platform like Gmail, receiving, filtering, storing, and organizing an enormous volume of mail per user, while keeping genuine spam and phishing out of the inbox without ever risking a real, legitimate email being lost. The organizational model here is deliberately different from a traditional single-folder mail client, an email can carry several labels at once, inbox, important, and a custom category, simultaneously, rather than living in exactly one folder, and archiving or filtering an email must never actually delete it.

![An incoming email is scored for spam signals and labeled inbox or spam accordingly, and the same email can carry additional labels at the same time, independent of that initial placement](../images/design-gmail/1785396017431-989149504.png)

The two techniques that make this both safe and flexible are spam and phishing scoring, combining several signals about an incoming email into one score checked against a configured threshold before it ever reaches an inbox, and a labels-as-tags data model, storing every email exactly once and treating organization as a many-to-many set of labels applied to it, rather than a single, mutually exclusive folder.

---

## 2. Functional Requirements

A user should be able to send and receive email. An incoming email should be automatically scored and labeled as either inbox or spam before the user ever sees it. A user should be able to apply multiple labels to the same email simultaneously, and archiving an email, removing its inbox label, should never delete the underlying message. Related emails in an ongoing exchange should be grouped together as one coherent conversation thread.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are what most distinguish this design from a traditional single-folder mail system.

![Accurate spam and phishing filtering, flexible and non-exclusive organization, never silently losing a legitimate email, fast search and delivery at massive scale, and coherent conversation threading](../images/design-gmail/1785230265922-614287933.png)

Accurate spam and phishing filtering means genuine junk and malicious mail has to be kept out of the inbox without wrongly hiding real, legitimate messages from the user. Flexible, non-exclusive organization means a single email should be able to belong to several categories at once, inbox, important, a custom label, rather than being forced into exactly one folder. Never silently losing a legitimate email means archiving or labeling an email must never actually delete it, only change how it is currently categorized. Fast search and delivery at massive scale means billions of emails move through the platform daily, and both delivery and search have to stay fast throughout. And coherent conversation threading means related messages in an ongoing back-and-forth exchange should read naturally together as one connected conversation, not as disconnected, individual messages.

---

## 4. Clarifying Questions

- What signals should the spam and phishing classifier weigh, sender reputation, subject line phrasing, link density, or a combination of all three?
- Should conversation threading rely on explicit reference headers, matching an email's own reply-chain metadata, or purely on subject-line similarity?
- Is full-text search across a user's entire mail history in scope in depth, or can this design assume the same underlying search techniques this project's dedicated search designs already cover?
- How should the spam threshold be tuned, and is it allowed to vary per user based on their own individual feedback signals over time?
- Is attachment scanning for malware itself in scope, or treated as a separate, upstream security concern?

---

## 5. Assumptions & Constraints

This design assumes spam and phishing scoring is a real, multi-signal check, sender reputation, subject line phrasing, and link density combined into one score against a configured threshold, rather than a single, simplistic keyword filter. Labels are assumed to be a genuine many-to-many relationship to emails, never a single, mutually exclusive folder assignment, an email is stored exactly once and labels are purely additive tags over it. Full-text search is assumed to reuse the same underlying inverted-index techniques this project's dedicated search design already covers, rather than being re-derived here.

---

## 6. Capacity Estimation

A platform at real scale might serve billions of mailboxes, with hundreds of billions of emails delivered per day across the entire platform. A very large share of all raw incoming mail volume is actually spam, filtered out before it ever reaches a real inbox, meaning the classifier itself sits directly on the critical path of an enormous fraction of total traffic. Search and label-based inbox views are read far more often than new mail actually arrives, making read-path performance at least as important as raw delivery throughput.

![Billions of mailboxes, hundreds of billions of emails delivered per day, a very large share of raw incoming mail actually being spam, and label-based views read far more often than new mail arrives](../images/design-gmail/1785230267547-122966013.png)

---

## 7. High-Level Architecture

An incoming email passes through the mail ingest service to a spam and phishing classifier, which scores it and applies an initial label, inbox or spam, before it is stored exactly once in the mail store. A separate label index tracks the many-to-many relationship between emails and labels, letting a user's later actions, applying a custom label, archiving, starring, change how an email is categorized without ever touching the underlying stored message itself. A threading service groups related emails from the same exchange into one coherent conversation.

![An incoming email is scored by a spam and phishing classifier and labeled inbox or spam before being stored exactly once, with a separate label index tracking every label an email carries and a threading service grouping related messages](../images/design-gmail/1785230269148-189342463.png)

### 7.1 Spam And Phishing Scoring

An incoming email is scored using several combined signals, sender reputation, subject line phrasing, and link density among them, and only once that combined score crosses a configured threshold is it labeled spam and kept out of the inbox, an email scoring below the threshold is delivered normally.

![Several signals are combined into one overall spam score, and only crossing the configured threshold results in a spam label rather than normal inbox delivery](../images/design-gmail/1785230270826-313493430.png)

### 7.2 Labels As Tags

An email is stored exactly once, and any number of labels can be applied to it simultaneously, inbox, a custom category, and important all at the same time, none of them mutually exclusive the way separate folders in a traditional mail client would be.

![One email, stored once, can carry several labels at the same time, inbox, a custom label, and important, none of them mutually exclusive](../images/design-gmail/1785230272490-758169607.png)

### 7.3 Non-Destructive Archiving

Archiving an email simply removes its inbox label, the underlying email itself is completely unchanged and remains fully stored, still fully findable through search or through any of its other labels.

![Archiving an email only removes its inbox label; the email itself is unchanged and remains fully findable through search or any of its other labels](../images/design-gmail/1785230274005-325626582.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Mail Ingest Service | Accepts an incoming email and hands it to spam scoring | The entry point every piece of incoming mail passes through | Scales with incoming mail volume, stateless |
| Spam and Phishing Classifier | Scores an email and decides its initial inbox or spam label | This is where genuine junk and malicious mail is actually kept out | Scales with incoming mail volume, sits on the critical delivery path |
| Mail Store | Durably holds every email exactly once | The single, authoritative copy every label and search operation refers back to | Partitioned by recipient mailbox |
| Label Index | Tracks the many-to-many relationship between emails and labels | Lets organization be flexible and non-destructive, entirely separate from the email itself | Partitioned by mailbox, read far more often than written |
| Threading Service | Groups related emails from the same exchange into one conversation | Reading a back-and-forth exchange as one coherent thread is far more useful than disconnected messages | Scales with mail volume |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /mail/send | POST | Send a new email |
| /mail/:emailId/labels | POST | Apply or remove a label on an email, never affecting the email itself |
| /mail?label= | GET | Fetch every email currently carrying a specific label |

Fetching mail is deliberately always scoped by label, inbox, a custom label, spam, rather than by a single, exclusive folder path, directly reflecting the underlying many-to-many data model in the API shape itself.

---

## 10. Database Design

![Email carrying its own spam score and thread membership, Label, the many-to-many EmailLabel join, and Thread grouping related emails together](../images/design-gmail/1785230275762-551048054.png)

EmailLabel is the entire basis of the labels-as-tags model, a single email row can be referenced by any number of EmailLabel rows at once, which is exactly what makes multiple, simultaneous, non-exclusive labels possible without duplicating the underlying email.

---

## 11. Data Modeling Decisions

Labels are modeled as a genuine many-to-many join table rather than a single folder-id column on Email, since the entire point of this design is that an email can belong to several categories simultaneously, a single foreign key column could never represent that. An email's spam score is stored alongside it permanently, even after delivery, letting later analysis or a user's own correction, marking a message as not spam, be applied without needing to re-run the full classifier from scratch.

---

## 12. High-Level Data Flow

### 12.1 Delivery Flow

![An incoming email is scored by the spam classifier and stored once with its initial inbox or spam label](../images/design-gmail/1785230277415-115722151.png)

### 12.2 Label Flow

![Applying or removing a label updates only the label index, never the underlying stored email itself](../images/design-gmail/1785230279464-305304869.png)

---

## 13. Detailed Workflows

The happy path is the delivery flow above, an email scored, labeled, and stored cleanly. The workflow worth walking through separately is a user organizing an email after delivery, applying a custom label, archiving it, marking it important, each of these actions only ever touches the label index, the underlying email in the mail store is never rewritten or moved, which is exactly what makes it safe to apply, remove, and reapply labels freely without any risk of actually losing the message itself.

---

## 14. Caching Strategy

![A user's recently viewed inbox is served from a brief cache; an expired or first view instead reads fresh from the label index, then caches the result](../images/design-gmail/1785230281570-103905235.png)

Caching a label-based view like the inbox is a natural, high-value optimization given how much more often a user checks their inbox than new mail actually arrives or gets relabeled.

---

## 15. Message Queues & Async Processing

![A newly received email is queued for spam scoring and delivery, processed by workers that label and store it](../images/design-gmail/1785230283562-874949401.png)

Queuing ingest processing lets the platform absorb bursts in incoming mail volume, including a coordinated spam wave, without that surge directly overwhelming the classifier or delivery path in real time.

---

## 16. Load Balancing Strategy

![An email is routed to a mailbox partition by hashing the recipient's user id, so every operation on one mailbox is handled consistently](../images/design-gmail/1785230285593-16419143.png)

Partitioning by recipient keeps one mailbox's emails, labels, and threads strictly local to one partition, letting an unusually high-volume mailbox be handled without needing coordination across every other mailbox on the platform.

---

## 17. Scaling Strategy

![A growing ingest backlog or rising spam classifier latency triggers adding more ingest or spam scoring capacity](../images/design-gmail/1785396018028-592579808.png)

Because the spam classifier sits directly on the delivery critical path, scaling it independently of ordinary mail storage and label reads is essential, a sudden coordinated spam campaign needs to be absorbed by adding classifier capacity, not by slowing down every other part of the system.

---

## 18. Database Scaling

The mail store is partitioned by recipient mailbox and scales as a very large, append-heavy store, since every delivered email, spam or not, is stored exactly once regardless of how it is later labeled. The label index is comparatively smaller and read far more often than written, easily replicated widely per mailbox.

---

## 19. Consistency & Availability

![An email's own content, once delivered, is immutable and strongly consistent; which labels currently apply to it, as seen across a user's devices, is eventually consistent, a brief propagation delay is acceptable](../images/design-gmail/1785230290172-505936149.png)

The underlying email content itself never changes after delivery, so strong consistency there is straightforward, the harder consistency question is only ever about label state genuinely propagating promptly across every device a user reads mail from.

---

## 20. Reliability & Fault Tolerance

![If the spam classifier is temporarily degraded, an email is still delivered, defaulting toward the inbox rather than being silently dropped, and flagged for a later re-score once the classifier recovers](../images/design-gmail/1785396017430-746962545.png)

Defaulting toward delivery rather than silent loss when the classifier itself is unhealthy is a deliberate choice, an occasional spam message reaching an inbox during a degraded period is a far smaller harm than a genuine, important email being dropped outright because the filtering step happened to be unavailable.

---

## 21. Security Considerations

![An incoming email matching known phishing patterns, a spoofed sender or a credential-harvesting link, is blocked or heavily flagged before the user ever sees it; an ordinary email is scored and delivered normally](../images/design-gmail/1785230293623-21322785.png)

Phishing detection is this design's defining security concern, distinct from generic spam, since a successful phishing email directly targets account takeover or credential theft, a fundamentally more serious harm than an unwanted advertisement, and deserves its own dedicated detection signals beyond ordinary spam scoring.

---

## 22. Monitoring & Observability

Spam classifier accuracy, both false-positive rate, genuine mail wrongly marked spam, and false-negative rate, real spam reaching the inbox, is the single most important quality signal in the entire system, and both directions matter, not just one. Ingest queue backlog and classifier latency are worth watching too, since the classifier sits directly on every single email's delivery path.

---

## 23. Bottlenecks & Single Points of Failure

![An enormous incoming spam wave during a coordinated campaign, spam classifier latency directly delaying delivery for every incoming email, and a single mailbox receiving an unusually large volume of mail at once](../images/design-gmail/1785230295318-963060742.png)

The second of these is precisely why classifier latency deserves its own dedicated monitoring and scaling attention separate from ordinary storage and read-path concerns, since every single incoming email, spam or genuine, has to pass through it before delivery.

---

## 24. Trade-Offs

| Approach | Organizational flexibility | Safety against accidental data loss | Where it breaks down |
|---|---|---|---|
| Labels as many-to-many tags over a single stored copy | High, an email can belong to any number of categories at once | Very safe, archiving or relabeling never touches the underlying email | Requires a genuine join table rather than a simple folder column |
| Traditional single, mutually exclusive folder per email | Low, an email lives in exactly one place at a time | Moving between folders risks accidental loss if implemented as a true move | Cannot represent an email that genuinely belongs to more than one category |
| Physically duplicating an email into every folder it should appear in | Similar flexibility to labels, in principle | Risky, multiple copies can silently drift out of sync with each other | Wastes storage and creates real consistency problems across the duplicated copies |

> Labels as many-to-many tags over a single stored copy are the right default because they deliver the same organizational flexibility as duplicating an email into multiple folders, without ever risking the copies drifting apart, since there is only ever one true copy of the email's actual content to begin with.

---

## 25. Cost Optimization

Storing every email exactly once, regardless of how many labels it eventually carries, is the largest storage optimization in this entire design, avoiding the multiplied storage cost a duplicate-per-folder model would otherwise pay. Filtering genuine spam out before it consumes further inbox-facing processing and storage overhead reduces meaningful cost given how large a share of raw incoming volume spam actually represents.

---

## 26. Edge Cases

- A user archives an email and later needs it again, correctly still fully findable through search or any of its other labels, never actually deleted.
- A genuinely important email is incorrectly scored as spam, correctly recoverable by the user manually removing the spam label and marking it as legitimate mail.
- The same email needs to be both in the inbox and carry a custom project label simultaneously, correctly representable without any duplication or conflict.
- The spam classifier itself becomes temporarily unavailable during a genuine incoming mail surge, correctly still delivering mail, defaulting toward the inbox, rather than dropping messages outright.

---

## 27. Production Considerations

A change to spam classifier scoring or thresholds needs careful, gradual rollout with real monitoring of both false-positive and false-negative rates, since either direction has a real, meaningful user impact. Label index schema changes deserve caution too, since this is the core structure the entire flexible-organization model depends on, a bug here risks emails silently disappearing from views a user expects to see them in.

---

## 28. Future Improvements

Per-user adaptive spam thresholds, learning from an individual user's own corrections over time rather than one fixed, platform-wide threshold, would likely improve filtering accuracy for users with genuinely unusual mail patterns. Smarter, priority-aware inbox ordering, surfacing likely-important emails first rather than strict chronological order, would extend this design's labeling foundation into a more actively helpful triage experience.

---

## 29. Follow-Up Questions

- How would you design per-user adaptive spam thresholds that learn from an individual user's own corrections over time?
- How would you extend conversation threading to correctly handle a message whose reference headers are missing or malformed?
- How would you design priority-aware inbox ordering on top of this design's existing labels-as-tags foundation?

---

## 30. Final Architecture Diagram

![The complete system: incoming email is scored by a spam and phishing classifier and stored exactly once, with a separate label index enabling flexible, non-destructive organization and a threading service grouping related messages, all watched by monitoring](../images/design-gmail/1785230296865-722911154.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of spam scoring and a many-to-many labels-as-tags model, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a genuine email correctly labeled inbox, an obviously spammy email correctly labeled spam, an email carrying several simultaneous labels, and archiving correctly removing only the inbox label without deleting the email or its other labels.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        MailService mail = new MailService();

        // A genuine, legitimate email: low spam score, delivered to the inbox.
        mail.deliverEmail("email-1", "boss@company.com", "Meeting tomorrow", "Let's meet at 3pm to discuss the roadmap.");
        System.out.println("email-1 labels after delivery: " + mail.labelsOf("email-1"));

        // An obviously spammy email: suspicious sender, urgent subject, excessive links, high spam score.
        mail.deliverEmail("email-2", "winner@free-prizes.biz", "URGENT: You have WON FREE MONEY",
            "Click here http://x.co http://x.co http://x.co http://x.co http://x.co to claim your prize now!!!");
        System.out.println("email-2 labels after delivery: " + mail.labelsOf("email-2"));

        // Apply additional, simultaneous labels to email-1: labels are not mutually exclusive.
        mail.applyLabel("email-1", "Work");
        mail.applyLabel("email-1", "Important");
        System.out.println("email-1 labels after tagging Work and Important: " + mail.labelsOf("email-1"));

        // Archive email-1: only the Inbox label is removed, the email and its other labels remain.
        mail.removeLabel("email-1", "INBOX");
        System.out.println("email-1 labels after archiving (Inbox removed, others remain): " + mail.labelsOf("email-1"));

        System.out.println("Emails currently in Inbox (should exclude archived email-1 and spam email-2): " + mail.emailsWithLabel("INBOX"));
        System.out.println("Emails currently labeled Work (should still include email-1): " + mail.emailsWithLabel("Work"));
        System.out.println("Emails currently labeled Spam (should include email-2): " + mail.emailsWithLabel("SPAM"));
    }
}

// One stored email: its recipient-facing labels, a many-to-many set rather
// than a single, mutually exclusive folder assignment.
class Email {
    String emailId;
    Set<String> labels = new LinkedHashSet<>();

    Email(String emailId) {
        this.emailId = emailId;
    }
}

// Scores incoming email for spam signals, applies an initial label, and
// manages a many-to-many labels-as-tags model where an email is stored
// exactly once but can carry any number of simultaneous, non-exclusive labels.
class MailService {
    private final Map<String, Email> emails = new LinkedHashMap<>();
    private static final double SPAM_THRESHOLD = 5.0;

    void deliverEmail(String emailId, String sender, String subject, String body) {
        double score = computeSpamScore(sender, subject, body);
        Email email = new Email(emailId);
        email.labels.add(score >= SPAM_THRESHOLD ? "SPAM" : "INBOX"); // initial label based on the spam score
        emails.put(emailId, email);
    }

    // A simplified, real point-based spam score combining a few genuine signals.
    private double computeSpamScore(String sender, String subject, String body) {
        double score = 0;
        if (sender.contains("free-prizes") || sender.contains("winner@")) score += 3; // suspicious sender pattern
        String upperSubject = subject.toUpperCase();
        if (upperSubject.contains("URGENT") || upperSubject.contains("FREE MONEY")) score += 2; // suspicious phrasing
        int linkCount = body.split("http").length - 1; // crude link count by counting "http" occurrences
        if (linkCount >= 3) score += 3; // excessive link density
        return score;
    }

    void applyLabel(String emailId, String label) {
        emails.get(emailId).labels.add(label); // additive: never affects any other label already applied
    }

    void removeLabel(String emailId, String label) {
        emails.get(emailId).labels.remove(label); // only removes this one label; the email and its other labels are untouched
    }

    Set<String> labelsOf(String emailId) {
        return emails.get(emailId).labels;
    }

    List<String> emailsWithLabel(String label) {
        List<String> result = new ArrayList<>();
        for (Email email : emails.values()) {
            if (email.labels.contains(label)) result.add(email.emailId);
        }
        return result;
    }
}
```

**python**

```python
class Email:
    # One stored email: its recipient-facing labels, a many-to-many set
    # rather than a single, mutually exclusive folder assignment.
    def __init__(self, email_id):
        self.email_id = email_id
        self.labels = set()


class MailService:
    # Scores incoming email for spam signals, applies an initial label, and
    # manages a many-to-many labels-as-tags model where an email is stored
    # exactly once but can carry any number of simultaneous, non-exclusive labels.
    SPAM_THRESHOLD = 5.0

    def __init__(self):
        self.emails = {}

    def deliver_email(self, email_id, sender, subject, body):
        score = self._compute_spam_score(sender, subject, body)
        email = Email(email_id)
        email.labels.add("SPAM" if score >= self.SPAM_THRESHOLD else "INBOX")  # initial label based on the spam score
        self.emails[email_id] = email

    def _compute_spam_score(self, sender, subject, body):
        # A simplified, real point-based spam score combining a few genuine signals.
        score = 0
        if "free-prizes" in sender or "winner@" in sender:
            score += 3  # suspicious sender pattern
        upper_subject = subject.upper()
        if "URGENT" in upper_subject or "FREE MONEY" in upper_subject:
            score += 2  # suspicious phrasing
        link_count = body.count("http")  # crude link count by counting "http" occurrences
        if link_count >= 3:
            score += 3  # excessive link density
        return score

    def apply_label(self, email_id, label):
        self.emails[email_id].labels.add(label)  # additive: never affects any other label already applied

    def remove_label(self, email_id, label):
        self.emails[email_id].labels.discard(label)  # only removes this one label; the email and its other labels are untouched

    def labels_of(self, email_id):
        return self.emails[email_id].labels

    def emails_with_label(self, label):
        return [e.email_id for e in self.emails.values() if label in e.labels]


def main():
    mail = MailService()

    # A genuine, legitimate email: low spam score, delivered to the inbox.
    mail.deliver_email("email-1", "boss@company.com", "Meeting tomorrow", "Let's meet at 3pm to discuss the roadmap.")
    print("email-1 labels after delivery:", mail.labels_of("email-1"))

    # An obviously spammy email: suspicious sender, urgent subject, excessive links, high spam score.
    mail.deliver_email("email-2", "winner@free-prizes.biz", "URGENT: You have WON FREE MONEY",
                        "Click here http://x.co http://x.co http://x.co http://x.co http://x.co to claim your prize now!!!")
    print("email-2 labels after delivery:", mail.labels_of("email-2"))

    # Apply additional, simultaneous labels to email-1: labels are not mutually exclusive.
    mail.apply_label("email-1", "Work")
    mail.apply_label("email-1", "Important")
    print("email-1 labels after tagging Work and Important:", mail.labels_of("email-1"))

    # Archive email-1: only the Inbox label is removed, the email and its other labels remain.
    mail.remove_label("email-1", "INBOX")
    print("email-1 labels after archiving (Inbox removed, others remain):", mail.labels_of("email-1"))

    print("Emails currently in Inbox (should exclude archived email-1 and spam email-2):", mail.emails_with_label("INBOX"))
    print("Emails currently labeled Work (should still include email-1):", mail.emails_with_label("Work"))
    print("Emails currently labeled Spam (should include email-2):", mail.emails_with_label("SPAM"))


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
#include <algorithm>
using namespace std;

// One stored email: its recipient-facing labels, a many-to-many set rather
// than a single, mutually exclusive folder assignment.
struct Email {
    string emailId;
    set<string> labels;
};

// Scores incoming email for spam signals, applies an initial label, and
// manages a many-to-many labels-as-tags model where an email is stored
// exactly once but can carry any number of simultaneous, non-exclusive labels.
class MailService {
public:
    static constexpr double SPAM_THRESHOLD = 5.0;

    void deliverEmail(const string& emailId, const string& sender, const string& subject, const string& body) {
        double score = computeSpamScore(sender, subject, body);
        Email email;
        email.emailId = emailId;
        email.labels.insert(score >= SPAM_THRESHOLD ? "SPAM" : "INBOX"); // initial label based on the spam score
        emails[emailId] = email;
    }

    void applyLabel(const string& emailId, const string& label) {
        emails[emailId].labels.insert(label); // additive: never affects any other label already applied
    }

    void removeLabel(const string& emailId, const string& label) {
        emails[emailId].labels.erase(label); // only removes this one label; the email and its other labels are untouched
    }

    set<string> labelsOf(const string& emailId) {
        return emails[emailId].labels;
    }

    vector<string> emailsWithLabel(const string& label) {
        vector<string> result;
        for (const auto& entry : emails) {
            if (entry.second.labels.count(label)) result.push_back(entry.first);
        }
        return result;
    }

private:
    map<string, Email> emails;

    // A simplified, real point-based spam score combining a few genuine signals.
    double computeSpamScore(const string& sender, const string& subject, const string& body) {
        double score = 0;
        if (sender.find("free-prizes") != string::npos || sender.find("winner@") != string::npos) score += 3; // suspicious sender
        string upperSubject = subject;
        transform(upperSubject.begin(), upperSubject.end(), upperSubject.begin(), ::toupper);
        if (upperSubject.find("URGENT") != string::npos || upperSubject.find("FREE MONEY") != string::npos) score += 2; // suspicious phrasing
        int linkCount = 0;
        size_t pos = 0;
        while ((pos = body.find("http", pos)) != string::npos) { linkCount++; pos += 4; } // crude link count
        if (linkCount >= 3) score += 3; // excessive link density
        return score;
    }
};

void printSet(const string& label, const set<string>& s) {
    cout << label << ": {";
    bool first = true;
    for (const auto& item : s) {
        if (!first) cout << ", ";
        cout << item;
        first = false;
    }
    cout << "}" << endl;
}

int main() {
    MailService mail;

    // A genuine, legitimate email: low spam score, delivered to the inbox.
    mail.deliverEmail("email-1", "boss@company.com", "Meeting tomorrow", "Let's meet at 3pm to discuss the roadmap.");
    printSet("email-1 labels after delivery", mail.labelsOf("email-1"));

    // An obviously spammy email: suspicious sender, urgent subject, excessive links, high spam score.
    mail.deliverEmail("email-2", "winner@free-prizes.biz", "URGENT: You have WON FREE MONEY",
        "Click here http://x.co http://x.co http://x.co http://x.co http://x.co to claim your prize now!!!");
    printSet("email-2 labels after delivery", mail.labelsOf("email-2"));

    // Apply additional, simultaneous labels to email-1: labels are not mutually exclusive.
    mail.applyLabel("email-1", "Work");
    mail.applyLabel("email-1", "Important");
    printSet("email-1 labels after tagging Work and Important", mail.labelsOf("email-1"));

    // Archive email-1: only the Inbox label is removed, the email and its other labels remain.
    mail.removeLabel("email-1", "INBOX");
    printSet("email-1 labels after archiving (Inbox removed, others remain)", mail.labelsOf("email-1"));

    cout << "Emails currently in Inbox (should exclude archived email-1 and spam email-2): ";
    for (const auto& e : mail.emailsWithLabel("INBOX")) cout << e << " ";
    cout << endl;

    cout << "Emails currently labeled Work (should still include email-1): ";
    for (const auto& e : mail.emailsWithLabel("Work")) cout << e << " ";
    cout << endl;

    cout << "Emails currently labeled Spam (should include email-2): ";
    for (const auto& e : mail.emailsWithLabel("SPAM")) cout << e << " ";
    cout << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: incoming mail scored by a spam and phishing classifier and stored exactly once, with a many-to-many label index enabling flexible, non-destructive organization and a threading service grouping related messages.
- Capacity: billions of mailboxes, hundreds of billions of emails delivered per day, and a very large share of raw incoming mail actually being spam.
- The core techniques: multi-signal spam and phishing scoring, and a many-to-many labels-as-tags data model, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a mailbox-partitioned mail store holding each email exactly once, alongside a many-to-many label index tracking its current categorization.
- End-to-end workflows: a normal delivery-and-score flow and a non-destructive label-change flow, both traced as sequence diagrams.
- Consistency: immutable, strongly consistent email content once delivered, paired with an eventually consistent, cross-device label state.
- Trade-offs: many-to-many labels over a single stored copy versus a traditional single-folder model versus physically duplicating an email per folder, compared directly on organizational flexibility and safety against accidental data loss.
