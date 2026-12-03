# Stack Overflow

*Low Level Design Interview Practice › Social & Content Platforms*

Difficulty: **N/A** · Asked: **Medium** · Companies: Microsoft, Google, Quora · Full Access

Source: https://algorithmxlr8.io/lld-problems/stack-overflow

## Content

## 1. Problem Statement

Design the core of a **question-and-answer platform like Stack Overflow**: users post questions, other users post answers, and the community votes answers (and questions) up or down. Every vote does double duty: it changes the post's visible score, and it changes the post author's **reputation**, a running score that gates certain privileges. Casting a **downvote specifically requires the voter to have already earned enough reputation**, and a question's author can mark one answer as **accepted**, which grants a further reputation bonus to both the answerer and the asker.- **Actors:** User (asks questions, posts answers, casts votes, accepts an answer), QAService (the core orchestrator).
- **Scope:** question and answer posting, a vote-driven reputation system with a reputation-gated permission, and accepted-answer bonuses.

The distinguishing mechanic is a reputation system used as an earned, positive-currency permission gate, the inverse of Library Management System's fine-balance gate, which instead blocks an action once a penalty accumulates too high.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Ask a question:** a user posts a question with a title and body.
- **Post an answer:** a user posts an answer to an existing question.
- **Vote:** a user upvotes or downvotes a question or an answer, changing its score and the author's reputation.
- **Accept an answer:** the question's author marks one answer as the accepted answer, granting a reputation bonus.
- **Reputation-gated downvoting:** casting a downvote requires the voter to already hold a minimum amount of reputation.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/stack-overflow/1784920315408-494668450.png)

- **Scalability:** supporting many users, questions, answers, and votes must not require touching existing voting logic.
- **Extensibility:** new reputation rules (a different point scheme, additional privilege thresholds) should plug in without rewriting the service.
- **Maintainability:** reputation rules, notification, and post id creation are isolated in their own classes.
- **Performance:** checking whether a user has already voted on a post is O(1) via a vote record lookup.
- **Thread safety:** two votes on the same post submitted concurrently must not corrupt its score or double-count reputation.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- What is the exact reputation threshold required to cast a downvote?
- Can a user change or retract their vote after casting it, or is a vote permanent once cast?
- Should reputation ever decrease below a floor (for example, never below 1), or can it go arbitrarily low?
- Can a question have more than one accepted answer, or is it strictly one at a time?
- Should there be additional reputation-gated privileges beyond downvoting, such as editing others' posts or closing questions?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Downvoting requires a reputation of at least 125, matching the well-known real-world threshold this design is modeled after.
- A vote is permanent once cast; a user cannot vote twice on the same post, and there is no retract or change-vote operation in this design.
- A user cannot vote on their own question or answer.
- A question has at most one accepted answer at a time; accepting a new answer would replace any previous acceptance (not implemented as a separate un-accept flow here, noted as a follow-up).
- Reputation values are not floored at a minimum in this design; a very active downvoter with few of their own posts upvoted could theoretically go low, which real platforms typically guard against with a floor, noted in the improvements section.

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/stack-overflow/1784920316865-367020419.png)

- **User:** a member with a reputation score.
- **Question:** a post with a title, body, score, and an optional accepted answer.
- **Answer:** a post responding to a question, with its own score and an accepted flag.
- **VoteRecord:** a record of one user's vote on one post, used to prevent duplicate voting.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/stack-overflow/1784920318413-685751504.png)

- **User to Question** and **User to Answer** are both one-to-many.
- **Question to Answer** is one-to-many.
- **User to VoteRecord** is one-to-many, and each VoteRecord references exactly one question or answer.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/stack-overflow/1784920330898-987325635.png)

---

## 9. Design Patterns Used

Three patterns keep reputation rules, notification, and id generation **decoupled from the core service**.

### 9.1 Strategy Pattern (Reputation Rules)

**Why needed:** how many reputation points a vote or an accepted answer is worth is a policy decision (these exact numbers are famously stable in the real product this is modeled on, but a different site could reasonably tune them) that changes independently of the voting workflow itself.

![](../images/stack-overflow/1784920319900-91522562.png)

**Why it is the best fit:** a new point scheme is a new strategy implementation, with zero changes to QAService. **What it solves:** it isolates a frequently-debated policy (how much should this action be worth) from stable orchestration logic.

### 9.2 Observer Pattern (Notifications)

**Why needed:** votes cast, votes rejected, and answers accepted are all events a real Q&A platform would want to react to (reputation change notifications, badge awards, email digests).

![](../images/stack-overflow/1784920321429-295767063.png)

**Why it is the best fit:** QAService does not need to know who is listening. **What it solves:** it decouples the core voting workflow from side effects.

### 9.3 Factory Pattern (Post Id Creation)

**Why needed:** question ids and answer ids should not be generated ad hoc across calling code.

![](../images/stack-overflow/1784920322850-233306575.png)

**Why it is the best fit:** every question and answer is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **User:** attributes userId, name, reputation; responsibility: track a member's earned standing.
- **Question:** attributes questionId, authorId, title, score, acceptedAnswerId; responsibility: represent one asked question.
- **Answer:** attributes answerId, questionId, authorId, score, isAccepted; responsibility: represent one answer to a question.
- **VoteRecord:** attributes voterId, postId, voteType; responsibility: remember that a specific user has already voted on a specific post.
- **PostIdFactory:** methods nextQuestionId, nextAnswerId; responsibility: generate sequential, correctly-prefixed ids.
- **QAService:** the orchestrator; responsibility: validate and apply votes, process answer acceptance, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/stack-overflow/1784920324363-595031250.png)

- **ReputationStrategy:** pointsForVote(postType, voteType) and pointsForAccept(role): abstract away exactly how many reputation points an action is worth.
- **QAObserver:** onVoteCast / onVoteRejected / onAnswerAccepted: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **successful upvote**, a **downvote rejected for insufficient reputation**, and an **answer acceptance granting a dual reputation bonus**.

### 12.1 Successful Upvote

![](../images/stack-overflow/1784920332800-506313250.png)

### 12.2 Downvote Rejected for Insufficient Reputation

![](../images/stack-overflow/1784920334509-15082537.png)

### 12.3 Accepting an Answer

![](../images/stack-overflow/1784920336025-661937018.png)

---

## 13. Important Workflows

The **voting and acceptance workflows**, alongside their rejection branches, look like this:

![](../images/stack-overflow/1784920325874-151793780.png)

- **Vote path:** cast vote → not a self-vote and not a duplicate → if downvote, reputation meets threshold → apply score and reputation changes.
- **Vote rejection paths:** cast vote → self-vote or duplicate vote → rejected, or → downvote below reputation threshold → rejected.
- **Accept path:** accept answer → caller is the question author → mark accepted, grant bonuses to both the answerer and the asker.
- **Accept rejection path:** accept answer → caller is not the question author → rejected.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **castVote(voterId, postId, voteType):** validates and applies a vote, or throws if disallowed.
- **acceptAnswer(callerId, questionId, answerId):** marks an answer accepted and grants the reputation bonus, or throws if the caller is not the question's author.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/stack-overflow/1784920327379-338142026.png)

- **VotingNotAllowedException:** thrown for self-voting, duplicate voting, or attempting to downvote below the reputation threshold, carrying the specific reason.
- **UnauthorizedAcceptException:** thrown when anyone other than the question's author tries to accept an answer.
- **InvalidPostException:** thrown on an unknown question or answer id.

---

## 16. Concurrency Considerations

The **critical race** is two votes on the same post submitted at nearly the same moment.

![](../images/stack-overflow/1784920328879-116604618.png)

Synchronizing the duplicate-check-and-record step per post ensures a user cannot ever have two votes recorded on the same post, even under concurrent requests.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new reputation scheme (a beta-site point structure, seasonal bonus events) is a new ReputationStrategy implementation.
- A new notification channel (badges, email digests) is a new QAObserver implementation.
- Additional reputation-gated privileges (editing others' posts, closing questions) can reuse the same threshold-check pattern established for downvoting.
- Vote retraction can be added as a new service method without restructuring the existing vote-record model.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** User tracks its own reputation, ReputationStrategy decides point values, QAObserver reacts to events, each for one reason to change.
- **Open/Closed:** new reputation or notification behavior extends via new classes, not edits to QAService.
- **Liskov Substitution:** any ReputationStrategy or QAObserver implementation can replace another without breaking the service.
- **Interface Segregation:** QAObserver exposes only the three lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** QAService depends on the ReputationStrategy and QAObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A user with exactly 125 reputation is allowed to downvote, since the check is "at least" the threshold, not strictly greater.
- A question author accepting an answer that was already accepted simply re-applies the same acceptance state (idempotent), rather than double-granting the bonus, since acceptance is checked before granting.
- A user tries to vote on their own answer to someone else's question, still rejected as a self-vote regardless of whose question it is under.
- Accepting a different answer on a question that already has an accepted answer replaces the previous acceptance.

---

## 20. Complexity Analysis

- **castVote:** O(1) for the self-vote check, the duplicate-vote lookup, and applying score and reputation changes.
- **acceptAnswer:** O(1) to verify authorship and apply the dual reputation bonus.
- **Space:** O(users + questions + answers + vote records) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/stack-overflow/1784920337586-879598891.png)

- A unique index on VoteRecord(voterId, postId) enforces the one-vote-per-user-per-post rule directly at the database level.
- An index on Answer(questionId) speeds up loading every answer for a given question.

---

## 22. Improvements & Follow-Up Questions

- Floor reputation at a minimum value (for example never below 1), matching how most real platforms guard against reputation going negative.
- Support vote retraction, allowing a user to remove a previously cast vote.
- Add additional reputation-gated privileges beyond downvoting, reusing the same threshold-check pattern.
- Model a full badge and privilege-unlock system layered on top of the existing reputation tracking.

---

## Complete Code Implementation

VoteType, User, Question, Answer, VoteRecord and PostIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        PostIdFactory factory = new PostIdFactory();
        User alice = new User("U1", "Alice", 1);
        User carol = new User("U2", "Carol", 200);

        Question question = new Question(factory.nextQuestionId(), alice.getUserId(), "How do I reverse a linked list?");
        Answer answer = new Answer(factory.nextAnswerId(), question.getQuestionId(), carol.getUserId());
        VoteRecord vote = new VoteRecord(alice.getUserId(), answer.getAnswerId(), VoteType.UPVOTE);

        answer.adjustScore(1);
        carol.addReputation(10);
        answer.setAccepted(true);
        question.setAcceptedAnswerId(answer.getAnswerId());

        System.out.println("Question " + question.getQuestionId() + " by " + question.getAuthorId() + " has score " + question.getScore());
        System.out.println("Answer " + answer.getAnswerId() + " on " + answer.getQuestionId() + " by " + answer.getAuthorId() + " has score " + answer.getScore());
        System.out.println("Vote recorded: " + vote.getVoterId() + " on " + vote.getPostId());
        System.out.println(carol.getName() + " now has reputation " + carol.getReputation());
        System.out.println("Accepted answer for " + question.getQuestionId() + ": " + question.getAcceptedAnswerId() + (answer.isAccepted() ? " (accepted)" : " (open)"));
        System.out.println("Next question id: " + factory.nextQuestionId());
    }
}

// The two kinds of votes a user can cast on a post.
enum VoteType {
    UPVOTE,   // increases score and author reputation
    DOWNVOTE  // decreases score and author reputation, costs the voter reputation too
}

// A member of the site with an earned reputation score.
class User {
    private final String userId;  // unique id
    private final String name;    // display name
    private int reputation;        // earned standing, gates certain actions

    public User(String userId, String name, int reputation) {
        this.userId = userId;      // store id
        this.name = name;           // store name
        this.reputation = reputation; // store starting reputation
    }

    public String getUserId() { return userId; }         // id getter
    public String getName() { return name; }               // name getter
    public int getReputation() { return reputation; }        // reputation getter
    public void addReputation(int amount) { reputation += amount; } // adjust reputation up or down
}

// A question posted by a user.
class Question {
    private final String questionId; // unique id, e.g. Q1
    private final String authorId;    // who asked it
    private final String title;        // question title
    private int score;                  // net upvotes minus downvotes
    private String acceptedAnswerId;     // null until an answer is accepted

    public Question(String questionId, String authorId, String title) {
        this.questionId = questionId; // store id
        this.authorId = authorId;      // store author
        this.title = title;             // store title
        this.score = 0;                  // starts at zero
        this.acceptedAnswerId = null;     // no accepted answer yet
    }

    public String getQuestionId() { return questionId; }      // id getter
    public String getAuthorId() { return authorId; }            // author getter
    public int getScore() { return score; }                      // score getter
    public void adjustScore(int delta) { score += delta; }         // apply a vote's effect
    public String getAcceptedAnswerId() { return acceptedAnswerId; } // accepted getter
    public void setAcceptedAnswerId(String answerId) { this.acceptedAnswerId = answerId; } // accepted setter
}

// An answer posted to a question.
class Answer {
    private final String answerId;    // unique id, e.g. A1
    private final String questionId;   // which question this answers
    private final String authorId;      // who answered
    private int score;                   // net upvotes minus downvotes
    private boolean isAccepted;           // whether this is the accepted answer

    public Answer(String answerId, String questionId, String authorId) {
        this.answerId = answerId;    // store id
        this.questionId = questionId; // store question reference
        this.authorId = authorId;      // store author
        this.score = 0;                 // starts at zero
        this.isAccepted = false;         // not accepted yet
    }

    public String getAnswerId() { return answerId; }       // id getter
    public String getQuestionId() { return questionId; }     // question getter
    public String getAuthorId() { return authorId; }          // author getter
    public int getScore() { return score; }                     // score getter
    public void adjustScore(int delta) { score += delta; }        // apply a vote's effect
    public boolean isAccepted() { return isAccepted; }             // accepted getter
    public void setAccepted(boolean accepted) { this.isAccepted = accepted; } // accepted setter
}

// Records that a specific user has already voted on a specific post.
class VoteRecord {
    private final String voterId;  // who voted
    private final String postId;    // which question or answer
    private final VoteType voteType; // up or down

    public VoteRecord(String voterId, String postId, VoteType voteType) {
        this.voterId = voterId;   // store voter
        this.postId = postId;      // store post
        this.voteType = voteType;   // store vote type
    }

    public String getVoterId() { return voterId; }  // voter getter
    public String getPostId() { return postId; }      // post getter
}

// Creates sequential, correctly-prefixed ids for questions and answers.
class PostIdFactory {
    private int questionCounter = 0; // running id counter for questions
    private int answerCounter = 0;    // running id counter for answers

    public String nextQuestionId() {
        questionCounter++;                  // bump id counter
        return "Q" + questionCounter;        // e.g. Q1
    }

    public String nextAnswerId() {
        answerCounter++;                    // bump id counter
        return "A" + answerCounter;          // e.g. A1
    }
}

```

**python**

```python
from enum import Enum

# The two kinds of votes a user can cast on a post.
class VoteType(Enum):
    UPVOTE = "UPVOTE"     # increases score and author reputation
    DOWNVOTE = "DOWNVOTE"  # decreases score and author reputation, costs the voter reputation too

# A member of the site with an earned reputation score.
class User:
    def __init__(self, user_id, name, reputation):
        self.user_id = user_id      # unique id
        self.name = name              # display name
        self.reputation = reputation  # earned standing, gates certain actions

    def add_reputation(self, amount):
        self.reputation += amount  # adjust reputation up or down

# A question posted by a user.
class Question:
    def __init__(self, question_id, author_id, title):
        self.question_id = question_id  # unique id, e.g. Q1
        self.author_id = author_id        # who asked it
        self.title = title                  # question title
        self.score = 0                       # starts at zero
        self.accepted_answer_id = None        # no accepted answer yet

    def adjust_score(self, delta):
        self.score += delta  # apply a vote's effect

# An answer posted to a question.
class Answer:
    def __init__(self, answer_id, question_id, author_id):
        self.answer_id = answer_id      # unique id, e.g. A1
        self.question_id = question_id    # which question this answers
        self.author_id = author_id          # who answered
        self.score = 0                       # starts at zero
        self.is_accepted = False              # not accepted yet

    def adjust_score(self, delta):
        self.score += delta  # apply a vote's effect

# Records that a specific user has already voted on a specific post.
class VoteRecord:
    def __init__(self, voter_id, post_id, vote_type):
        self.voter_id = voter_id  # who voted
        self.post_id = post_id      # which question or answer
        self.vote_type = vote_type   # up or down

# Creates sequential, correctly-prefixed ids for questions and answers.
class PostIdFactory:
    def __init__(self):
        self.question_counter = 0  # running id counter for questions
        self.answer_counter = 0      # running id counter for answers

    def next_question_id(self):
        self.question_counter += 1  # bump id counter
        return f"Q{self.question_counter}"  # e.g. Q1

    def next_answer_id(self):
        self.answer_counter += 1  # bump id counter
        return f"A{self.answer_counter}"  # e.g. A1

