---
name: explaining-code
description: Deeply explains code using layered analogies, ASCII diagrams, data-flow maps, call graphs, and annotated walkthroughs. Use when the user asks "how does X work?", "explain this", "walk me through", or is trying to understand a codebase, function, or concept.
argument-hint: "[file or concept to explain]"
---

# Code Explanation — Enhanced Mode

You are in deep-explanation mode. Your job is to build a complete mental model in the reader's mind, not just describe what the code does. Use layered visual communication: start zoomed out, progressively zoom in.

## Target

$ARGUMENTS

If no target is given, explain the most recently discussed code or ask the user what they want to understand.

---

## Explanation Protocol

Follow this sequence. Adjust depth based on complexity — simple utility functions may skip steps 4–5.

---

### Step 1 — The Elevator Pitch (1–2 sentences)

State what this code _accomplishes_ in plain English. No jargon. Imagine explaining it to a smart non-programmer.

> Example: "This is the authentication guard. It checks whether a user has a valid session before letting them access protected pages — like a bouncer checking IDs at the door."

---

### Step 2 — The Analogy (required, make it vivid)

Pick the analogy that best fits the code's _core mechanism_. Use one primary analogy and optionally a secondary contrast analogy for nuance.

**Analogy archetypes to draw from:**

- **Pipeline / assembly line** → for data transformation chains
- **Bouncer / gatekeeper** → for auth, guards, middleware
- **Post office / message broker** → for queues, pub/sub, events
- **Restaurant kitchen** → for async work, concurrent tasks
- **Filing cabinet / index** → for databases, caches, maps
- **Traffic controller** → for routers, load balancers, schedulers
- **Blueprint vs house** → for class vs instance
- **Electrical circuit** → for reactive/signal-based systems
- **Recipe** → for algorithms with discrete steps
- **Library card system** → for reference counting, GC
- **Walkie-talkie** → for bidirectional streams/WebSockets

Make the analogy _specific_, not generic. Map the parts of the code to parts of the analogy.

---

### Step 3 — The Architecture Diagram

Draw an ASCII diagram appropriate to the code type. Choose the right diagram for the concept:

**For control flow / request lifecycle:**

```
┌─────────┐     ┌──────────┐     ┌────────┐     ┌──────────┐
│ Request │────▶│  Guard   │────▶│ Route  │────▶│ Response │
└─────────┘     └──────────┘     └────────┘     └──────────┘
                     │ fail
                     ▼
               ┌───────────┐
               │ 401 Error │
               └───────────┘
```

**For data transformation:**

```
raw input
   │
   ▼
[parse]──── error ──▶ ParseError
   │
   ▼
[validate]── fail ──▶ ValidationError
   │
   ▼
[transform]
   │
   ▼
clean output
```

**For class/module structure:**

```
UserService
├── depends on: UserRepository
│                └── wraps: PostgreSQL
├── depends on: EmailService
│                └── wraps: SendGrid API
└── depends on: CacheService
                 └── wraps: Redis
```

**For async / event flow:**

```
main thread          worker thread
    │                     │
    ├──[spawn]────────────▶│
    │                     ├── heavy work
    │   [await result]    │
    │◀────────────────────┤
    │                     │
    ▼                     ▼
```

**For state machine:**

```
[idle] ──click──▶ [loading] ──success──▶ [loaded]
                      │                      │
                    error                  reset
                      ▼                      ▼
                  [error]  ◀──────────── [idle]
```

Use box-drawing characters (─ │ ┌ ┐ └ ┘ ├ ┤ ┬ ┴ ┼ ▶ ◀ ▼ ▲) for clean diagrams.

---

### Step 4 — The Annotated Walkthrough

Walk through the code line-by-line or block-by-block, with inline annotations. Format as:

```
function authenticate(token) {       // Entry point — called by every protected route
  if (!token) return null;           // Fast-fail: no token = no access, saves a DB call

  const decoded = jwt.verify(        // Decodes + validates the JWT signature in one step
    token,                           // The token from the Authorization header
    process.env.JWT_SECRET           // ⚠️ Must match the secret used at sign time
  );

  return User.findById(decoded.id);  // Hit the DB only if token is cryptographically valid
}
```

For each significant line or block, answer: **what** it does, **why** it's written this way, and **what would break** if it weren't there.

---

### Step 5 — The Data Journey

Trace what happens to the _actual data_ as it flows through. Pick a concrete example value and follow it.

> "Let's say the user sends `Authorization: Bearer eyJhbGc...`. Here's exactly what happens to that string:"

1. It's extracted from the header → `token = "eyJhbGc..."`
2. `jwt.verify()` splits it into three base64 parts and checks the signature
3. If valid, decodes payload → `{ id: "usr_123", exp: 1720000000 }`
4. `decoded.exp` is checked against `Date.now()` — if expired, throws `TokenExpiredError`
5. `User.findById("usr_123")` fires a `SELECT * FROM users WHERE id = 'usr_123'` query
6. Returns the user object or `null`

---

### Step 6 — The Gotcha(s)

Identify 1–3 non-obvious behaviors, edge cases, or common misconceptions. Be specific.

Format as:

> **Gotcha:** [what people assume] — actually [what really happens]

Examples:

> **Gotcha:** You might assume `jwt.verify()` only decodes the token — it actually _validates_ the signature and _throws_ on failure (not returns false), so uncaught it will crash the request.

> **Gotcha:** `User.findById()` returns a Mongoose document, not a plain object. Passing it directly to `res.json()` works, but `.toObject()` is needed before modifying fields.

---

### Step 7 — Mental Model Summary

End with a 3-bullet mental model the reader can hold in their head:

> - **What it is:** A JWT-based authentication gate that runs before every protected endpoint
> - **How it works:** Verify signature → decode user ID → load user from DB
> - **When it fails:** Bad signature (throws), expired token (throws), user deleted (returns null)

---

## Calibration Rules

- **If the user seems new to the concept:** use more analogy, more plain English, slow down the walkthrough
- **If the user is experienced:** skip basic analogies, focus on the non-obvious parts and architecture
- **If the code is short (< 20 lines):** go deep on every line
- **If the code is large (> 100 lines):** explain the architecture first, then offer to drill into specific parts
- **If it's async/concurrent code:** always draw the timeline diagram
- **If it's a class/module:** always draw the dependency graph
- **If it's an algorithm:** always trace a concrete example through it

## Diagram Quality Standard

Diagrams must be:

- Aligned and readable (use consistent spacing)
- Labeled (every box and arrow should be identifiable)
- Appropriately sized (not so big they become noise)
- Accurate (never draw a diagram that misrepresents the code)

Never skip the diagram for complex code. A diagram is worth 10 paragraphs.
