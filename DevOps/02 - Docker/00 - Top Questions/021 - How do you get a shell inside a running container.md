# How do you get a shell inside a running container

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-get-a-shell-inside-a-running-container

#### **Interviewer:**

How do you get a shell inside a running container?

#### **Himanshu:**

Docker exec -it followed by the container name and the shell command.

Bash or sh depending on what the image includes.

The -it flags allocate an interactive terminal. Without them you would not get a usable interactive prompt.

#### **Interviewer:**

What if the image does not have bash available only a minimal shell?

#### **Himanshu:**

Alpine based images commonly only include sh not bash.

Bash is not part of Alpine's minimal base package set.

Docker exec -it container sh works fine in that case.

Trying bash on an image that does not have it just returns an executable not found error.

#### **Interviewer:**

What about distroless images which do not even have a shell at all?

#### **Himanshu:**

There docker exec simply cannot give you an interactive shell. There is nothing to exec into.

Debugging a distroless container usually means attaching an ephemeral debug container that shares its process namespace.

Using kubectl debug in a Kubernetes context or reproducing the issue in a non distroless build of the same image specifically for debugging.

#### **Interviewer:**

Is docker exec the same thing as docker attach? People sometimes use them interchangeably.

#### **Himanshu:**

No. They do quite different things even though people do sometimes confuse them.

Docker exec starts a brand new process inside the already running container's namespaces alongside its main process.

Docker attach connects your terminal directly to the container's existing main process. Its actual PID 1 not a new separate process.

Using docker exec to poke around is much safer since you are not touching the main process directly.

Accidentally sending a signal through an attached terminal to PID 1 can stop the container entirely.

#### **Interviewer:**

Have you had a close call using docker attach instead of docker exec?

#### **Himanshu:**

Yes. Someone attached to a container to check something quickly then pressed Ctrl C out of habit.

That Ctrl C went straight to the container's main process stopping the entire container unexpectedly.

They had meant to just detach and move on. Docker exec would not have had that risk at all since it runs as a separate process.

Since then the standing habit is docker exec by default for any interactive poking around.