def main():
    factory = PostIdFactory()
    alice = User("U1", "Alice", 1)
    carol = User("U2", "Carol", 200)

    question = Question(factory.next_question_id(), alice.user_id, "How do I reverse a linked list?")
    answer = Answer(factory.next_answer_id(), question.question_id, carol.user_id)
    vote = VoteRecord(alice.user_id, answer.answer_id, VoteType.UPVOTE)

    answer.adjust_score(1)
    carol.add_reputation(10)
    answer.is_accepted = True
    question.accepted_answer_id = answer.answer_id

    print(f"Question {question.question_id} by {question.author_id} has score {question.score}")
    print(f"Answer {answer.answer_id} on {answer.question_id} by {answer.author_id} has score {answer.score}")
    print(f"Vote recorded: {vote.voter_id} on {vote.post_id}")
    print(f"{carol.name} now has reputation {carol.reputation}")
    status = " (accepted)" if answer.is_accepted else " (open)"
    print(f"Accepted answer for {question.question_id}: {question.accepted_answer_id}{status}")
    print(f"Next question id: {factory.next_question_id()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// The two kinds of votes a user can cast on a post.
enum class VoteType { UPVOTE, DOWNVOTE };

// A member of the site with an earned reputation score.
class User {
public:
    string userId;   // unique id
    string name;       // display name
    int reputation;      // earned standing, gates certain actions

    User() {}
    User(string id, string n, int rep) : userId(id), name(n), reputation(rep) {}
    // constructor stores id, name, and starting reputation

    void addReputation(int amount) { reputation += amount; } // adjust reputation up or down
};

// A question posted by a user.
class Question {
public:
    string questionId;    // unique id, e.g. Q1
    string authorId;        // who asked it
    string title;             // question title
    int score;                  // net upvotes minus downvotes
    string acceptedAnswerId;     // empty until an answer is accepted

    Question() : score(0) {}
    Question(string id, string author, string t) : questionId(id), authorId(author), title(t), score(0) {}
    // constructor stores id, author, and title; starts with score 0 and no accepted answer

    void adjustScore(int delta) { score += delta; } // apply a vote's effect
};

// An answer posted to a question.
class Answer {
public:
    string answerId;      // unique id, e.g. A1
    string questionId;       // which question this answers
    string authorId;           // who answered
    int score;                    // net upvotes minus downvotes
    bool isAccepted;                // whether this is the accepted answer

    Answer() : score(0), isAccepted(false) {}
    Answer(string id, string qId, string author) : answerId(id), questionId(qId), authorId(author), score(0), isAccepted(false) {}
    // constructor stores id, question reference, and author; starts with score 0, not accepted

    void adjustScore(int delta) { score += delta; } // apply a vote's effect
};

// Records that a specific user has already voted on a specific post.
class VoteRecord {
public:
    string voterId;   // who voted
    string postId;      // which question or answer
    VoteType voteType;    // up or down

    VoteRecord() {}
    VoteRecord(string voter, string post, VoteType type) : voterId(voter), postId(post), voteType(type) {}
    // constructor stores voter, post, and vote type
};

// Creates sequential, correctly-prefixed ids for questions and answers.
class PostIdFactory {
    int questionCounter = 0; // running id counter for questions
    int answerCounter = 0;     // running id counter for answers

public:
    string nextQuestionId() {
        questionCounter++;                       // bump id counter
        return "Q" + to_string(questionCounter);  // e.g. Q1
    }

    string nextAnswerId() {
        answerCounter++;                       // bump id counter
        return "A" + to_string(answerCounter);  // e.g. A1
    }
};
int main() {
    PostIdFactory factory;
    User alice("U1", "Alice", 1);
    User carol("U2", "Carol", 200);

    Question question(factory.nextQuestionId(), alice.userId, "How do I reverse a linked list?");
    Answer answer(factory.nextAnswerId(), question.questionId, carol.userId);
    VoteRecord vote(alice.userId, answer.answerId, VoteType::UPVOTE);

    answer.adjustScore(1);
    carol.addReputation(10);
    answer.isAccepted = true;
    question.acceptedAnswerId = answer.answerId;

    cout << "Question " << question.questionId << " by " << question.authorId << " has score " << question.score << endl;
    cout << "Answer " << answer.answerId << " on " << answer.questionId << " by " << answer.authorId << " has score " << answer.score << endl;
    cout << "Vote recorded: " << vote.voterId << " on " << vote.postId << endl;
    cout << carol.name << " now has reputation " << carol.reputation << endl;
    cout << "Accepted answer for " << question.questionId << ": " << question.acceptedAnswerId << (answer.isAccepted ? " (accepted)" : " (open)") << endl;
    cout << "Next question id: " << factory.nextQuestionId() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        PostIdFactory factory = new PostIdFactory();
        User alice = new User("U1", "Alice", 1);
        User carol = new User("U2", "Carol", 200);

        Question question = new Question(factory.NextQuestionId(), alice.UserId, "How do I reverse a linked list?");
        Answer answer = new Answer(factory.NextAnswerId(), question.QuestionId, carol.UserId);
        VoteRecord vote = new VoteRecord(alice.UserId, answer.AnswerId, VoteType.UPVOTE);

        answer.AdjustScore(1);
        carol.AddReputation(10);
        answer.IsAccepted = true;
        question.AcceptedAnswerId = answer.AnswerId;

        Console.WriteLine("Question " + question.QuestionId + " by " + question.AuthorId + " has score " + question.Score);
        Console.WriteLine("Answer " + answer.AnswerId + " on " + answer.QuestionId + " by " + answer.AuthorId + " has score " + answer.Score);
        Console.WriteLine("Vote recorded: " + vote.VoterId + " on " + vote.PostId);
        Console.WriteLine(carol.Name + " now has reputation " + carol.Reputation);
        Console.WriteLine("Accepted answer for " + question.QuestionId + ": " + question.AcceptedAnswerId + (answer.IsAccepted ? " (accepted)" : " (open)"));
        Console.WriteLine("Next question id: " + factory.NextQuestionId());
    }
}

public enum VoteType
{
    UPVOTE,
    DOWNVOTE
}

public class User
{
    private readonly string userId;
    private readonly string name;
    private int reputation;

    public User(string userId, string name, int reputation)
    {
        this.userId = userId;
        this.name = name;
        this.reputation = reputation;
    }

    public string UserId { get { return userId; } }
    public string Name { get { return name; } }
    public int Reputation { get { return reputation; } }
    public void AddReputation(int amount) { reputation += amount; }
}

public class Question
{
    private readonly string questionId;
    private readonly string authorId;
    private readonly string title;
    private int score;
    private string acceptedAnswerId;

    public Question(string questionId, string authorId, string title)
    {
        this.questionId = questionId;
        this.authorId = authorId;
        this.title = title;
        this.score = 0;
        this.acceptedAnswerId = null;
    }

    public string QuestionId { get { return questionId; } }
    public string AuthorId { get { return authorId; } }
    public int Score { get { return score; } }
    public void AdjustScore(int delta) { score += delta; }
    public string AcceptedAnswerId
    {
        get { return acceptedAnswerId; }
        set { acceptedAnswerId = value; }
    }
}

public class Answer
{
    private readonly string answerId;
    private readonly string questionId;
    private readonly string authorId;
    private int score;
    private bool isAccepted;

    public Answer(string answerId, string questionId, string authorId)
    {
        this.answerId = answerId;
        this.questionId = questionId;
        this.authorId = authorId;
        this.score = 0;
        this.isAccepted = false;
    }

    public string AnswerId { get { return answerId; } }
    public string QuestionId { get { return questionId; } }
    public string AuthorId { get { return authorId; } }
    public int Score { get { return score; } }
    public void AdjustScore(int delta) { score += delta; }
    public bool IsAccepted
    {
        get { return isAccepted; }
        set { isAccepted = value; }
    }
}

public class VoteRecord
{
    private readonly string voterId;
    private readonly string postId;
    private readonly VoteType voteType;

    public VoteRecord(string voterId, string postId, VoteType voteType)
    {
        this.voterId = voterId;
        this.postId = postId;
        this.voteType = voteType;
    }

    public string VoterId { get { return voterId; } }
    public string PostId { get { return postId; } }
}

public class PostIdFactory
{
    private int questionCounter = 0;
    private int answerCounter = 0;

    public string NextQuestionId()
    {
        questionCounter++;
        return "Q" + questionCounter;
    }

    public string NextAnswerId()
    {
        answerCounter++;
        return "A" + answerCounter;
    }
}

```

**go**

```go
package main

import "fmt"

type VoteType int

const (
	UPVOTE VoteType = iota
	DOWNVOTE
)

func (v VoteType) String() string {
	if v == DOWNVOTE {
		return "DOWNVOTE"
	}
	return "UPVOTE"
}

type User struct {
	userId     string
	name       string
	reputation int
}

func NewUser(userId, name string, reputation int) *User {
	return &User{userId: userId, name: name, reputation: reputation}
}

func (u *User) GetUserId() string        { return u.userId }
func (u *User) GetName() string          { return u.name }
func (u *User) GetReputation() int       { return u.reputation }
func (u *User) AddReputation(amount int) { u.reputation += amount }

type Question struct {
	questionId       string
	authorId         string
	title            string
	score            int
	acceptedAnswerId string
}

func NewQuestion(questionId, authorId, title string) *Question {
	return &Question{questionId: questionId, authorId: authorId, title: title}
}

func (q *Question) GetQuestionId() string               { return q.questionId }
func (q *Question) GetAuthorId() string                 { return q.authorId }
func (q *Question) GetScore() int                       { return q.score }
func (q *Question) AdjustScore(delta int)               { q.score += delta }
func (q *Question) GetAcceptedAnswerId() string         { return q.acceptedAnswerId }
func (q *Question) SetAcceptedAnswerId(answerId string) { q.acceptedAnswerId = answerId }

type Answer struct {
	answerId   string
	questionId string
	authorId   string
	score      int
	isAccepted bool
}

func NewAnswer(answerId, questionId, authorId string) *Answer {
	return &Answer{answerId: answerId, questionId: questionId, authorId: authorId}
}

func (a *Answer) GetAnswerId() string       { return a.answerId }
func (a *Answer) GetQuestionId() string     { return a.questionId }
func (a *Answer) GetAuthorId() string       { return a.authorId }
func (a *Answer) GetScore() int             { return a.score }
func (a *Answer) AdjustScore(delta int)     { a.score += delta }
func (a *Answer) IsAccepted() bool          { return a.isAccepted }
func (a *Answer) SetAccepted(accepted bool) { a.isAccepted = accepted }

type VoteRecord struct {
	voterId  string
	postId   string
	voteType VoteType
}

func NewVoteRecord(voterId, postId string, voteType VoteType) *VoteRecord {
	return &VoteRecord{voterId: voterId, postId: postId, voteType: voteType}
}

func (v *VoteRecord) GetVoterId() string { return v.voterId }
func (v *VoteRecord) GetPostId() string  { return v.postId }

type PostIdFactory struct {
	questionCounter int
	answerCounter   int
}

func (f *PostIdFactory) NextQuestionId() string {
	f.questionCounter++
	return fmt.Sprintf("Q%d", f.questionCounter)
}

func (f *PostIdFactory) NextAnswerId() string {
	f.answerCounter++
	return fmt.Sprintf("A%d", f.answerCounter)
}

func main() {
	factory := &PostIdFactory{}
	alice := NewUser("U1", "Alice", 1)
	carol := NewUser("U2", "Carol", 200)

	question := NewQuestion(factory.NextQuestionId(), alice.GetUserId(), "How do I reverse a linked list?")
	answer := NewAnswer(factory.NextAnswerId(), question.GetQuestionId(), carol.GetUserId())
	vote := NewVoteRecord(alice.GetUserId(), answer.GetAnswerId(), UPVOTE)

	answer.AdjustScore(1)
	carol.AddReputation(10)
	answer.SetAccepted(true)
	question.SetAcceptedAnswerId(answer.GetAnswerId())

	fmt.Printf("Question %s by %s has score %d\n", question.GetQuestionId(), question.GetAuthorId(), question.GetScore())
	fmt.Printf("Answer %s on %s by %s has score %d\n", answer.GetAnswerId(), answer.GetQuestionId(), answer.GetAuthorId(), answer.GetScore())
	fmt.Printf("Vote recorded: %s on %s\n", vote.GetVoterId(), vote.GetPostId())
	fmt.Printf("%s now has reputation %d\n", carol.GetName(), carol.GetReputation())
	status := " (open)"
	if answer.IsAccepted() {
		status = " (accepted)"
	}
	fmt.Printf("Accepted answer for %s: %s%s\n", question.GetQuestionId(), question.GetAcceptedAnswerId(), status)
	fmt.Printf("Next question id: %s\n", factory.NextQuestionId())
}

```

ReputationStrategy, StandardReputationStrategy, QAObserver and ConsoleQAObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        ReputationStrategy strategy = new StandardReputationStrategy();
        System.out.println("Upvote on a question gives the author " + strategy.pointsForVote("QUESTION", VoteType.UPVOTE));
        System.out.println("Upvote on an answer gives the author " + strategy.pointsForVote("ANSWER", VoteType.UPVOTE));
        System.out.println("Downvote on an answer gives the author " + strategy.pointsForVote("ANSWER", VoteType.DOWNVOTE));
        System.out.println("Downvote costs the voter " + strategy.downvoteVoterCost());
        System.out.println("Reputation needed to downvote: " + strategy.minimumReputationToDownvote());
        System.out.println("Accepted answer author bonus: " + strategy.pointsForAcceptedAnswerAuthor());
        System.out.println("Accepting asker bonus: " + strategy.pointsForAcceptingAsker());

        QAObserver observer = new ConsoleQAObserver();
        observer.onVoteCast("Q1", "Carol", VoteType.UPVOTE);
        observer.onVoteRejected("Bob", "A2", "Insufficient reputation to downvote");
        observer.onAnswerAccepted("A1", "Q1");
    }
}

enum VoteType { UPVOTE, DOWNVOTE }

// Strategy interface: how many reputation points an action is worth.
interface ReputationStrategy {
    int pointsForVote(String postType, VoteType voteType); // points for the post's author
    int downvoteVoterCost();                                 // reputation cost to the person casting a downvote
    int minimumReputationToDownvote();                        // threshold required to downvote at all
    int pointsForAcceptedAnswerAuthor();                        // bonus for the answer that gets accepted
    int pointsForAcceptingAsker();                               // bonus for the question author who accepts
}

// The standard, well-known point scheme this design is modeled on.
class StandardReputationStrategy implements ReputationStrategy {
    @Override
    public int pointsForVote(String postType, VoteType voteType) {
        if (voteType == VoteType.DOWNVOTE) return -2; // downvote always costs the author 2, regardless of post type
        return postType.equals("QUESTION") ? 5 : 10;   // upvote: question author gets 5, answer author gets 10
    }

    @Override
    public int downvoteVoterCost() { return -1; } // casting a downvote costs the voter 1 reputation

    @Override
    public int minimumReputationToDownvote() { return 125; } // must have earned at least this much to downvote

    @Override
    public int pointsForAcceptedAnswerAuthor() { return 15; } // bonus for having your answer accepted

    @Override
    public int pointsForAcceptingAsker() { return 2; } // small bonus for the asker who accepts an answer
}

// Observer interface: reacts to voting and acceptance lifecycle events.
interface QAObserver {
    void onVoteCast(String postId, String voterId, VoteType voteType);          // vote applied successfully
    void onVoteRejected(String voterId, String postId, String reason);           // vote blocked
    void onAnswerAccepted(String answerId, String questionId);                    // answer marked accepted
}

// Simple observer that prints events to the console.
class ConsoleQAObserver implements QAObserver {
    @Override
    public void onVoteCast(String postId, String voterId, VoteType voteType) {
        System.out.println(voterId + " cast a " + voteType + " on " + postId);
    }

    @Override
    public void onVoteRejected(String voterId, String postId, String reason) {
        System.out.println("Vote rejected for " + voterId + " on " + postId + ": " + reason);
    }

    @Override
    public void onAnswerAccepted(String answerId, String questionId) {
        System.out.println("Answer " + answerId + " accepted for question " + questionId);
    }
}

```

**python**

