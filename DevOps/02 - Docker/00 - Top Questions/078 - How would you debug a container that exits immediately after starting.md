# How would you debug a container that exits immediately after starting

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-debug-a-container-that-exits-immediately-after-starting

#### **Interviewer:**

A container exits immediately after starting. How would you debug that?

#### **Himanshu:**

Docker ps -a first to check its exit code. That alone often narrows things down considerably.

Docker logs against that stopped container comes right after to see whatever output the application produced before it exited.

#### **Interviewer:**

What if the logs are empty or too generic to tell you anything useful?

#### **Himanshu:**

That usually means the process is failing very early before the application has even gotten far enough to log anything meaningful.

Overriding the container's entrypoint to drop into a shell instead lets you manually run the actual intended startup command and see exactly what error appears.

#### **Interviewer:**

What are some of the most common actual root causes of a container exiting immediately like this?

#### **Himanshu:**

- A missing required environment variable the application expects to be set at startup
- A configuration file the application expects that is not present inside the container
- The main process itself crashing on startup due to a application bug
- The CMD or ENTRYPOINT referencing an executable that does not exist at that path

#### **Interviewer:**

Does the specific exit code itself give a useful hint about which of these it might be?

#### **Himanshu:**

Yes. Exit code 127 typically means command not found pointing straight at a missing executable or an incorrect path.

Exit code 1 is more generic and usually worth checking the actual logs closely for.

Exit code 126 usually means the command exists but is not executable often a missing execute permission.

#### **Interviewer:**

Have you had a real case where overriding the entrypoint to debug interactively revealed the root cause quickly?

#### **Himanshu:**

Yes. A container was exiting immediately with no useful log output at all.

Overriding the entrypoint to drop into a shell revealed the actual startup script itself was missing execute permission.

A build step had copied it in without preserving that permission bit. Adding an explicit chmod in the Dockerfile fixed it immediately.
