# UPDATE

## 2026-12-04
Added: first release (0.1.0).
Added: `add` records one chat message (Messenger, Zalo, website, email) or review (Google Business Profile, Facebook page, marketplace shop), and `load` records a batch from a JSONL file, all-or-nothing, safe to repeat. Each item is due 1 hour (chat) or 24 hours (review) after it came in.
Added: `draf` writes AI drafts through the Claude Code CLI (all tools off, prompt on stdin) then llama.cpp, with your tone, signature and banned words, a time limit, a daily cap and a per-item try cap. AI is off until you turn it on; a practice run never calls AI.
Added: `edit` lets a person write or fix a draft; `mark` records that a person sent or dropped the reply. A person's change made while AI runs always wins.
Added: `list` (open, new, draft, sent, dropped, late) and `show` (one item with customer text and draft). Due times print as UTC time (`--json` keeps `due_ms`).
Added: `outb` hands draft-ready, sent and dropped changes to another app by cursor, with an AI flag and no text.
Added: `purg` blanks old customer text, context and drafts of finished items.
Added: no hub job ships; nothing runs on a schedule unless you add it.
