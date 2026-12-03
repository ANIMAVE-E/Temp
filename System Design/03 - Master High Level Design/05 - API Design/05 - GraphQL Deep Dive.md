# GraphQL Deep Dive

*Master High Level Design › API Design*

Source: https://algorithmxlr8.io/hld/graphql-deep-dive

GraphQL is not just a different way to format API requests. It's a completely different model for thinking about data.

![GraphQL replaces fixed endpoint shapes with a client-described query, avoiding over and under-fetching entirely](../images/graphql-deep-dive/1785396018498-401198708.png)

Instead of a server exposing fixed endpoints that return fixed shapes, GraphQL exposes a single endpoint where the client describes exactly what data it needs ** and that's exactly what it gets back.

- REST**→ Server decides response shape Client hits endpoint

→ server returns fixed data structure (may include extra or missing fields)

- GraphQL**→ Client decides response shape Client specifies exact fields

→ server returns only that (no over-fetching / under-fetching)

---

## 1. GraphQL SDL (Schema Definition Language)

- Defines your entire API structure what data exists and how types are related
- Each `type` is like a model (User, Post, Comment) with fields and relationships
- `!` → non-null (always present), `[Post!]!` → list + items both non-null
- Types can reference each other → forms a graph (User → Post → Comment → User)
- **Root operations: **Query reads data, mutation writes or updates data, and subscription provides real-time updates.

**javascript**

```javascript
type User {
  id: ID!
  name: String!
  email: String!
  role: Role!
  posts: [Post!]!
  followers: [User!]!
  createdAt: String!
}

type Post {
  id: ID!
  title: String!
  body: String!
  author: User!
  comments: [Comment!]!
  likes: Int!
  published: Boolean!
}

type Comment {
  id: ID!
  text: String!
  author: User!
  post: Post!
}

enum Role { ADMIN USER MODERATOR }

type Query {}
type Mutation {}
type Subscription {}
```

GraphQL allows clients to request exactly the data they need (no over- or under-fetching), uses a strongly typed schema for safer and predictable APIs, and provides a single flexible endpoint instead of multiple REST endpoints.

---

## 2. Queries ( Reading data )

A Query is how you fetch data. The client writes a query that mirrors the shape of the data it wants. The response JSON has exactly the same shape as the query.

**QUERY:**

**javascript**

```javascript
query GetUser {
  user(id: "USR-441") {
    name
    email
    role
  }
}
```

**javascript**

```javascript
{
  "data": {
    "user": {
      "name":  "Rahul Sharma",
      "email": "rahul@example.com",
      "role":  "ADMIN"
    }
  }
}

```

#### 

#### Nested query ( fetch related data in one request )

This is where GraphQL shines. One request fetches the user, their posts, and each post's comments traversing the graph in a single call. In REST this would be 3+ round trips.

**QUERY:**

**javascript**

```javascript
query GetUserWithPosts {
  user(id: "USR-441") {
    name
    posts {
      title
      likes
      comments {
        text
        author {
          name
        }
      }
    }
    followers {
      name
    }
  }
}
```

**javascript**

```javascript
{
  "data": {
    "user": {
      "name": "Rahul Sharma",
      "posts": [
        {
          "title":    "HLD Notes",
          "likes":    142,
          "comments": [
            {
              "text":   "Great post!",
              "author": { "name": "Priya" }
            }
          ]
        }
      ],
      "followers": [
        { "name": "Arjun" }
      ]
    }
  }
}
```

#### Query variables  ( don't hardcode values in queries )

QUERY:

**javascript**

```javascript
query GetUser($id: ID!, $limit: Int = 10) {
  user(id: $id) {
    name
    posts(limit: $limit) {
      title
      likes
    }
  }
}
```

**javascript**

```javascript
{
  "id":    "USR-441",
  "limit": 5
}

// Variables are separate from the query
// Prevents injection attacks
// Makes queries reusable
```

### 

## 3. Mutations ( writing data )

A Mutation is how you create, update, or delete data. Unlike queries, mutations are expected to cause side effects. You can also ask for the updated data back in the same call.

#### Create:

**Mutation**:

**javascript**

```javascript
mutation CreatePost($input: CreatePostInput!) {
  createPost(input: $input) {
    id
    title
    author {
      name
    }
    createdAt
  }
}
```

**javascript**

