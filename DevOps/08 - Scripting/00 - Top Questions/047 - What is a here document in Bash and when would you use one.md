# What is a here document in Bash and when would you use one

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-a-here-document-in-bash-and-when-would-you-use-one

#### **Interviewer:**

What is a here document in Bash and when would you use one?

#### **Himanshu:**

A here document lets a script embed a multi line block of text directly inline rather than reading from a separate file.

It is useful for generating configuration files or sending multi line input to a command without an actual external file.

#### **Interviewer:**

Why would you prefer a here document over writing that text to a separate file first?

#### **Himanshu:**

- Keeping the content directly next to the code that uses it improves readability
- It avoids managing an extra separate file just for embedded text
- A here document makes the script self contained without external file dependencies

#### **Interviewer:**

Would you use a here document for sensitive content like a template containing secrets?

#### **Himanshu:**

Not directly embedding real secret values. Sensitive content should come from a secrets manager rather than being hardcoded.

A here document is fine for the surrounding template structure as long as the actual secret values get injected separately.

#### **Interviewer:**

What would you watch out for regarding variable expansion inside a here document?

#### **Himanshu:**

Whether variables get expanded depends on how the here document delimiter is quoted at the start.

Forgetting that detail could cause a variable to either expand unexpectedly or stay literal when you wanted it expanded.

#### **Interviewer:**

Have you used a here document in a real script and what did it help generate?

#### **Himanshu:**

Yes I used one to generate a configuration file for a service directly from within a provisioning script.

Keeping that template inline made the script easier to read since the config structure was visible right where it was used.

It avoided needing a separate template file just for that one small piece of generated configuration.
