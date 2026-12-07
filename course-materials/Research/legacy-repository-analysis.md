# Legacy Repository Analysis: Choosing Context and Tools

## Start with the task

| Need | Choice | Why |
| --- | --- | --- |
| Known file, method, or bug | `rg`, original source, caller, and test | Exact symbols and behavior without packing the whole repo. |
| Subsystem overview, export to chat | Repomix with `--include` / `--ignore` | Reproducible scope, paths, and token counts. |
| Orienting on classes and dependencies | [Aider repo-map](https://aider.chat/docs/repomap.html) (not tested locally on jFTP) | Highlights key symbols and needed files within a context budget. |
| Repeated questions about a framework or multiple repos | Persistent index of code and verified docs | Retrieves task-specific snippets and stays fresh across changes. |

Repomix creates a bundle; it does not automatically explain how the app behaves. Compression helps you get oriented, but read the full method whenever you need exact behavior, conditionals, error handling, or edits. Do not strip tests, resources, or configuration files needed for your question from the selected scope.

## jFTP measurement

Repomix 1.18.1, jFTP `14e62ceba4e371c2a0b955604b10f065f46f4f7d`, scope `**/*.java,pom.xml`:

- Full scope: 183 files, 221,241 tokens.
- Same scope with compression: 138,187 tokens, 37.54% reduction.
- Selected `JFTPUtil.java` and POM: 2 files, 2,859 tokens.

These numbers come from the Repomix tokenizer, not every model's tokenizer. In the compressed `getTimeString`, calculations and conditionals are missing. Narrowing to two files measures scope selection, not full-repo compression efficiency.

To reproduce in a separate clone, after installing Node.js 22+ and pnpm:

```bash
pnpm dlx repomix@1.18.1 --include '**/*.java,pom.xml' --style xml --output jftp-full.xml
```

```bash
pnpm dlx repomix@1.18.1 --include '**/*.java,pom.xml' --style xml --compress --output jftp-compressed.xml
```

Two files from the last measurement:

```bash
pnpm dlx repomix@1.18.1 --include 'src/main/java/com/myjavaworld/jftp/JFTPUtil.java,pom.xml' --style xml --output jftp-utility-scope.xml
```

## Opinions and limitations

In a [user discussion](https://www.reddit.com/r/ChatGPTCoding/comments/1lzmicv/is_repomix_useful/), some developers see no value when an agent can already read files directly. Others use scoped bundles for planning in a separate chat. These are user reports, not a shared benchmark.

A [Claude Pro thread](https://www.reddit.com/r/ClaudeAI/comments/1l7s291/) describes exporting a repo to chat and handing the resulting plan to an agent. That helps when the chat has no file access, but it does not prove an advantage over selective file reading.

The [author of Yek](https://news.ycombinator.com/item?id=42755517) reported a large speed multiplier in January 2025 against a linked fork of Repomix. Do not treat that as a current comparison of official releases. [Yek](https://github.com/mohsen1/yek) is an alternative exporter; its token limit can drop files, so always inspect what made it into the bundle. [files-to-prompt](https://github.com/simonw/files-to-prompt) is a simpler choice for exporting specific files.

[Issue #1815](https://github.com/yamadashy/repomix/issues/1815) describes broken directory trees in `split-output` on version 1.18.0. In a small local `split-output` example separate from jFTP on version 1.18.1, both bundles had directory trees matching their files, so we did not reproduce the bug. A bug report from an older version is not enough reason to reject the current release.

Competitor feature descriptions and tool rankings are only leads. Verify capabilities in official docs and test usefulness on the same repo and questions.

## Code and documentation in Context7

[Context7](https://context7.com/docs/adding-libraries) accepts repositories as sources. It usually parses documentation; when documentation is sparse, it can generate examples from source code. For private repos, generating docs from code is optional. Do not assume that adding a repo automatically indexes every Java file.

A custom backend can index raw code alongside verified API cards. The [CLI](https://github.com/upstash/context7/blob/master/packages/cli/src/index.ts) lets you point to it with `--base-url`. A local test with unmodified `ctx7 0.5.13` covered 182 Java files, 701 chunks, five pre-selected symbol queries, and two queries for non-existent APIs. We indexed raw code with no API cards. SQLite FTS5 returned the expected file in the top 3 for 4/5 queries; boosting definitions (tuned on the same set) raised that to 5/5. Both non-existent symbol queries returned zero chunks, and the client displayed a no-results message. Returned chunks matched the original source lines. This was a compatibility and symbol-lookup check, not an evaluation of semantic RAG or a large framework.

## Extension: persistent index

[ken](https://github.com/townsendmerino/ken) provides a local BM25 + embeddings hybrid index with Java support. [Qdrant](https://github.com/qdrant/qdrant-client) offers a local mode for experiments and a server mode for shared use; [hybrid queries](https://qdrant.tech/documentation/concepts/hybrid-queries/) combine dense and sparse rankings. [claude-context](https://github.com/zilliztech/claude-context) provides a code index and MCP server backed by Milvus and a configurable embeddings model. Each option needs a separate test against our actual questions.

SQLite FTS5 is enough to start. `sqlite-vec` can add vector search, but you still have to supply embeddings, rank fusion, and index refreshes. The official [Chroma Search API](https://docs.trychroma.com/cloud/search-api/overview) docs currently describe advanced hybrid search as a cloud feature; do not assume the same API works locally.

Benchmark against at least 20 pre-written questions covering symbols, behavior, callers, the framework/application boundary, non-existent APIs, and an older version. Measure retrieved sources, citation accuracy, token usage, indexing time, and query latency. Test file edits and deletions. Add a reranker only if it improves results within an acceptable latency budget, and verify the model license separately from the engine license.

Sources and tests verified: October 5, 2026.
