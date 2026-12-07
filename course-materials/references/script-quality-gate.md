# Script Quality Gate (for cron agent)

Use this checklist before marking the private trainer timetable as DONE. Keep `COURSE AGENDA - <course> <group>.md` beside the course notes in the trainer's Obsidian vault, never in participant materials, repositories, slides or chats. Public materials contain scope and ordered presentations only.

## 1) Coherence and continuity (day-by-day)
- Does day N logically follow day N-1?
- Is repetition of the same content without new value avoided?
- Is there a clear transition to the next day at the end of each day?

## 2) Requirement coverage
- Does every block have: what I say (a detailed script, not just a list of bullets) / what I demo / what I paste into the chat (concrete links, prompts, exercises, not just a concept brief) / an exercise (a link to the specific exercise .md file - one file per exercise) / feedback / time?
- Are the "What we will learn" and "Why it matters" sections there?
- Is the narration in the course's delivery language, with English terms explained?
- IMPORTANT: this has to be a script like a screenplay - what I will actually say, not a list of bullets and ideas! The script must contain, right away, what I paste into the chat, which exercise, which prompt; I will not have time to hunt through files - everything must be in the private COURSE AGENDA, in separate sections for each day!

## 3) Time and feasibility
- Does the schedule fit the agreed course hours with breaks?
- Do the block estimates sum up realistically and are they feasible?
- Is a pace checkpoint recorded at every break: the planned and actual state, plus the next step or a shortened variant?
- Does every block have a day, hours, deck and the exact slide, and do break hours in participant materials appear only in the course start?
- Are the exercises feasible on the VM and within the time limit?

## 4) Zoom/chat usability
- Does every prompt/exercise have a separate file for quick posting in the chat?
- Does the daily script have paths to those files?
- Are the chat-paste texts short (zoom-friendly)?

## 5) Tools and consistency with assumptions
- Is Claude Code-first preserved, with Codex only as a short positioning note?
- Are the Claude/IntelliJ comparisons short and factual?
- Is tool sprawl avoided (OpenCode/Goose/Cursor/Zed as the core)?
- IMPORTANT: is it consistent with the agreed course scope and the list of presentations on the materials page?

## 6) Cloud vs on-prem realism
- Is the "maximum capability" (cloud) shown + "how to adapt it on-prem"?
- Are the CI/CD and integration examples grounded in research and sources?
- Do we show how to use alternative models (e.g. Ollama, OpenRouter) mainly in Claude Code (CLI and Desktop), with Codex/IntelliJ only as a short comparison? (so participants can later move to on-prem models)

## 7) Style and tone
- Are what I say and the exercises engaging, interesting, encouraging and motivating? (this should be an adventure, not a dry boring training)
- Is the style professional and client-facing?
- Is the humor subtle and nerdy, without overdoing it?
- Is the narrative positive and motivating (without judgmental language about gaps)?

## Decision rule
- If 2 or more points are "NO" -> do not mark the TODO as DONE.
- Fix first, commit only afterwards.
