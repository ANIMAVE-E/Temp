# What is JSON parsing in Python and how would you handle malformed JSON gracefully

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-json-parsing-in-python-and-how-would-you-handle-malformed-json-gracefully

#### **Interviewer:**

What is JSON parsing in Python and how would you handle malformed JSON gracefully?

#### **Himanshu:**

Python's json module parses a string into native Python objects like dictionaries and lists for actual use.

Handling malformed JSON means catching the decode exception and responding with a clear actionable error rather than crashing.

#### **Interviewer:**

Why would you want a clear error message rather than letting the script crash on malformed JSON?

#### **Himanshu:**

- A vague crash gives no indication of what data caused the failure
- A clear error including the source of the bad JSON speeds up debugging significantly
- Graceful handling lets the script continue processing other valid data if appropriate

#### **Interviewer:**

Would you try to partially recover data from malformed JSON or simply reject it outright?

#### **Himanshu:**

Rejecting it outright is safer in most cases since partially parsed data could be misleading or incomplete.

I would log the rejected input for review rather than attempt fragile recovery that could introduce actual incorrect data.

#### **Interviewer:**

What would you do if malformed JSON was coming from an external system you did not control?

#### **Himanshu:**

Logging it with enough context to raise with that external system's owner rather than silently working around it.

Silently working around malformed input just hides a real upstream problem that should get fixed at the source.

#### **Interviewer:**

Have you dealt with malformed JSON from a real external system before?

#### **Himanshu:**

Yes an external webhook payload occasionally arrived with malformed JSON due to a bug on the sender's side.

Our script caught the decode error logged the raw payload and alerted rather than crashing the entire processing pipeline.

That logging gave us the evidence needed to raise the issue with the external team and get it properly fixed.