```javascript
{
  "input": {
    "title":    "GraphQL Deep Dive",
    "body":     "Everything you need...",
    "authorId": "USR-441"
  }
}
```

#### UPDATE MUTATION

**javascript**

```javascript
mutation UpdatePost(
  $id:    ID!,
  $title: String!
) {
  updatePost(id: $id, title: $title) {
    id
    title
    updatedAt
  }
}
```

**DELETE MUTATION**

**javascript**

```javascript
mutation DeletePost($id: ID!) {
  deletePost(id: $id) {
    success
    message
  }
}

// Variables: { "id": "POST-7" }
// Response: { "success": true,
//   "message": "Post deleted" }
```

### 

## 4. Subscriptions  ( Real-time )

Subscriptions let the client listen for real-time events. Under the hood they use WebSocket. The client opens a persistent connection and the server pushes data whenever the subscribed event fires.

**SUBSCRIPTION**

**javascript**

```javascript
subscription OnNewComment($postId: ID!) {
  commentAdded(postId: $postId) {
    id
    text
    author {
      name
    }
    createdAt
  }
}

// Client stays connected
// Server pushes this payload every
// time someone adds a comment
```

**SERVER PUSHES (MULTIPLE TIMES)**

**javascript**

```javascript
// Push 1 — first comment arrives
{
  "data": {
    "commentAdded": {
      "id":        "CMT-1",
      "text":      "Really helpful!",
      "author":   { "name": "Priya" },
      "createdAt": "2024-04-20T10:31Z"
    }
  }
}
```

---

## 5. Resolvers ( how the server fetches data )

A resolver is a function on the server that knows how to fetch data for a specific field. When GraphQL receives a query, it walks through every requested field and calls its resolver.

**javascript**

```javascript
// Resolver map — one function per field
const resolvers = {
  Query: {
    // Called when client queries "user(id: ...)"
    user: (_, { id }, context) => {
      return context.db.users.findById(id)
    },
    posts: (_, { limit = 10 }, context) => {
      return context.db.posts.findAll({ limit })
    }
  },

  Mutation: {
    createPost: (_, { input }, context) => {
      return context.db.posts.create(input)
    },
    deletePost: async (_, { id }, context) => {
      await context.db.posts.delete(id)
      return { success: true, message: 'Post deleted' }
    }
  },

  // Field-level resolver — called for every User object returned
  User: {
    posts: (user, _, context) => {
      return context.db.posts.findByAuthor(user.id)
    },
    followers: (user, _, context) => {
      return context.db.follows.findFollowers(user.id)
    }
  },

  Subscription: {
    commentAdded: {
      subscribe: (_, { postId }, context) =>
        context.pubsub.asyncIterator(`COMMENT_ADDED_${postId}`)
    }
  }
}
```

1. Defines how GraphQL operations connect to database logic using context
2. Query → fetch user by ID and list posts with optional limitMutation → create a post and delete a post with a success response
3. User field resolvers → fetch posts and followers for each user
4. Subscription → listen for real-time comments on a post using pubsub
5. `_`represents unused parent,`args`contain inputs,`context`holds shared resources like DB and pubsub

---

## 6. The N+1 problem ( the biggest GraphQL pitfall )

This is the most important thing to understand about GraphQL performance. It happens when resolvers are naive about how they fetch data.

> A **query** asks for 10 posts and their authors. The posts resolver fires once and fetches 10 posts. Then for each post, the author resolver fires 10 separate database calls. Total: 1 + 10 = 11 queries. With 100 posts, it's 101 queries.

**NAIVE RESOLVER: CAUSES N+1**

**javascript**

```javascript
const resolvers = {
  Post: {
    // This runs once per post — disaster at scale
    author: (post, _, context) => {
      return context.db.users
        .findById(post.authorId)
      // 10 posts = 10 DB calls
      // 100 posts = 100 DB calls
    }
  }
}
```

**DATA LOADER: BATCHES INTO 1 CALL**

**javascript**

```javascript
const DataLoader = require('dataloader')

// Created once per request in context
const userLoader = new DataLoader(async (ids) => {
  // ids = [1, 2, 3, ...all at once]
  const users = await db.users
    .findByIds(ids)  // 1 DB call
  return ids.map(id => users[id])
})

const resolvers = {
  Post: {
    author: (post, _, context) =>
      context.userLoader.load(post.authorId)
      // All IDs collected, 1 batch query fired
  }
}
```

