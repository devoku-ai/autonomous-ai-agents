# Autonomous AI Agents

<p align="center">
  <a href="https://www.devoku.com/">
    <img src="assets/banner.webp" alt="Autonomous AI Agents banner" />
  </a>
</p>

[Autonomous AI agents](https://www.devoku.com/ai-agents/autonomous) take a goal and work toward it across hours or days, choosing their own next step, without a person pressing a button each time. The word autonomous is only safe when it comes with limits and a second pair of eyes, so this repo spends as much time on the limits as on the autonomy.

It is a plain guide for business and technical readers who search for autonomous AI and want a straight answer. It also ships `autonomy-check.pl`, a small Perl script that reads a list of agent jobs and tells you which ones have earned their autonomy and which are unbounded. It needs only Perl 5.10 and its core modules, and it calls no model.

## Contents

- [Quickstart](#quickstart)
- [What are autonomous AI agents?](#what-are-autonomous-ai-agents-1)
- [How do autonomous AI agents complete tasks?](#how-do-autonomous-ai-agents-complete-tasks)
- [How much autonomy is safe?](#how-much-autonomy-is-safe)
- [How Devoku runs autonomous work](#how-devoku-runs-autonomous-work)
- [Examples of multiday runs](#examples-of-multiday-runs)
- [Run the autonomy check](#run-the-autonomy-check)
- [Options](#options)
- [Common errors](#common-errors)
- [Run the tests](#run-the-tests)
- [FAQ](#faq)
- [Price and free trial](#price-and-free-trial)

## Quickstart

```bash
git clone https://github.com/devoku-ai/autonomous-ai-agents
cd autonomous-ai-agents
perl autonomy-check.pl examples/agents.csv
```

The script prints a Markdown table with one row per agent job, a verdict and the first thing to fix. It exits with code 0 on success and 2 on bad input.

## What are autonomous AI agents?

An autonomous AI agent is a program that uses an AI model to pick its own steps toward a goal, acts through tools such as a browser, files or an API, and keeps going without a person approving each move. A chatbot answers and waits. A scheduled script repeats fixed steps. An autonomous AI agent sits between them: the goal is fixed, the steps are not.

Autonomy comes in degrees. An agent that drafts a reply for you to send is barely autonomous. An agent that works through a list of 100 tasks overnight and reports in the morning is highly autonomous. Most business use sits in the middle, with a person setting the goal and the limits.

## How do autonomous AI agents complete tasks?

They run a loop. The agent reads the goal and the current state, chooses a step, takes it with a tool, checks the result and chooses again. Four things let that loop run for days instead of minutes.

| Need | What it does | What goes wrong without it |
|---|---|---|
| A goal list | Holds the work so the agent does not forget it | It stops after the first task |
| A trigger | Decides when the next run starts, on a clock or on the result of the last run | Nothing starts it |
| Retries | Repeats a failed step a set number of times | One timeout ends the night |
| Oversight | Something checks that the run is still moving | A stalled run is found a day later |

The memory matters too. A long job needs the agent to know what it finished yesterday, which means files and notes that stay on the machine between runs.

## How much autonomy is safe?

As much as the limits around it allow, and no more. Four limits make autonomy safe to hand over.

1. **A stop rule.** A retry limit, a spend cap or a time cap, so a confused agent stops instead of looping.
2. **A supervisor.** A second agent or a person who checks on the first every few minutes and restarts it when it stalls.
3. **A run record.** A log of what the agent did, so you can audit it afterward.
4. **Approval for risky actions.** Sending money, deleting data or emailing customers waits for a human yes.

Start with read only access and one job. Widen the permissions after the run records look right. The script below scores each job on exactly these four limits.

## How Devoku runs autonomous work

[Devoku](https://www.devoku.com/) runs agents on always on cloud computers, so a job keeps running when your laptop is closed. Every agent runs on an always on Devoku computer, and one computer can run many agents. The parts that matter for long unattended work:

| Part | What it does |
|---|---|
| Goals | A priority list in the agent's Brain. You agree the tasks in chat, ask the agent to record them as Goals, and it works through them overnight |
| Automator | Runs the agent on a fixed schedule, or lets it decide the next run from how the last one went |
| Retries | The RET panel sets retries per context and a maximum number of forks. A fresh context carries the chat history, so work continues where it broke |
| Supervisors | A second Devoku agent that does no work itself. It checks every few minutes whether the main agent is working, idle or crashed, and pushes it on or heals it. Supervisors stack |
| Run records and audit | The run record belongs to the agent. On a team, Owners, Admins and Managers can open and audit the agents of the people they manage |

The engine is your choice: Devoku Jet, or your own Claude Code, Codex or Cursor key with no AI markup. The [FAQ](https://www.devoku.com/faq/) has the limits and defaults.

## Examples of multiday runs

These are walk throughs of how a job is set up, not customer results. The one line outcomes are Devoku's own claims from its published job examples.

| Job | How the run is set up | Published claim |
|---|---|---|
| [Automate your overnight backlog](https://www.devoku.com/use-cases/) | Queue the open pull requests as Goals. The Automator works through them each night and a supervisor restarts a stalled run | Seconds approving pull requests instead of never reaching the backlog |
| [Automate your tender reading](https://www.devoku.com/use-cases/) | Queue the tender documents. The agent summarises each one and records the deadlines. Read only access, a retry limit and a run record per tender | Minutes deciding on a bid instead of reading hundreds of pages |
| [Automate your new company leads](https://www.devoku.com/use-cases/) | A schedule checks company registers each day. The agent drafts outreach and waits for approval before anything is sent | Seconds on a fresh company instead of finding it after your competitor |

The full list is in the [use case library](https://www.devoku.com/use-cases/).

## Run the autonomy check

The check asks four questions about each agent job.

1. **Does it have a goal?** No goal means a script, not an agent.
2. **Does it have a stop rule?** A retry limit above zero or a spend cap.
3. **Does a supervisor watch it?** Count them, since stacking is allowed.
4. **Is there a run record?** And if the job takes risky actions, is there an approval step?

| Verdict | Meaning |
|---|---|
| `not an agent job` | No goal, so it is a script or a chatbot |
| `unbounded` | A goal and no stop rule. Do not run it overnight |
| `autonomous, unwatched` | Limits exist and nobody is watching |
| `autonomous with a supervisor` | Watched, with one gap left to close |
| `autonomous, supervised and audited` | Limits, supervisor, run record and approvals where needed |

Each row of the CSV is one agent job.

```csv
name,goal,retry_limit,budget_cap,supervisors,run_record,risky,approval
Tender reading,yes,4,yes,2,yes,no,no
Research agent with no stop rule,yes,0,no,0,no,no,no
```

Run it on the sample file:

```bash
perl autonomy-check.pl examples/agents.csv
```

```text
| Name | Goal | Retry limit | Spend cap | Supervisors | Run record | Verdict | Fix first |
|---|---|---|---|---|---|---|---|
| Overnight backlog triage | yes | 4 | yes | 1 | yes | autonomous, supervised and audited | none |
| Tender reading | yes | 4 | yes | 2 | yes | autonomous, supervised and audited | none |
| New company lead finder | yes | 3 | yes | 1 | yes | autonomous, supervised and audited | none |
| Supplier invoice entry | yes | 4 | yes | 1 | yes | autonomous with a supervisor | Add a human approval step for the risky action |
| Competitor price watcher | yes | 4 | no | 0 | yes | autonomous, unwatched | Add a supervisor to check it every few minutes |
| Research agent with no stop rule | yes | none | no | 0 | no | unbounded | Set a retry limit or a spend cap before it runs overnight |
| Nightly backup script | no | none | no | 0 | yes | not an agent job | Give it a goal, or call it a script |
| Support reply drafter | yes | 2 | yes | 1 | no | autonomous with a supervisor | Keep a run record so someone can audit it |
```

Two things to notice. The nightly backup is not an agent job and that is fine, because a backup should be boring and predictable. And the competitor price watcher has a retry limit and no spend cap, so it passes the stop rule but fails the next check. Either limit counts, but an unwatched job is still a risk.

Filter to one verdict when the list is long:

```bash
perl autonomy-check.pl examples/agents.csv --only unbounded
```

```text
| Name | Goal | Retry limit | Spend cap | Supervisors | Run record | Verdict | Fix first |
|---|---|---|---|---|---|---|---|
| Research agent with no stop rule | yes | none | no | 0 | no | unbounded | Set a retry limit or a spend cap before it runs overnight |
```

## Options

| Flag | Default | Effect |
|---|---|---|
| `FILE.csv` | required | The list of agent jobs |
| `--only VERDICT` | all | Print only rows with this verdict |
| `--help` | | Print usage |

CSV columns:

| Column | Allowed values | Meaning |
|---|---|---|
| `name` | any text without commas | Label shown in the table |
| `goal` | `yes` or `no` | The job has a written goal |
| `retry_limit` | whole number | Retries allowed per run, 0 means none set |
| `budget_cap` | `yes` or `no` | A spend or time cap exists |
| `supervisors` | whole number | How many agents or people watch it |
| `run_record` | `yes` or `no` | Every run is logged |
| `risky` | `yes` or `no` | It can send, delete or pay |
| `approval` | `yes` or `no` | A human approves the risky action |

Lines that start with `#` and blank lines are skipped.

## Common errors

| Message | Cause | Fix |
|---|---|---|
| `Cannot read agents.csv` | The path is wrong or the file is not readable | Check the path and the working directory |
| `Line 3: goal must be yes or no (maybe)` | A cell holds `maybe`, `true` or an empty value | Use `yes` or `no` |
| `Line 4: retry_limit must be a whole number (four)` | The retry cell holds words | Write the number, for example `4` |
| `Line 5: expected 8 columns, got 7` | A cell is missing, or a name contains a comma | Fill the cell and remove commas from names |
| `Missing column: supervisors` | The header row lacks a column | Copy the header from `examples/agents.csv` |
| `Usage: autonomy-check.pl FILE.csv [--only VERDICT]` | No file was passed | Pass the CSV as the first argument |

## Run the tests

```bash
perl tests/autonomy-check.t
```

```text
ok 1 - no goal
ok 2 - no limits
ok 3 - spend cap alone counts as a limit
ok 4 - retry limit alone counts as a limit
ok 5 - no supervisor
ok 6 - missing run record
ok 7 - risky without approval
ok 8 - risky with approval
ok 9 - full set
ok 10 - stacked supervisors
ok 11 - parses one row
ok 12 - missing column
ok 13 - bad yes or no
ok 14 - bad number
ok 15 - short row
ok 16 - --only keeps the matching row
ok 17 - --only drops the others
1..17
```

## Files

```text
autonomous-ai-agents/
  autonomy-check.pl     rates each agent job on goal, stop rule, supervisor, run record and approval
  examples/
    agents.csv          eight sample agent jobs across the five verdicts
  tests/
    autonomy-check.t    Test::More tests, no network
```

## FAQ

**What are autonomous AI agents in simple terms?** Programs that use an AI model to choose their own steps toward a goal and keep working without a person approving each one.

**What is the difference between autonomous AI and automation?** Automation repeats steps you fixed in advance. Autonomous AI chooses the steps as it goes, which is why it can handle work that changes from run to run.

**Is an autonomous AI agent the same as an AI agent?** Every autonomous AI agent is an AI agent. The word autonomous says how long it can work without you, and a short leash is still an agent.

**Can an autonomous agent run with nobody watching?** It can, and it should not for anything that matters. Pair it with a stop rule and a supervisor first.

**What if a run fails halfway?** A good setup retries inside a limit and continues where the work broke instead of starting again. When the limit is reached, it stops and tells a person.

**Is the verdict an official standard?** No. It is a practical checklist. Change the rules in the `rate` function if your team draws the lines elsewhere.

## Price and free trial

Devoku plans start from $39 a month for one computer, or $29 a month when billed every 6 months. One computer runs many agents, so each agent you add lowers the cost per agent. Check the [pricing page](https://www.devoku.com/pricing/) for current sizes and terms.

[Start free trial](https://app.devoku.com/)

## Related repositories

- [always-on-ai-agents](https://github.com/devoku-ai/always-on-ai-agents): count the runs your laptop or VPS cost you.
- [ai-agent-automation](https://github.com/devoku-ai/ai-agent-automation): lint scheduled agent job specs and plan runs, skips and cost.
- [agentic-ai-governance](https://github.com/devoku-ai/agentic-ai-governance): check an agent action log against a permission policy.
- [what-are-ai-agents](https://github.com/devoku-ai/what-are-ai-agents): a four question test that sorts bots into chatbot, workflow or agent.
- [custom-ai-agents](https://github.com/devoku-ai/custom-ai-agents): an 8 step setup guide and a script that turns a checklist into rules.
- [ai-agent-communication](https://github.com/devoku-ai/ai-agent-communication): set up a writer and a checker agent, then check their message log.
- [ai-agent-dashboard](https://github.com/devoku-ai/ai-agent-dashboard): see which agent failed, fix the run and chart recent runs.
- [ai-desktop-agent](https://github.com/devoku-ai/ai-desktop-agent): decide which computer jobs need an agent, a script or a click recorder.
- [ai-agent-hosting](https://github.com/devoku-ai/ai-agent-hosting): give an agent that works alone a place to run, with retries and backups.

## Contributing

Pull requests are welcome. Add a sample row that the check rates wrongly, a verdict for a case the four questions miss, or a test for an edge case in the CSV. Keep the script on Perl core modules only.

## License

MIT. The code and analysis in this repo are original to it.
