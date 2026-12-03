# What is the difference between EXPOSE and -p when publishing ports

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-expose-and-p-when-publishing-ports

#### **Interviewer:**

What is the difference between the EXPOSE instruction and the -p flag for publishing ports?

#### **Himanshu:**

EXPOSE is purely documentation embedded in the image itself. It does not publish or open anything at all on its own.

-p on docker run is what creates the real mapping between a port on the host and a port inside the container.

#### **Interviewer:**

If EXPOSE does not do anything functional why does it exist at all in the Dockerfile spec?

#### **Himanshu:**

It serves as useful self documenting metadata for anyone reading the Dockerfile or inspecting the image.

It also has one small functional side effect. Docker run -P automatically publishes every port listed in EXPOSE to a randomly assigned host port.

The specific mapping still needs -p if you want a fixed predictable host port.

#### **Interviewer:**

Can you clarify what happens if a Dockerfile has an EXPOSE instruction but the container is run without any -p flag at all?

#### **Himanshu:**

The container runs completely normally and the application inside it listens on that port exactly as expected.

Without -p that port is not reachable from outside the container at all.

#### **Interviewer:**

Is EXPOSE ever required for -p to work correctly?

#### **Himanshu:**

No. -p works completely independently of whether EXPOSE was ever declared in the Dockerfile at all.

- EXPOSE is documentation only with no actual functional networking effect on its own
- -p is the actual mechanism that creates a real functioning port mapping
- -P publishes every EXPOSEd port automatically but to a randomly chosen host port

#### **Interviewer:**

Have you seen someone confused by this distinction assuming EXPOSE alone was enough to make a service reachable?

#### **Himanshu:**

Yes. Someone added EXPOSE 8080 to a Dockerfile and was confused why they still could not reach the service from outside.

Once we clarified that EXPOSE is purely documentation adding the correct -p flag when running the container resolved the issue immediately.
