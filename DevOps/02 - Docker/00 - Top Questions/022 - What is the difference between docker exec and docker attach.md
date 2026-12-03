# What is the difference between docker exec and docker attach

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-docker-exec-and-docker-attach

#### **Interviewer:**

What is the difference between docker exec and docker attach?

#### **Himanshu:**

Docker exec runs a brand new process inside a container's existing namespaces separate from whatever the container's main process is doing.

Docker attach connects your terminal directly to the container's already running main process. Its stdin stdout and stderr.

#### **Interviewer:**

Can you give a concrete scenario where you would specifically want attach rather than exec?

#### **Himanshu:**

If a container's main process is an interactive program that reads from stdin and you need to send it input directly.

Attach connects you to that exact process's stdin.

Exec by contrast would start a completely separate new process. It has no way to inject input into the main process's own stdin since it is not the same process at all.

#### **Interviewer:**

Why is exec generally safer or more commonly recommended for routine debugging then?

#### **Himanshu:**

Because it isolates your debugging session from the container's actual main process entirely.

Running a shell via exec to poke around and check files and inspect environment variables cannot accidentally affect the main process's own execution.

It is a fully independent process from the start.

Attach by contrast puts you directly in the same stream as the main process. A stray Ctrl C or an unexpected signal can affect that process directly.

#### **Interviewer:**

Does exec create any lasting change to the container or is it fully transient?

#### **Himanshu:**

The process it starts is transient. It exits and is gone once you exit that shell or command. It does not persist as part of the container's own definition.

Any changes made to the filesystem from within that exec session do persist though since they land in the container's writable layer.

Exactly the same as if the main process itself had made those changes.

#### **Interviewer:**

Have you used docker exec to fix something live inside a running container rather than just to inspect it?

#### **Himanshu:**

Yes. In a emergency I once used exec to patch a config file directly inside a running container to stop an active incident.

Buying time before a proper fix could be built tested and redeployed through the normal pipeline.

That kind of direct live patch is very much a last resort.

It does not persist across a container restart or redeploy and skips code review and testing entirely.

But for stopping active bleeding during a real incident it can be the right call when minutes matter.
