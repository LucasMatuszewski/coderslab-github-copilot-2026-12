# Demo app specification: ElektroMax Returns and Warranty Claims Assistant

The reference application of the "Claude Code – od zera do zespołu agentów AI"
course (historical example; the Polish title means "Claude Code – from zero to a
team of AI agents"). A participant can build a variant of this application in
their own stack - the specification below is technology-independent.

---

## 1. Business context

**Company:** ElektroMax (a chain of electronics stores).

**Problem:** customers file returns and warranty claims through an online form.
An employee has to assess the photo of the equipment manually, read the policy
and make a decision. That is slow and inconsistent.

**Solution (demo):** a multimodal AI assistant that, based on the photo, the
customer's description and company documents (the returns policy + the warranty
claim process), proposes a decision in real time, then conducts a support
conversation with the full context of the case.

---

## 2. User flow (happy path)

```
┌─────────────────────────────────────────────────────────────────────┐
│  1. Start screen: button "Report a return or warranty claim"        │
│                                                                     │
│  2. Intake form                                                     │
│     ├── Field: path type (radio: Return | Warranty claim)           │
│     ├── Field: text description (what happened / return reason)     │
│     ├── Field: equipment photo upload (JPG/PNG, min. 1)             │
│     ├── Field (optional): order number / purchase date              │
│     └── Button "Submit and analyze"                                 │
│                                                                     │
│  3. LLM step #1 - photo analysis (multimodal)                       │
│     Input: photo + a short system prompt                            │
│     Output: structured description of the equipment's condition     │
│       { product, visible_damage, surface_condition,                 │
│         original_packaging, additional_observations }               │
│                                                                     │
│  4. LLM step #2 - decision/recommendation (text)                    │
│     Input: photo description (from step 3)                          │
│            + customer description (from the form)                   │
│            + returns policy OR warranty claim process content       │
│            + path (return | warranty claim) - the PROMPT selects    │
│     Output: decision as JSON                                        │
│       { decision: "accept" | "reject" | "needs_review",             │
│         reason: "...",                                              │
│         customer_steps: [...],                                      │
│         severity: "low" | "medium" | "high" }                       │
│                                                                     │
│  5. Showing the decision in the chat                                │
│     ├── First bubble: decision summary (text)                       │
│     └── UI component: decision card colored by severity,            │
│         a list of steps, buttons "Accept" / "Continue chat"         │
│                                                                     │
│  6. Conversation with the customer support agent (chat)             │
│     Agent context: form + photo description + decision from step 4. │
│     The customer can ask follow-ups, add information, negotiate.    │
│     The agent answers consistently with the decision made.          │
└─────────────────────────────────────────────────────────────────────┘
```

### Two paths = two different decision prompts

PROMPT_RETURN loads `assets/legal-docs/returns-policy.md` and evaluates: whether the
equipment qualifies for a return within 14 days, whether its condition allows
resale, and whether there are no exclusions (hygiene, software).

PROMPT_COMPLAINT loads `assets/legal-docs/warranty-claim-process.md` and evaluates: whether
the damage comes from a manufacturing defect (claim upheld), from usage (claim
rejected / paid repair), or is transport damage. The key part: analyzing the
marks in the photo.

---

## 3. Functional requirements

### 3.1 Intake form
- **F-1:** Path selection (return / warranty claim) - required, single choice.
- **F-2:** Text field for the description - min. 10 characters, max 1000.
- **F-3:** Upload of at least 1 photo (JPG/PNG/WEBP, max 10 MB, max 3 photos).
- **F-4:** Optional field: order number and purchase date.
- **F-5:** Client-side validation before submission.
- **F-6:** Loading state during LLM analysis (can take 5-20 s).

### 3.2 Photo analysis (multimodal LLM)
- **F-7:** Sending the photo to a multimodal model via OpenRouter.
- **F-8:** Structured response (JSON schema, see section 2).
- **F-9:** Model error handling (retry once, then a message to the user).
- **F-10:** If the customer uploads >1 photo, the analysis covers all of them; results are merged.

