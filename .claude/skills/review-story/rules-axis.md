# The `rules` axis

The sixth axis of step 3. It checks `spec.md` and every issue file (open and
`done/`) against two parts, and flags any decision that requires or implies
breaking one of their rules:

- **Security**: the whole `SECURITY_RULES.md` at the repo root. The reviewer
  judges which rules apply; there is no fixed subset.
- **ADRs**: every Accepted ADR, all but its background sections ("What a pass
  checks").

**Accepted ADRs** are the ADR files listed by
`git ls-files --cached --others --exclude-standard -- 'docs/adr/*.md' '*/docs/adr/*.md'` (the root `docs/adr/` and
any `<context>/docs/adr/`) whose Status, a `status:` frontmatter field or a
`Status:` line, read in any case, is `accepted`, or is absent (a legacy ADR, see
`ADR-FORMAT.md`). A qualified Status is classified by its first word, so `Accepted - …`,
`Accepted, §3 superseded by …` or `Accepted (amends …)` count. An ADR whose Status is `proposed`, `deprecated` or `superseded`
(`superseded by …`) is left out, except `Superseded by <ADR> for <part>`, which
names a part: it counts, with only that part superseded. Find each Status with a
targeted search of those files that prints only one Status line of each, with no context lines: in frontmatter
(an exact `---` line 1 up to a closing `---` or `...` line, which may end in spaces or tabs; with no closing line, those lines are read as body) the first unindented `status` key (bare, or in matching single or double quotes; spaces or tabs before the colon allowed, a space, a tab or the line end after it), else the first `Status:` line (the label may carry `*`/`_` emphasis) indented at most three
spaces outside fenced code blocks (a fence closes only on a line of its own marker, at least as long, with nothing after it but spaces or tabs), with
CRLF endings read as LF
(e.g. `awk 'function B(l){if(match(l,/^ ? ? ?(````*|~~~~*)/)){m=substr(l,RSTART,RLENGTH);r=substr(l,RSTART+RLENGTH);gsub(/ /,"",m);if(f=="")f=m;else if(substr(m,1,1)==substr(f,1,1)&&length(m)>=length(f)&&r~/^[ \t]*$/)f="";return}if(f==""&&!d&&tolower(l)~/^ ? ? ?[*_]*status[*_]*:/){print F": "l;d=1}} function R(){for(i=1;i<=n;i++)B(b[i]);y=0} {sub(/\r$/,"")} FNR==1{if(y)R();F=FILENAME;f="";d=0;y=0;n=0;if($0=="---"){y=1;next}} y{if($0~/^(---|\.\.\.)[ \t]*$/){for(i=1;i<=n;i++)if(!d&&tolower(b[i])~/^(status|"status"|\047status\047)[ \t]*:([ \t]|$)/){print F": "b[i];d=1};y=0;next}b[++n]=$0;next} {B($0)} END{if(y)R()}'`).
Shortcut: the search reads only the plain block-style frontmatter and plain or emphasised `Status:` lines described here. Any other YAML or Markdown form is not handled, and how the awk treats it is unspecified: for example fences in list items, indented, escaped or explicit (`?`) keys, block-scalar values, flow-mapping (`{…}`) frontmatter, a byte-order mark, malformed emphasis or fence info strings, and a `---` page divider on line 1 followed by a second `---` or `...` (read as frontmatter). Upgrade to a Markdown/YAML parser when a repo's ADRs need one. Never open an ADR
to find its Status; an ADR the search finds no Status in counts as Status-less. A search that fails to read a
file (an error, not merely no match) fails the pass, as an unreadable pointer does. The **ADR id** is the file's repo-relative path
(`docs/adr/0001-slug.md`), so a root and a context ADR with the same number
never match each other.

**Boundaries.** A rule break or a contradiction of an Accepted ADR is `rules`.
A story that cites a superseded ADR is `staleness`; one that follows a
superseded decision its Accepted replacement reverses contradicts the
replacement, so it is `rules`, naming the replacement. A breach of the tracker
conventions stays `convention`. Coding standards (`CODING_STANDARDS.md`) are in
no axis of this skill: `review-code` checks them against the diff.

## Rules-file check

Run in step 0, before choosing delta or full. Apply checks 1 to 4 of
[`review-code` step 3a](../review-code/SKILL.md#3a-gate-on-the-two-standards-files)
to `SECURITY_RULES.md`, with the commands, thresholds and messages written
there, `/review-story` standing for `/review-code` in them. Only the outcome
differs:

- **Every 3a stop** (missing, empty, header, more than 40 days) is a warning
  instead: 3a's message, without its `/review-code needs it.` sentence and its
  `then rerun` ending, then `The security part of the rules axis is skipped
  this pass.` The pass makes no security findings and goes on; the ADR part
  still runs. When there is no Accepted ADR either, the second sentence is
  `The rules axis runs nothing this pass: the security part is skipped and
  there is no Accepted ADR.`
- **3a's over-30-days warning** (31 to 40 days) stays a warning, its last
  sentence reading `After 40 days the security part is skipped.`, and the
  rules are applied.
- **A pass** applies the rules.

Each warning goes into the chat report and into the journal row's `Notes`; a
skip is recorded there as `security skipped: <missing | empty | header | age>`,
which step 0 looks for. This skill never stops on the rules file and never
edits it, its `Last reviewed` line included.

No Accepted ADR is no warning: the axis checks security only.

## What a pass checks

The rules file and the Accepted ADRs are the yardstick, not the reviewed text:
read the rules file in full and the ADRs all but the background sections, in
every pass, delta or full, except a part the rules-file check skipped.

An ADR's **background sections** are its level-2 sections whose heading starts
with Context, Kontext, Consequences, Folgen, Considered Options, Alternatives or
Alternativen, each up to the next level-2 heading. Skip only those. Every other
section is read, `## Decision`, `## Entscheidung`, dated `## Amendment …`
sections and headings not listed here included; an ADR without level-2
headings is read whole.

A story contradicts an ADR when it does what a read section rules out, or
omits what it requires. Text that only describes a state, a risk or a planned
path binds nothing: changing that state, or taking that path, is no finding. A
part that the ADR's own Status names as superseded by another ADR
(`Accepted, §3 superseded by …`, `Superseded by <ADR> for <part>`) binds no
longer: following the named replacement is no finding against it ("Boundaries"
covers following the superseded part). The rule reference stays the ADR id.

A **full** pass checks every
section of `spec.md` and of every issue file. A **delta** pass checks only the
changed hunks and the sections step 1 prescribes, each against the whole
yardstick. A rules file or ADR that changed since the last review does not
widen a delta pass; step 0's nudge covers it.

## Findings

- **Shape**: `Axis` = `rules`. The `Description` names the **rule reference**
  and the spec or issue section that implies the break. The rule reference is
  the rule's number (`rule 12`), or, for an unnumbered rule, its heading plus
  its position under that heading when the heading holds several
  (`Secrets, 2nd rule`), or, for an ADR, its ADR id.
- **Always `open`, never `advisory`.** A rule break cites the rule or ADR it breaks,
  so `MATERIALITY.md`'s cite-or-name test passes by construction (its Security
  floor). Nobody, the user included, demotes a `rules` row to `advisory`: the
  only way to accept one is a waiver.
- A spec that records an exception with no matching waived row is itself a
  `rules` finding.

## Waivers

The only way to accept a `rules` row is both of:

1. **The row**: the user sets it to `wontfix`, with a dated comment that gives
   the user's reason.
2. **The spec record**: a line in an "Exceptions" list under "Further Notes" in
   `spec.md`, one per waived row:
   `- R<n>: <rule reference>, <YYYY-MM-DD>, <the user's reason>`.

`/address-story-review-findings`' Waive outcome writes both.

**Audit**, in step 2, for a `rules` row closed as `wontfix`: the comment is
dated and gives the user's reason, and the spec's "Exceptions" list holds a
line with the same `R<n>` and the same rule reference. Missing any of these →
reopen the row, dated, saying which.

**Re-audit**, like an advisory: a full pass re-checks every `rules` waiver, a
delta pass those whose "Exceptions" line or `Affects` section changed. A
waiver whose spec record is gone reopens.

**Filed is no closure**: a `rules` row closed as filed is reopened. The fix is
to change the spec or issue text, or to waive.
