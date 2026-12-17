# Course AI service: e-INFRA CZ AI as a Service

Decided 15 December 2026.

## Decision

The course uses e-INFRA CZ AI as a Service, run by CERIT-SC, for all AI assistance: the chat at <https://chat.ai.e-infra.cz> for tutor mode, and the OpenAI-compatible API at `https://llm.ai.e-infra.cz/v1/` for coding agents from module 07. Documentation: <https://docs.cerit.io/en/docs/ai-as-a-service/chat-ai>.

Students register at the start of the course, together with GitHub, and run two smoke tests that the [setup page](../../website/setup/index.qmd) describes: a question in the chat, and a model list and a one-word completion through the API from the course server, using a personal API key stored in `~/.e-infra-key` with mode 600.

## Reasons

- Free for Czech research and education; students need no commercial subscription.
- Models run on e-INFRA CZ infrastructure. Queries are not sent to external providers by default and are not used for training (CERIT data privacy policy), which suits university coursework.
- The API is OpenAI-compatible, and CERIT documents configurations for Claude Code, Codex, OpenCode, Continue and other tools, so module 07 can choose an agent without changing the service.

## Registration routes (from the CERIT documentation, December 2026)

- An active MetaCentrum account can log in directly.
- Masaryk University members can use a fast-track form with automatic approval (chat and API only).
- Others apply for a MetaCentrum account; approval time is not stated, so students register in week 1.

## Open points for module 07

- Which agent the course uses on the server, and its configuration. *Decided 17 December 2026: OpenCode in the server terminal ([decision 0005](0005-coding-agent.md)).* CERIT documents Claude Code (`ANTHROPIC_BASE_URL=https://llm.ai.e-infra.cz/`, model aliases `agentic`, `thinker`, `mini`), Codex and OpenCode. Positron integration is not documented by CERIT.
- How agents read the key without it appearing in project files or Git.
- Limits: four parallel requests per account (HTTP 429 beyond that); model names and aliases change, so course pages link to the live [model list](https://docs.cerit.io/en/docs/ai-as-a-service/llm-models) rather than pinning versions.
- Data rules for students: no sensitive or unpublished third-party data; chat uploads cannot be deleted by the user.
- Check that the course server can reach `llm.ai.e-infra.cz` over HTTPS.
