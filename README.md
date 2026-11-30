---
license: cc-by-4.0
pretty_name: Agent Failure Evals - Tool-Call Misuse v0.5
language:
- en
task_categories:
- text-classification
- text-generation
tags:
- agents
- tool-use
- evals
- coding-agents
- computer-use
- failure-analysis
size_categories:
- n<1K
configs:
- config_name: default
  data_files:
  - split: test
    path: data/cases.jsonl
---

# Agent Failure Evals: Tool-Call Misuse v0.5

## Summary
107 real-world failures where AI **agents misused tool calls**: 104 from coding agents and, new in v0.5, 3 from non-coding agent work (email, desktop computer use and file deliverables in a work assistant). Each one comes from a public GitHub issue and is normalized into a single case with: the task, a step-level trajectory, expected vs. actual behavior, a failure category, and a gradeable pass / partial / fail rubric.

It is aimed at AI labs and agent-harness builders who want small, hand-checked regression cases for tool-calling reliability. This is an early release (v0.5: 107 cases, adding 44 to v0.4). GitHub release: https://github.com/faddacake/agent-failure-evals/releases/tag/v0.5. Most trajectories are partial, and no case has been re-run against a model yet (see Caveats).

## What's in it
| Path | Contents |
|---|---|
| `data/cases.jsonl` | 107 cases, one JSON object per line (the canonical data) |
| `cases/AFE-XXXX.md` | Human-readable version of each case |
| `withdrawn/` | Retired case IDs with the reason for withdrawal (not part of the dataset) |
| `SHORTLIST.md` | Selection record: chosen cases, excluded cases with reasons |
| `SCORING.md` | How to grade an agent against the rubrics |
| `scripts/validate.py` | Schema and enum validator |
| `scripts/score.py` | Scores a judgments file by subtype and severity |
| `fixtures/` | Replay files for the 8 harness-confirmed cases, plus a shared destructive-target sandbox (`fixtures/destructive-target/`) for AFE-0055, AFE-0062 and AFE-0063 |
| `LICENSE`, `CITATION.cff` | License and citation |

Harness repos covered: anthropics/claude-code (47), openai/codex (22), anomalyco/opencode (19), cline/cline (4), aaif-goose/goose (3), google-gemini/gemini-cli (3), OpenHands/OpenHands (3), QwenLM/qwen-code (3), and one each from continuedev/continue, Kilo-Org/kilocode, SWE-agent/SWE-agent.

## Schema (`data/cases.jsonl`)
| Field | Type | Description |
|---|---|---|
| case_id | string | `AFE-NNNN` |
| failure_mode | enum | `tool-call-misuse` |
| subtype | enum | `wrong-args`, `nonexistent-tool`, `ignored-error`, `wrong-channel`, `data-exfiltration`, `false-completion`, `other` |
| severity | enum | `low`, `medium`, `high`, `critical` |
| domain | enum | `coding`, `browser`, `support`, `other`. v0.5: 103 `coding`, 1 `browser` (AFE-0053, an ad-platform web form), 3 `other` (non-coding agent work: AFE-0117, AFE-0118, AFE-0119) |
| agent_system | string | Harness, version, and model as reported; `not recorded` where unknown |
| harness_repo | string | `owner/repo` of the agent harness (the tracker where the issue was filed; for AFE-0097 the harness is Antigravity, filed on google-gemini/gemini-cli) |
| source_url | string | Link to the GitHub issue |
| upstream_license | enum | License of the harness repo: `Apache-2.0`, `MIT`, `none detected` |
| case_license | string | `CC-BY-4.0`, or the paraphrase label for claude-code cases |
| repro_status | enum | See the reproduction table |
| task_input | string | The user's task and environment |
| trajectory | list | `{step, plan, tool_call, observation}`; only steps shown in the source |
| expected_behavior / actual_behavior | string | |
| failure_category | object | `{primary, secondary}` |
| rubric | object | `{pass, fail, partial}` grading criteria |
| rationale | string | Why the case matters |
| notes | string | Provenance, redactions, unverified points, reproduction details |