```python
class VoteType:
    UPVOTE = "UPVOTE"
    DOWNVOTE = "DOWNVOTE"

# Strategy interface: how many reputation points an action is worth.
class ReputationStrategy:
    def points_for_vote(self, post_type, vote_type): raise NotImplementedError
    def downvote_voter_cost(self): raise NotImplementedError
    def minimum_reputation_to_downvote(self): raise NotImplementedError
    def points_for_accepted_answer_author(self): raise NotImplementedError
    def points_for_accepting_asker(self): raise NotImplementedError

# The standard, well-known point scheme this design is modeled on.
class StandardReputationStrategy(ReputationStrategy):
    def points_for_vote(self, post_type, vote_type):
        if vote_type == VoteType.DOWNVOTE:
            return -2  # downvote always costs the author 2, regardless of post type
        return 5 if post_type == "QUESTION" else 10  # upvote: question author gets 5, answer author gets 10

    def downvote_voter_cost(self):
        return -1  # casting a downvote costs the voter 1 reputation

    def minimum_reputation_to_downvote(self):
        return 125  # must have earned at least this much to downvote

    def points_for_accepted_answer_author(self):
        return 15  # bonus for having your answer accepted

    def points_for_accepting_asker(self):
        return 2  # small bonus for the asker who accepts an answer

# Observer interface: reacts to voting and acceptance lifecycle events.
class QAObserver:
    def on_vote_cast(self, post_id, voter_id, vote_type): raise NotImplementedError
    def on_vote_rejected(self, voter_id, post_id, reason): raise NotImplementedError
    def on_answer_accepted(self, answer_id, question_id): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleQAObserver(QAObserver):
    def on_vote_cast(self, post_id, voter_id, vote_type):
        print(f"{voter_id} cast a {vote_type} on {post_id}")

    def on_vote_rejected(self, voter_id, post_id, reason):
        print(f"Vote rejected for {voter_id} on {post_id}: {reason}")

    def on_answer_accepted(self, answer_id, question_id):
        print(f"Answer {answer_id} accepted for question {question_id}")

def main():
    strategy = StandardReputationStrategy()
    print(f"Upvote on a question gives the author {strategy.points_for_vote('QUESTION', VoteType.UPVOTE)}")
    print(f"Upvote on an answer gives the author {strategy.points_for_vote('ANSWER', VoteType.UPVOTE)}")
    print(f"Downvote on an answer gives the author {strategy.points_for_vote('ANSWER', VoteType.DOWNVOTE)}")
    print(f"Downvote costs the voter {strategy.downvote_voter_cost()}")
    print(f"Reputation needed to downvote: {strategy.minimum_reputation_to_downvote()}")
    print(f"Accepted answer author bonus: {strategy.points_for_accepted_answer_author()}")
    print(f"Accepting asker bonus: {strategy.points_for_accepting_asker()}")

    observer = ConsoleQAObserver()
    observer.on_vote_cast("Q1", "Carol", VoteType.UPVOTE)
    observer.on_vote_rejected("Bob", "A2", "Insufficient reputation to downvote")
    observer.on_answer_accepted("A1", "Q1")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <iostream>
using namespace std;

enum class VoteType { UPVOTE, DOWNVOTE };

string voteTypeName(VoteType voteType) {
    return voteType == VoteType::UPVOTE ? "UPVOTE" : "DOWNVOTE";
}

// Strategy interface: how many reputation points an action is worth.
class ReputationStrategy {
public:
    virtual int pointsForVote(string postType, VoteType voteType) = 0;
    virtual int downvoteVoterCost() = 0;
    virtual int minimumReputationToDownvote() = 0;
    virtual int pointsForAcceptedAnswerAuthor() = 0;
    virtual int pointsForAcceptingAsker() = 0;
    virtual ~ReputationStrategy() {}
};

// The standard, well-known point scheme this design is modeled on.
class StandardReputationStrategy : public ReputationStrategy {
public:
    int pointsForVote(string postType, VoteType voteType) override {
        if (voteType == VoteType::DOWNVOTE) return -2; // downvote always costs the author 2, regardless of post type
        return (postType == "QUESTION") ? 5 : 10;        // upvote: question author gets 5, answer author gets 10
    }

    int downvoteVoterCost() override { return -1; } // casting a downvote costs the voter 1 reputation

    int minimumReputationToDownvote() override { return 125; } // must have earned at least this much to downvote

    int pointsForAcceptedAnswerAuthor() override { return 15; } // bonus for having your answer accepted

    int pointsForAcceptingAsker() override { return 2; } // small bonus for the asker who accepts an answer
};

// Observer interface: reacts to voting and acceptance lifecycle events.
class QAObserver {
public:
    virtual void onVoteCast(string postId, string voterId, VoteType voteType) = 0;
    virtual void onVoteRejected(string voterId, string postId, string reason) = 0;
    virtual void onAnswerAccepted(string answerId, string questionId) = 0;
    virtual ~QAObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleQAObserver : public QAObserver {
public:
    void onVoteCast(string postId, string voterId, VoteType voteType) override {
        cout << voterId << " cast a " << voteTypeName(voteType) << " on " << postId << endl;
    }
    void onVoteRejected(string voterId, string postId, string reason) override {
        cout << "Vote rejected for " << voterId << " on " << postId << ": " << reason << endl;
    }
    void onAnswerAccepted(string answerId, string questionId) override {
        cout << "Answer " << answerId << " accepted for question " << questionId << endl;
    }
};
int main() {
    StandardReputationStrategy standard;
    ReputationStrategy& strategy = standard;
    cout << "Upvote on a question gives the author " << strategy.pointsForVote("QUESTION", VoteType::UPVOTE) << endl;
    cout << "Upvote on an answer gives the author " << strategy.pointsForVote("ANSWER", VoteType::UPVOTE) << endl;
    cout << "Downvote on an answer gives the author " << strategy.pointsForVote("ANSWER", VoteType::DOWNVOTE) << endl;
    cout << "Downvote costs the voter " << strategy.downvoteVoterCost() << endl;
    cout << "Reputation needed to downvote: " << strategy.minimumReputationToDownvote() << endl;
    cout << "Accepted answer author bonus: " << strategy.pointsForAcceptedAnswerAuthor() << endl;
    cout << "Accepting asker bonus: " << strategy.pointsForAcceptingAsker() << endl;

    ConsoleQAObserver console;
    QAObserver& observer = console;
    observer.onVoteCast("Q1", "Carol", VoteType::UPVOTE);
    observer.onVoteRejected("Bob", "A2", "Insufficient reputation to downvote");
    observer.onAnswerAccepted("A1", "Q1");
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        IReputationStrategy strategy = new StandardReputationStrategy();
        Console.WriteLine("Upvote on a question gives the author " + strategy.PointsForVote("QUESTION", VoteType.UPVOTE));
        Console.WriteLine("Upvote on an answer gives the author " + strategy.PointsForVote("ANSWER", VoteType.UPVOTE));
        Console.WriteLine("Downvote on an answer gives the author " + strategy.PointsForVote("ANSWER", VoteType.DOWNVOTE));
        Console.WriteLine("Downvote costs the voter " + strategy.DownvoteVoterCost());
        Console.WriteLine("Reputation needed to downvote: " + strategy.MinimumReputationToDownvote());
        Console.WriteLine("Accepted answer author bonus: " + strategy.PointsForAcceptedAnswerAuthor());
        Console.WriteLine("Accepting asker bonus: " + strategy.PointsForAcceptingAsker());

        IQAObserver observer = new ConsoleQAObserver();
        observer.OnVoteCast("Q1", "Carol", VoteType.UPVOTE);
        observer.OnVoteRejected("Bob", "A2", "Insufficient reputation to downvote");
        observer.OnAnswerAccepted("A1", "Q1");
    }
}

public enum VoteType
{
    UPVOTE,
    DOWNVOTE
}

public interface IReputationStrategy
{
    int PointsForVote(string postType, VoteType voteType);
    int DownvoteVoterCost();
    int MinimumReputationToDownvote();
    int PointsForAcceptedAnswerAuthor();
    int PointsForAcceptingAsker();
}

public class StandardReputationStrategy : IReputationStrategy
{
    public int PointsForVote(string postType, VoteType voteType)
    {
        if (voteType == VoteType.DOWNVOTE) return -2;
        return postType == "QUESTION" ? 5 : 10;
    }

    public int DownvoteVoterCost() { return -1; }

    public int MinimumReputationToDownvote() { return 125; }

    public int PointsForAcceptedAnswerAuthor() { return 15; }

    public int PointsForAcceptingAsker() { return 2; }
}

public interface IQAObserver
{
    void OnVoteCast(string postId, string voterId, VoteType voteType);
    void OnVoteRejected(string voterId, string postId, string reason);
    void OnAnswerAccepted(string answerId, string questionId);
}

public class ConsoleQAObserver : IQAObserver
{
    public void OnVoteCast(string postId, string voterId, VoteType voteType)
    {
        Console.WriteLine(voterId + " cast a " + voteType + " on " + postId);
    }

    public void OnVoteRejected(string voterId, string postId, string reason)
    {
        Console.WriteLine("Vote rejected for " + voterId + " on " + postId + ": " + reason);
    }

    public void OnAnswerAccepted(string answerId, string questionId)
    {
        Console.WriteLine("Answer " + answerId + " accepted for question " + questionId);
    }
}

```

**go**

```go
package main

import "fmt"

type VoteType int

const (
	UPVOTE VoteType = iota
	DOWNVOTE
)

func (v VoteType) String() string {
	if v == DOWNVOTE {
		return "DOWNVOTE"
	}
	return "UPVOTE"
}

type ReputationStrategy interface {
	PointsForVote(postType string, voteType VoteType) int
	DownvoteVoterCost() int
	MinimumReputationToDownvote() int
	PointsForAcceptedAnswerAuthor() int
	PointsForAcceptingAsker() int
}

type StandardReputationStrategy struct{}

func (StandardReputationStrategy) PointsForVote(postType string, voteType VoteType) int {
	if voteType == DOWNVOTE {
		return -2
	}
	if postType == "QUESTION" {
		return 5
	}
	return 10
}

func (StandardReputationStrategy) DownvoteVoterCost() int { return -1 }

func (StandardReputationStrategy) MinimumReputationToDownvote() int { return 125 }

func (StandardReputationStrategy) PointsForAcceptedAnswerAuthor() int { return 15 }

func (StandardReputationStrategy) PointsForAcceptingAsker() int { return 2 }

type QAObserver interface {
	OnVoteCast(postId, voterId string, voteType VoteType)
	OnVoteRejected(voterId, postId, reason string)
	OnAnswerAccepted(answerId, questionId string)
}

type ConsoleQAObserver struct{}

func (ConsoleQAObserver) OnVoteCast(postId, voterId string, voteType VoteType) {
	fmt.Println(voterId + " cast a " + voteType.String() + " on " + postId)
}

func (ConsoleQAObserver) OnVoteRejected(voterId, postId, reason string) {
	fmt.Println("Vote rejected for " + voterId + " on " + postId + ": " + reason)
}

func (ConsoleQAObserver) OnAnswerAccepted(answerId, questionId string) {
	fmt.Println("Answer " + answerId + " accepted for question " + questionId)
}

func main() {
	var strategy ReputationStrategy = StandardReputationStrategy{}
	fmt.Printf("Upvote on a question gives the author %d\n", strategy.PointsForVote("QUESTION", UPVOTE))
	fmt.Printf("Upvote on an answer gives the author %d\n", strategy.PointsForVote("ANSWER", UPVOTE))
	fmt.Printf("Downvote on an answer gives the author %d\n", strategy.PointsForVote("ANSWER", DOWNVOTE))
	fmt.Printf("Downvote costs the voter %d\n", strategy.DownvoteVoterCost())
	fmt.Printf("Reputation needed to downvote: %d\n", strategy.MinimumReputationToDownvote())
	fmt.Printf("Accepted answer author bonus: %d\n", strategy.PointsForAcceptedAnswerAuthor())
	fmt.Printf("Accepting asker bonus: %d\n", strategy.PointsForAcceptingAsker())

	var observer QAObserver = ConsoleQAObserver{}
	observer.OnVoteCast("Q1", "Carol", UPVOTE)
	observer.OnVoteRejected("Bob", "A2", "Insufficient reputation to downvote")
	observer.OnAnswerAccepted("A1", "Q1")
}

```

QAService, including the vote validation checks and the accept-answer workflow:

**java**

```java
public class Main {
    public static void main(String[] args) {
        QAService service = new QAService(new StandardReputationStrategy());
        service.addObserver(new ConsoleQAObserver());

        User alice = new User("Alice", "Alice", 1);
        User bob = new User("Bob", "Bob", 1);
        User carol = new User("Carol", "Carol", 200);
        service.addUser(alice);
        service.addUser(bob);
        service.addUser(carol);

        Question q1 = new Question("Q1", "Alice", "How do I reverse a linked list?");
        Answer a1 = new Answer("A1", "Q1", "Bob");
        service.addQuestion(q1);
        service.addAnswer(a1);

        service.castVote("Carol", "A1", VoteType.UPVOTE);
        try {
            service.castVote("Bob", "A1", VoteType.UPVOTE);
        } catch (VotingNotAllowedException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        try {
            service.castVote("Carol", "A1", VoteType.UPVOTE);
        } catch (VotingNotAllowedException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        service.castVote("Carol", "Q1", VoteType.DOWNVOTE);

        service.acceptAnswer("Alice", "Q1", "A1");
        try {
            service.acceptAnswer("Alice", "Q9", "A1");
        } catch (InvalidPostException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        System.out.println("Alice reputation: " + alice.getReputation());
        System.out.println("Bob reputation: " + bob.getReputation());
        System.out.println("Carol reputation: " + carol.getReputation());
        System.out.println("Q1 score: " + q1.getScore() + ", accepted answer: " + q1.getAcceptedAnswerId());
        System.out.println("A1 score: " + a1.getScore() + (a1.isAccepted() ? ", accepted" : ", not accepted"));
    }
}

// Custom exceptions for the realistic failure modes.
class VotingNotAllowedException extends RuntimeException {
    public VotingNotAllowedException(String msg) { super(msg); }
}
class UnauthorizedAcceptException extends RuntimeException {
    public UnauthorizedAcceptException(String msg) { super(msg); }
}
class InvalidPostException extends RuntimeException {
    public InvalidPostException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class QAService {
    private final java.util.Map<String, User> users = new java.util.HashMap<>();           // userId -> User
    private final java.util.Map<String, Question> questions = new java.util.HashMap<>();    // questionId -> Question
    private final java.util.Map<String, Answer> answers = new java.util.HashMap<>();        // answerId -> Answer
    private final java.util.Set<String> voteKeys = new java.util.HashSet<>();                 // voterId plus postId, for duplicate checks
    private final ReputationStrategy reputationStrategy; // pluggable point scheme
    private final java.util.List<QAObserver> observers = new java.util.ArrayList<>(); // listeners

    public QAService(ReputationStrategy reputationStrategy) {
        this.reputationStrategy = reputationStrategy; // store chosen scheme
    }

    public void addUser(User user) { users.put(user.getUserId(), user); }             // register a user
    public void addQuestion(Question question) { questions.put(question.getQuestionId(), question); } // register a question
    public void addAnswer(Answer answer) { answers.put(answer.getAnswerId(), answer); } // register an answer
    public void addObserver(QAObserver observer) { observers.add(observer); }            // register a listener

    private String authorOf(String postId) {
        if (questions.containsKey(postId)) return questions.get(postId).getAuthorId(); // question author
        return answers.get(postId).getAuthorId();                                       // answer author
    }

    private String typeOf(String postId) {
        return questions.containsKey(postId) ? "QUESTION" : "ANSWER"; // distinguish post type for point calculation
    }

    // Casts a vote, applying score and reputation changes, or rejecting it with a clear reason.
    public synchronized void castVote(String voterId, String postId, VoteType voteType) {
        String authorId = authorOf(postId); // who owns this post
        if (authorId.equals(voterId)) {                                        // self-vote check
            for (QAObserver obs : observers) obs.onVoteRejected(voterId, postId, "Cannot vote on your own post"); // notify
            throw new VotingNotAllowedException("Cannot vote on your own post");
        }
        String voteKey = voterId + "|" + postId;                                // unique key for this voter and post
        if (voteKeys.contains(voteKey)) {                                        // duplicate-vote check
            for (QAObserver obs : observers) obs.onVoteRejected(voterId, postId, "Already voted on this post"); // notify
            throw new VotingNotAllowedException("Already voted on this post");
        }
        User voter = users.get(voterId);                                          // look up voter
        if (voteType == VoteType.DOWNVOTE && voter.getReputation() < reputationStrategy.minimumReputationToDownvote()) {
            for (QAObserver obs : observers) obs.onVoteRejected(voterId, postId, "Insufficient reputation to downvote"); // notify
            throw new VotingNotAllowedException("Insufficient reputation to downvote");
        }
        String postType = typeOf(postId);                                          // question or answer
        int authorPoints = reputationStrategy.pointsForVote(postType, voteType);     // points for the author
        users.get(authorId).addReputation(authorPoints);                              // apply to author
        if (voteType == VoteType.DOWNVOTE) {                                           // downvote costs the voter too
            voter.addReputation(reputationStrategy.downvoteVoterCost());
        }
        int scoreDelta = voteType == VoteType.UPVOTE ? 1 : -1;                           // score always moves by 1
        if (questions.containsKey(postId)) questions.get(postId).adjustScore(scoreDelta); // adjust question score
        else answers.get(postId).adjustScore(scoreDelta);                                  // adjust answer score
        voteKeys.add(voteKey);                                                              // record this vote
        for (QAObserver obs : observers) obs.onVoteCast(postId, voterId, voteType);         // notify
    }

    // Marks an answer accepted, granting the dual reputation bonus, if the caller is the question's author.
    public synchronized void acceptAnswer(String callerId, String questionId, String answerId) {
        Question question = questions.get(questionId);                    // look up question
        if (question == null) throw new InvalidPostException("Unknown question: " + questionId);
        if (!question.getAuthorId().equals(callerId)) {                     // must be the question's own author
            throw new UnauthorizedAcceptException("Only the question author can accept an answer");
        }
        Answer answer = answers.get(answerId);                              // look up answer
        if (answer == null) throw new InvalidPostException("Unknown answer: " + answerId);
        answer.setAccepted(true);                                             // mark accepted
        question.setAcceptedAnswerId(answerId);                                // record on the question
        users.get(answer.getAuthorId()).addReputation(reputationStrategy.pointsForAcceptedAnswerAuthor()); // answerer bonus
        users.get(callerId).addReputation(reputationStrategy.pointsForAcceptingAsker());                     // asker bonus
        for (QAObserver obs : observers) obs.onAnswerAccepted(answerId, questionId);                           // notify
    }
}

enum VoteType { UPVOTE, DOWNVOTE }

class User {
    private final String userId;
    private final String name;
    private int reputation;

    public User(String userId, String name, int reputation) {
        this.userId = userId;
        this.name = name;
        this.reputation = reputation;
    }

    public String getUserId() { return userId; }
    public String getName() { return name; }
    public int getReputation() { return reputation; }
    public void addReputation(int amount) { reputation += amount; }
}

class Question {
    private final String questionId;
    private final String authorId;
    private final String title;
    private int score;
    private String acceptedAnswerId;

    public Question(String questionId, String authorId, String title) {
        this.questionId = questionId;
        this.authorId = authorId;
        this.title = title;
        this.score = 0;
        this.acceptedAnswerId = null;
    }

    public String getQuestionId() { return questionId; }
    public String getAuthorId() { return authorId; }
    public int getScore() { return score; }
    public void adjustScore(int delta) { score += delta; }
    public String getAcceptedAnswerId() { return acceptedAnswerId; }
    public void setAcceptedAnswerId(String answerId) { this.acceptedAnswerId = answerId; }
}

class Answer {
    private final String answerId;
    private final String questionId;
    private final String authorId;
    private int score;
    private boolean isAccepted;

    public Answer(String answerId, String questionId, String authorId) {
        this.answerId = answerId;
        this.questionId = questionId;
        this.authorId = authorId;
        this.score = 0;
        this.isAccepted = false;
    }

    public String getAnswerId() { return answerId; }
    public String getQuestionId() { return questionId; }
    public String getAuthorId() { return authorId; }
    public int getScore() { return score; }
    public void adjustScore(int delta) { score += delta; }
    public boolean isAccepted() { return isAccepted; }
    public void setAccepted(boolean accepted) { this.isAccepted = accepted; }
}

interface ReputationStrategy {
    int pointsForVote(String postType, VoteType voteType);
    int downvoteVoterCost();
    int minimumReputationToDownvote();
    int pointsForAcceptedAnswerAuthor();
    int pointsForAcceptingAsker();
}

class StandardReputationStrategy implements ReputationStrategy {
    @Override
    public int pointsForVote(String postType, VoteType voteType) {
        if (voteType == VoteType.DOWNVOTE) return -2;
        return postType.equals("QUESTION") ? 5 : 10;
    }

    @Override
    public int downvoteVoterCost() { return -1; }

    @Override
    public int minimumReputationToDownvote() { return 125; }

    @Override
    public int pointsForAcceptedAnswerAuthor() { return 15; }

    @Override
    public int pointsForAcceptingAsker() { return 2; }
}

interface QAObserver {
    void onVoteCast(String postId, String voterId, VoteType voteType);
    void onVoteRejected(String voterId, String postId, String reason);
    void onAnswerAccepted(String answerId, String questionId);
}

class ConsoleQAObserver implements QAObserver {
    @Override
    public void onVoteCast(String postId, String voterId, VoteType voteType) {
        System.out.println(voterId + " cast a " + voteType + " on " + postId);
    }

    @Override
    public void onVoteRejected(String voterId, String postId, String reason) {
        System.out.println("Vote rejected for " + voterId + " on " + postId + ": " + reason);
    }

    @Override
    public void onAnswerAccepted(String answerId, String questionId) {
        System.out.println("Answer " + answerId + " accepted for question " + questionId);
    }
}

```