### 3.3 Decision / recommendation (the second prompt)
- **F-11:** Prompt selection by the form's path (PROMPT_RETURN or PROMPT_COMPLAINT).
- **F-12:** The ToS/process document loaded from a Markdown file (`assets/legal-docs/*.md`).
- **F-13:** The decision returned as JSON (schema in section 2).
- **F-14:** Handling an ambiguous answer (status `needs_review`).

### 3.4 Showing the decision in the chat
- **F-15:** The decision appears as the first bubble after the analysis.
- **F-16** Visual decision card: header color by `severity` (green/yellow/red), a list of `customer_steps`, action buttons.
- **F-17:** The full `reason` text expandable under the card.

### 3.5 Customer support agent (chat after the decision)
- **F-18:** Chat history kept in the session (conversational memory).
- **F-19:** The agent's system context contains: the form, the photo description, the decision.
- **F-20:** The agent answers consistently with the decision (does not contradict it without new information).
- **F-21:** If the customer provides new relevant information, the agent may propose a re-analysis.
- **F-22:** Streaming responses (token by token) - required UX.

### 3.6 Model access
- **F-23:** All LLM calls through OpenRouter with `OPENROUTER_API_KEY` from the environment.
- **F-24:** At least one multimodal model (e.g. from the GPT-4o / Claude / Gemini families).
- **F-25:** The key is NOT exposed in client code - calls go through the backend.

---

## 4. Non-functional requirements

- **NF-1:** Response time of the whole flow (steps 3+4) ≤ 30 s at the 90th percentile.
- **NF-2:** The application runs in demo mode - no authentic data, but real LLM calls (E2E and manual tests without mocks; unit/integration per the table in AGENTS.md).
- **NF-3:** Photos sent to the model are removed from memory after the analysis (no persistent storage in the demo).
- **NF-4:** The entire interface in English.
- **NF-5:** Works in the latest Chrome and Firefox (Edge is Chromium-based = OK).

---

## 5. Acceptance criteria

| ID | Criterion | How to verify |
|----|-----------|------------------|
| AC-1 | The form accepts the path, description and photo; it blocks submission without required fields. | E2e + manual test |
| AC-2 | After submission the photo reaches the multimodal model; the answer contains the structure from section 2. | E2E test on a live LLM |
| AC-3 | The second prompt picks the correct template (return vs warranty claim) based on the form selection. | Unit test of the selection logic + E2E |
| AC-4 | The decision renders as a UI card with severity coloring. | Visual / manual test |
| AC-5 | The support agent answers consistently with the decision even after 3 exchanges. | Manual test (live LLM) |
| AC-6 | Responses stream token by token. | Manual observation |
| AC-7 | The OpenRouter key does not appear in the client bundle. | `grep` in build output |
| AC-8 | The application starts with one command (`npm run dev` / `./mvnw spring-boot:run` etc.). | Trainer verification |

---

## 6. Stack variants (non-binding - the decision is made in an ADR with the group)

The participant picks a stack in the ADR phase. The variants below are only
starting points for the discussion - library names are NOT a recommendation.
The agent should not pick a stack or API based on this file, only on the ADRs
produced during the course.

### 6.1 Variant A - TypeScript / Next.js / Vercel AI SDK (the trainer's demo)
- **Framework:** Next.js 14+ (App Router).
- **AI:** Vercel AI SDK (`ai` + `@ai-sdk/openai` or `@openrouter/ai-sdk-provider`).
  - `generateObject` for structured photo analysis (step 3) and the decision (step 4).
  - `streamText` for the support agent (step 6).
- **UI:** Shadcn/ui + `useChat` from the AI SDK; a custom decision card component.
- **Documents:** loaded from the filesystem on the server side (Route Handler).
- **Provider:** OpenRouter (one key, many models including multimodal ones).
- **In-repo context:** the `ai-sdk`, `assistant-ui` skills.

