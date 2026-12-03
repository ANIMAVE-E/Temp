# What is the difference between structured and unstructured logging

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-structured-and-unstructured-logging

#### **Interviewer:**

What is the difference between structured and unstructured logging?

#### **Himanshu:**

Structured logging writes entries as defined fields while unstructured logging writes a free form text message.

Structured logs are machine parseable by design while unstructured logs require pattern matching to extract anything useful.

#### **Interviewer:**

Why does that distinction matter more as a system's log volume grows?

#### **Himanshu:**

- At low volume a human can scan unstructured text without much trouble
- At high volume automated filtering and aggregation become necessary
- Automated tooling works reliably against structured fields but struggles against free form text

#### **Interviewer:**

Would you convert an existing unstructured logging system all at once or gradually?

#### **Himanshu:**

Gradually. Migrating service by service avoids a risky big bang change touching every logging call at once.

Each converted service immediately becomes easier to search while the rest catch up over time.

#### **Interviewer:**

What would you do about unstructured third party logs you cannot control?

#### **Himanshu:**

Adding a parsing step at ingestion that extracts whatever structure is reliably present from that third party format.

Even partial structure extracted at ingestion is better than leaving that data fully opaque downstream.

#### **Interviewer:**

Have you dealt with a mix of structured and unstructured logs in the same pipeline?

#### **Himanshu:**

Yes some of our older services still logged unstructured text while newer ones were fully structured.

We built ingestion time parsing for the older format so both ended up searchable through the same interface.

That bridge let us migrate the older services on our own timeline without losing search coverage in the meantime.