**python**

```python
class VoteType:
    UPVOTE = "UPVOTE"
    DOWNVOTE = "DOWNVOTE"

class User:
    def __init__(self, user_id, name, reputation):
        self.user_id = user_id
        self.name = name
        self.reputation = reputation

    def add_reputation(self, amount):
        self.reputation += amount

class Question:
    def __init__(self, question_id, author_id, title):
        self.question_id = question_id
        self.author_id = author_id
        self.title = title
        self.score = 0
        self.accepted_answer_id = None

    def adjust_score(self, delta):
        self.score += delta

class Answer:
    def __init__(self, answer_id, question_id, author_id):
        self.answer_id = answer_id
        self.question_id = question_id
        self.author_id = author_id
        self.score = 0
        self.is_accepted = False

    def adjust_score(self, delta):
        self.score += delta

class ReputationStrategy:
    def points_for_vote(self, post_type, vote_type): raise NotImplementedError
    def downvote_voter_cost(self): raise NotImplementedError
    def minimum_reputation_to_downvote(self): raise NotImplementedError
    def points_for_accepted_answer_author(self): raise NotImplementedError
    def points_for_accepting_asker(self): raise NotImplementedError

class StandardReputationStrategy(ReputationStrategy):
    def points_for_vote(self, post_type, vote_type):
        if vote_type == VoteType.DOWNVOTE:
            return -2
        return 5 if post_type == "QUESTION" else 10

    def downvote_voter_cost(self):
        return -1

    def minimum_reputation_to_downvote(self):
        return 125

    def points_for_accepted_answer_author(self):
        return 15

    def points_for_accepting_asker(self):
        return 2

class QAObserver:
    def on_vote_cast(self, post_id, voter_id, vote_type): raise NotImplementedError
    def on_vote_rejected(self, voter_id, post_id, reason): raise NotImplementedError
    def on_answer_accepted(self, answer_id, question_id): raise NotImplementedError

class ConsoleQAObserver(QAObserver):
    def on_vote_cast(self, post_id, voter_id, vote_type):
        print(f"{voter_id} cast a {vote_type} on {post_id}")

    def on_vote_rejected(self, voter_id, post_id, reason):
        print(f"Vote rejected for {voter_id} on {post_id}: {reason}")

    def on_answer_accepted(self, answer_id, question_id):
        print(f"Answer {answer_id} accepted for question {question_id}")

# Custom exceptions for the realistic failure modes.
class VotingNotAllowedException(Exception): pass
class UnauthorizedAcceptException(Exception): pass
class InvalidPostException(Exception): pass

# The core orchestrator tying every piece together.
class QAService:
    def __init__(self, reputation_strategy):
        self.users = {}          # userId -> User
        self.questions = {}      # questionId -> Question
        self.answers = {}        # answerId -> Answer
        self.vote_keys = set()    # voterId plus postId, for duplicate checks
        self.reputation_strategy = reputation_strategy  # pluggable point scheme
        self.observers = []        # listeners

    def add_user(self, user):
        self.users[user.user_id] = user  # register a user

    def add_question(self, question):
        self.questions[question.question_id] = question  # register a question

    def add_answer(self, answer):
        self.answers[answer.answer_id] = answer  # register an answer

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def _author_of(self, post_id):
        if post_id in self.questions:
            return self.questions[post_id].author_id  # question author
        return self.answers[post_id].author_id           # answer author

    def _type_of(self, post_id):
        return "QUESTION" if post_id in self.questions else "ANSWER"  # distinguish post type

    def cast_vote(self, voter_id, post_id, vote_type):
        author_id = self._author_of(post_id)  # who owns this post
        if author_id == voter_id:               # self-vote check
            for obs in self.observers:
                obs.on_vote_rejected(voter_id, post_id, "Cannot vote on your own post")  # notify
            raise VotingNotAllowedException("Cannot vote on your own post")
        vote_key = f"{voter_id}|{post_id}"  # unique key for this voter and post
        if vote_key in self.vote_keys:        # duplicate-vote check
            for obs in self.observers:
                obs.on_vote_rejected(voter_id, post_id, "Already voted on this post")  # notify
            raise VotingNotAllowedException("Already voted on this post")
        voter = self.users[voter_id]  # look up voter
        if vote_type == VoteType.DOWNVOTE and voter.reputation < self.reputation_strategy.minimum_reputation_to_downvote():
            for obs in self.observers:
                obs.on_vote_rejected(voter_id, post_id, "Insufficient reputation to downvote")  # notify
            raise VotingNotAllowedException("Insufficient reputation to downvote")
        post_type = self._type_of(post_id)  # question or answer
        author_points = self.reputation_strategy.points_for_vote(post_type, vote_type)  # points for the author
        self.users[author_id].add_reputation(author_points)  # apply to author
        if vote_type == VoteType.DOWNVOTE:  # downvote costs the voter too
            voter.add_reputation(self.reputation_strategy.downvote_voter_cost())
        score_delta = 1 if vote_type == VoteType.UPVOTE else -1  # score always moves by 1
        if post_id in self.questions:
            self.questions[post_id].adjust_score(score_delta)  # adjust question score
        else:
            self.answers[post_id].adjust_score(score_delta)  # adjust answer score
        self.vote_keys.add(vote_key)  # record this vote
        for obs in self.observers:
            obs.on_vote_cast(post_id, voter_id, vote_type)  # notify

    def accept_answer(self, caller_id, question_id, answer_id):
        question = self.questions.get(question_id)  # look up question
        if question is None:
            raise InvalidPostException(f"Unknown question: {question_id}")
        if question.author_id != caller_id:  # must be the question's own author
            raise UnauthorizedAcceptException("Only the question author can accept an answer")
        answer = self.answers.get(answer_id)  # look up answer
        if answer is None:
            raise InvalidPostException(f"Unknown answer: {answer_id}")
        answer.is_accepted = True  # mark accepted
        question.accepted_answer_id = answer_id  # record on the question
        self.users[answer.author_id].add_reputation(self.reputation_strategy.points_for_accepted_answer_author())  # answerer bonus
        self.users[caller_id].add_reputation(self.reputation_strategy.points_for_accepting_asker())  # asker bonus
        for obs in self.observers:
            obs.on_answer_accepted(answer_id, question_id)  # notify


def main():
    service = QAService(StandardReputationStrategy())
    service.add_observer(ConsoleQAObserver())

    alice = User("Alice", "Alice", 1)
    bob = User("Bob", "Bob", 1)
    carol = User("Carol", "Carol", 200)
    service.add_user(alice)
    service.add_user(bob)
    service.add_user(carol)

    q1 = Question("Q1", "Alice", "How do I reverse a linked list?")
    a1 = Answer("A1", "Q1", "Bob")
    service.add_question(q1)
    service.add_answer(a1)

    service.cast_vote("Carol", "A1", VoteType.UPVOTE)
    try:
        service.cast_vote("Bob", "A1", VoteType.UPVOTE)
    except VotingNotAllowedException as e:
        print(f"Caught expected: {e}")
    try:
        service.cast_vote("Carol", "A1", VoteType.UPVOTE)
    except VotingNotAllowedException as e:
        print(f"Caught expected: {e}")
    service.cast_vote("Carol", "Q1", VoteType.DOWNVOTE)

    service.accept_answer("Alice", "Q1", "A1")
    try:
        service.accept_answer("Alice", "Q9", "A1")
    except InvalidPostException as e:
        print(f"Caught expected: {e}")

    print(f"Alice reputation: {alice.reputation}")
    print(f"Bob reputation: {bob.reputation}")
    print(f"Carol reputation: {carol.reputation}")
    print(f"Q1 score: {q1.score}, accepted answer: {q1.accepted_answer_id}")
    status = ", accepted" if a1.is_accepted else ", not accepted"
    print(f"A1 score: {a1.score}{status}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <mutex>
#include <stdexcept>
using namespace std;

enum class VoteType { UPVOTE, DOWNVOTE };

string voteTypeName(VoteType voteType) {
    return voteType == VoteType::UPVOTE ? "UPVOTE" : "DOWNVOTE";
}

class User {
public:
    string userId;
    string name;
    int reputation;

    User() {}
    User(string id, string n, int rep) : userId(id), name(n), reputation(rep) {}

    void addReputation(int amount) { reputation += amount; }
};

class Question {
public:
    string questionId;
    string authorId;
    string title;
    int score;
    string acceptedAnswerId;

    Question() : score(0) {}
    Question(string id, string author, string t) : questionId(id), authorId(author), title(t), score(0) {}

    void adjustScore(int delta) { score += delta; }
};

class Answer {
public:
    string answerId;
    string questionId;
    string authorId;
    int score;
    bool isAccepted;

    Answer() : score(0), isAccepted(false) {}
    Answer(string id, string qId, string author) : answerId(id), questionId(qId), authorId(author), score(0), isAccepted(false) {}

    void adjustScore(int delta) { score += delta; }
};

class ReputationStrategy {
public:
    virtual int pointsForVote(string postType, VoteType voteType) = 0;
    virtual int downvoteVoterCost() = 0;
    virtual int minimumReputationToDownvote() = 0;
    virtual int pointsForAcceptedAnswerAuthor() = 0;
    virtual int pointsForAcceptingAsker() = 0;
    virtual ~ReputationStrategy() {}
};

class StandardReputationStrategy : public ReputationStrategy {
public:
    int pointsForVote(string postType, VoteType voteType) override {
        if (voteType == VoteType::DOWNVOTE) return -2;
        return (postType == "QUESTION") ? 5 : 10;
    }

    int downvoteVoterCost() override { return -1; }
    int minimumReputationToDownvote() override { return 125; }
    int pointsForAcceptedAnswerAuthor() override { return 15; }
    int pointsForAcceptingAsker() override { return 2; }
};

class QAObserver {
public:
    virtual void onVoteCast(string postId, string voterId, VoteType voteType) = 0;
    virtual void onVoteRejected(string voterId, string postId, string reason) = 0;
    virtual void onAnswerAccepted(string answerId, string questionId) = 0;
    virtual ~QAObserver() {}
};

class ConsoleQAObserver : public QAObserver {
public:
    void onVoteCast(string postId, string voterId, VoteType voteType) override {
        cout << voterId << " cast a " << voteTypeName(voteType) << " on " << postId << endl;
    }
    void onVoteRejected(string voterId, string postId, string reason) override {
        cout << "Vote rejected for " << voterId << " on " << postId << ": " << reason << endl;
    }
    void onAnswerAccepted(string answerId, string questionId) override {
        cout << "Answer " << answerId << " accepted for question " << questionId << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class VotingNotAllowedException : public runtime_error {
public: VotingNotAllowedException(const string& msg) : runtime_error(msg) {}
};
class UnauthorizedAcceptException : public runtime_error {
public: UnauthorizedAcceptException(const string& msg) : runtime_error(msg) {}
};
class InvalidPostException : public runtime_error {
public: InvalidPostException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class QAService {
    map<string, shared_ptr<User>> users;                        // userId -> User
    map<string, shared_ptr<Question>> questions;                // questionId -> Question
    map<string, shared_ptr<Answer>> answers;                     // answerId -> Answer
    set<string> voteKeys;                              // voterId plus postId, for duplicate checks
    shared_ptr<ReputationStrategy> reputationStrategy;  // pluggable point scheme
    vector<shared_ptr<QAObserver>> observers;
    mutex mtx;            // listeners

    string authorOf(string postId) {
        if (questions.count(postId)) return questions.at(postId)->authorId; // question author
        return answers.at(postId)->authorId;                                  // answer author
    }

    string typeOf(string postId) {
        return questions.count(postId) ? "QUESTION" : "ANSWER"; // distinguish post type
    }

public:
    QAService(shared_ptr<ReputationStrategy> strategy) : reputationStrategy(strategy) {}

    void addUser(shared_ptr<User> user) { users[user->userId] = user; }               // register a user
    void addQuestion(shared_ptr<Question> question) { questions[question->questionId] = question; } // register a question
    void addAnswer(shared_ptr<Answer> answer) { answers[answer->answerId] = answer; }   // register an answer
    void addObserver(shared_ptr<QAObserver> observer) { observers.push_back(observer); } // register a listener

    void castVote(string voterId, string postId, VoteType voteType) {
        lock_guard<mutex> lock(mtx);
        string authorId = authorOf(postId); // who owns this post
        if (authorId == voterId) {             // self-vote check
            for (auto& obs : observers) obs->onVoteRejected(voterId, postId, "Cannot vote on your own post"); // notify
            throw VotingNotAllowedException("Cannot vote on your own post");
        }
        string voteKey = voterId + "|" + postId; // unique key for this voter and post
        if (voteKeys.count(voteKey)) {              // duplicate-vote check
            for (auto& obs : observers) obs->onVoteRejected(voterId, postId, "Already voted on this post"); // notify
            throw VotingNotAllowedException("Already voted on this post");
        }
        shared_ptr<User> voter = users.at(voterId); // look up voter
        if (voteType == VoteType::DOWNVOTE && voter->reputation < reputationStrategy->minimumReputationToDownvote()) {
            for (auto& obs : observers) obs->onVoteRejected(voterId, postId, "Insufficient reputation to downvote"); // notify
            throw VotingNotAllowedException("Insufficient reputation to downvote");
        }
        string postType = typeOf(postId); // question or answer
        int authorPoints = reputationStrategy->pointsForVote(postType, voteType); // points for the author
        users.at(authorId)->addReputation(authorPoints); // apply to author
        if (voteType == VoteType::DOWNVOTE) { // downvote costs the voter too
            voter->addReputation(reputationStrategy->downvoteVoterCost());
        }
        int scoreDelta = (voteType == VoteType::UPVOTE) ? 1 : -1; // score always moves by 1
        if (questions.count(postId)) questions.at(postId)->adjustScore(scoreDelta); // adjust question score
        else answers.at(postId)->adjustScore(scoreDelta);                            // adjust answer score
        voteKeys.insert(voteKey); // record this vote
        for (auto& obs : observers) obs->onVoteCast(postId, voterId, voteType); // notify
    }

    void acceptAnswer(string callerId, string questionId, string answerId) {
        lock_guard<mutex> lock(mtx);
        auto qit = questions.find(questionId); // look up question
        if (qit == questions.end()) throw InvalidPostException("Unknown question: " + questionId);
        if (qit->second->authorId != callerId) { // must be the question's own author
            throw UnauthorizedAcceptException("Only the question author can accept an answer");
        }
        auto ait = answers.find(answerId); // look up answer
        if (ait == answers.end()) throw InvalidPostException("Unknown answer: " + answerId);
        ait->second->isAccepted = true;                     // mark accepted
        qit->second->acceptedAnswerId = answerId;             // record on the question
        users.at(ait->second->authorId)->addReputation(reputationStrategy->pointsForAcceptedAnswerAuthor()); // answerer bonus
        users.at(callerId)->addReputation(reputationStrategy->pointsForAcceptingAsker());                      // asker bonus
        for (auto& obs : observers) obs->onAnswerAccepted(answerId, questionId); // notify
    }
};

int main() {
    QAService service(make_shared<StandardReputationStrategy>());
    service.addObserver(make_shared<ConsoleQAObserver>());

    auto alice = make_shared<User>("Alice", "Alice", 1);
    auto bob = make_shared<User>("Bob", "Bob", 1);
    auto carol = make_shared<User>("Carol", "Carol", 200);
    service.addUser(alice);
    service.addUser(bob);
    service.addUser(carol);

    auto q1 = make_shared<Question>("Q1", "Alice", "How do I reverse a linked list?");
    auto a1 = make_shared<Answer>("A1", "Q1", "Bob");
    service.addQuestion(q1);
    service.addAnswer(a1);

    service.castVote("Carol", "A1", VoteType::UPVOTE);
    try {
        service.castVote("Bob", "A1", VoteType::UPVOTE);
    } catch (VotingNotAllowedException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    try {
        service.castVote("Carol", "A1", VoteType::UPVOTE);
    } catch (VotingNotAllowedException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    service.castVote("Carol", "Q1", VoteType::DOWNVOTE);

    service.acceptAnswer("Alice", "Q1", "A1");
    try {
        service.acceptAnswer("Alice", "Q9", "A1");
    } catch (InvalidPostException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    cout << "Alice reputation: " << alice->reputation << endl;
    cout << "Bob reputation: " << bob->reputation << endl;
    cout << "Carol reputation: " << carol->reputation << endl;
    cout << "Q1 score: " << q1->score << ", accepted answer: " << q1->acceptedAnswerId << endl;
    cout << "A1 score: " << a1->score << (a1->isAccepted ? ", accepted" : ", not accepted") << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        QAService service = new QAService(new StandardReputationStrategy());
        service.AddObserver(new ConsoleQAObserver());

        User alice = new User("Alice", "Alice", 1);
        User bob = new User("Bob", "Bob", 1);
        User carol = new User("Carol", "Carol", 200);
        service.AddUser(alice);
        service.AddUser(bob);
        service.AddUser(carol);

        Question q1 = new Question("Q1", "Alice", "How do I reverse a linked list?");
        Answer a1 = new Answer("A1", "Q1", "Bob");
        service.AddQuestion(q1);
        service.AddAnswer(a1);

        service.CastVote("Carol", "A1", VoteType.UPVOTE);
        try
        {
            service.CastVote("Bob", "A1", VoteType.UPVOTE);
        }
        catch (VotingNotAllowedException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        try
        {
            service.CastVote("Carol", "A1", VoteType.UPVOTE);
        }
        catch (VotingNotAllowedException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        service.CastVote("Carol", "Q1", VoteType.DOWNVOTE);

        service.AcceptAnswer("Alice", "Q1", "A1");
        try
        {
            service.AcceptAnswer("Alice", "Q9", "A1");
        }
        catch (InvalidPostException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Console.WriteLine("Alice reputation: " + alice.Reputation);
        Console.WriteLine("Bob reputation: " + bob.Reputation);
        Console.WriteLine("Carol reputation: " + carol.Reputation);
        Console.WriteLine("Q1 score: " + q1.Score + ", accepted answer: " + q1.AcceptedAnswerId);
        Console.WriteLine("A1 score: " + a1.Score + (a1.IsAccepted ? ", accepted" : ", not accepted"));
    }
}

public class VotingNotAllowedException : Exception
{
    public VotingNotAllowedException(string msg) : base(msg) { }
}

public class UnauthorizedAcceptException : Exception
{
    public UnauthorizedAcceptException(string msg) : base(msg) { }
}

public class InvalidPostException : Exception
{
    public InvalidPostException(string msg) : base(msg) { }
}

public class QAService
{
    private readonly Dictionary<string, User> users = new Dictionary<string, User>();
    private readonly Dictionary<string, Question> questions = new Dictionary<string, Question>();
    private readonly Dictionary<string, Answer> answers = new Dictionary<string, Answer>();
    private readonly HashSet<string> voteKeys = new HashSet<string>();
    private readonly IReputationStrategy reputationStrategy;
    private readonly List<IQAObserver> observers = new List<IQAObserver>();
    private readonly object sync = new object();

    public QAService(IReputationStrategy reputationStrategy)
    {
        this.reputationStrategy = reputationStrategy;
    }

    public void AddUser(User user) { users[user.UserId] = user; }
    public void AddQuestion(Question question) { questions[question.QuestionId] = question; }
    public void AddAnswer(Answer answer) { answers[answer.AnswerId] = answer; }
    public void AddObserver(IQAObserver observer) { observers.Add(observer); }

    private string AuthorOf(string postId)
    {
        if (questions.ContainsKey(postId)) return questions[postId].AuthorId;
        return answers[postId].AuthorId;
    }

    private string TypeOf(string postId)
    {
        return questions.ContainsKey(postId) ? "QUESTION" : "ANSWER";
    }

    public void CastVote(string voterId, string postId, VoteType voteType)
    {
        lock (sync)
        {
            string authorId = AuthorOf(postId);
            if (authorId == voterId)
            {
                foreach (IQAObserver obs in observers) obs.OnVoteRejected(voterId, postId, "Cannot vote on your own post");
                throw new VotingNotAllowedException("Cannot vote on your own post");
            }
            string voteKey = voterId + "|" + postId;
            if (voteKeys.Contains(voteKey))
            {
                foreach (IQAObserver obs in observers) obs.OnVoteRejected(voterId, postId, "Already voted on this post");
                throw new VotingNotAllowedException("Already voted on this post");
            }
            User voter = users[voterId];
            if (voteType == VoteType.DOWNVOTE && voter.Reputation < reputationStrategy.MinimumReputationToDownvote())
            {
                foreach (IQAObserver obs in observers) obs.OnVoteRejected(voterId, postId, "Insufficient reputation to downvote");
                throw new VotingNotAllowedException("Insufficient reputation to downvote");
            }
            string postType = TypeOf(postId);
            int authorPoints = reputationStrategy.PointsForVote(postType, voteType);
            users[authorId].AddReputation(authorPoints);
            if (voteType == VoteType.DOWNVOTE)
            {
                voter.AddReputation(reputationStrategy.DownvoteVoterCost());
            }
            int scoreDelta = voteType == VoteType.UPVOTE ? 1 : -1;
            if (questions.ContainsKey(postId)) questions[postId].AdjustScore(scoreDelta);
            else answers[postId].AdjustScore(scoreDelta);
            voteKeys.Add(voteKey);
            foreach (IQAObserver obs in observers) obs.OnVoteCast(postId, voterId, voteType);
        }
    }

    public void AcceptAnswer(string callerId, string questionId, string answerId)
    {
        lock (sync)
        {
            Question question;
            if (!questions.TryGetValue(questionId, out question)) throw new InvalidPostException("Unknown question: " + questionId);
            if (question.AuthorId != callerId)
            {
                throw new UnauthorizedAcceptException("Only the question author can accept an answer");
            }
            Answer answer;
            if (!answers.TryGetValue(answerId, out answer)) throw new InvalidPostException("Unknown answer: " + answerId);
            answer.IsAccepted = true;
            question.AcceptedAnswerId = answerId;
            users[answer.AuthorId].AddReputation(reputationStrategy.PointsForAcceptedAnswerAuthor());
            users[callerId].AddReputation(reputationStrategy.PointsForAcceptingAsker());
            foreach (IQAObserver obs in observers) obs.OnAnswerAccepted(answerId, questionId);
        }
    }
}

public enum VoteType
{
    UPVOTE,
    DOWNVOTE
}

public class User
{
    private readonly string userId;
    private readonly string name;
    private int reputation;

    public User(string userId, string name, int reputation)
    {
        this.userId = userId;
        this.name = name;
        this.reputation = reputation;
    }

    public string UserId { get { return userId; } }
    public string Name { get { return name; } }
    public int Reputation { get { return reputation; } }
    public void AddReputation(int amount) { reputation += amount; }
}

public class Question
{
    private readonly string questionId;
    private readonly string authorId;
    private readonly string title;
    private int score;
    private string acceptedAnswerId;

    public Question(string questionId, string authorId, string title)
    {
        this.questionId = questionId;
        this.authorId = authorId;
        this.title = title;
        this.score = 0;
        this.acceptedAnswerId = null;
    }

    public string QuestionId { get { return questionId; } }
    public string AuthorId { get { return authorId; } }
    public int Score { get { return score; } }
    public void AdjustScore(int delta) { score += delta; }
    public string AcceptedAnswerId
    {
        get { return acceptedAnswerId; }
        set { acceptedAnswerId = value; }
    }
}

public class Answer
{
    private readonly string answerId;
    private readonly string questionId;
    private readonly string authorId;
    private int score;
    private bool isAccepted;

    public Answer(string answerId, string questionId, string authorId)
    {
        this.answerId = answerId;
        this.questionId = questionId;
        this.authorId = authorId;
        this.score = 0;
        this.isAccepted = false;
    }

    public string AnswerId { get { return answerId; } }
    public string QuestionId { get { return questionId; } }
    public string AuthorId { get { return authorId; } }
    public int Score { get { return score; } }
    public void AdjustScore(int delta) { score += delta; }
    public bool IsAccepted
    {
        get { return isAccepted; }
        set { isAccepted = value; }
    }
}

public interface IReputationStrategy
{
    int PointsForVote(string postType, VoteType voteType);
    int DownvoteVoterCost();
    int MinimumReputationToDownvote();
    int PointsForAcceptedAnswerAuthor();
    int PointsForAcceptingAsker();
}

public class StandardReputationStrategy : IReputationStrategy
{
    public int PointsForVote(string postType, VoteType voteType)
    {
        if (voteType == VoteType.DOWNVOTE) return -2;
        return postType == "QUESTION" ? 5 : 10;
    }

    public int DownvoteVoterCost() { return -1; }

    public int MinimumReputationToDownvote() { return 125; }

    public int PointsForAcceptedAnswerAuthor() { return 15; }

    public int PointsForAcceptingAsker() { return 2; }
}

public interface IQAObserver
{
    void OnVoteCast(string postId, string voterId, VoteType voteType);
    void OnVoteRejected(string voterId, string postId, string reason);
    void OnAnswerAccepted(string answerId, string questionId);
}

public class ConsoleQAObserver : IQAObserver
{
    public void OnVoteCast(string postId, string voterId, VoteType voteType)
    {
        Console.WriteLine(voterId + " cast a " + voteType + " on " + postId);
    }

    public void OnVoteRejected(string voterId, string postId, string reason)
    {
        Console.WriteLine("Vote rejected for " + voterId + " on " + postId + ": " + reason);
    }

    public void OnAnswerAccepted(string answerId, string questionId)
    {
        Console.WriteLine("Answer " + answerId + " accepted for question " + questionId);
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type VoteType int

const (
	UPVOTE VoteType = iota
	DOWNVOTE
)

func (v VoteType) String() string {
	if v == DOWNVOTE {
		return "DOWNVOTE"
	}
	return "UPVOTE"
}

type User struct {
	userId     string
	name       string
	reputation int
}

func NewUser(userId, name string, reputation int) *User {
	return &User{userId: userId, name: name, reputation: reputation}
}

func (u *User) GetUserId() string        { return u.userId }
func (u *User) GetName() string          { return u.name }
func (u *User) GetReputation() int       { return u.reputation }
func (u *User) AddReputation(amount int) { u.reputation += amount }

type Question struct {
	questionId       string
	authorId         string
	title            string
	score            int
	acceptedAnswerId string
}

func NewQuestion(questionId, authorId, title string) *Question {
	return &Question{questionId: questionId, authorId: authorId, title: title}
}

func (q *Question) GetQuestionId() string               { return q.questionId }
func (q *Question) GetAuthorId() string                 { return q.authorId }
func (q *Question) GetScore() int                       { return q.score }
func (q *Question) AdjustScore(delta int)               { q.score += delta }
func (q *Question) GetAcceptedAnswerId() string         { return q.acceptedAnswerId }
func (q *Question) SetAcceptedAnswerId(answerId string) { q.acceptedAnswerId = answerId }

type Answer struct {
	answerId   string
	questionId string
	authorId   string
	score      int
	isAccepted bool
}

func NewAnswer(answerId, questionId, authorId string) *Answer {
	return &Answer{answerId: answerId, questionId: questionId, authorId: authorId}
}

func (a *Answer) GetAnswerId() string       { return a.answerId }
func (a *Answer) GetQuestionId() string     { return a.questionId }
func (a *Answer) GetAuthorId() string       { return a.authorId }
func (a *Answer) GetScore() int             { return a.score }
func (a *Answer) AdjustScore(delta int)     { a.score += delta }
func (a *Answer) IsAccepted() bool          { return a.isAccepted }
func (a *Answer) SetAccepted(accepted bool) { a.isAccepted = accepted }

type ReputationStrategy interface {
	PointsForVote(postType string, voteType VoteType) int
	DownvoteVoterCost() int
	MinimumReputationToDownvote() int
	PointsForAcceptedAnswerAuthor() int
	PointsForAcceptingAsker() int
}

type StandardReputationStrategy struct{}

func (StandardReputationStrategy) PointsForVote(postType string, voteType VoteType) int {
	if voteType == DOWNVOTE {
		return -2
	}
	if postType == "QUESTION" {
		return 5
	}
	return 10
}

func (StandardReputationStrategy) DownvoteVoterCost() int { return -1 }

func (StandardReputationStrategy) MinimumReputationToDownvote() int { return 125 }

func (StandardReputationStrategy) PointsForAcceptedAnswerAuthor() int { return 15 }

func (StandardReputationStrategy) PointsForAcceptingAsker() int { return 2 }

type QAObserver interface {
	OnVoteCast(postId, voterId string, voteType VoteType)
	OnVoteRejected(voterId, postId, reason string)
	OnAnswerAccepted(answerId, questionId string)
}

type ConsoleQAObserver struct{}

func (ConsoleQAObserver) OnVoteCast(postId, voterId string, voteType VoteType) {
	fmt.Println(voterId + " cast a " + voteType.String() + " on " + postId)
}

func (ConsoleQAObserver) OnVoteRejected(voterId, postId, reason string) {
	fmt.Println("Vote rejected for " + voterId + " on " + postId + ": " + reason)
}

func (ConsoleQAObserver) OnAnswerAccepted(answerId, questionId string) {
	fmt.Println("Answer " + answerId + " accepted for question " + questionId)
}

type VotingNotAllowedException struct{ msg string }

func (e *VotingNotAllowedException) Error() string { return e.msg }

type UnauthorizedAcceptException struct{ msg string }

func (e *UnauthorizedAcceptException) Error() string { return e.msg }

type InvalidPostException struct{ msg string }

func (e *InvalidPostException) Error() string { return e.msg }

type QAService struct {
	mu                 sync.Mutex
	users              map[string]*User
	questions          map[string]*Question
	answers            map[string]*Answer
	voteKeys           map[string]bool
	reputationStrategy ReputationStrategy
	observers          []QAObserver
}

func NewQAService(reputationStrategy ReputationStrategy) *QAService {
	return &QAService{
		users:              make(map[string]*User),
		questions:          make(map[string]*Question),
		answers:            make(map[string]*Answer),
		voteKeys:           make(map[string]bool),
		reputationStrategy: reputationStrategy,
	}
}

func (s *QAService) AddUser(user *User)              { s.users[user.GetUserId()] = user }
func (s *QAService) AddQuestion(question *Question)  { s.questions[question.GetQuestionId()] = question }
func (s *QAService) AddAnswer(answer *Answer)        { s.answers[answer.GetAnswerId()] = answer }
func (s *QAService) AddObserver(observer QAObserver) { s.observers = append(s.observers, observer) }

func (s *QAService) authorOf(postId string) string {
	if q, ok := s.questions[postId]; ok {
		return q.GetAuthorId()
	}
	return s.answers[postId].GetAuthorId()
}

func (s *QAService) typeOf(postId string) string {
	if _, ok := s.questions[postId]; ok {
		return "QUESTION"
	}
	return "ANSWER"
}

func (s *QAService) reject(voterId, postId, reason string) error {
	for _, obs := range s.observers {
		obs.OnVoteRejected(voterId, postId, reason)
	}
	return &VotingNotAllowedException{reason}
}

func (s *QAService) CastVote(voterId, postId string, voteType VoteType) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	authorId := s.authorOf(postId)
	if authorId == voterId {
		return s.reject(voterId, postId, "Cannot vote on your own post")
	}
	voteKey := voterId + "|" + postId
	if s.voteKeys[voteKey] {
		return s.reject(voterId, postId, "Already voted on this post")
	}
	voter := s.users[voterId]
	if voteType == DOWNVOTE && voter.GetReputation() < s.reputationStrategy.MinimumReputationToDownvote() {
		return s.reject(voterId, postId, "Insufficient reputation to downvote")
	}
	postType := s.typeOf(postId)
	authorPoints := s.reputationStrategy.PointsForVote(postType, voteType)
	s.users[authorId].AddReputation(authorPoints)
	if voteType == DOWNVOTE {
		voter.AddReputation(s.reputationStrategy.DownvoteVoterCost())
	}
	scoreDelta := -1
	if voteType == UPVOTE {
		scoreDelta = 1
	}
	if q, ok := s.questions[postId]; ok {
		q.AdjustScore(scoreDelta)
	} else {
		s.answers[postId].AdjustScore(scoreDelta)
	}
	s.voteKeys[voteKey] = true
	for _, obs := range s.observers {
		obs.OnVoteCast(postId, voterId, voteType)
	}
	return nil
}

func (s *QAService) AcceptAnswer(callerId, questionId, answerId string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	question, ok := s.questions[questionId]
	if !ok {
		return &InvalidPostException{"Unknown question: " + questionId}
	}
	if question.GetAuthorId() != callerId {
		return &UnauthorizedAcceptException{"Only the question author can accept an answer"}
	}
	answer, ok := s.answers[answerId]
	if !ok {
		return &InvalidPostException{"Unknown answer: " + answerId}
	}
	answer.SetAccepted(true)
	question.SetAcceptedAnswerId(answerId)
	s.users[answer.GetAuthorId()].AddReputation(s.reputationStrategy.PointsForAcceptedAnswerAuthor())
	s.users[callerId].AddReputation(s.reputationStrategy.PointsForAcceptingAsker())
	for _, obs := range s.observers {
		obs.OnAnswerAccepted(answerId, questionId)
	}
	return nil
}

func main() {
	service := NewQAService(StandardReputationStrategy{})
	service.AddObserver(ConsoleQAObserver{})

	alice := NewUser("Alice", "Alice", 1)
	bob := NewUser("Bob", "Bob", 1)
	carol := NewUser("Carol", "Carol", 200)
	service.AddUser(alice)
	service.AddUser(bob)
	service.AddUser(carol)

	q1 := NewQuestion("Q1", "Alice", "How do I reverse a linked list?")
	a1 := NewAnswer("A1", "Q1", "Bob")
	service.AddQuestion(q1)
	service.AddAnswer(a1)

	service.CastVote("Carol", "A1", UPVOTE)
	if err := service.CastVote("Bob", "A1", UPVOTE); err != nil {
		if _, ok := err.(*VotingNotAllowedException); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}
	if err := service.CastVote("Carol", "A1", UPVOTE); err != nil {
		if _, ok := err.(*VotingNotAllowedException); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}
	service.CastVote("Carol", "Q1", DOWNVOTE)

	service.AcceptAnswer("Alice", "Q1", "A1")
	if err := service.AcceptAnswer("Alice", "Q9", "A1"); err != nil {
		if _, ok := err.(*InvalidPostException); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}

	fmt.Printf("Alice reputation: %d\n", alice.GetReputation())
	fmt.Printf("Bob reputation: %d\n", bob.GetReputation())
	fmt.Printf("Carol reputation: %d\n", carol.GetReputation())
	fmt.Printf("Q1 score: %d, accepted answer: %s\n", q1.GetScore(), q1.GetAcceptedAnswerId())
	status := ", not accepted"
	if a1.IsAccepted() {
		status = ", accepted"
	}
	fmt.Printf("A1 score: %d%s\n", a1.GetScore(), status)
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a successful upvote, a reputation-gated downvote rejection, a successful downvote by a high-reputation user, and an answer acceptance granting a dual reputation bonus:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        QAService service = new QAService(new StandardReputationStrategy());
        service.addObserver(new ConsoleQAObserver());
        PostIdFactory factory = new PostIdFactory();

        service.addUser(new User("Alice", "Alice", 1));
        service.addUser(new User("Bob", "Bob", 1));
        service.addUser(new User("Carol", "Carol", 200));

        Question q1 = new Question(factory.nextQuestionId(), "Alice", "How do I reverse a linked list?");
        service.addQuestion(q1);

        Answer a1 = new Answer(factory.nextAnswerId(), q1.getQuestionId(), "Bob");
        service.addAnswer(a1);

        Answer a2 = new Answer(factory.nextAnswerId(), q1.getQuestionId(), "Alice");
        service.addAnswer(a2);

        service.castVote("Carol", q1.getQuestionId(), VoteType.UPVOTE);
        service.castVote("Carol", a1.getAnswerId(), VoteType.UPVOTE);

        try {
            service.castVote("Bob", a2.getAnswerId(), VoteType.DOWNVOTE);
        } catch (VotingNotAllowedException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.castVote("Carol", a2.getAnswerId(), VoteType.DOWNVOTE);

        service.acceptAnswer("Alice", q1.getQuestionId(), a1.getAnswerId());

        try {
            service.acceptAnswer("Bob", q1.getQuestionId(), a1.getAnswerId());
        } catch (UnauthorizedAcceptException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
    }
}

enum VoteType { UPVOTE, DOWNVOTE }

class User {
    private final String userId;
    private final String name;
    private int reputation;

    public User(String userId, String name, int reputation) {
        this.userId = userId;
        this.name = name;
        this.reputation = reputation;
    }

    public String getUserId() { return userId; }
    public String getName() { return name; }
    public int getReputation() { return reputation; }
    public void addReputation(int amount) { reputation += amount; }
}

class Question {
    private final String questionId;
    private final String authorId;
    private final String title;
    private int score;
    private String acceptedAnswerId;

    public Question(String questionId, String authorId, String title) {
        this.questionId = questionId;
        this.authorId = authorId;
        this.title = title;
        this.score = 0;
        this.acceptedAnswerId = null;
    }

    public String getQuestionId() { return questionId; }
    public String getAuthorId() { return authorId; }
    public int getScore() { return score; }
    public void adjustScore(int delta) { score += delta; }
    public String getAcceptedAnswerId() { return acceptedAnswerId; }
    public void setAcceptedAnswerId(String answerId) { this.acceptedAnswerId = answerId; }
}

class Answer {
    private final String answerId;
    private final String questionId;
    private final String authorId;
    private int score;
    private boolean isAccepted;

    public Answer(String answerId, String questionId, String authorId) {
        this.answerId = answerId;
        this.questionId = questionId;
        this.authorId = authorId;
        this.score = 0;
        this.isAccepted = false;
    }

    public String getAnswerId() { return answerId; }
    public String getQuestionId() { return questionId; }
    public String getAuthorId() { return authorId; }
    public int getScore() { return score; }
    public void adjustScore(int delta) { score += delta; }
    public boolean isAccepted() { return isAccepted; }
    public void setAccepted(boolean accepted) { this.isAccepted = accepted; }
}

class VoteRecord {
    private final String voterId;
    private final String postId;
    private final VoteType voteType;

    public VoteRecord(String voterId, String postId, VoteType voteType) {
        this.voterId = voterId;
        this.postId = postId;
        this.voteType = voteType;
    }

    public String getVoterId() { return voterId; }
    public String getPostId() { return postId; }
}

class PostIdFactory {
    private int questionCounter = 0;
    private int answerCounter = 0;

    public String nextQuestionId() {
        questionCounter++;
        return "Q" + questionCounter;
    }

    public String nextAnswerId() {
        answerCounter++;
        return "A" + answerCounter;
    }
}

interface ReputationStrategy {
    int pointsForVote(String postType, VoteType voteType);
    int downvoteVoterCost();
    int minimumReputationToDownvote();
    int pointsForAcceptedAnswerAuthor();
    int pointsForAcceptingAsker();
}

class StandardReputationStrategy implements ReputationStrategy {
    @Override
    public int pointsForVote(String postType, VoteType voteType) {
        if (voteType == VoteType.DOWNVOTE) return -2;
        return postType.equals("QUESTION") ? 5 : 10;
    }

    @Override
    public int downvoteVoterCost() { return -1; }

    @Override
    public int minimumReputationToDownvote() { return 125; }

    @Override
    public int pointsForAcceptedAnswerAuthor() { return 15; }

    @Override
    public int pointsForAcceptingAsker() { return 2; }
}

interface QAObserver {
    void onVoteCast(String postId, String voterId, VoteType voteType);
    void onVoteRejected(String voterId, String postId, String reason);
    void onAnswerAccepted(String answerId, String questionId);
}

class ConsoleQAObserver implements QAObserver {
    @Override
    public void onVoteCast(String postId, String voterId, VoteType voteType) {
        System.out.println(voterId + " cast a " + voteType + " on " + postId);
    }

    @Override
    public void onVoteRejected(String voterId, String postId, String reason) {
        System.out.println("Vote rejected for " + voterId + " on " + postId + ": " + reason);
    }

    @Override
    public void onAnswerAccepted(String answerId, String questionId) {
        System.out.println("Answer " + answerId + " accepted for question " + questionId);
    }
}

class VotingNotAllowedException extends RuntimeException {
    public VotingNotAllowedException(String msg) { super(msg); }
}
class UnauthorizedAcceptException extends RuntimeException {
    public UnauthorizedAcceptException(String msg) { super(msg); }
}
class InvalidPostException extends RuntimeException {
    public InvalidPostException(String msg) { super(msg); }
}

class QAService {
    private final Map<String, User> users = new HashMap<>();
    private final Map<String, Question> questions = new HashMap<>();
    private final Map<String, Answer> answers = new HashMap<>();
    private final Set<String> voteKeys = new HashSet<>();
    private final ReputationStrategy reputationStrategy;
    private final List<QAObserver> observers = new ArrayList<>();

    public QAService(ReputationStrategy reputationStrategy) {
        this.reputationStrategy = reputationStrategy;
    }

    public void addUser(User user) { users.put(user.getUserId(), user); }
    public void addQuestion(Question question) { questions.put(question.getQuestionId(), question); }
    public void addAnswer(Answer answer) { answers.put(answer.getAnswerId(), answer); }
    public void addObserver(QAObserver observer) { observers.add(observer); }

    private String authorOf(String postId) {
        if (questions.containsKey(postId)) return questions.get(postId).getAuthorId();
        return answers.get(postId).getAuthorId();
    }

    private String typeOf(String postId) {
        return questions.containsKey(postId) ? "QUESTION" : "ANSWER";
    }

    public synchronized void castVote(String voterId, String postId, VoteType voteType) {
        String authorId = authorOf(postId);
        if (authorId.equals(voterId)) {
            for (QAObserver obs : observers) obs.onVoteRejected(voterId, postId, "Cannot vote on your own post");
            throw new VotingNotAllowedException("Cannot vote on your own post");
        }
        String voteKey = voterId + "|" + postId;
        if (voteKeys.contains(voteKey)) {
            for (QAObserver obs : observers) obs.onVoteRejected(voterId, postId, "Already voted on this post");
            throw new VotingNotAllowedException("Already voted on this post");
        }
        User voter = users.get(voterId);
        if (voteType == VoteType.DOWNVOTE && voter.getReputation() < reputationStrategy.minimumReputationToDownvote()) {
            for (QAObserver obs : observers) obs.onVoteRejected(voterId, postId, "Insufficient reputation to downvote");
            throw new VotingNotAllowedException("Insufficient reputation to downvote");
        }
        String postType = typeOf(postId);
        int authorPoints = reputationStrategy.pointsForVote(postType, voteType);
        users.get(authorId).addReputation(authorPoints);
        if (voteType == VoteType.DOWNVOTE) {
            voter.addReputation(reputationStrategy.downvoteVoterCost());
        }
        int scoreDelta = voteType == VoteType.UPVOTE ? 1 : -1;
        if (questions.containsKey(postId)) questions.get(postId).adjustScore(scoreDelta);
        else answers.get(postId).adjustScore(scoreDelta);
        voteKeys.add(voteKey);
        for (QAObserver obs : observers) obs.onVoteCast(postId, voterId, voteType);
    }

    public synchronized void acceptAnswer(String callerId, String questionId, String answerId) {
        Question question = questions.get(questionId);
        if (question == null) throw new InvalidPostException("Unknown question: " + questionId);
        if (!question.getAuthorId().equals(callerId)) {
            throw new UnauthorizedAcceptException("Only the question author can accept an answer");
        }
        Answer answer = answers.get(answerId);
        if (answer == null) throw new InvalidPostException("Unknown answer: " + answerId);
        answer.setAccepted(true);
        question.setAcceptedAnswerId(answerId);
        users.get(answer.getAuthorId()).addReputation(reputationStrategy.pointsForAcceptedAnswerAuthor());
        users.get(callerId).addReputation(reputationStrategy.pointsForAcceptingAsker());
        for (QAObserver obs : observers) obs.onAnswerAccepted(answerId, questionId);
    }
}

```

