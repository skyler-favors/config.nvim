# Neovim AI-Assisted Coding and Code Review Workflows

**Research date:** 2026-09-10

## Scope and method

This report focuses on workflows available inside or adjacent to Neovim, with code review treated as more than asking a model to "review this." Sources are primarily official plugin repositories and documentation, Neovim help, and first-party tool documentation. GitHub repository metadata was checked on the research date for archival state and recent pushes. A recent push is an activity signal, not proof of stability or support quality.

The labels below distinguish evidence from synthesis:

- **Documented** means the named tool explicitly supports the capability in linked first-party documentation.
- **Composed** means the workflow combines separately documented capabilities; the integration as a whole is a recommendation, not a feature promised by one maintainer.

## Practical synthesis

1. **Use different tools for generation and acceptance.** Inline completion is optimized for flow, not scrutiny. Keep suggestions small, accept incrementally, and use a Git diff as the final source of truth. Copilot.lua exposes whole, line, and word acceptance plus a suggestion panel; Minuet supports incremental line acceptance; Sidekick's Next Edit Suggestions (NES) render richer diffs and support hunk-by-hunk navigation ([copilot.lua](https://github.com/zbirenbaum/copilot.lua#suggestion), [Minuet](https://github.com/milanglacier/minuet-ai.nvim#features), [Sidekick](https://github.com/folke/sidekick.nvim#%EF%B8%8F-next-edit-suggestions-nes)).
2. **There are three distinct review boundaries.** Completion acceptance reviews one suggestion; an agent proposal diff reviews one file edit; a repository diff reviews the cumulative worktree. The last boundary catches shell edits, follow-up edits, and cross-file effects that proposal UIs can miss. CodeCompanion explicitly solves this with a Git baseline and one quickfix entry per hunk; Diffview, Gitsigns, and mini.diff provide independent Git-backed inspection surfaces ([CodeCompanion code review](https://codecompanion.olimorris.dev/usage/code-review), [Diffview](https://github.com/sindrets/diffview.nvim#usage), [Gitsigns](https://github.com/lewis6991/gitsigns.nvim#-features), [mini.diff](https://github.com/nvim-mini/mini.diff#features)).
3. **CodeCompanion currently has the most complete Neovim-native agent-review loop found.** It snapshots a worktree-scoped baseline, lists changed hunks in quickfix, supports line/range comments, accepts or ignores hunks, sends comments back through chat/CLI, and advances the baseline for re-review. Its docs also explain how to point Diffview or Gitsigns at the same baseline ([code-review docs](https://codecompanion.olimorris.dev/usage/code-review)).
4. **Agent front ends differ mainly in control surface.** Avante provides a Cursor-like sidebar, apply controls, conflict-style diff choices, optional RAG, tools, and ACP; claudecode.nvim exposes Claude Code's IDE protocol and editable native diffs with explicit accept/deny; Sidekick is a lightweight terminal/session bridge for many CLIs plus Copilot NES; CodeCompanion supports native chat, CLI agents, ACP, MCP, and review baselines ([Avante README](https://github.com/avante-corp/avante.nvim), [claudecode.nvim](https://github.com/coder/claudecode.nvim#working-with-diffs), [Sidekick](https://github.com/folke/sidekick.nvim#-ai-cli-integration), [CodeCompanion README](https://github.com/olimorris/codecompanion.nvim#sparkles-features)).
5. **Context selection usually beats indiscriminate RAG.** For review, the changed diff, affected tests, diagnostics, and a few dependency files are higher-signal than a broad repository dump. CodeCompanion exposes buffer, selection, diagnostics, diff, quickfix, terminal, and viewport context; CopilotChat exposes explicit `#buffer`, `#file`, `#gitdiff`, `#selection`, URL resources, and workspace tools ([CodeCompanion editor context](https://codecompanion.olimorris.dev/usage/chat-buffer/editor-context.html), [CopilotChat core concepts and functions](https://github.com/CopilotC-Nvim/CopilotChat.nvim#core-concepts)).
6. **Repository maps are a practical middle ground.** Aider sends a token-budgeted, graph-ranked map of important symbols across the Git repository; Avante offers `@codebase`, a repository map, and an optional Docker/Nix RAG service. MCP can add external retrieval, but it expands the trust and configuration surface ([Aider repo map](https://aider.chat/docs/repomap.html), [Avante RAG service](https://github.com/avante-corp/avante.nvim#rag-service), [CodeCompanion MCP support](https://codecompanion.olimorris.dev/model-context-protocol)).
7. **Tests and diagnostics should be gates, not decoration.** Neotest can rerun related tests on changes and publishes failures through `vim.diagnostic`; Overseer can parse task output into diagnostics or quickfix; CodeCompanion and Sidekick can send diagnostics/terminal or quickfix output to an agent. Aider can automatically lint and test after edits and attempt repairs on non-zero exits ([Neotest consumers](https://github.com/nvim-neotest/neotest#consumers), [Overseer features](https://github.com/stevearc/overseer.nvim#features), [CodeCompanion CLI workflows](https://codecompanion.olimorris.dev/usage/cli), [Sidekick prompts/context](https://github.com/folke/sidekick.nvim#prompts--context), [Aider lint/test](https://aider.chat/docs/usage/lint-test.html)).
8. **For GitHub PRs, Octo is the review transport, not the AI reviewer.** It opens PR diffs, changed-file panels and CI checks, supports pending line comments/suggestions, and submits approve/comment/request-changes reviews. Pairing its selected diff or local checkout with an AI chat is a composed workflow; verify model findings yourself before publishing them ([Octo PR reviews and mappings](https://github.com/pwntester/octo.nvim#-pr-reviews), [Octo commands](https://github.com/pwntester/octo.nvim#-commands)).

## Comparison

| Tool | Primary role | Context and transforms | Review/apply boundary | Agent/terminal and codebase context | Activity observed 2026-09-10 | Best fit |
|---|---|---|---|---|---|---|
| [CodeCompanion.nvim](https://github.com/olimorris/codecompanion.nvim) | Multi-provider chat, inline edits, CLI and ACP client | Selection/buffers, diagnostics, Git diff, quickfix, terminal, rules; inline add/replace/before/new/chat ([context](https://codecompanion.olimorris.dev/usage/chat-buffer/editor-context.html), [inline](https://codecompanion.olimorris.dev/usage/inline.html)) | Inline accept/reject plus persistent Git-baseline review, hunk acceptance, comments, approve/share and re-review ([review](https://codecompanion.olimorris.dev/usage/code-review)) | CLI agents, ACP sessions/permissions/diff preview, built-in MCP subset ([CLI](https://codecompanion.olimorris.dev/usage/cli), [ACP](https://codecompanion.olimorris.dev/agent-client-protocol), [MCP](https://codecompanion.olimorris.dev/model-context-protocol)) | Not archived; pushed 2026-09-10 ([metadata](https://api.github.com/repos/olimorris/codecompanion.nvim)) | Most complete review-centric setup; provider and agent flexibility |
| [Avante.nvim](https://github.com/avante-corp/avante.nvim) | Cursor-like sidebar and agentic editing | Visual selection, files/buffers, diagnostics, quickfix, `@codebase`, repo map, project instructions ([README](https://github.com/avante-corp/avante.nvim#available-completion-sources)) | Apply current/all; conflict-style ours/theirs/both choices; auto-apply is configurable and off by default in published defaults ([configuration](https://github.com/avante-corp/avante.nvim#configuration)) | Agentic mode, tools, ACP, MCP integrations, optional local RAG ([ACP](https://github.com/avante-corp/avante.nvim#acp-support), [RAG](https://github.com/avante-corp/avante.nvim#rag-service)) | Not archived; pushed 2026-09-09 ([metadata](https://api.github.com/repos/avante-corp/avante.nvim)) | Integrated IDE-like experience and optional retrieval |
| [CopilotChat.nvim](https://github.com/CopilotC-Nvim/CopilotChat.nvim) | Copilot-centered chat with custom providers | Explicit resources for buffers, files, selections, staged/unstaged Git diffs and URLs; tools for read/search/bash/edit ([functions](https://github.com/CopilotC-Nvim/CopilotChat.nvim#predefined-functions)) | Chat diffs can be previewed, accepted, yanked, or sent to quickfix; `/Review` asks for line-specific findings ([chat mappings](https://github.com/CopilotC-Nvim/CopilotChat.nvim#chat-key-mappings), [prompts](https://github.com/CopilotC-Nvim/CopilotChat.nvim#predefined-prompts)) | Tool calls require manual approval by default; MCPHub integration is documented ([tools](https://github.com/CopilotC-Nvim/CopilotChat.nvim#tool-usage)) | Not archived; pushed 2026-08-30 ([metadata](https://api.github.com/repos/CopilotC-Nvim/CopilotChat.nvim)) | Existing GitHub Copilot users who want explicit context and control |
| [Sidekick.nvim](https://github.com/folke/sidekick.nvim) | Copilot NES plus multi-CLI terminal bridge | File, cursor, selection, function/class, diagnostics, all diagnostics, buffers and quickfix prompt variables ([context](https://github.com/folke/sidekick.nvim#prompts--context)) | NES uses word/character diffs and jump/apply; CLI file edits reload automatically, so final review should be Git-backed ([features](https://github.com/folke/sidekick.nvim#-features)) | Preconfigured aider, Claude, Codex, Gemini, Copilot, OpenCode and others; tmux/zellij persistence ([CLI tools](https://github.com/folke/sidekick.nvim#default-cli-tools)) | Not archived; pushed 2026-09-08 ([metadata](https://api.github.com/repos/folke/sidekick.nvim)) | Minimal UI around existing AI CLIs plus strong next-edit UX |
| [claudecode.nvim](https://github.com/coder/claudecode.nvim) | Claude Code IDE bridge and terminal | Current file and live selection; file/range add; diagnostics/workspace info exposed through Claude's IDE connection ([usage](https://github.com/coder/claudecode.nvim#usage)) | Native vertical/horizontal/unified editable diff; save/accept or deny; lifecycle events ([diffs](https://github.com/coder/claudecode.nvim#working-with-diffs), [options](https://github.com/coder/claudecode.nvim#diff-lifecycle-events)) | Claude Code only; native, Snacks, external, or no terminal provider ([terminal providers](https://github.com/coder/claudecode.nvim#terminal-providers)) | Not archived; pushed 2026-09-03; README labels it beta ([metadata](https://api.github.com/repos/coder/claudecode.nvim), [README](https://github.com/coder/claudecode.nvim)) | Claude Code users wanting first-class editable proposals in Neovim |
| [Aider](https://github.com/Aider-AI/aider) via Sidekick, `:terminal`, tmux, or `--watch-files` | Git-aware terminal pair programmer | Explicit files plus graph-ranked whole-repo map; in-file `AI!`/`AI?` comments can trigger edits/questions ([repo map](https://aider.chat/docs/repomap.html), [watch mode](https://aider.chat/docs/usage/watch.html)) | Auto-commits by default; `/diff` shows changes since last message and `/undo` reverts the last change ([Git integration](https://aider.chat/docs/git.html)) | Terminal-native; Sidekick has a preconfigured adapter ([Sidekick tools](https://github.com/folke/sidekick.nvim#default-cli-tools)) | Not archived; pushed 2026-05-22 ([metadata](https://api.github.com/repos/Aider-AI/aider)) | Users who value auditable AI commits, repo maps, and automatic lint/test loops |
| [gp.nvim](https://github.com/Robitx/gp.nvim) | Lightweight native chat and text transforms | Selection/range templates, multi-file chat paste, per-repo `.gp.md`; rewrite/append/prepend/new-buffer targets ([README](https://github.com/Robitx/gp.nvim#goals-and-features)) | Rewrites modify buffers with normal undo; output-to-new-buffer and an example `GpCodeReview` hook provide safer inspection, but no documented proposal-diff workflow ([text commands](https://github.com/Robitx/gp.nvim#textcode-commands), [hooks](https://github.com/Robitx/gp.nvim#extend-functionality)) | Direct HTTP providers, not a general coding-agent terminal/RAG client | Not archived, but last push 2025-08-11 ([metadata](https://api.github.com/repos/Robitx/gp.nvim)) | Small, native, low-dependency chat/transforms; accept lower activity and simpler review |
| [copilot.lua](https://github.com/zbirenbaum/copilot.lua) | GitHub Copilot inline completion | Current-buffer/workspace completion context; panel and ghost text ([README](https://github.com/zbirenbaum/copilot.lua)) | Accept whole/line/word, cycle/dismiss; experimental NES available ([suggestion](https://github.com/zbirenbaum/copilot.lua#suggestion), [NES](https://github.com/zbirenbaum/copilot.lua#nes-next-edit-suggestion)) | No chat/agent review by itself | Not archived; pushed 2026-09-10 ([metadata](https://api.github.com/repos/zbirenbaum/copilot.lua)) | Mature Copilot completion component in a composed stack |
| [Minuet AI](https://github.com/milanglacier/minuet-ai.nvim) | Provider-neutral/local inline completion | Prefix/suffix context with chat or FIM models; supports virtual text, cmp, blink and opt-in in-process LSP ([features](https://github.com/milanglacier/minuet-ai.nvim#features)) | Whole/line/N-line incremental acceptance; highly experimental next-edit preview/apply/dismiss ([virtual text](https://github.com/milanglacier/minuet-ai.nvim#virtual-text-setup), [Duet](https://github.com/milanglacier/minuet-ai.nvim#duet-next-edit-prediction)) | No chat or repository review by itself; experimental RAG is documented in its README | Not archived; pushed 2026-08-14 ([metadata](https://api.github.com/repos/milanglacier/minuet-ai.nvim)) | Local models, bring-your-own API, or no Copilot subscription |
| [Diffview.nvim](https://github.com/sindrets/diffview.nvim) | Repository-wide Git diff and history UI | Any revision/range/path; working tree/index; file history | Cycle files, inspect/copy hunks, stage through index buffers, restore files ([usage](https://github.com/sindrets/diffview.nvim#usage)) | No AI; composes with any agent and CodeCompanion baselines | Not archived, but last push 2024-08-02 ([metadata](https://api.github.com/repos/sindrets/diffview.nvim)) | Best full-screen final audit if mature-but-low-activity is acceptable |
| [Gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) / [mini.diff](https://github.com/nvim-mini/mini.diff) | In-buffer Git hunks | Current file against index or configurable revision/reference | Navigate, preview, stage/apply or reset hunks; Gitsigns can populate quickfix ([Gitsigns features](https://github.com/lewis6991/gitsigns.nvim#-features), [mini.diff features](https://github.com/nvim-mini/mini.diff#features)) | No AI; low-friction independent audit | Both not archived; pushed 2026-09-09 and 2026-07-30 respectively ([Gitsigns metadata](https://api.github.com/repos/lewis6991/gitsigns.nvim), [mini.diff metadata](https://api.github.com/repos/nvim-mini/mini.diff)) | Always-on local review layer |
| [Octo.nvim](https://github.com/pwntester/octo.nvim) | GitHub issue and PR client | Remote PR metadata, changed files, commits, review threads and CI checks | Start/resume/discard/submit reviews; line comments and suggestions; approve/comment/request changes ([PR review docs](https://github.com/pwntester/octo.nvim#-pr-reviews)) | No built-in AI; compose with chat/CLI after local checkout or selected-diff capture | Not archived; pushed 2026-08-28 ([metadata](https://api.github.com/repos/pwntester/octo.nvim)) | Publishing real GitHub reviews without leaving Neovim |
| [Neotest](https://github.com/nvim-neotest/neotest) / [Overseer](https://github.com/stevearc/overseer.nvim) | Test and task feedback | Test output, positions, diagnostics; arbitrary build/lint/test task output | Objective pass/fail gate; watch/rerun; diagnostic and quickfix surfaces ([Neotest](https://github.com/nvim-neotest/neotest#consumers), [Overseer](https://github.com/stevearc/overseer.nvim#features)) | Feed output to chat/CLI through diagnostics, quickfix, terminal, or agent tools | Both not archived; pushed 2026-08-16 and 2026-05-24 ([Neotest metadata](https://api.github.com/repos/nvim-neotest/neotest), [Overseer metadata](https://api.github.com/repos/stevearc/overseer.nvim)) | Verification loop around any AI editor |

## Category notes

### Inline completion

Copilot.lua remains the straightforward Copilot-specific option, while Minuet is the high-signal provider-neutral option for cloud or local models. Sidekick's NES is complementary rather than a replacement for ordinary completion: its own FAQ distinguishes as-you-type completion from larger, context-aware next edits ([Sidekick FAQ](https://github.com/folke/sidekick.nvim#does-sidekicknvim-replace-copilots-inline-suggestions)). On Neovim 0.12, servers can expose the native `vim.lsp.inline_completion` interface; Minuet documents both that route and why its richer virtual-text frontend remains preferable for manual triggering and partial acceptance ([Minuet inline completion](https://github.com/milanglacier/minuet-ai.nvim#inline-completion), [Neovim LSP docs](https://neovim.io/doc/user/lsp.html#lsp-inline_completion)).

Review implication: configure separate accept-whole and accept-line/word mappings, avoid automatic acceptance, and inspect the cumulative Git hunk after a burst of completions. This is a **composed** safety practice, not a guarantee from a completion provider.

### Chat, context selection, and inline transforms

CodeCompanion and CopilotChat offer the clearest explicit context vocabularies. CodeCompanion captures Neovim-native state such as diagnostics, quickfix, terminal output, viewport and Git diff; CopilotChat uses discoverable `#resource`, `@tool`, `$model`, and `/prompt` syntax and requires tool approval by default ([CodeCompanion context](https://codecompanion.olimorris.dev/usage/chat-buffer/editor-context.html), [CopilotChat core concepts](https://github.com/CopilotC-Nvim/CopilotChat.nvim#core-concepts)). Avante supplies `@file`, `@buffers`, `@diagnostics`, `@quickfix`, and `@codebase`; gp.nvim is simpler, using visual/range operations and `.gp.md` project instructions ([Avante completion sources](https://github.com/avante-corp/avante.nvim#available-completion-sources), [gp.nvim custom instructions](https://github.com/Robitx/gp.nvim#custom-instructions)).

For transforms, CodeCompanion shows an accept/reject diff by default; Avante provides apply-current/apply-all and conflict choices; gp.nvim writes streaming output directly to rewrite/append/prepend targets and relies on Vim undo or a new-buffer target for inspection ([CodeCompanion diff mode](https://codecompanion.olimorris.dev/usage/inline.html#diff-mode), [Avante key bindings](https://github.com/avante-corp/avante.nvim#key-bindings), [gp.nvim text commands](https://github.com/Robitx/gp.nvim#textcode-commands)).

### Diff/apply review and local Git diffs

Proposal diffs answer "should this edit enter the buffer?" Repository diffs answer "what changed overall?" Use both for agentic work. claudecode.nvim allows editing Claude's proposed side before acceptance; CodeCompanion inline edits offer accept/reject; Avante exposes conflict-resolution mappings ([claudecode.nvim diffs](https://github.com/coder/claudecode.nvim#working-with-diffs), [CodeCompanion inline](https://codecompanion.olimorris.dev/usage/inline.html#diff-mode), [Avante mappings](https://github.com/avante-corp/avante.nvim#key-bindings)).

For the cumulative audit, Diffview opens the whole working tree or `origin/main...HEAD`; Gitsigns previews, resets, and stages hunks and can list repository hunks in quickfix; mini.diff gives a compact overlay with apply/reset operators ([Diffview usage](https://github.com/sindrets/diffview.nvim#usage), [Gitsigns hunk actions](https://github.com/lewis6991/gitsigns.nvim#-features), [mini.diff mappings](https://github.com/nvim-mini/mini.diff#mappings)). CodeCompanion's baseline can be opened directly with `:DiffviewOpen refs/worktree/codecompanion/baseline` or set as the Gitsigns base, a **documented composition** ([CodeCompanion diffing](https://codecompanion.olimorris.dev/usage/code-review#diffing)).

### Agentic coding, terminal integration, and codebase context

Four patterns are current:

- **Native orchestrator:** CodeCompanion uses chat/tools, ACP agents, CLI agents, and MCP. Its ACP implementation supports sessions, file operations, permissions and received file diffs, but does not advertise ACP terminal operations or render agent plans as of this report ([ACP limitations](https://codecompanion.olimorris.dev/agent-client-protocol#current-limitations)).
- **IDE-like agent sidebar:** Avante defaults to agentic mode, offers tools and ACP providers, and can add repo-map or optional RAG context ([Avante configuration](https://github.com/avante-corp/avante.nvim#configuration), [Avante RAG](https://github.com/avante-corp/avante.nvim#rag-service)).
- **Dedicated IDE bridge:** claudecode.nvim implements Claude Code's editor connection, tracks selections, opens files and proposals in Neovim, and leaves the actual agent in a terminal ([how it works](https://github.com/coder/claudecode.nvim#how-it-works)).
- **CLI wrapper:** Sidekick keeps a lightweight Neovim terminal around many agents, can persist sessions through tmux/zellij, sends precise editor context, and watches files changed externally ([Sidekick features](https://github.com/folke/sidekick.nvim#-features)).

For broad context, Aider's repository map is documented and token-budgeted. Avante's RAG service is optional and operationally heavier because it needs Docker or Nix and embedding/LLM configuration. MCPHub is a separate MCP client with tools/resources/prompts and documented integrations for CodeCompanion, Avante, and CopilotChat, but its last observed push was 2026-01-18, so compare it with CodeCompanion's now-built-in MCP subset before adding another layer ([Aider repo map](https://aider.chat/docs/repomap.html), [Avante RAG](https://github.com/avante-corp/avante.nvim#rag-service), [MCPHub features](https://github.com/ravitemer/mcphub.nvim#-features), [MCPHub metadata](https://api.github.com/repos/ravitemer/mcphub.nvim)).

### Reviewing GitHub pull requests

Octo provides the remote review mechanics: open PRs, inspect changed files and checks, start/resume a pending review, add line comments or GitHub suggestions, mark files viewed, and submit approve/comment/request-changes ([Octo mappings](https://github.com/pwntester/octo.nvim#-configuration), [Octo PR reviews](https://github.com/pwntester/octo.nvim#-pr-reviews)). It requires `gh` and Neovim 0.10+ ([requirements](https://github.com/pwntester/octo.nvim#-requirements)).

No reviewed source showed Octo shipping an AI reviewer. Sending an Octo visual selection to CodeCompanion, CopilotChat, Sidekick, or Claude Code is therefore **composed**. A safer pattern is to ask AI for candidate findings on a local checkout or explicit patch, reproduce each finding, then write and submit the human-owned review in Octo.

### Tests and diagnostics as feedback loops

Neotest's watch consumer reruns tests related to changed files, and its diagnostic consumer places failure messages at source locations. Overseer manages arbitrary tasks and integrates output with `vim.diagnostic` and quickfix ([Neotest consumers](https://github.com/nvim-neotest/neotest#consumers), [Overseer features](https://github.com/stevearc/overseer.nvim#features)). CodeCompanion can pass `#{diagnostics}`, `#{quickfix}`, or incremental `#{terminal}` output; Sidekick has diagnostics, all-diagnostics, and quickfix context variables; CopilotChat's buffer and selection resources include diagnostics ([CodeCompanion context](https://codecompanion.olimorris.dev/usage/chat-buffer/editor-context.html), [Sidekick context](https://github.com/folke/sidekick.nvim#prompts--context), [CopilotChat functions](https://github.com/CopilotC-Nvim/CopilotChat.nvim#predefined-functions)).

The robust loop is **composed**: run the narrowest test first, send only the concrete failure to the agent, rerun, then run the broader suite and inspect the final Git diff. Do not treat disappearance of LSP diagnostics as proof of behavioral correctness.

## Concrete review workflows

### 1. Baseline, comment, repair, re-review

**Plugins:** CodeCompanion + optional Diffview or Gitsigns. **Status:** Mostly documented end to end.

1. Before an external CLI agent starts, run `:CodeCompanionCodeReview Start`. For a CodeCompanion editing interaction, the baseline is taken automatically on the first prompt.
2. Let the agent edit. Run tests independently with the project runner.
3. Run `:CodeCompanionCodeReview`; use `]q` to traverse one quickfix entry per hunk and `d` to open a diff.
4. Use `c` on a line or visual range to leave comments. Use `a` only for hunks actually reviewed; use `x` for generated files.
5. For a repository-wide visual pass, run `:DiffviewOpen refs/worktree/codecompanion/baseline` or `:Gitsigns change_base refs/worktree/codecompanion/baseline`.
6. In CodeCompanion chat/CLI, send `Please action #{code_review}`. For an unrelated external terminal, run `:CodeCompanionCodeReview Share` and give the resulting `review.md` path to the agent.
7. Re-run tests and `:CodeCompanionCodeReview`. Because submission advances the baseline, this pass shows only the response to the review.
8. Approve with `:CodeCompanionCodeReview Approve` only after the tests and final diff pass.

Source: [CodeCompanion code review workflow, baseline behavior, external CLI sharing, and Diffview/Gitsigns integration](https://codecompanion.olimorris.dev/usage/code-review).

### 2. Editable Claude proposal, then independent Git audit

**Plugins:** claudecode.nvim + Gitsigns or mini.diff + Neotest/Overseer. **Status:** Composed.

1. Start Claude with `:ClaudeCode`, add the current file or an exact visual selection with `:ClaudeCodeAdd`/`:ClaudeCodeSend`, and state acceptance criteria.
2. When Claude proposes an edit, inspect the native side-by-side or unified diff. Edit the proposed side if needed.
3. Accept with `:w`/`:ClaudeCodeDiffAccept` or reject with `:ClaudeCodeDiffDeny`. Avoid auto-save on proposal buffers because the plugin documents that saving means acceptance.
4. Run the nearest affected tests, then the file/package suite. Inspect source-located Neotest diagnostics or the Overseer task output.
5. Use Gitsigns hunk navigation/inline preview or mini.diff's overlay to audit the resulting worktree against Git, not merely Claude's proposal.
6. Send exact failing diagnostics or test output back to Claude; repeat proposal review. Finish with a repository-wide `git diff` or Diffview if the change spans files.

Sources: [claudecode.nvim diff behavior and auto-save warning](https://github.com/coder/claudecode.nvim#working-with-diffs), [Gitsigns hunk actions](https://github.com/lewis6991/gitsigns.nvim#-features), [mini.diff overlay](https://github.com/nvim-mini/mini.diff#overlay), [Neotest consumers](https://github.com/nvim-neotest/neotest#consumers), [Overseer](https://github.com/stevearc/overseer.nvim#features).

### 3. Multi-agent CLI with a stable Neovim review layer

**Plugins:** Sidekick + agent CLI (Aider/Claude/Codex/Gemini/etc.) + Diffview/Gitsigns. **Status:** Composed.

1. Open or attach to the chosen agent through `:Sidekick cli select`; enable tmux/zellij only if session persistence is wanted.
2. Send `{selection}`, `{function}`, `{file}`, or selected Snacks picker entries instead of pasting broad buffers. Use `{diagnostics}` or `{quickfix}` only after running the relevant checks.
3. Ask the agent to implement, but keep its own auto-approval policy conservative. Sidekick watches external file changes and reloads them into Neovim.
4. Review Copilot NES separately, hunk by hunk, when it appears; do not confuse NES changes with the CLI agent's changes.
5. Open `:DiffviewOpen` for the cumulative worktree or use Gitsigns to inspect/reset/stage each hunk.
6. Run tests; use Sidekick's `diagnostics`, `diagnostics_all`, or `quickfix` prompt to return objective failures to the current CLI.

Sources: [Sidekick CLI, context, file watching and NES](https://github.com/folke/sidekick.nvim), [Diffview usage](https://github.com/sindrets/diffview.nvim#usage), [Gitsigns hunk actions](https://github.com/lewis6991/gitsigns.nvim#-features).

### 4. Git-committed Aider rounds

**Plugins:** Aider in Sidekick/Neovim terminal + Diffview. **Status:** Composed around Aider's documented Git model.

1. Start from a clean topic branch. Let Aider keep its default auto-commit behavior so pre-existing dirty changes and Aider-authored edits remain separated.
2. Add only writable files needed for the task; rely on the repository map for broad symbol awareness rather than adding the whole repository.
3. After each request, use Aider `/diff` for the immediate delta and `/undo` for an obviously wrong round.
4. Use `:DiffviewOpen HEAD^!` to inspect the last Aider commit, or a wider revision range to review several rounds. Amend by asking Aider for a follow-up, not by trusting the commit message.
5. Configure Aider lint/test commands or run project checks independently. A non-zero result can be fed back for repair.
6. Before merge, inspect `origin/main...HEAD` in Diffview and run the full required suite.

Sources: [Aider Git integration](https://aider.chat/docs/git.html), [Aider repository map](https://aider.chat/docs/repomap.html), [Aider lint/test loop](https://aider.chat/docs/usage/lint-test.html), [Diffview revision ranges](https://github.com/sindrets/diffview.nvim#usage).

### 5. AI-assisted GitHub PR review without AI-authored comments escaping unchecked

**Plugins:** Octo + CodeCompanion or CopilotChat + optional local checkout/Diffview. **Status:** Composed.

1. Open the PR with `:Octo pr edit <number>` and start a pending review with `:Octo review start`.
2. Read the PR description, commits, changed-file panel, existing threads, and CI checks before asking the model. This establishes intent and avoids duplicate findings.
3. Prefer a local checkout and give the model an explicit comparison diff, such as CodeCompanion `#{diff}` or CopilotChat `#gitdiff`, plus only relevant files. If using an Octo diff selection directly, clearly identify it as partial context.
4. Ask for candidate correctness, security, concurrency, migration, and test-gap findings with file/line evidence. Do not ask the model to publish.
5. Reproduce every candidate against the complete diff and codebase. Run focused tests or inspect call sites; discard speculative findings.
6. Add only verified line comments/suggestions in Octo. Mark files viewed as completed.
7. Submit the human-owned pending review as approve, comment, or request changes, then check updated CI.

Sources: [Octo PR review operations and submission modes](https://github.com/pwntester/octo.nvim#-pr-reviews), [Octo PR checks and changed files](https://github.com/pwntester/octo.nvim#-commands), [CodeCompanion diff context](https://codecompanion.olimorris.dev/usage/chat-buffer/editor-context.html#diff), [CopilotChat gitdiff resource](https://github.com/CopilotC-Nvim/CopilotChat.nvim#predefined-functions).

### 6. Diagnostics-to-test feedback loop

**Plugins:** Neotest or Overseer + CodeCompanion/Sidekick/CopilotChat. **Status:** Composed.

1. Run the nearest test with Neotest or the narrowest build/lint task with Overseer.
2. Inspect the raw output and source diagnostic first. Decide whether the failure is product code, test expectation, fixture, environment, or flaky behavior.
3. Send the smallest faithful payload: `#{diagnostics}`, `#{quickfix}`, or `#{terminal}` in CodeCompanion; `{diagnostics}`/`{quickfix}` in Sidekick; or the affected `#buffer` with diagnostics in CopilotChat.
4. Ask for a diagnosis before an edit when root cause is uncertain. Then allow a proposal and review its diff.
5. Re-run the failed test, related tests, and finally the broader suite. Review the cumulative Git diff for weakened assertions or deleted checks.

Sources: [Neotest run and diagnostic consumers](https://github.com/nvim-neotest/neotest#usage), [Overseer task/diagnostic integration](https://github.com/stevearc/overseer.nvim#features), [CodeCompanion editor context](https://codecompanion.olimorris.dev/usage/chat-buffer/editor-context.html), [Sidekick context](https://github.com/folke/sidekick.nvim#prompts--context), [CopilotChat buffer resource](https://github.com/CopilotC-Nvim/CopilotChat.nvim#predefined-functions).

## Recommendations by preference

| Preference | Recommendation | Why / caveat |
|---|---|---|
| Review discipline above all | **CodeCompanion + Gitsigns**, add Diffview if desired | Only surveyed AI plugin with a documented persistent baseline, hunk quickfix, comments, share, approve, and re-review loop. Diffview itself is low-activity, so Gitsigns is the more active default ([CodeCompanion review](https://codecompanion.olimorris.dev/usage/code-review), [activity](https://api.github.com/repos/lewis6991/gitsigns.nvim)). |
| Cursor-like all-in-one UX | **Avante + Gitsigns/mini.diff + Neotest/Overseer** | Rich sidebar, apply/conflict UI, agentic tools, ACP and optional RAG. Keep auto-apply disabled and retain an independent Git/test gate ([Avante defaults](https://github.com/avante-corp/avante.nvim#configuration)). |
| GitHub Copilot subscription | **copilot.lua or Sidekick NES + CopilotChat + Gitsigns** | Completion/NES, explicit Copilot chat resources/tools, and independent hunks. Sidekick requires newer Neovim and Copilot LSP for NES ([Sidekick requirements](https://github.com/folke/sidekick.nvim#-requirements), [CopilotChat](https://github.com/CopilotC-Nvim/CopilotChat.nvim)). |
| Claude Code is the main agent | **claudecode.nvim + Gitsigns**, or **CodeCompanion ACP/CLI + its code review** | claudecode.nvim gives the direct IDE bridge and editable proposals; CodeCompanion gives the stronger multi-round baseline/comment workflow ([claudecode.nvim](https://github.com/coder/claudecode.nvim), [CodeCompanion ACP](https://codecompanion.olimorris.dev/agent-client-protocol)). |
| Switch among many terminal agents | **Sidekick + CodeCompanion code review**, or Sidekick + Diffview/Gitsigns | Sidekick standardizes terminals/context/session persistence; CodeCompanion can baseline even an external CLI's edits ([Sidekick](https://github.com/folke/sidekick.nvim), [external CLI review](https://codecompanion.olimorris.dev/usage/code-review#working-in-the-cli)). |
| Local/open models and provider freedom | **Minuet for completion + CodeCompanion/Avante for chat + Gitsigns** | Minuet handles local FIM/chat completion; the other tool supplies context and proposal review. Avoid overlapping completion frontends ([Minuet providers and frontends](https://github.com/milanglacier/minuet-ai.nvim#features)). |
| Git-first, auditable agent rounds | **Aider + Diffview or CodeCompanion baseline review** | Aider's auto-commits, `/diff`, `/undo`, repo map, and lint/test integration create explicit checkpoints ([Aider Git](https://aider.chat/docs/git.html)). |
| Minimal dependencies and native buffers | **gp.nvim + Gitsigns/mini.diff** | gp.nvim is simple and unobtrusive, but activity is lower and its direct rewrite path has no first-class proposal diff. Prefer new-buffer outputs for review-sensitive transforms ([gp.nvim](https://github.com/Robitx/gp.nvim), [metadata](https://api.github.com/repos/Robitx/gp.nvim)). |
| Review GitHub PRs in Neovim | **Octo + local Diffview/Gitsigns + one explicit-context AI chat** | Octo owns real GitHub review state; AI supplies candidate analysis only. Keep publishing manual ([Octo](https://github.com/pwntester/octo.nvim)). |
| Lowest configuration surface | **One completion tool + Gitsigns + `:terminal`** | Neovim already provides terminal buffers, diagnostics, quickfix and diff mode; add a chat/agent plugin only when context transfer becomes the bottleneck ([Neovim terminal](https://neovim.io/doc/user/terminal.html), [diagnostics](https://neovim.io/doc/user/diagnostic.html), [quickfix](https://neovim.io/doc/user/quickfix.html), [diff](https://neovim.io/doc/user/diff.html)). |

## Maintenance and staleness notes

- **High current activity signals:** CodeCompanion, Avante, CopilotChat, Sidekick, claudecode.nvim, copilot.lua, Minuet, Octo, Gitsigns, mini.diff and Neotest were unarchived and had pushes in August or September 2026 when checked; see each metadata link in the comparison table.
- **Active enough but verify before adopting:** Aider and Overseer were unarchived with last pushes in May 2026 ([Aider metadata](https://api.github.com/repos/Aider-AI/aider), [Overseer metadata](https://api.github.com/repos/stevearc/overseer.nvim)).
- **Lower activity:** gp.nvim's last observed push was 2025-08-11; MCPHub's was 2026-01-18. Their documented features may still work, but test against the Neovim/provider versions you run ([gp.nvim metadata](https://api.github.com/repos/Robitx/gp.nvim), [MCPHub metadata](https://api.github.com/repos/ravitemer/mcphub.nvim)).
- **Mature but notably quiet:** Diffview was not archived, but its last observed push was 2024-08-02. It remains functionally distinctive and is explicitly documented by CodeCompanion as a compatible baseline viewer, but Gitsigns or mini.diff are safer defaults for users prioritizing recent maintenance ([Diffview metadata](https://api.github.com/repos/sindrets/diffview.nvim), [CodeCompanion integration](https://codecompanion.olimorris.dev/usage/code-review#diffing)).
- **Older tools omitted from recommendations:** ChatGPT.nvim and neoai.nvim were not archived, but their last observed pushes were 2026-01-13 and 2025-07-25 respectively, while current alternatives above offer stronger agent, context, and review primitives ([ChatGPT.nvim metadata](https://api.github.com/repos/jackMort/ChatGPT.nvim), [neoai.nvim metadata](https://api.github.com/repos/Bryley/neoai.nvim)). "Not archived" should not be read as "actively maintained."

## Bottom line

For a review-first Neovim setup, start with **Gitsigns as the always-on truth layer, CodeCompanion as the AI interaction and baseline-review layer, and Neotest or Overseer as the objective feedback layer**. Add one completion provider, not several. Add Diffview for large cross-file audits if its mature-but-quiet maintenance profile is acceptable. Use Octo only for the final GitHub review transport. If a specialized CLI is central, keep it behind Sidekick or claudecode.nvim while preserving the same Git and test gates.

The essential loop is: **select narrow context -> request or generate -> review the proposal -> inspect the cumulative Git diff -> run diagnostics/tests -> feed back concrete failures -> re-review only the response -> publish or commit**.
