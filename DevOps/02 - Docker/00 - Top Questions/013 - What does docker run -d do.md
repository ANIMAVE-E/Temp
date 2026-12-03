# What does docker run -d do

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-does-docker-run-d-do

#### **Interviewer:**

What does the -d flag do with docker run?

#### **Himanshu:**

It runs the container in detached mode in the background.

It immediately returns your terminal instead of attaching to the container's output.

Without -d the container runs in the foreground and your terminal stays attached until it exits.

#### **Interviewer:**

Why does detached mode matter for how you operate containers in production?

#### **Himanshu:**

Almost every real service needs to keep running independently of whatever terminal session started it.

Running detached means the container keeps running after you close your terminal or disconnect from SSH.

That is exactly the behavior you want for a long running service.

#### **Interviewer:**

If a container is running detached how would you still see its output when you need to check on it?

#### **Himanshu:**

Docker logs with the container name or ID shows the accumulated stdout and stderr output.

Adding -f follows the logs in real time similar to tail -f on a regular log file.

#### **Interviewer:**

Is there a difference between detaching from an already running attached container versus starting one detached from the beginning?

#### **Himanshu:**

Functionally the end state is similar but the mechanism differs.

Ctrl P then Ctrl Q detaches from a currently attached container without stopping it.

Starting with -d never attaches in the first place.

Using Ctrl C on an attached container by contrast usually sends a signal to the main process and can stop it.

That surprises people who expect it to behave like detaching.

#### **Interviewer:**

Have you seen someone run into trouble specifically because they misunderstood detached versus attached mode?

#### **Himanshu:**

Yes. Someone ran a container in the foreground during a demo then pressed Ctrl C to switch to another terminal.

They did not realize that stopped the container entirely rather than just detaching.

They had to restart it and lost a few minutes scrambling mid demo.

Since then the habit on our team is to default to -d for anything meant to keep running.

We reserve foreground mode specifically for quick throwaway debugging sessions.
