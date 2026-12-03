# How would you write a script to validate YAML indentation errors before they break a deployment

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-validate-yaml-indentation-errors-before-they-break-a-deployment

#### **Interviewer:**

How would you write a script to validate YAML indentation errors before they break a deployment?

#### **Himanshu:**

Parsing every YAML file with a strict parser that fails clearly on malformed indentation rather than silently guessing.

Running that check as an early pipeline step so a malformed file never reaches the deployment stage.

#### **Interviewer:**

Why would you want a strict parser rather than a lenient one that tries to guess the intended structure?

#### **Himanshu:**

- A lenient parser could silently misinterpret ambiguous indentation producing an actual wrong structure
- That silent misinterpretation is far more dangerous than an explicit failure
- A strict parser surfaces the problem immediately rather than letting it propagate further downstream

#### **Interviewer:**

What would you include in the error message when the script catches a YAML indentation error?

#### **Himanshu:**

The exact file name and line number where the parser detected the problem.

That specific location saves whoever wrote the file from having to scan the entire document manually.

#### **Interviewer:**

Would you run this validation locally as a pre commit check as well as in the pipeline?

#### **Himanshu:**

Yes running it locally catches the mistake immediately while the pipeline check acts as a final safety net.

Relying on just the pipeline check alone means a slower feedback loop for the person who made the mistake.

#### **Interviewer:**

Have you built and used this kind of YAML validation and did it prevent a real deployment failure?

#### **Himanshu:**

Yes a pre commit hook and pipeline step both validated YAML files before they could reach a deployment step.

It once caught a subtle indentation mistake that would have caused kubectl apply to misinterpret the manifest's structure.

That early catch saved time compared to debugging a confusing deployment failure directly against the real cluster.