**python**

```python
class VoteType:
    UPVOTE = "UPVOTE"
    DOWNVOTE = "DOWNVOTE"

class User:
    def __init__(self, user_id, name, reputation):
        self.user_id = user_id
        self.name = name
        self.reputation = reputation

    def add_reputation(self, amount):
        self.reputation += amount

class Question:
    def __init__(self, question_id, author_id, title):
        self.question_id = question_id
        self.author_id = author_id
        self.title = title
        self.score = 0
        self.accepted_answer_id = None

    def adjust_score(self, delta):
        self.score += delta

class Answer:
    def __init__(self, answer_id, question_id, author_id):
        self.answer_id = answer_id
        self.question_id = question_id
        self.author_id = author_id
        self.score = 0
        self.is_accepted = False

    def adjust_score(self, delta):
        self.score += delta

class VoteRecord:
    def __init__(self, voter_id, post_id, vote_type):
        self.voter_id = voter_id
        self.post_id = post_id
        self.vote_type = vote_type

class PostIdFactory:
    def __init__(self):
        self.question_counter = 0
        self.answer_counter = 0

    def next_question_id(self):
        self.question_counter += 1
        return f"Q{self.question_counter}"

    def next_answer_id(self):
        self.answer_counter += 1
        return f"A{self.answer_counter}"

class ReputationStrategy:
    def points_for_vote(self, post_type, vote_type): raise NotImplementedError
    def downvote_voter_cost(self): raise NotImplementedError
    def minimum_reputation_to_downvote(self): raise NotImplementedError
    def points_for_accepted_answer_author(self): raise NotImplementedError
    def points_for_accepting_asker(self): raise NotImplementedError

class StandardReputationStrategy(ReputationStrategy):
    def points_for_vote(self, post_type, vote_type):
        if vote_type == VoteType.DOWNVOTE:
            return -2
        return 5 if post_type == "QUESTION" else 10

    def downvote_voter_cost(self):
        return -1

    def minimum_reputation_to_downvote(self):
        return 125

    def points_for_accepted_answer_author(self):
        return 15

    def points_for_accepting_asker(self):
        return 2

class QAObserver:
    def on_vote_cast(self, post_id, voter_id, vote_type): raise NotImplementedError
    def on_vote_rejected(self, voter_id, post_id, reason): raise NotImplementedError
    def on_answer_accepted(self, answer_id, question_id): raise NotImplementedError

class ConsoleQAObserver(QAObserver):
    def on_vote_cast(self, post_id, voter_id, vote_type):
        print(f"{voter_id} cast a {vote_type} on {post_id}")

    def on_vote_rejected(self, voter_id, post_id, reason):
        print(f"Vote rejected for {voter_id} on {post_id}: {reason}")

    def on_answer_accepted(self, answer_id, question_id):
        print(f"Answer {answer_id} accepted for question {question_id}")

class VotingNotAllowedException(Exception): pass
class UnauthorizedAcceptException(Exception): pass
class InvalidPostException(Exception): pass

class QAService:
    def __init__(self, reputation_strategy):
        self.users = {}
        self.questions = {}
        self.answers = {}
        self.vote_keys = set()
        self.reputation_strategy = reputation_strategy
        self.observers = []

    def add_user(self, user):
        self.users[user.user_id] = user

    def add_question(self, question):
        self.questions[question.question_id] = question

    def add_answer(self, answer):
        self.answers[answer.answer_id] = answer

    def add_observer(self, observer):
        self.observers.append(observer)

    def _author_of(self, post_id):
        if post_id in self.questions:
            return self.questions[post_id].author_id
        return self.answers[post_id].author_id

    def _type_of(self, post_id):
        return "QUESTION" if post_id in self.questions else "ANSWER"

    def cast_vote(self, voter_id, post_id, vote_type):
        author_id = self._author_of(post_id)
        if author_id == voter_id:
            for obs in self.observers:
                obs.on_vote_rejected(voter_id, post_id, "Cannot vote on your own post")
            raise VotingNotAllowedException("Cannot vote on your own post")
        vote_key = f"{voter_id}|{post_id}"
        if vote_key in self.vote_keys:
            for obs in self.observers:
                obs.on_vote_rejected(voter_id, post_id, "Already voted on this post")
            raise VotingNotAllowedException("Already voted on this post")
        voter = self.users[voter_id]
        if vote_type == VoteType.DOWNVOTE and voter.reputation < self.reputation_strategy.minimum_reputation_to_downvote():
            for obs in self.observers:
                obs.on_vote_rejected(voter_id, post_id, "Insufficient reputation to downvote")
            raise VotingNotAllowedException("Insufficient reputation to downvote")
        post_type = self._type_of(post_id)
        author_points = self.reputation_strategy.points_for_vote(post_type, vote_type)
        self.users[author_id].add_reputation(author_points)
        if vote_type == VoteType.DOWNVOTE:
            voter.add_reputation(self.reputation_strategy.downvote_voter_cost())
        score_delta = 1 if vote_type == VoteType.UPVOTE else -1
        if post_id in self.questions:
            self.questions[post_id].adjust_score(score_delta)
        else:
            self.answers[post_id].adjust_score(score_delta)
        self.vote_keys.add(vote_key)
        for obs in self.observers:
            obs.on_vote_cast(post_id, voter_id, vote_type)

    def accept_answer(self, caller_id, question_id, answer_id):
        question = self.questions.get(question_id)
        if question is None:
            raise InvalidPostException(f"Unknown question: {question_id}")
        if question.author_id != caller_id:
            raise UnauthorizedAcceptException("Only the question author can accept an answer")
        answer = self.answers.get(answer_id)
        if answer is None:
            raise InvalidPostException(f"Unknown answer: {answer_id}")
        answer.is_accepted = True
        question.accepted_answer_id = answer_id
        self.users[answer.author_id].add_reputation(self.reputation_strategy.points_for_accepted_answer_author())
        self.users[caller_id].add_reputation(self.reputation_strategy.points_for_accepting_asker())
        for obs in self.observers:
            obs.on_answer_accepted(answer_id, question_id)

def main():
    service = QAService(StandardReputationStrategy())
    service.add_observer(ConsoleQAObserver())
    factory = PostIdFactory()

    service.add_user(User("Alice", "Alice", 1))
    service.add_user(User("Bob", "Bob", 1))
    service.add_user(User("Carol", "Carol", 200))

    q1 = Question(factory.next_question_id(), "Alice", "How do I reverse a linked list?")
    service.add_question(q1)

    a1 = Answer(factory.next_answer_id(), q1.question_id, "Bob")
    service.add_answer(a1)

    a2 = Answer(factory.next_answer_id(), q1.question_id, "Alice")
    service.add_answer(a2)

    service.cast_vote("Carol", q1.question_id, VoteType.UPVOTE)
    service.cast_vote("Carol", a1.answer_id, VoteType.UPVOTE)

    try:
        service.cast_vote("Bob", a2.answer_id, VoteType.DOWNVOTE)
    except VotingNotAllowedException as e:
        print(f"Caught expected: {e}")

    service.cast_vote("Carol", a2.answer_id, VoteType.DOWNVOTE)

    service.accept_answer("Alice", q1.question_id, a1.answer_id)

    try:
        service.accept_answer("Bob", q1.question_id, a1.answer_id)
    except UnauthorizedAcceptException as e:
        print(f"Caught expected: {e}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <mutex>
#include <stdexcept>
using namespace std;

enum class VoteType { UPVOTE, DOWNVOTE };

string voteTypeName(VoteType voteType) {
    return voteType == VoteType::UPVOTE ? "UPVOTE" : "DOWNVOTE";
}

class User {
public:
    string userId;
    string name;
    int reputation;

    User() {}
    User(string id, string n, int rep) : userId(id), name(n), reputation(rep) {}

    void addReputation(int amount) { reputation += amount; }
};

class Question {
public:
    string questionId;
    string authorId;
    string title;
    int score;
    string acceptedAnswerId;

    Question() : score(0) {}
    Question(string id, string author, string t) : questionId(id), authorId(author), title(t), score(0) {}

    void adjustScore(int delta) { score += delta; }
};

class Answer {
public:
    string answerId;
    string questionId;
    string authorId;
    int score;
    bool isAccepted;

    Answer() : score(0), isAccepted(false) {}
    Answer(string id, string qId, string author) : answerId(id), questionId(qId), authorId(author), score(0), isAccepted(false) {}

    void adjustScore(int delta) { score += delta; }
};

class VoteRecord {
public:
    string voterId;
    string postId;
    VoteType voteType;

    VoteRecord() {}
    VoteRecord(string voter, string post, VoteType type) : voterId(voter), postId(post), voteType(type) {}
};

class PostIdFactory {
    int questionCounter = 0;
    int answerCounter = 0;

public:
    string nextQuestionId() {
        questionCounter++;
        return "Q" + to_string(questionCounter);
    }

    string nextAnswerId() {
        answerCounter++;
        return "A" + to_string(answerCounter);
    }
};

class ReputationStrategy {
public:
    virtual int pointsForVote(string postType, VoteType voteType) = 0;
    virtual int downvoteVoterCost() = 0;
    virtual int minimumReputationToDownvote() = 0;
    virtual int pointsForAcceptedAnswerAuthor() = 0;
    virtual int pointsForAcceptingAsker() = 0;
    virtual ~ReputationStrategy() {}
};

class StandardReputationStrategy : public ReputationStrategy {
public:
    int pointsForVote(string postType, VoteType voteType) override {
        if (voteType == VoteType::DOWNVOTE) return -2;
        return (postType == "QUESTION") ? 5 : 10;
    }

    int downvoteVoterCost() override { return -1; }
    int minimumReputationToDownvote() override { return 125; }
    int pointsForAcceptedAnswerAuthor() override { return 15; }
    int pointsForAcceptingAsker() override { return 2; }
};

class QAObserver {
public:
    virtual void onVoteCast(string postId, string voterId, VoteType voteType) = 0;
    virtual void onVoteRejected(string voterId, string postId, string reason) = 0;
    virtual void onAnswerAccepted(string answerId, string questionId) = 0;
    virtual ~QAObserver() {}
};

class ConsoleQAObserver : public QAObserver {
public:
    void onVoteCast(string postId, string voterId, VoteType voteType) override {
        cout << voterId << " cast a " << voteTypeName(voteType) << " on " << postId << endl;
    }
    void onVoteRejected(string voterId, string postId, string reason) override {
        cout << "Vote rejected for " << voterId << " on " << postId << ": " << reason << endl;
    }
    void onAnswerAccepted(string answerId, string questionId) override {
        cout << "Answer " << answerId << " accepted for question " << questionId << endl;
    }
};

class VotingNotAllowedException : public runtime_error {
public: VotingNotAllowedException(const string& msg) : runtime_error(msg) {}
};
class UnauthorizedAcceptException : public runtime_error {
public: UnauthorizedAcceptException(const string& msg) : runtime_error(msg) {}
};
class InvalidPostException : public runtime_error {
public: InvalidPostException(const string& msg) : runtime_error(msg) {}
};

class QAService {
    map<string, shared_ptr<User>> users;
    map<string, shared_ptr<Question>> questions;
    map<string, shared_ptr<Answer>> answers;
    set<string> voteKeys;
    shared_ptr<ReputationStrategy> reputationStrategy;
    vector<shared_ptr<QAObserver>> observers;
    mutex mtx;

    string authorOf(string postId) {
        if (questions.count(postId)) return questions.at(postId)->authorId;
        return answers.at(postId)->authorId;
    }

    string typeOf(string postId) {
        return questions.count(postId) ? "QUESTION" : "ANSWER";
    }

public:
    QAService(shared_ptr<ReputationStrategy> strategy) : reputationStrategy(strategy) {}

    void addUser(shared_ptr<User> user) { users[user->userId] = user; }
    void addQuestion(shared_ptr<Question> question) { questions[question->questionId] = question; }
    void addAnswer(shared_ptr<Answer> answer) { answers[answer->answerId] = answer; }
    void addObserver(shared_ptr<QAObserver> observer) { observers.push_back(observer); }

    void castVote(string voterId, string postId, VoteType voteType) {
        lock_guard<mutex> lock(mtx);
        string authorId = authorOf(postId);
        if (authorId == voterId) {
            for (auto& obs : observers) obs->onVoteRejected(voterId, postId, "Cannot vote on your own post");
            throw VotingNotAllowedException("Cannot vote on your own post");
        }
        string voteKey = voterId + "|" + postId;
        if (voteKeys.count(voteKey)) {
            for (auto& obs : observers) obs->onVoteRejected(voterId, postId, "Already voted on this post");
            throw VotingNotAllowedException("Already voted on this post");
        }
        shared_ptr<User> voter = users.at(voterId);
        if (voteType == VoteType::DOWNVOTE && voter->reputation < reputationStrategy->minimumReputationToDownvote()) {
            for (auto& obs : observers) obs->onVoteRejected(voterId, postId, "Insufficient reputation to downvote");
            throw VotingNotAllowedException("Insufficient reputation to downvote");
        }
        string postType = typeOf(postId);
        int authorPoints = reputationStrategy->pointsForVote(postType, voteType);
        users.at(authorId)->addReputation(authorPoints);
        if (voteType == VoteType::DOWNVOTE) {
            voter->addReputation(reputationStrategy->downvoteVoterCost());
        }
        int scoreDelta = (voteType == VoteType::UPVOTE) ? 1 : -1;
        if (questions.count(postId)) questions.at(postId)->adjustScore(scoreDelta);
        else answers.at(postId)->adjustScore(scoreDelta);
        voteKeys.insert(voteKey);
        for (auto& obs : observers) obs->onVoteCast(postId, voterId, voteType);
    }

    void acceptAnswer(string callerId, string questionId, string answerId) {
        lock_guard<mutex> lock(mtx);
        auto qit = questions.find(questionId);
        if (qit == questions.end()) throw InvalidPostException("Unknown question: " + questionId);
        if (qit->second->authorId != callerId) {
            throw UnauthorizedAcceptException("Only the question author can accept an answer");
        }
        auto ait = answers.find(answerId);
        if (ait == answers.end()) throw InvalidPostException("Unknown answer: " + answerId);
        ait->second->isAccepted = true;
        qit->second->acceptedAnswerId = answerId;
        users.at(ait->second->authorId)->addReputation(reputationStrategy->pointsForAcceptedAnswerAuthor());
        users.at(callerId)->addReputation(reputationStrategy->pointsForAcceptingAsker());
        for (auto& obs : observers) obs->onAnswerAccepted(answerId, questionId);
    }
};

int main() {
    QAService service(make_shared<StandardReputationStrategy>());
    service.addObserver(make_shared<ConsoleQAObserver>());
    PostIdFactory factory;

    service.addUser(make_shared<User>("Alice", "Alice", 1));
    service.addUser(make_shared<User>("Bob", "Bob", 1));
    service.addUser(make_shared<User>("Carol", "Carol", 200));

    auto q1 = make_shared<Question>(factory.nextQuestionId(), "Alice", "How do I reverse a linked list?");
    service.addQuestion(q1);

    auto a1 = make_shared<Answer>(factory.nextAnswerId(), q1->questionId, "Bob");
    service.addAnswer(a1);

    auto a2 = make_shared<Answer>(factory.nextAnswerId(), q1->questionId, "Alice");
    service.addAnswer(a2);

    service.castVote("Carol", q1->questionId, VoteType::UPVOTE);
    service.castVote("Carol", a1->answerId, VoteType::UPVOTE);

    try {
        service.castVote("Bob", a2->answerId, VoteType::DOWNVOTE);
    } catch (VotingNotAllowedException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.castVote("Carol", a2->answerId, VoteType::DOWNVOTE);

    service.acceptAnswer("Alice", q1->questionId, a1->answerId);

    try {
        service.acceptAnswer("Bob", q1->questionId, a1->answerId);
    } catch (UnauthorizedAcceptException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        QAService service = new QAService(new StandardReputationStrategy());
        service.AddObserver(new ConsoleQAObserver());
        PostIdFactory factory = new PostIdFactory();

        service.AddUser(new User("Alice", "Alice", 1));
        service.AddUser(new User("Bob", "Bob", 1));
        service.AddUser(new User("Carol", "Carol", 200));

        Question q1 = new Question(factory.NextQuestionId(), "Alice", "How do I reverse a linked list?");
        service.AddQuestion(q1);

        Answer a1 = new Answer(factory.NextAnswerId(), q1.QuestionId, "Bob");
        service.AddAnswer(a1);

        Answer a2 = new Answer(factory.NextAnswerId(), q1.QuestionId, "Alice");
        service.AddAnswer(a2);

        service.CastVote("Carol", q1.QuestionId, VoteType.UPVOTE);
        service.CastVote("Carol", a1.AnswerId, VoteType.UPVOTE);

        try
        {
            service.CastVote("Bob", a2.AnswerId, VoteType.DOWNVOTE);
        }
        catch (VotingNotAllowedException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.CastVote("Carol", a2.AnswerId, VoteType.DOWNVOTE);

        service.AcceptAnswer("Alice", q1.QuestionId, a1.AnswerId);

        try
        {
            service.AcceptAnswer("Bob", q1.QuestionId, a1.AnswerId);
        }
        catch (UnauthorizedAcceptException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
    }
}

public enum VoteType
{
    UPVOTE,
    DOWNVOTE
}

public class User
{
    private readonly string userId;
    private readonly string name;
    private int reputation;

    public User(string userId, string name, int reputation)
    {
        this.userId = userId;
        this.name = name;
        this.reputation = reputation;
    }

    public string UserId { get { return userId; } }
    public string Name { get { return name; } }
    public int Reputation { get { return reputation; } }
    public void AddReputation(int amount) { reputation += amount; }
}

public class Question
{
    private readonly string questionId;
    private readonly string authorId;
    private readonly string title;
    private int score;
    private string acceptedAnswerId;

    public Question(string questionId, string authorId, string title)
    {
        this.questionId = questionId;
        this.authorId = authorId;
        this.title = title;
        this.score = 0;
        this.acceptedAnswerId = null;
    }

    public string QuestionId { get { return questionId; } }
    public string AuthorId { get { return authorId; } }
    public int Score { get { return score; } }
    public void AdjustScore(int delta) { score += delta; }
    public string AcceptedAnswerId
    {
        get { return acceptedAnswerId; }
        set { acceptedAnswerId = value; }
    }
}

public class Answer
{
    private readonly string answerId;
    private readonly string questionId;
    private readonly string authorId;
    private int score;
    private bool isAccepted;

    public Answer(string answerId, string questionId, string authorId)
    {
        this.answerId = answerId;
        this.questionId = questionId;
        this.authorId = authorId;
        this.score = 0;
        this.isAccepted = false;
    }

    public string AnswerId { get { return answerId; } }
    public string QuestionId { get { return questionId; } }
    public string AuthorId { get { return authorId; } }
    public int Score { get { return score; } }
    public void AdjustScore(int delta) { score += delta; }
    public bool IsAccepted
    {
        get { return isAccepted; }
        set { isAccepted = value; }
    }
}

public class VoteRecord
{
    private readonly string voterId;
    private readonly string postId;
    private readonly VoteType voteType;

    public VoteRecord(string voterId, string postId, VoteType voteType)
    {
        this.voterId = voterId;
        this.postId = postId;
        this.voteType = voteType;
    }

    public string VoterId { get { return voterId; } }
    public string PostId { get { return postId; } }
}

public class PostIdFactory
{
    private int questionCounter = 0;
    private int answerCounter = 0;

    public string NextQuestionId()
    {
        questionCounter++;
        return "Q" + questionCounter;
    }

    public string NextAnswerId()
    {
        answerCounter++;
        return "A" + answerCounter;
    }
}

public interface IReputationStrategy
{
    int PointsForVote(string postType, VoteType voteType);
    int DownvoteVoterCost();
    int MinimumReputationToDownvote();
    int PointsForAcceptedAnswerAuthor();
    int PointsForAcceptingAsker();
}

public class StandardReputationStrategy : IReputationStrategy
{
    public int PointsForVote(string postType, VoteType voteType)
    {
        if (voteType == VoteType.DOWNVOTE) return -2;
        return postType == "QUESTION" ? 5 : 10;
    }

    public int DownvoteVoterCost() { return -1; }

    public int MinimumReputationToDownvote() { return 125; }

    public int PointsForAcceptedAnswerAuthor() { return 15; }

    public int PointsForAcceptingAsker() { return 2; }
}

public interface IQAObserver
{
    void OnVoteCast(string postId, string voterId, VoteType voteType);
    void OnVoteRejected(string voterId, string postId, string reason);
    void OnAnswerAccepted(string answerId, string questionId);
}

public class ConsoleQAObserver : IQAObserver
{
    public void OnVoteCast(string postId, string voterId, VoteType voteType)
    {
        Console.WriteLine(voterId + " cast a " + voteType + " on " + postId);
    }

    public void OnVoteRejected(string voterId, string postId, string reason)
    {
        Console.WriteLine("Vote rejected for " + voterId + " on " + postId + ": " + reason);
    }

    public void OnAnswerAccepted(string answerId, string questionId)
    {
        Console.WriteLine("Answer " + answerId + " accepted for question " + questionId);
    }
}

public class VotingNotAllowedException : Exception
{
    public VotingNotAllowedException(string msg) : base(msg) { }
}

public class UnauthorizedAcceptException : Exception
{
    public UnauthorizedAcceptException(string msg) : base(msg) { }
}

public class InvalidPostException : Exception
{
    public InvalidPostException(string msg) : base(msg) { }
}

public class QAService
{
    private readonly Dictionary<string, User> users = new Dictionary<string, User>();
    private readonly Dictionary<string, Question> questions = new Dictionary<string, Question>();
    private readonly Dictionary<string, Answer> answers = new Dictionary<string, Answer>();
    private readonly HashSet<string> voteKeys = new HashSet<string>();
    private readonly IReputationStrategy reputationStrategy;
    private readonly List<IQAObserver> observers = new List<IQAObserver>();
    private readonly object sync = new object();

    public QAService(IReputationStrategy reputationStrategy)
    {
        this.reputationStrategy = reputationStrategy;
    }

    public void AddUser(User user) { users[user.UserId] = user; }
    public void AddQuestion(Question question) { questions[question.QuestionId] = question; }
    public void AddAnswer(Answer answer) { answers[answer.AnswerId] = answer; }
    public void AddObserver(IQAObserver observer) { observers.Add(observer); }

    private string AuthorOf(string postId)
    {
        if (questions.ContainsKey(postId)) return questions[postId].AuthorId;
        return answers[postId].AuthorId;
    }

    private string TypeOf(string postId)
    {
        return questions.ContainsKey(postId) ? "QUESTION" : "ANSWER";
    }

    public void CastVote(string voterId, string postId, VoteType voteType)
    {
        lock (sync)
        {
            string authorId = AuthorOf(postId);
            if (authorId == voterId)
            {
                foreach (IQAObserver obs in observers) obs.OnVoteRejected(voterId, postId, "Cannot vote on your own post");
                throw new VotingNotAllowedException("Cannot vote on your own post");
            }
            string voteKey = voterId + "|" + postId;
            if (voteKeys.Contains(voteKey))
            {
                foreach (IQAObserver obs in observers) obs.OnVoteRejected(voterId, postId, "Already voted on this post");
                throw new VotingNotAllowedException("Already voted on this post");
            }
            User voter = users[voterId];
            if (voteType == VoteType.DOWNVOTE && voter.Reputation < reputationStrategy.MinimumReputationToDownvote())
            {
                foreach (IQAObserver obs in observers) obs.OnVoteRejected(voterId, postId, "Insufficient reputation to downvote");
                throw new VotingNotAllowedException("Insufficient reputation to downvote");
            }
            string postType = TypeOf(postId);
            int authorPoints = reputationStrategy.PointsForVote(postType, voteType);
            users[authorId].AddReputation(authorPoints);
            if (voteType == VoteType.DOWNVOTE)
            {
                voter.AddReputation(reputationStrategy.DownvoteVoterCost());
            }
            int scoreDelta = voteType == VoteType.UPVOTE ? 1 : -1;
            if (questions.ContainsKey(postId)) questions[postId].AdjustScore(scoreDelta);
            else answers[postId].AdjustScore(scoreDelta);
            voteKeys.Add(voteKey);
            foreach (IQAObserver obs in observers) obs.OnVoteCast(postId, voterId, voteType);
        }
    }

    public void AcceptAnswer(string callerId, string questionId, string answerId)
    {
        lock (sync)
        {
            Question question;
            if (!questions.TryGetValue(questionId, out question)) throw new InvalidPostException("Unknown question: " + questionId);
            if (question.AuthorId != callerId)
            {
                throw new UnauthorizedAcceptException("Only the question author can accept an answer");
            }
            Answer answer;
            if (!answers.TryGetValue(answerId, out answer)) throw new InvalidPostException("Unknown answer: " + answerId);
            answer.IsAccepted = true;
            question.AcceptedAnswerId = answerId;
            users[answer.AuthorId].AddReputation(reputationStrategy.PointsForAcceptedAnswerAuthor());
            users[callerId].AddReputation(reputationStrategy.PointsForAcceptingAsker());
            foreach (IQAObserver obs in observers) obs.OnAnswerAccepted(answerId, questionId);
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type VoteType int

const (
	UPVOTE VoteType = iota
	DOWNVOTE
)

func (v VoteType) String() string {
	if v == DOWNVOTE {
		return "DOWNVOTE"
	}
	return "UPVOTE"
}

type User struct {
	userId     string
	name       string
	reputation int
}

func NewUser(userId, name string, reputation int) *User {
	return &User{userId: userId, name: name, reputation: reputation}
}

func (u *User) GetUserId() string        { return u.userId }
func (u *User) GetName() string          { return u.name }
func (u *User) GetReputation() int       { return u.reputation }
func (u *User) AddReputation(amount int) { u.reputation += amount }

type Question struct {
	questionId       string
	authorId         string
	title            string
	score            int
	acceptedAnswerId string
}

func NewQuestion(questionId, authorId, title string) *Question {
	return &Question{questionId: questionId, authorId: authorId, title: title}
}

func (q *Question) GetQuestionId() string               { return q.questionId }
func (q *Question) GetAuthorId() string                 { return q.authorId }
func (q *Question) GetScore() int                       { return q.score }
func (q *Question) AdjustScore(delta int)               { q.score += delta }
func (q *Question) GetAcceptedAnswerId() string         { return q.acceptedAnswerId }
func (q *Question) SetAcceptedAnswerId(answerId string) { q.acceptedAnswerId = answerId }

type Answer struct {
	answerId   string
	questionId string
	authorId   string
	score      int
	isAccepted bool
}

func NewAnswer(answerId, questionId, authorId string) *Answer {
	return &Answer{answerId: answerId, questionId: questionId, authorId: authorId}
}

func (a *Answer) GetAnswerId() string       { return a.answerId }
func (a *Answer) GetQuestionId() string     { return a.questionId }
func (a *Answer) GetAuthorId() string       { return a.authorId }
func (a *Answer) GetScore() int             { return a.score }
func (a *Answer) AdjustScore(delta int)     { a.score += delta }
func (a *Answer) IsAccepted() bool          { return a.isAccepted }
func (a *Answer) SetAccepted(accepted bool) { a.isAccepted = accepted }

type VoteRecord struct {
	voterId  string
	postId   string
	voteType VoteType
}

func NewVoteRecord(voterId, postId string, voteType VoteType) *VoteRecord {
	return &VoteRecord{voterId: voterId, postId: postId, voteType: voteType}
}

func (v *VoteRecord) GetVoterId() string { return v.voterId }
func (v *VoteRecord) GetPostId() string  { return v.postId }

type PostIdFactory struct {
	questionCounter int
	answerCounter   int
}

func (f *PostIdFactory) NextQuestionId() string {
	f.questionCounter++
	return fmt.Sprintf("Q%d", f.questionCounter)
}

func (f *PostIdFactory) NextAnswerId() string {
	f.answerCounter++
	return fmt.Sprintf("A%d", f.answerCounter)
}

type ReputationStrategy interface {
	PointsForVote(postType string, voteType VoteType) int
	DownvoteVoterCost() int
	MinimumReputationToDownvote() int
	PointsForAcceptedAnswerAuthor() int
	PointsForAcceptingAsker() int
}

type StandardReputationStrategy struct{}

func (StandardReputationStrategy) PointsForVote(postType string, voteType VoteType) int {
	if voteType == DOWNVOTE {
		return -2
	}
	if postType == "QUESTION" {
		return 5
	}
	return 10
}

func (StandardReputationStrategy) DownvoteVoterCost() int { return -1 }

func (StandardReputationStrategy) MinimumReputationToDownvote() int { return 125 }

func (StandardReputationStrategy) PointsForAcceptedAnswerAuthor() int { return 15 }

func (StandardReputationStrategy) PointsForAcceptingAsker() int { return 2 }

type QAObserver interface {
	OnVoteCast(postId, voterId string, voteType VoteType)
	OnVoteRejected(voterId, postId, reason string)
	OnAnswerAccepted(answerId, questionId string)
}

type ConsoleQAObserver struct{}

func (ConsoleQAObserver) OnVoteCast(postId, voterId string, voteType VoteType) {
	fmt.Println(voterId + " cast a " + voteType.String() + " on " + postId)
}

func (ConsoleQAObserver) OnVoteRejected(voterId, postId, reason string) {
	fmt.Println("Vote rejected for " + voterId + " on " + postId + ": " + reason)
}

func (ConsoleQAObserver) OnAnswerAccepted(answerId, questionId string) {
	fmt.Println("Answer " + answerId + " accepted for question " + questionId)
}

type VotingNotAllowedException struct{ msg string }

func (e *VotingNotAllowedException) Error() string { return e.msg }

type UnauthorizedAcceptException struct{ msg string }

func (e *UnauthorizedAcceptException) Error() string { return e.msg }

type InvalidPostException struct{ msg string }

func (e *InvalidPostException) Error() string { return e.msg }

type QAService struct {
	mu                 sync.Mutex
	users              map[string]*User
	questions          map[string]*Question
	answers            map[string]*Answer
	voteKeys           map[string]bool
	reputationStrategy ReputationStrategy
	observers          []QAObserver
}

func NewQAService(reputationStrategy ReputationStrategy) *QAService {
	return &QAService{
		users:              make(map[string]*User),
		questions:          make(map[string]*Question),
		answers:            make(map[string]*Answer),
		voteKeys:           make(map[string]bool),
		reputationStrategy: reputationStrategy,
	}
}

func (s *QAService) AddUser(user *User)              { s.users[user.GetUserId()] = user }
func (s *QAService) AddQuestion(question *Question)  { s.questions[question.GetQuestionId()] = question }
func (s *QAService) AddAnswer(answer *Answer)        { s.answers[answer.GetAnswerId()] = answer }
func (s *QAService) AddObserver(observer QAObserver) { s.observers = append(s.observers, observer) }

func (s *QAService) authorOf(postId string) string {
	if q, ok := s.questions[postId]; ok {
		return q.GetAuthorId()
	}
	return s.answers[postId].GetAuthorId()
}

func (s *QAService) typeOf(postId string) string {
	if _, ok := s.questions[postId]; ok {
		return "QUESTION"
	}
	return "ANSWER"
}

func (s *QAService) reject(voterId, postId, reason string) error {
	for _, obs := range s.observers {
		obs.OnVoteRejected(voterId, postId, reason)
	}
	return &VotingNotAllowedException{reason}
}

func (s *QAService) CastVote(voterId, postId string, voteType VoteType) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	authorId := s.authorOf(postId)
	if authorId == voterId {
		return s.reject(voterId, postId, "Cannot vote on your own post")
	}
	voteKey := voterId + "|" + postId
	if s.voteKeys[voteKey] {
		return s.reject(voterId, postId, "Already voted on this post")
	}
	voter := s.users[voterId]
	if voteType == DOWNVOTE && voter.GetReputation() < s.reputationStrategy.MinimumReputationToDownvote() {
		return s.reject(voterId, postId, "Insufficient reputation to downvote")
	}
	postType := s.typeOf(postId)
	authorPoints := s.reputationStrategy.PointsForVote(postType, voteType)
	s.users[authorId].AddReputation(authorPoints)
	if voteType == DOWNVOTE {
		voter.AddReputation(s.reputationStrategy.DownvoteVoterCost())
	}
	scoreDelta := -1
	if voteType == UPVOTE {
		scoreDelta = 1
	}
	if q, ok := s.questions[postId]; ok {
		q.AdjustScore(scoreDelta)
	} else {
		s.answers[postId].AdjustScore(scoreDelta)
	}
	s.voteKeys[voteKey] = true
	for _, obs := range s.observers {
		obs.OnVoteCast(postId, voterId, voteType)
	}
	return nil
}

func (s *QAService) AcceptAnswer(callerId, questionId, answerId string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	question, ok := s.questions[questionId]
	if !ok {
		return &InvalidPostException{"Unknown question: " + questionId}
	}
	if question.GetAuthorId() != callerId {
		return &UnauthorizedAcceptException{"Only the question author can accept an answer"}
	}
	answer, ok := s.answers[answerId]
	if !ok {
		return &InvalidPostException{"Unknown answer: " + answerId}
	}
	answer.SetAccepted(true)
	question.SetAcceptedAnswerId(answerId)
	s.users[answer.GetAuthorId()].AddReputation(s.reputationStrategy.PointsForAcceptedAnswerAuthor())
	s.users[callerId].AddReputation(s.reputationStrategy.PointsForAcceptingAsker())
	for _, obs := range s.observers {
		obs.OnAnswerAccepted(answerId, questionId)
	}
	return nil
}

func main() {
	service := NewQAService(StandardReputationStrategy{})
	service.AddObserver(ConsoleQAObserver{})
	factory := &PostIdFactory{}

	service.AddUser(NewUser("Alice", "Alice", 1))
	service.AddUser(NewUser("Bob", "Bob", 1))
	service.AddUser(NewUser("Carol", "Carol", 200))

	q1 := NewQuestion(factory.NextQuestionId(), "Alice", "How do I reverse a linked list?")
	service.AddQuestion(q1)

	a1 := NewAnswer(factory.NextAnswerId(), q1.GetQuestionId(), "Bob")
	service.AddAnswer(a1)

	a2 := NewAnswer(factory.NextAnswerId(), q1.GetQuestionId(), "Alice")
	service.AddAnswer(a2)

	service.CastVote("Carol", q1.GetQuestionId(), UPVOTE)
	service.CastVote("Carol", a1.GetAnswerId(), UPVOTE)

	if err := service.CastVote("Bob", a2.GetAnswerId(), DOWNVOTE); err != nil {
		if _, ok := err.(*VotingNotAllowedException); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}

	service.CastVote("Carol", a2.GetAnswerId(), DOWNVOTE)

	service.AcceptAnswer("Alice", q1.GetQuestionId(), a1.GetAnswerId())

	if err := service.AcceptAnswer("Bob", q1.GetQuestionId(), a1.GetAnswerId()); err != nil {
		if _, ok := err.(*UnauthorizedAcceptException); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/qa/
  VoteType.java
  User.java
  Question.java
  Answer.java
  VoteRecord.java
  PostIdFactory.java
  ReputationStrategy.java
  StandardReputationStrategy.java
  QAObserver.java
  ConsoleQAObserver.java
  QAService.java
  exceptions/
    VotingNotAllowedException.java
    UnauthorizedAcceptException.java
    InvalidPostException.java
  Main.java
```

