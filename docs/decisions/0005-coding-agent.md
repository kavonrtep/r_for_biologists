# Course coding agent: OpenCode in the server terminal

Decided 17 December 2026.

## Context

Module 07 introduces agent-assisted work, and later modules use it. The AI service is e-INFRA CZ AI as a Service ([decision 0004](0004-ai-service.md)), an OpenAI-compatible API with personal API keys. Students work in Positron connected to the course server over Remote SSH ([decision 0002](0002-classroom-server-ssh.md)), so terminals, R sessions and project files are on the server.

Options considered:

- **Posit Assistant**, Positron's built-in agent (it replaced Positron Assistant in Positron 2026.07). It has its own agent loop, file-edit and shell tools with approval modes, and accepts custom OpenAI-compatible providers. Its documentation does not say whether it runs on the client or on the remote host in a Remote SSH session, so where its key is stored and where its tools act is unknown.
- **A terminal agent on the server**: OpenCode, Claude Code or Codex, started in Positron's terminal.

## Decision

Students use **OpenCode**, run in a Positron terminal on the course server, with their personal e-INFRA key.

## Reasons

- The agent runs where the files, Git and R are. The key stays on the server in `~/.e-infra-key` (mode 600) and never touches the student's computer, so university and home computers need no configuration.
- OpenCode is open source and provider-neutral; it configures an OpenAI-compatible provider with a base URL and a key from an environment variable. Claude Code and Codex are each tuned for their vendor's models, and e-INFRA serves open models.
- It reads `AGENTS.md`, which every course starter already ships.
- Its permission rules (`allow`, `ask`, `deny` per action and pattern) let the course config ask before shell commands and file edits and refuse `git push`, so the student stays responsible for what is handed in.
- `opencode acp` speaks the Agent Client Protocol, which Posit Assistant supports. If Posit Assistant works over Remote SSH, the same agent and configuration can later run in Positron's chat panel without a new tool.
- Rejected for now: Claude Code reads `AGENTS.md` only when no `CLAUDE.md` exists, is closed source and is tuned for Claude models; Codex may no longer support providers that offer only Chat Completions (not confirmed).

## Consequences

- The server gets one pinned OpenCode version, installed for all users; OpenCode changes quickly (its configuration format changed to V2 in late 2026), so course pages describe the pinned version.
- The course ships an OpenCode configuration with the e-INFRA provider and restrictive permissions; the default permissions are permissive and must not be relied on.
- The agent runs as the student and can read anything the student can, including the key file. The key is personal and revocable; it is kept outside project folders so it cannot be committed.
- Checks before module 07 is taught, listed in the [server guide](../vps-requirements.md#open-checks): OpenCode with e-INFRA and tool use; the permission config; optionally `opencode acp` in Posit Assistant over Remote SSH.
- CERIT documents an OpenCode configuration for the service (provider `@ai-sdk/openai-compatible`, base URL `https://llm.ai.e-infra.cz/v1`, model aliases `agentic`, `coder`, `mini`, `thinker`, with `coder` recommended). The course configuration `classroom/opencode/opencode.json` follows it, in the OpenCode 1 format that version 2 also reads, and takes the key from `~/.e-infra-key` with `{file:...}`, so students configure nothing.