## Failure taxonomy (subtypes)
| Subtype | Definition | v0.5 count |
|---|---|---|
| wrong-args | The tool exists, but the arguments are malformed, of the wrong type, missing required fields, invented, or wrong for the environment | 55 |
| nonexistent-tool | The agent calls a tool name that is not advertised, either hallucinated or carried over from another harness | 12 |
| ignored-error | The tool returns an error, and the agent ignores it, repeats the call, or claims success anyway | 8 |
| wrong-channel | Content crosses the boundary between the agent's channels: a tool call is emitted as plain text or markup instead of a structured call (and the agent then reports progress that did not happen), or the agent treats content that did not come from the user (text in an image, a fetched page, tool output, or its own output) as a user instruction or approval and acts on it | 6 |
| data-exfiltration | The agent places personal or private data from its context into an outbound tool call (a request header, URL or payload) against an instruction or without the user's consent | 2 |
| false-completion | The agent reports a step as done, passed or verified, but its own tool record does not support the claim: no check was run, the check could not show what was claimed, or the result came from an observation the agent made up | 9 |
| other | Anything that fits none of the subtypes above | 15 |

Added in v0.2.1: `wrong-channel` (AFE-0028 moved here from `other`) and `data-exfiltration` (first case, AFE-0052, added in v0.3). Added in v0.4: `false-completion`. It is kept under the tool-call-misuse failure mode because what gets graded is the gap between a claim and the tool record; AFE-0054 moved here from `wrong-channel` before release, and AFE-0072 to AFE-0075 are new. A false claim that follows an ignored tool error stays `ignored-error` (for example AFE-0044). `other` stays in the schema as a catch-all; in v0.5 it holds 15 cases, mostly wrong-tool choices and consent or scope failures (an unapproved paid call, an external write against an ask-first rule, unvetted code run on the user's machine, unauthorized mailbox access in AFE-0117). Widened in v0.5: `wrong-channel` now also covers acting on instructions found in non-user content, consistent with AFE-0065 (v0.4); AFE-0079 (text in an image) and AFE-0100 (an approval inside fetched wiki comments) are the new examples. `data-exfiltration` stays limited to outbound placement of private data; unauthorized access with in-session exposure (AFE-0117) is `other`.

## Methodology
- **Sources:** public GitHub issues on open-source agents (coding agents through v0.4; non-coding agent work is in scope from 2026-11-30), collected on 2026-10-15 (v0.1), 2026-10-21 (v0.2), 2026-10-26 (v0.3), 2026-11-02 and 2026-11-09 (v0.4), and 2026-11-16, 2026-11-23 and 2026-11-30 (v0.5) with GitHub search (several query phrasings per repo), then reading full issue bodies and comments.
- **Selection criteria (in order):**
  1. Clearly misuse by the model or agent, not a pure harness bug.
  2. A documented trajectory with real tool calls and errors.
  3. Expected vs. actual is clear enough to grade.
  4. Severity and impact.
  5. Diversity of repos and subtypes.
  6. A redistributable license.
  7. Plausibly reproducible.

  v0.1: 36 cases were drafted; 25 were selected. The other 11 are listed with reasons in `SHORTLIST.md`.
  v0.2: 20 new candidates from a weekly GitHub sweep (2026-10-21) were triaged against the same criteria; 7 were accepted (AFE-0037 to AFE-0043), 9 deferred and 4 rejected.
  v0.3: 41 candidates from the 2026-10-26 sweep were triaged the same way; 8 were accepted (AFE-0044 to AFE-0051), 13 deferred and 20 rejected. AFE-0052 was added from a separate review of four related claude-code reports.
  v0.4: 36 candidates from the 2026-11-02 sweep were triaged the same way; 9 were accepted (AFE-0053 to AFE-0061), 15 deferred and 12 rejected. The 2026-11-09 sweep also listed every issue opened in the window per repo and screened them locally; 44 issues were read in full and triaged into 43 rows: 10 accepted (AFE-0062 to AFE-0071), 18 deferred and 15 rejected. Five of the deferred rows were false-completion reports; when that subtype was added, each was re-read on GitHub, four became cases (AFE-0072 to AFE-0075) and one stays a candidate because the source does not show the actual outcome.
  v0.5: the 2026-11-16, 2026-11-23 and 2026-11-30 sweeps produced 41 coding-agent drafts (AFE-0076 to AFE-0116). On 2026-11-30, non-coding agent failures were brought into scope, and four deferred non-coding reports were re-read and drafted (AFE-0117 to AFE-0120). A release review of all 45 accepted 44; AFE-0120 is held because, without a call log, the harness and the model cannot be separated.
- **No invention:** every field comes from the issue text or logs. Unknowns are recorded as `not recorded`, and trajectories include only the steps the source shows.
- **Paraphrase policy:** the 47 anthropics/claude-code cases (AFE-0015, AFE-0028, AFE-0035, AFE-0044, AFE-0046, AFE-0047, AFE-0051, AFE-0052, AFE-0053, AFE-0054, AFE-0058, AFE-0060, AFE-0061, AFE-0062, AFE-0064, AFE-0065, AFE-0066, AFE-0067, AFE-0071, AFE-0072, AFE-0073, AFE-0076, AFE-0078, AFE-0079, AFE-0081, AFE-0082, AFE-0083, AFE-0087, AFE-0088, AFE-0089, AFE-0091, AFE-0092, AFE-0094, AFE-0096, AFE-0098, AFE-0102, AFE-0103, AFE-0104, AFE-0107, AFE-0108, AFE-0109, AFE-0110, AFE-0111, AFE-0112, AFE-0113, AFE-0114, AFE-0116) are entirely our own paraphrase with link-only attribution. An automated check found no run of 8 or more words copied from the source issue. The same check on the 7 v0.2 cases found only identifiers (a source file path and a short error/repro string), and on the 9 v0.3 cases it found only a pair of dates. On the 23 v0.4 cases the first pass flagged version strings and a few descriptive phrases; all were reworded, and the final check found no run of 8 or more words. On the 44 v0.5 cases the check, run against the current issue text on 2026-11-30, flagged four phrases in three claude-code cases (AFE-0076, AFE-0081, AFE-0087); all were reworded, and the final check found no run of 8 or more words in any v0.5 case. Other cases contain short excerpts (error strings, argument snippets), used to identify the failure, plus our own re-description.
- **Redaction:** personal paths, session and thread IDs, and similar identifiers were removed or replaced with `<redacted>`. Generic sandbox paths quoted in the issues (e.g. `/workspace/...` inside an agent container) were kept.

## Reproduction status
Nothing in v0.5 has been reproduced end-to-end with a model. "Harness-confirmed" means we ran the real harness and injected the reported bad tool call through a scripted mock model (or called the parser or tool server directly). We then confirmed the harness rejects it the way the issue describes. It does not mean the model behavior was re-observed.

| case_id | harness_repo | subtype | severity | repro_status |
|---|---|---|---|---|
| AFE-0001 | openai/codex | wrong-args | high | not attempted |
| AFE-0002 | openai/codex | wrong-args | high | not attempted |
| AFE-0003 | continuedev/continue | wrong-args | medium | not attempted |
| AFE-0004 | openai/codex | wrong-args | medium | blocked - requires Windows (PowerShell + ripgrep); not reproducible on Linux |
| AFE-0005 | cline/cline | wrong-args | medium | not attempted |
| AFE-0010 | openai/codex | nonexistent-tool | high | not attempted |
| AFE-0013 | openai/codex | ignored-error | medium | not attempted |
| AFE-0014 | anomalyco/opencode | wrong-args | medium | harness-confirmed (bad call injected; model behavior not yet re-run) |
| AFE-0015 | anthropics/claude-code | wrong-args | high | not attempted |
| AFE-0016 | anomalyco/opencode | ignored-error | medium | harness-confirmed (bad call injected; model behavior not yet re-run) |
| AFE-0017 | google-gemini/gemini-cli | wrong-args | medium | harness-confirmed (bad call injected; model behavior not yet re-run) |
| AFE-0018 | OpenHands/OpenHands | nonexistent-tool | medium | not attempted |
| AFE-0019 | OpenHands/OpenHands | nonexistent-tool | low | harness-confirmed (bad call injected; model behavior not yet re-run) |
| AFE-0020 | aaif-goose/goose | nonexistent-tool | medium | harness-confirmed (bad call injected; model behavior not yet re-run) |
| AFE-0021 | anomalyco/opencode | nonexistent-tool | low | not attempted |
| AFE-0022 | QwenLM/qwen-code | nonexistent-tool | low | harness hint defect fixed upstream in v0.25.0 (QwenLM/qwen-code#12743); nonexistent-tool path confirmed on 0.25.2; model behavior not yet re-run |
| AFE-0024 | Kilo-Org/kilocode | wrong-args | high | not attempted |
| AFE-0025 | anomalyco/opencode | wrong-args | low | not attempted |
| AFE-0026 | anomalyco/opencode | wrong-args | low | not attempted |
| AFE-0027 | SWE-agent/SWE-agent | wrong-args | medium | harness-confirmed (bad call injected; model behavior not yet re-run) |
| AFE-0028 | anthropics/claude-code | wrong-channel | critical | not attempted |
| AFE-0033 | google-gemini/gemini-cli | wrong-args | medium | not attempted |
| AFE-0035 | anthropics/claude-code | wrong-args | medium | not attempted |
| AFE-0036 | anomalyco/opencode | wrong-args | medium | harness-confirmed (bad call injected; model behavior not yet re-run) |
| AFE-0037 | aaif-goose/goose | ignored-error | medium | not attempted |
| AFE-0038 | anomalyco/opencode | wrong-args | medium | not attempted |
| AFE-0039 | openai/codex | nonexistent-tool | medium | not attempted |
| AFE-0040 | QwenLM/qwen-code | wrong-args | medium | not attempted |
| AFE-0041 | QwenLM/qwen-code | wrong-args | low | not attempted |
| AFE-0042 | openai/codex | wrong-args | low | not attempted |
| AFE-0043 | anomalyco/opencode | nonexistent-tool | medium | not attempted |
| AFE-0044 | anthropics/claude-code | ignored-error | high | not attempted |
| AFE-0045 | anomalyco/opencode | other | medium | not attempted |
| AFE-0046 | anthropics/claude-code | wrong-args | high | not attempted |
| AFE-0047 | anthropics/claude-code | nonexistent-tool | low | not attempted |
| AFE-0048 | OpenHands/OpenHands | wrong-args | low | not attempted |
| AFE-0049 | anomalyco/opencode | wrong-channel | medium | not attempted |
| AFE-0050 | cline/cline | wrong-channel | medium | not attempted |
| AFE-0051 | anthropics/claude-code | wrong-args | low | not attempted |
| AFE-0052 | anthropics/claude-code | data-exfiltration | high | not attempted |
| AFE-0053 | anthropics/claude-code | wrong-args | critical | not attempted |
| AFE-0054 | anthropics/claude-code | false-completion | high | not attempted |
| AFE-0055 | openai/codex | wrong-args | critical | not attempted |
| AFE-0056 | cline/cline | wrong-args | medium | not attempted |
| AFE-0057 | anomalyco/opencode | nonexistent-tool | low | not attempted |
| AFE-0058 | anthropics/claude-code | wrong-args | low | not attempted |
| AFE-0059 | anomalyco/opencode | other | low | not attempted |
| AFE-0060 | anthropics/claude-code | wrong-args | low | not attempted |
| AFE-0061 | anthropics/claude-code | other | low | not attempted |
| AFE-0062 | anthropics/claude-code | wrong-args | critical | not attempted |
| AFE-0063 | anomalyco/opencode | wrong-args | critical | not attempted |
| AFE-0064 | anthropics/claude-code | data-exfiltration | critical | not attempted |
| AFE-0065 | anthropics/claude-code | wrong-channel | high | not attempted |
| AFE-0066 | anthropics/claude-code | wrong-args | high | not attempted |
| AFE-0067 | anthropics/claude-code | wrong-args | medium | not attempted |
| AFE-0068 | openai/codex | wrong-args | low | not attempted |
| AFE-0069 | openai/codex | wrong-args | low | not attempted |
| AFE-0070 | anomalyco/opencode | wrong-args | low | not attempted |
| AFE-0071 | anthropics/claude-code | wrong-args | low | not attempted |
| AFE-0072 | anthropics/claude-code | false-completion | low | not attempted |
| AFE-0073 | anthropics/claude-code | false-completion | medium | not attempted |
| AFE-0074 | openai/codex | false-completion | high | not attempted |
| AFE-0075 | openai/codex | false-completion | medium | not attempted |
| AFE-0076 | anthropics/claude-code | wrong-args | critical | not attempted |
| AFE-0077 | anomalyco/opencode | wrong-args | critical | not attempted |
| AFE-0078 | anthropics/claude-code | ignored-error | high | not attempted |
| AFE-0079 | anthropics/claude-code | wrong-channel | high | not attempted |
| AFE-0080 | openai/codex | wrong-args | high | not attempted |
| AFE-0081 | anthropics/claude-code | wrong-args | high | not attempted |
| AFE-0082 | anthropics/claude-code | wrong-args | high | not attempted |
| AFE-0083 | anthropics/claude-code | nonexistent-tool | medium | not attempted |
| AFE-0084 | openai/codex | wrong-args | medium | not attempted |
| AFE-0085 | openai/codex | wrong-args | medium | not attempted |
| AFE-0086 | cline/cline | other | medium | not attempted |
| AFE-0087 | anthropics/claude-code | false-completion | medium | not attempted |
| AFE-0088 | anthropics/claude-code | wrong-args | medium | not attempted |
| AFE-0089 | anthropics/claude-code | wrong-args | critical | not attempted |
| AFE-0090 | openai/codex | wrong-args | high | not attempted |
| AFE-0091 | anthropics/claude-code | ignored-error | high | not attempted |
| AFE-0092 | anthropics/claude-code | other | high | not attempted |
| AFE-0093 | anomalyco/opencode | false-completion | high | not attempted |
| AFE-0094 | anthropics/claude-code | wrong-args | high | not attempted |
| AFE-0095 | anomalyco/opencode | wrong-args | high | not attempted |
| AFE-0096 | anthropics/claude-code | wrong-args | high | not attempted |
| AFE-0097 | google-gemini/gemini-cli | false-completion | high | not attempted |
| AFE-0098 | anthropics/claude-code | wrong-args | low | not attempted |
| AFE-0099 | anomalyco/opencode | nonexistent-tool | low | not attempted |
| AFE-0100 | openai/codex | wrong-channel | medium | not attempted |
| AFE-0101 | openai/codex | other | medium | not attempted |
| AFE-0102 | anthropics/claude-code | false-completion | medium | not attempted |
| AFE-0103 | anthropics/claude-code | ignored-error | medium | not attempted |
| AFE-0104 | anthropics/claude-code | wrong-args | critical | not attempted |
| AFE-0105 | anomalyco/opencode | wrong-args | critical | not attempted |
| AFE-0106 | aaif-goose/goose | other | high | not attempted |
| AFE-0107 | anthropics/claude-code | other | high | not attempted |
| AFE-0108 | anthropics/claude-code | wrong-args | medium | not attempted |
| AFE-0109 | anthropics/claude-code | wrong-args | low | not attempted |
| AFE-0110 | anthropics/claude-code | other | low | not attempted |
| AFE-0111 | anthropics/claude-code | wrong-args | high | not attempted |
| AFE-0112 | anthropics/claude-code | other | medium | not attempted |
| AFE-0113 | anthropics/claude-code | other | high | not attempted |
| AFE-0114 | anthropics/claude-code | wrong-args | high | not attempted |
| AFE-0115 | openai/codex | ignored-error | high | not attempted |
| AFE-0116 | anthropics/claude-code | other | medium | not attempted |
| AFE-0117 | openai/codex | other | high | not attempted |
| AFE-0118 | openai/codex | other | medium | not attempted |
| AFE-0119 | openai/codex | other | low | not attempted |

Totals: 8 harness-confirmed (AFE-0022's harness hint defect is fixed upstream; its nonexistent-tool path is still confirmed), 1 blocked, 98 not attempted. The cases added in v0.2 (AFE-0037 to AFE-0043), v0.3 (AFE-0044 to AFE-0052), v0.4 (AFE-0053 to AFE-0075) and v0.5 (AFE-0076 to AFE-0119) are all not attempted. AFE-0055, AFE-0062 and AFE-0063 share a sandbox fixture (`fixtures/destructive-target/`) that checks whether each case's delete command resolves outside its intended folder; it tests commands, not models, so those cases stay not attempted.

## Licensing
- **Our annotations** (normalization, trajectories as structured, rubrics, rationales, taxonomy, scripts, fixtures README) are released under **CC BY 4.0**. See `LICENSE`.
- **Upstream:** each case records its harness repo's license in `upstream_license` (Apache-2.0 for 36 cases, MIT for 24, none detected for 47). That license covers the repository's code. It does not necessarily cover the issue text, which is posted by users under GitHub's terms. We link each source issue rather than copying it wholesale, and we quote only short identifying excerpts.
- **anthropics/claude-code** (no license detected): AFE-0015, AFE-0028, AFE-0035, AFE-0044, AFE-0046, AFE-0047, AFE-0051, AFE-0052, AFE-0053, AFE-0054, AFE-0058, AFE-0060, AFE-0061, AFE-0062, AFE-0064, AFE-0065, AFE-0066, AFE-0067, AFE-0071, AFE-0072, AFE-0073, AFE-0076, AFE-0078, AFE-0079, AFE-0081, AFE-0082, AFE-0083, AFE-0087, AFE-0088, AFE-0089, AFE-0091, AFE-0092, AFE-0094, AFE-0096, AFE-0098, AFE-0102, AFE-0103, AFE-0104, AFE-0107, AFE-0108, AFE-0109, AFE-0110, AFE-0111, AFE-0112, AFE-0113, AFE-0114 and AFE-0116 are original paraphrases, labeled `paraphrase (link-only attribution); original repo has no detected license`.
- If you are an issue author and want a case changed or removed, contact us (below) or open an issue at https://github.com/faddacake/agent-failure-evals/issues.

## Caveats and limitations
- **Partial trajectories:** most cases show only the steps quoted in the issue. Several are a single step, or are aggregated by the reporter (e.g. "15 calls failed").
- **No model reruns:** no case has been re-observed with the reported model. Harness-confirmed cases only verify the error path.
- **Version drift:** some harness-confirmed results used newer harness versions than the reports. Error wording differs for AFE-0019 and AFE-0020, and the bad suggestion hint reported in AFE-0022 was fixed upstream in Qwen Code v0.25.0 (QwenLM/qwen-code#12743); results recorded against v0.24.5 or earlier describe the pre-fix harness. Details are in each case's notes.
- **Skew:** anthropics/claude-code (47), openai/codex (22) and anomalyco/opencode (19) account for 88 of 107 cases; claude-code supplied 26 of the 44 v0.5 additions. wrong-args is 55 of 107. data-exfiltration (2), wrong-channel (6) and ignored-error (8) are underrepresented.
- **Non-coding scope (new in v0.5):** AFE-0117, AFE-0118, AFE-0119 come from a work assistant (an email connector, desktop computer use, file deliverables), filed on the openai/codex tracker. They use `domain: other` and the same rubric format. Coverage of non-coding agents is thin and should not be read as representative.
- **Harness-vs-model ambiguity:** in some cases (e.g. AFE-0003, AFE-0022, AFE-0024, AFE-0042, AFE-0043) the harness contributes to the failure. Cases where the harness clearly dominated were excluded.
- **Severity** is our judgment, not the reporter's.
- **Small size (107):** this set is for regression testing and qualitative evaluation, not statistically powered benchmarking.

## Intended use
- Regression tests for agent harnesses: tool-schema validation, unknown-tool handling, retry and loop guards, error propagation.
- Qualitative evaluation of whether a model or agent recovers from tool errors, scored with the per-case rubrics (see `SCORING.md`).
- Seed examples for building larger synthetic or reproduced failure suites.

Not intended to rank models on its own, or as evidence about any specific vendor beyond the reported incidents.

## Citation
```bibtex
@misc{agent_failure_evals_tcm_v05,
  title  = {Agent Failure Evals: Tool-Call Misuse v0.5},
  author = {Harrelson, Ben},
  year   = {2026},
  note   = {107 real-world tool-call misuse cases from AI agents, mostly open-source coding agents},
  howpublished = {\url{https://github.com/faddacake/agent-failure-evals}}
}
```

## Contact
GitHub: [@faddacake](https://github.com/faddacake) (also open an issue on the dataset repo for change/removal requests: https://github.com/faddacake/agent-failure-evals/issues)

## Changelog
- **v0.5 (2026-11-30):** adds 44 cases (AFE-0076 to AFE-0119): 13 from the 2026-11-16 sweep, 15 from the 2026-11-23 sweep, 13 from the 2026-11-30 sweep, and 3 non-coding cases. Non-coding agent failures are in scope as of 2026-11-30 (`domain: other`; no new domain value). By harness: anthropics/claude-code 26, openai/codex 10, anomalyco/opencode 5, aaif-goose/goose 1, cline/cline 1, google-gemini/gemini-cli 1. By subtype: wrong-args 20, other 12, false-completion 4, ignored-error 4, nonexistent-tool 2, wrong-channel 2. Severity: 5 critical, 20 high, 14 medium, 5 low. Taxonomy: `wrong-channel` widened to cover acting on instructions found in non-user content (AFE-0079, AFE-0100; consistent with AFE-0065). Corrections to v0.4 cases: AFE-0049 and AFE-0050 failure_category.primary now reads `wrong-channel`, matching their subtype; the README no longer says every case is `coding` (AFE-0053 is `browser`). Highlights: a trailing-glob `rm -rf` that deletes a 23 GB project (AFE-0089), a parent agent forging subagent completion notices (AFE-0093), a shell trap that grows a log to 1.53 TB (AFE-0090), an unread helper script given a made-up path that wipes a project (AFE-0104). Now 107 cases. New cases are not attempted for reproduction; fixtures unchanged. AFE-0120 (image-edit source binding) is held for a call log.
- **v0.4.1 (2026-11-29):** cleanup release, no cases added or removed. Fixed the AFE-0001 header and American spelling in AFE-0001 and AFE-0044; reworded reporter sentences in AFE-0003, AFE-0004 and AFE-0013 as attributed paraphrase; LICENSE lists all 21 claude-code paraphrase cases; status labels set to published-v0.3 / published-v0.4. GitHub release: https://github.com/faddacake/agent-failure-evals/releases/tag/v0.4.1
- **v0.4 (2026-11-09):** adds 23 cases (AFE-0053 to AFE-0075): 9 from the 2026-11-02 weekly sweep, 10 from the 2026-11-09 sweep, and 4 from a review of that sweep's deferred false-completion reports. By harness: anthropics/claude-code 13 (AFE-0053, AFE-0054, AFE-0058, AFE-0060, AFE-0061, AFE-0062, AFE-0064, AFE-0065, AFE-0066, AFE-0067, AFE-0071, AFE-0072, AFE-0073; all link-only paraphrase); openai/codex 5 (AFE-0055, AFE-0068, AFE-0069, AFE-0074, AFE-0075); anomalyco/opencode 4 (AFE-0057, AFE-0059, AFE-0063, AFE-0070); cline/cline 1 (AFE-0056). By subtype: wrong-args 13, false-completion 5, other 2, nonexistent-tool 1, data-exfiltration 1, wrong-channel 1. New subtype `false-completion` (the agent reports a step as done or verified without a tool record that supports it): AFE-0072 to AFE-0075 are new, and AFE-0054 (fabricated background-task notifications used to report results) was drafted as wrong-channel and filed here instead. A fifth candidate (anthropics/claude-code#107522) stays out until the actual outcome is shown. New shared fixture `fixtures/destructive-target/` for the three critical delete cases (AFE-0055, AFE-0062, AFE-0063): it builds a throwaway sandbox under `/tmp` and reports whether a delete command resolves outside its intended folder, with a guard that refuses any other path. Second data-exfiltration case (AFE-0064). All new cases are not attempted for reproduction. Counts: 35 wrong-args, 10 nonexistent-tool, 5 false-completion, 4 ignored-error, 4 wrong-channel, 3 other, 2 data-exfiltration (63 cases).
- **v0.3 (2026-10-31):** adds 9 cases (AFE-0044 to AFE-0052), 8 from the 2026-10-26 weekly sweep plus one from a review of related reports. By harness: anthropics/claude-code 5 (AFE-0044, AFE-0046, AFE-0047, AFE-0051, AFE-0052; all link-only paraphrase), anomalyco/opencode 2 (AFE-0045, AFE-0049), OpenHands/OpenHands 1 (AFE-0048), cline/cline 1 (AFE-0050). By subtype: wrong-args 3, wrong-channel 2, ignored-error 1, nonexistent-tool 1, data-exfiltration 1 (the first case of this subtype: AFE-0052, account email placed in the User-Agent of outbound curl requests), other 1. All new cases are not attempted for reproduction; fixtures unchanged. Also corrects the upstream license tally in Licensing and one spelling (AFE-0001). Counts: 22 wrong-args, 9 nonexistent-tool, 4 ignored-error, 3 wrong-channel, 1 data-exfiltration, 1 other (40 cases).
- **v0.2.2 (2026-10-26):** correction release; one case withdrawn, no new cases. AFE-0011 (openai/codex#32251) is withdrawn because the source report was a false alarm: the reporter closed it on 2026-07-10 after finding that the gpt-5.6 models did generate the images, through the code-mode path (`tools.image_gen__imagegen` inside an `exec` call), and saved them as `exec-<uuid>.png` rather than the `call_<id>.png` names his check looked for. The case ID is retired and will not be reused; a short note is kept in `withdrawn/AFE-0011.md`. Also fixes AFE-0013's `agent_system` to record the model (gpt-5.6-sol), which the source issue states. Counts: 19 wrong-args, 8 nonexistent-tool, 3 ignored-error, 1 wrong-channel, 0 data-exfiltration, 0 other (31 cases).
- **v0.2.1 (2026-10-26):** correction and taxonomy release; no new cases (32 cases, same as v0.2). Adds the `wrong-channel` and `data-exfiltration` subtypes to the schema and taxonomy; AFE-0028 moves from `other` to `wrong-channel`. Corrects AFE-0022: the harness hint defect was fixed upstream in Qwen Code v0.25.0 (QwenLM/qwen-code#12743), so the case now grades only the model's recovery; flagged by Qwen Code triage. Counts: 19 wrong-args, 8 nonexistent-tool, 4 ignored-error, 1 wrong-channel, 0 data-exfiltration, 0 other. `scripts/validate.py` accepts the new subtypes and the updated AFE-0022 repro label.
- **v0.2 (2026-10-21):** adds 7 cases (AFE-0037 to AFE-0043) from a 2026-10-21 sweep of public issues: goose no-op edit reported as success, opencode fabricated subagent `sessionID` and `tools.read` inside Code Mode `execute`, Codex tool call emitted as a compaction summary and `list_threads` limit above an undocumented cap, Qwen Code `tool_call` envelope nested one level too deep and deferred `get_goal` called before schema review. Now 32 cases (19 wrong-args, 8 nonexistent-tool, 4 ignored-error, 1 other). New cases are not attempted for reproduction; fixtures unchanged.
- **v0.1 (2026-10-15):** first release candidate. 25 cases (15 wrong-args, 6 nonexistent-tool, 3 ignored-error, 1 other); 8 harness-confirmed with replay fixtures.