### 6.2 Variant B - Java / Spring Boot (for the advanced)
- **BE stack:** Spring Boot 3.x + LangChain4j (multimodality via `VisionModel`).
- **FE stack:** CopilotKit (React) integrating with the Spring endpoints.
  - Alternative: AssistantUI or AI SDK UI / Elements.
- **Data structures:** Java records + JSON schema from LangChain4j (`@Tool`, structured outputs).
- **Tests:** JUnit 5 (the `java-junit` skill), Testcontainers optionally.
- **Architecture:** the `java-architect` + `java-springboot` skills in the repo.
- **Streaming:** SSE with LangChain4j (`StreamingResponseHandler`).

### 6.3 Variant C - Java / Spring Boot + OpenAI Java SDK (the rest of the Java devs)
- **BE stack:** Spring Boot 3.x + the official OpenAI Java SDK (OpenRouter-compatible via `baseUrl`).
- **FE stack:** AssistantUI or AI SDK UI (ready chat components).
- **Multimodality:** `ChatCompletionRequest` with `image_url` of type `input` in the user message.
- **Less abstraction than LangChain4j** - direct control over the payload.
- **Streaming:** SSE via `ChatCompletionStream` or a custom SSE endpoint.

### 6.4 Variant D - Angular + Material (optional)
- **FE:** Angular 17+ (standalone components), Angular Material.
- **BE:** any of the above (TS/Next.js or Spring recommended).
- **UX:** Material Design (the decision card as a `mat-card`, the steps list as a `mat-list`).
- **Rationale:** for participants who prefer Angular over React.

### 6.5 Other stacks (Python / C# / Go / Rust)
- Allowed. They implement the same specification; the choice is justified in an ADR.
- Hint: use an official SDK compatible with OpenRouter (OpenAI-compatible API).

---

## 7. LLM access

- **Default provider:** OpenRouter (`https://openrouter.ai/api/v1`).
- **Key:** `OPENROUTER_API_KEY` in the course VM environment variables (one key for everyone).
- **Recommended models (to be confirmed in the ADR):**
  - Multimodal: a chosen vision-capable model (e.g. from the GPT-4o / Claude / Gemini families).
  - Text model for decisions: any strong chat model.
  - Support agent: as above (a cheaper variant is fine).
- **Costs:** the demo is short; avoid unbounded call loops (set `max_tokens` and `max_steps` limits).

---

## 8. Source documents (fed to the LLM)

The application loads two ElektroMax company documents from `assets/legal-docs/`:

1. `assets/legal-docs/returns-policy.md` - the returns policy (14 days, equipment condition, exceptions).
2. `assets/legal-docs/warranty-claim-process.md` - the warranty claim process (warranty, assessing damage from a photo, deadlines).

The documents are deliberately short (30-50 lines each), realistic and in English. Their content drives the decision-prompt logic - changing a document changes the application's behavior.

---

## 9. What is NOT in the demo's scope

- User authentication (the demo runs anonymously).
- Persistent storage of cases in a database.
- ERP / warehouse system integration.
- Refund payments (this is only a decision recommendation).
- Multilingual support (English only).
- Performance / load testing.

---

## 10. How it maps to the course process

| Course process step | Artifact |
|---|---|
| Ideation + specification | This file + group discussion |
| Wireframes (optional) | Image-gen (participant's tool) |
| Design Guidelines | `docs/design-guidelines.md` |
| ADR (stack choice) | `docs/ADR/` (variant A/B/C/D) |
| Plan + agent matrix | `course-materials/agent-configs/` |
| TDD implementation | `app/` on the participant's branch |
| Manual tests (Playwright) | No mocks - live LLM |
| Debugging | Live |
| Demo | Participant presentation |

---

*Specification version 1.0 - the course process is described in `course-materials/references/master-process.md`.*