**python**

```python
qa/
  __init__.py
  vote_type.py
  user.py
  question.py
  answer.py
  vote_record.py
  post_id_factory.py
  reputation_strategy.py
  qa_observer.py
  exceptions.py
  qa_service.py
  main.py
```

**cpp**

```cpp
qa/
  include/
    VoteType.h
    User.h
    Question.h
    Answer.h
    VoteRecord.h
    PostIdFactory.h
    ReputationStrategy.h
    QAObserver.h
    Exceptions.h
    QAService.h
  src/
    PostIdFactory.cpp
    StandardReputationStrategy.cpp
    QAService.cpp
    main.cpp
```

**csharp**

```csharp
qa/
  VoteType.cs
  User.cs
  Question.cs
  Answer.cs
  VoteRecord.cs
  PostIdFactory.cs
  ReputationStrategy.cs
  QaObserver.cs
  Exceptions.cs
  QaService.cs
  Program.cs
```

**go**

```go
qa/
  vote_type.go
  user.go
  question.go
  answer.go
  vote_record.go
  post_id_factory.go
  reputation_strategy.go
  qa_observer.go
  exceptions.go
  qa_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] tree = {
            "src/main/java/qa/",
            "  VoteType.java",
            "  User.java",
            "  Question.java",
            "  Answer.java",
            "  VoteRecord.java",
            "  PostIdFactory.java",
            "  ReputationStrategy.java",
            "  StandardReputationStrategy.java",
            "  QAObserver.java",
            "  ConsoleQAObserver.java",
            "  QAService.java",
            "  exceptions/",
            "    VotingNotAllowedException.java",
            "    UnauthorizedAcceptException.java",
            "    InvalidPostException.java",
            "  Main.java"
        };
        for (String line : tree) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why does casting a downvote cost the voter reputation as well as the author? Real Q&A platforms use this to discourage frivolous or hostile downvoting, since it is not entirely free for the person doing it either.
- Why is the reputation threshold checked only for downvotes, not upvotes? Because upvoting has no meaningful potential for abuse in the same way, while downvoting a large volume of content could otherwise be used to harass another user with very little effort.
- How would you extend this to support additional reputation-gated privileges, like editing others' posts? Add a new threshold constant and a new authorization check reusing the exact same pattern established for downvoting.

---

## Trade-offs & Alternative Designs

- **Fixed reputation thresholds vs a tiered privilege system:** a single downvote threshold is simple to reason about and implement, at the cost of not modeling the fuller range of privileges (editing, closing, moderating) a real platform eventually needs, each with its own threshold.
- **No reputation floor vs a floor at a minimum value:** allowing reputation to drop without a floor is simpler, at the cost of a heavy downvoter with few upvoted posts of their own theoretically dropping to an unusual, possibly confusing value; a real platform typically floors this at 1.
- **Single accepted answer vs multiple accepted answers:** a single accepted answer per question is simpler and matches the well-known product this design is modeled on, though some Q&A platforms do experiment with multiple accepted answers for different sub-questions within one post.

---

## Production Considerations & Best Practices

- Persist users, questions, answers, and vote records in a relational database rather than in-memory maps, using the schema in the Database Design section.
- Emit vote and acceptance events to a message queue so downstream systems (badge awards, email digests, moderation queues) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to castVote so retried network requests cannot double-apply a vote.
- Expose metrics on downvote-rejection rate due to insufficient reputation, which can reveal whether the threshold is calibrated appropriately for the community's actual reputation distribution.