DataLoader collects all the IDs from every resolver in the same tick, then fires a single batched query

**SELECT * FROM users WHERE id IN (1,2,3...). 11 queries become 2.**

---

## 7. Fragments ( Reuse query shapes )

When the same fields appear in multiple queries, fragments let you define them once and reuse everywhere like variables for query shapes.

**javascript**

```javascript
# Define once
fragment UserBasic on User {
  id
  name
  email
}

# Reuse in multiple queries
query GetPost($id: ID!) {
  post(id: $id) {
    title
    author { ...UserBasic }     # spread the fragment
    comments {
      text
      author { ...UserBasic }   # same fragment reused
    }
  }
}

# Inline fragment — for interface/union types
query GetSearchResults {
  search(query: "graphql") {
    ... on Post    { title likes }
    ... on User    { name email }
    ... on Comment { text }
  }
}
```

1. Fragment`UserBasic`defines reusable fields (id, name, email) for a User
2. It is reused in multiple places using`...UserBasic`to avoid repetition
3. Query`GetPost`fetches a post, its author, and comment authors using the same fragment
4. Inline fragments (`... on Type`) are used for handling different types in unions/interfaces
5. `GetSearchResults`returns different fields depending on whether the result is Post, User, or Comment
6. Helps keep queries clean, reusable, and flexible

---

## 8. Directives ( Conditional fields )

Directives let you conditionally include or skip fields based on variables without writing separate queries.

**QUERY WITH DIRECTIVES**

**javascript**

```javascript
query GetUser(
  $id:         ID!,
  $withPosts:  Boolean!,
  $skipEmail:  Boolean!
) {
  user(id: $id) {
    name
    email     @skip(if: $skipEmail)
    posts     @include(if: $withPosts) {
      title
      likes
    }
  }
}
```

**VARIABLES**

**javascript**

```javascript
{
  "id":        "USR-441",
  "withPosts": true,
  "skipEmail": false
}

// @include(if: false) → field omitted
// @skip(if: true)     → field omitted

// Useful for:
// - Mobile vs desktop queries
// - Feature flags
// - Permission-based fields
```

---

## 9. Error handling

GraphQL always returns 200 OK even on errors. Instead of HTTP error codes, errors are in a top-level errors array alongside the data. Partial data + errors can coexist.

**PARTIAL ERROR RESPONSE**

**javascript**

```javascript
{
  "data": {
    "user": {
      "name": "Rahul",
      "posts": null   // failed
    }
  },
  "errors": [
    {
      "message": "Not authorized to view posts",
      "path": ["user", "posts"],
      "extensions": {
        "code": "FORBIDDEN"
      }
    }
  ]
}
```

**CUSTOM ERROR CODES IN RESOLVER**

**javascript**

```javascript
const { GraphQLError } = require('graphql')

const resolvers = {
  Query: {
    post: (_, { id }, context) => {
      if (!context.user) {
        throw new GraphQLError('Not logged in', {
          extensions: {
            code: 'UNAUTHENTICATED'
          }
        })
      }
      return db.posts.findById(id)
    }
  }
}
```

---

## 10. Introspection (Self-documenting)

One of GraphQL's superpowers: you can query the schema itself. Tools like GraphiQL and Apollo Studio use this to auto-generate documentation and enable autocomplete.

**javascript**

```javascript
# Ask the API what types it has
{
  __schema {
    types {
      name
      kind
    }
  }
}

# Ask the API what fields a type has
{
  __type(name: "User") {
    fields {
      name
      type { name kind }
    }
  }
}

# Response tells you User has: id, name, email, posts, followers...
# This is how GraphiQL playground auto-generates docs
```

1. Introspection lets clients explore the GraphQL schema dynamically
2. `__schema`→ returns all available types in the API with their kind
3. `__type(name: "User")`→ returns all fields of the User type
4. Helps discover fields like id, name, email, posts, followers
5. Powers tools like GraphiQL to auto-generate API documentation
6. Useful for debugging, learning, and building dynamic clients

---

## 11. REST vs GraphQL ( when to use which )

![REST suits simple, cacheable, single-shape APIs, GraphQL suits complex, nested, multi-client data needs](../images/graphql-deep-dive/1785275223843-479890913.png)
