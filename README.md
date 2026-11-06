# task-understanding

An OpenCode skill that makes the agent **ask the right questions and write a real plan**
before it writes code.

Most agents ask two polite questions and then guess the rest. This one has a checklist of
what it doesn't know, a protocol for asking, and a fixed contract for the plan it must
produce — so "I understood the task" stops being a feeling and becomes a document you can
reject in one minute.

Russian version: [README.ru.md](README.ru.md)

## The problem

Give an agent a one-line request and you get one of two failures:

1. **Two questions, then guessing.** The agent asks about the stack and the deadline,
   silently invents everything else, and you find out in a week.
2. **A plan that is a table of contents.** Seven lines: "scaffold, API client, storage,
   deploy". No files, no acceptance criteria, no way to tell whether it worked.

## What this skill changes

- **A gap checklist** — goal, audience, success criteria, non-goals, constraints, data,
  risks, verification, prior work. Each item is marked known / guessed / gap. Questions
  come only from real gaps, and only from gaps whose answer changes what gets built.
- **5–8 questions in one batch**, each with a proposed default, so silence is still
  actionable. Then a second round for whatever the answers uncovered.
- **Look before you ask** — never ask what the repository already answers.
- **A plan contract** — 11 mandatory sections, from "What this does NOT include" to
  "What to do if it breaks", with every task ending in a checkable "Done when".
- **Assumptions instead of silence** — if you don't answer, the agent picks a default,
  records it with its consequence, marks the plan as a draft, and keeps going.
- **Red flags table** — the excuses the agent would otherwise use to skip the work.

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

The agent loads the skill, reads your project, marks its gaps, asks 5–8 questions, then
writes one file:

```
docs/plans/YYYY-MM-DD-<name>.md
```

with these sections:

1. Understanding the task
2. Acceptance criteria
3. What is NOT included
4. Assumptions
5. Open questions
6. Approach (alternatives and why this one)
7. Files
8. Tasks (each with files, steps, a check command, and "Done when")
9. Risks
10. End-to-end verification
11. What to do if something breaks

If your answer opens a real fork, the agent presents 2–3 approaches with their costs and
lets you pick — it does not decide silently.

## What it does not do

- No spec document. You chose one file; this is it.
- No code before the plan exists.
- No `brainstorming` chain — the skill explicitly overrides that default for plan-only work.

## Tested behaviour

The skill was written against a measured baseline: two vague tasks given to agents without
it produced 4 and 7 questions and "plans" of 7 and 8 lines. With the skill, the same tasks
produced plans of 10 and 11 tasks, each with a checkable completion condition — and the
agent that was given a repository noticed the backend was missing before planning around it.

## License

MIT — see [LICENSE](LICENSE).
