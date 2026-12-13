# task-understanding

An OpenCode skill that makes the agent **run a full interrogation and write a real
plan** before it writes code.

Most agents ask two polite questions and then guess the rest. This one works through a
bank of 118 questions across 20 domains, asks 20–100 questions depending on task size,
and produces a plan under a fixed contract — so "I understood the task" stops being a
feeling and becomes a document you can reject in one minute.

Russian version: [README.ru.md](README.ru.md)

## The problem

Give an agent a one-line request and you get one of three failures:

1. **Too few questions.** The agent asks about the stack and the deadline, silently
   invents everything else, and you find out in a week.
2. **A plan that is a table of contents.** Seven lines: "scaffold, API client, storage,
   deploy". No files, no acceptance criteria, no way to tell whether it worked.
3. **A shallow interview.** It asks about the stack but not about permissions, data,
   failure modes, security, load, or support. That surfaces in production.

## What this skill changes

- **A bank of 118 questions across 20 domains** — product and UX through backend, data,
  integrations, security, privacy, infrastructure, observability, performance,
  reliability, testing, accessibility, documentation, cost, analytics, AI/LLM, and mobile.
- **S/M/L tiers** — 20–30, 50–70, or 70–100 questions. When in doubt, take the higher tier.
- **A questionnaire file** `docs/plans/...-questions.md` with global numbering, P0/P1/P2
  priorities, a "why this matters" line, a default, and an answer slot. The chat gets only
  a summary, the path, and the P0 blockers.
- **Look before you ask** — anything the repository answers is not asked; it is recorded
  in an "Known from the repository" block.
- **N/A confirmation** — an inapplicable domain is never dropped silently: the agent asks
  for confirmation with a list and a reason.
- **Deep backfill** — if reading the code leaves fewer questions than the tier minimum,
  the agent goes deeper: empty data, races, outages, IDOR, migrations, growth, incidents,
  privacy. It does not pad with filler.
- **Fast mode** — on an explicit "quick/light/no questions": 5–8 P0 questions, the rest
  as assumptions. User silence does not trigger fast mode.
- **A plan contract** — 12 mandatory sections, including "Security, data, and privacy",
  and every task ends in a checkable "Done when".
- **Assumptions instead of silence** — if you don't answer, the agent picks a default,
  records it with its consequence, marks the plan as a draft, and keeps going.
- **A red flags table** — the excuses the agent would otherwise use to skip the work.

## Install

```bash
git clone https://github.com/Vlad175cm/task-understanding.git ~/projects/task-understanding
bash ~/projects/task-understanding/install.sh
```

`install.sh` symlinks the repository into `~/.config/opencode/skills/task-understanding`,
so the live skill and the repository are the same file — they cannot drift apart.

Custom target directory:

```bash
bash install.sh ~/.config/opencode/skills/task-understanding
```

Then add this to your `AGENTS.md` so the skill runs by default:

```markdown
## By default: understand the task, then plan

Before any non-trivial task — new feature, project, refactor, migration, script, behavior
change, vague request — load the `task-understanding` skill and follow it.

Trivial work (typo, rename, one line without behavior change, a question about the code)
does not need it.
```

Without that rule the skill is still discoverable by description, but only the rule makes
it *default*.

## How it is used

1. The agent reads the repository: `AGENTS.md`, README, configs, dependencies, CI,
   migrations, tests, recent commits.
2. It determines the task tier and the question count.
3. It builds the questionnaire from the bank: adapts questions, removes what the repo
   already answers, adds an N/A confirmation, and backfills up to the minimum with deep
   questions.
4. It writes `docs/plans/YYYY-MM-DD-<name>-questions.md` and posts a short chat message:
   "understood as", tier, question count, path, and the first P0s.
5. You answer in the file or by numbers in chat: `d` — default, `n/a` — not applicable.
6. The agent fills new gaps, then writes the plan `docs/plans/YYYY-MM-DD-<name>.md`.

Tiers:

| Tier | When | Questions |
|---|---|---|
| S — small | 1–3 files, no new services/tables/roles, up to 1 day | 20–30 |
| M — medium | 2+ layers, a new entity, integration, role, 2–10 days | 50–70 |
| L — large | new project, migration, auth/payments/public API, over 10 days | 70–100 |

A questionnaire header looks like this:

```markdown
# Questionnaire: CSV export — M, 60 questions

## How to answer
- `d` or `default` — accept the default.
- `n/a` — not applicable, one sentence why.
- Never paste secrets: write "in vault", "in env", "admin only".

## Known from the repository
| What | Where | Fact |
|---|---|---|
| Stack | `package.json` | Next.js 15, Postgres |

## 1. Product and goal

### Q1. [P0] Who will use the export and why?
Why: this determines the format and the export size.
Default: one logged-in user exporting their own records.
Answer:
```

The plan has 12 sections:

1. Understanding the task
2. Acceptance criteria
3. What is NOT included
4. Assumptions
5. Open questions
6. Approach (alternatives and why this one)
7. Security, data, and privacy
8. Files
9. Tasks (each with files, steps, a check command, and "Done when")
10. Risks
11. End-to-end verification
12. What to do if something breaks

If your answer opens a real fork, the agent presents 2–3 approaches with their costs and
lets you pick — it does not decide silently.

## What it does not do

- No spec document. You chose one file; this is it.
- No code before the questionnaire and the plan exist.
- No `brainstorming` chain — the skill explicitly overrides that default for plan-only work.
- It never asks for passwords or keys. Only "where are they stored" and "who has access".
- It does not force you to answer all 100 questions: `d` is a valid answer, and the rest
  becomes assumptions.

## How to verify the skill works

1. Create an empty folder and give the agent a vague L-tier task, for example:
   "build a notes service with auth and payments".
2. Expected: the agent reads the folder, determines the L tier, creates
   `docs/plans/...-questions.md` with 70–100 questions, covers all 20 domains, and shows
   only the summary and P0s in chat.
3. Answer `d` to everything, or to the P0s.
4. Expected: the agent creates a 12-section plan, every task has "Done when", the security
   section has a permission matrix and PII handling, and no code exists before the plan.

## License

MIT — see [LICENSE](LICENSE).
