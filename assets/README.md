# Assets

Design tokens, logo, favicon, and example images for the course project.

Example images used as upload fixtures for E2E tests and manual QA live in
`example-images/` (see `example-images/README.md` for the file list).

Sample company documents for the app's LLM prompts live in `legal-docs/`:
`returns-policy.md` (returns policy) and `warranty-claim-process.md`
(warranty claim process). The app loads them as context when it assesses a return
or a warranty claim; edit them instead of researching or writing new ones.

These are generated during the course using the AI UX Researcher workflow:
1. Analyze a reference website with Playwright (Skill or MCP)
2. Extract design tokens (colors, fonts, spacing, button styles)
3. Save as `design-tokens.json`
4. Generate logo and favicon
