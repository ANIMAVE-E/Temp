# How would you write a Python script to compare two JSON configuration files and report differences

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-compare-two-json-configuration-files-and-report-differences

#### **Interviewer:**

How would you write a Python script to compare two JSON configuration files and report the actual differences?

#### **Himanshu:**

Parsing both files into Python dictionaries then recursively comparing keys and values between them.

Reporting each added removed or changed field rather than treating the comparison as a flat undifferentiated diff.

#### **Interviewer:**

Why would you need recursive comparison rather than a simple top level key comparison?

#### **Himanshu:**

- JSON configuration often nests several levels deep
- A top level only comparison would miss a difference buried inside a nested object
- Recursive comparison catches a change no matter how deeply it is nested

#### **Interviewer:**

What would you do if a field's value changed type between the two files rather than just its value?

#### **Himanshu:**

Flagging that explicitly as a distinct kind of change since a type change often signals something significant.

That explicit flag draws more attention than treating it the same as a simple value change within the same type.

#### **Interviewer:**

Would you build this comparison logic yourself or reach for an existing library handling deep diffs?

#### **Himanshu:**

For simple structures writing it myself keeps things lightweight. For anything complex an existing deep diff library saves time.

Existing libraries already handle edge cases like array reordering that a hand rolled comparison might easily get wrong.

#### **Interviewer:**

Have you built and used this kind of JSON diff script for a real configuration review process?

#### **Himanshu:**

Yes I built a script comparing configuration between two versions before a change was approved and merged.

It made reviews faster since reviewers could see the actual specific differences rather than manually comparing two large files.

That clarity once caught an accidental unrelated field change that would have been easy to overlook otherwise.
