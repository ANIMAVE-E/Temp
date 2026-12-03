# What is a named volume in Docker

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-named-volume-in-docker

#### **Interviewer:**

What is a named volume in Docker?

#### **Himanshu:**

Storage managed entirely by Docker itself identified by a name that exists independently of any specific container's lifecycle.

You create it once with docker volume create. Any container can mount it. Its data persists across container removal and recreation.

#### **Interviewer:**

Where does a named volume's actual data physically live on the host?

#### **Himanshu:**

Under Docker's own managed storage area typically var lib docker volumes in a location Docker controls entirely.

You are not meant to interact with that location directly.

You interact with the volume only through Docker's own commands and container mounts.

#### **Interviewer:**

Why would you choose a named volume over just writing data inside the container's own writable layer?

#### **Himanshu:**

Because the container's writable layer is deleted entirely when the container is removed. Any data stored only there is gone with it.

A named volume survives that removal. A new container can be created and immediately mount the same volume.

It picks up right where the previous container left off with the same data intact.

#### **Interviewer:**

Can you give a concrete example of when this matters?

#### **Himanshu:**

A database container is the classic case. You absolutely do not want your actual data disappearing every time that container gets recreated.

- Mount a named volume at the database's data directory inside the container
- The database container itself can be freely stopped removed and recreated from a newer image
- The named volume and the actual data within it persists across all of that

#### **Interviewer:**

Have you seen data loss happen because someone did not use a named volume for something that needed one?

#### **Himanshu:**

Yes. An early version of a service stored uploaded files directly inside the container's own filesystem with no volume mounted at all.

A routine redeploy recreated the container from a fresh image.

Every uploaded file that had only existed in the old container's writable layer was gone instantly with no warning.

Moving that upload directory onto a named volume became a hard requirement for every service going forward after that incident.
