---
id: SAP-ABAP-CLEAN-001
title: Clean ABAP - style guide, key rules, ABAP Cleaner and review checklist
domain: ABAP
type: module
difficulty: intermediate
priority: P1
prerequisites:
  - SAP-ABAP-SYNTAX-001
related_topics:
  - SAP-ABAP-SYNTAX-001
  - SAP-ABAP-SQL-001
  - SAP-ABAP-OO-001
  - SAP-ABAP-UNIT-001
  - SAP-CLOUD-ONPREM-001
  - SAP-CLOUD-TOOLING-001
  - SAP-SWE-DESIGN-001
  - SAP-SWE-REVIEW-001
  - SAP-SWE-REFACTOR-001
  - SAP-SWE-DOCS-001
  - SAP-REPL-CATALOGUE-001
deployment_models:
  - ECC
  - S4HANA_ON_PREMISE
  - S4HANA_PRIVATE_CLOUD
  - S4HANA_PUBLIC_CLOUD
  - BTP_ABAP_ENVIRONMENT
minimum_release: "Guide applies to all releases; some recommendations need 7.40+ syntax"
clean_core_status: not_applicable
verification_status: documentation_verified
last_verified: 2026-12-15
review_frequency: annual
volatility: stable
estimated_hours: 8
tags: [clean-abap, style-guide, abap-cleaner, code-pal, code-review, naming, refactoring, readability]
aliases: [Clean Code ABAP, SAP Clean ABAP style guide]
sources: [SRC-ABAP-006, SRC-ABAP-007, SRC-ABAP-008, SRC-ABAP-003, SRC-ABAP-005]
---

# Clean ABAP - style guide, key rules, ABAP Cleaner and review checklist

| Attribute | Value |
| --- | --- |
| Difficulty | Intermediate |
| Estimated effort | 8 hours |
| Market relevance | High - referenced in job descriptions and code review guidelines. |
| Future relevance | High - readable code is easier for humans and AI assistants to change. |
| Clean Core relevance | Independent: "Clean ABAP" is about code quality; "Clean Core" is about how extensions use SAP objects. Both are needed. |
| Products and releases | All |
| Deployment models | All |

## 1. Executive summary

**Clean ABAP** is SAP's open-source style guide (SRC-ABAP-006) that adapts
Robert C. Martin's *Clean Code* to ABAP. It gives concrete rules on names,
language constructs, tables, strings, booleans, conditions, classes, methods,
error handling, comments, formatting and testing, and explains how to apply
them to legacy code. **ABAP Cleaner** (SRC-ABAP-007) automates many of these
rules with 100+ configurable cleanup rules; **code pal for ABAP**
(SRC-ABAP-008) and ATC add checks. This module summarises the rules that
matter most in reviews, shows how to introduce them in a legacy team, and
provides a review checklist.

> **Recommended practice:** Do not confuse Clean ABAP with Clean Core. A
> beautifully formatted class that reads `EKPO` directly is clean ABAP but not
> clean core; a released-API extension full of 300-line methods is clean core
> but not clean ABAP.

## 2. Learning objectives

- Explain the purpose and structure of the Clean ABAP guide.
- Apply the key rules on names, methods, error handling, booleans and tables.
- Introduce Clean ABAP in a legacy code base with the four-step plan.
- Configure and use ABAP Cleaner, and know its limits.
- Run a code review with a consistent checklist.

## 3. Prerequisites

- [SAP-ABAP-SYNTAX-001](01-modern-abap-syntax.md).
- Familiarity with classes ([SAP-ABAP-OO-001](03-object-oriented-abap.md)).

## 4. Conceptual explanation

### 4.1 Structure of the guide

Chapters (SRC-ABAP-006): How to (get started, refactor legacy, check
automatically, disagree), Names, Language, Constants, Variables, Tables,
Strings, Booleans, Conditions, Ifs, Regular expressions, Classes, Methods,
Error handling, Comments, Formatting, Testing. Each rule has a short
justification and examples. The guide explicitly allows teams to disagree
and document deviations.

### 4.2 Key rules by area (paraphrased; see the guide for full text)

| Area | Rule | Why |
| --- | --- | --- |
| Names | Descriptive names; nouns for classes, verbs for methods; avoid Hungarian notation and prefixes such as `lv_`, `lt_` | Type information is in the IDE; prefixes add noise and go stale |
| Language | Prefer object orientation to procedural code; prefer functional constructs; avoid obsolete elements | Testability and readability |
| Constants | No magic numbers; prefer `ENUM` to constants interfaces | Intent and type safety |
| Variables | Prefer inline declarations; do not chain up-front declarations | Declaration near use |
| Tables | Use the right table type; avoid `DEFAULT KEY`; prefer `INSERT INTO TABLE`; prefer `line_exists( )` | Correctness and performance |
| Strings | Use backquotes for literals; use string templates to assemble text | Clear types and readable text building |
| Booleans | Use `abap_bool`, `abap_true`/`abap_false`, `xsdbool( )` | Avoid ambiguous `'X'`/space |
| Conditions | Positive conditions; `IS NOT` instead of `NOT IS`; extract complex conditions | Readability |
| Ifs | No empty branches; `CASE` over `ELSE IF` chains; low nesting | Readability |
| Classes | `FINAL` unless designed for inheritance; members private by default; prefer instance methods; public methods in interfaces | Encapsulation, testability |
| Methods | Few importing parameters (ideally fewer than three); prefer `RETURNING`; one thing per method; small methods; fail fast | Understandability |
| Error handling | Prefer exceptions to return codes; class-based exceptions; own superclasses; `CX_STATIC_CHECK` for manageable, `CX_NO_CHECK` for unrecoverable; wrap foreign exceptions | Clear contracts |
| Comments | Express yourself in code; comment the why; delete instead of comment out; ABAP Doc for public APIs | Comments rot |
| Formatting | Be consistent; one statement per line; reasonable line length; use the team formatter settings | Low-friction reviews |
| Testing | Write testable code; test public behaviour; inject doubles; test seams only as a temporary workaround; don't obsess about coverage | Sustainable tests |

> **SAP official:** The guide recommends `RAISE EXCEPTION NEW` over `RAISE
> EXCEPTION TYPE` (SRC-ABAP-006). When you need the `MESSAGE` addition,
> SAP's exceptions cheat sheet documents it with `RAISE EXCEPTION TYPE`
> (SRC-ABAP-005); both forms are acceptable in that case.

### 4.3 Refactoring legacy code: the four-step plan

From the guide's "How to refactor legacy code" section (SRC-ABAP-006),
paraphrased:

1. Get the team on board with a small, undisputed subset of rules.
2. Follow the **boy scout rule**: leave code you edit a little cleaner.
3. Build **clean islands**: occasionally make one small object fully clean.
4. Talk about it: reviews and shared learning.

The guide also advises not to mix styles within one object: if a legacy
method uses only up-front declarations and you cannot convert it completely,
keep its style.

### 4.4 ABAP Cleaner

| Fact (SRC-ABAP-007) | Detail |
| --- | --- |
| What | Eclipse plug-in (and VS Code support) that applies 100+ cleanup rules |
| Profiles | `default` (most rules active) and `essential` (only rules explicitly demanded by the Clean ABAP guide, about 40 % of rules); custom team profiles possible |
| Eclipse shortcuts | Ctrl+4 automated cleanup; Ctrl+Shift+4 interactive; Ctrl+Shift+5 read-only preview |
| Scope | Selected code, method or whole object |
| Limits | EML statements largely left unchanged (per README at time of reading); naming and design rules cannot be automated |
| Installation | Eclipse update site `https://sap.github.io/abap-cleaner/updatesite` |

### 4.5 Automatic checks

- **code pal for ABAP** (SRC-ABAP-008): ATC checks for Clean ABAP rules; the
  classic version supports 7.40 SP8 and later; a separate Cloud Edition
  repository exists.
- **ATC, Code Inspector, Extended Check**: general checks that also cover
  some Clean ABAP topics.
- **abapOpenChecks** and **abaplint**: open-source community tools named by
  the guide (abaplint runs outside the system, for example in CI).

## 5. Internal working and architecture

- ABAP Cleaner parses the source into tokens and statements locally and
  applies rules in sequence; it does not change semantics by design, but
  reviewers must still check diffs.
- code pal checks run on the ABAP server inside ATC like any other check
  class.

## 6. Business use cases

- Lower maintenance cost and faster onboarding: new developers understand
  clean code faster.
- Lower risk during S/4HANA conversion and upgrades because code is easier to
  analyse and adapt.

## 7. Technical use cases

- Team-wide ABAP Cleaner profile applied before each transport release.
- Pull-request style reviews in ADT or abapGit with a checklist.

## 8. Step-by-step implementation

1. Read the guide's "How to" chapter with the team; pick 10-15 rules to
   start.
2. Create an ABAP Cleaner team profile reflecting those rules; distribute it.
3. Add code pal or ATC checks for the chosen rules (warnings first).
4. Apply the boy scout rule in daily work; schedule one clean island per
   sprint.
5. Review with the checklist in section 12; revisit the rule set quarterly.

## 9. Code examples

### Example 1: legacy method vs clean version

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.50+ for the clean version |
| ABAP language version | Standard ABAP or ABAP for Cloud Development (clean version) |
| Deployment model | All |
| Required objects | Example custom objects: table `ZPUR_ORDER_ITEM`, exception class `ZCX_PUR_ERROR`, message class `ZPUR` |
| Required released APIs | None |
| Clean Core | Level A (own objects only) |
| Known limitations | Simplified; the legacy part is intentionally poor style. |
| Verification | Illustrative or pseudocode |

```abap
" ---------- Legacy ----------
METHOD check_order.
* check order
  DATA: lv_flag TYPE c, lt_items TYPE TABLE OF zpur_order_item, ls_item TYPE zpur_order_item.
  SELECT * FROM zpur_order_item INTO TABLE lt_items WHERE order_id = iv_order.
  IF sy-subrc <> 0.
    ev_rc = 4.
    EXIT.
  ENDIF.
  LOOP AT lt_items INTO ls_item.
    IF NOT ls_item-amount > 0.
      lv_flag = 'X'.
    ENDIF.
  ENDLOOP.
  IF lv_flag = 'X'.
    ev_rc = 8.
  ELSE.
    ev_rc = 0.
  ENDIF.
ENDMETHOD.

" ---------- Clean ----------
METHOD ensure_order_is_valid.      " IMPORTING order_id; RAISING zcx_pur_error
  DATA(items) = read_items( order_id ).
  IF items IS INITIAL.
    RAISE EXCEPTION TYPE zcx_pur_error MESSAGE e010(zpur) WITH order_id.
  ENDIF.
  IF has_non_positive_amount( items ).
    RAISE EXCEPTION TYPE zcx_pur_error MESSAGE e011(zpur) WITH order_id.
  ENDIF.
ENDMETHOD.

METHOD has_non_positive_amount.    " IMPORTING items; RETURNING VALUE(result) TYPE abap_bool
  result = xsdbool( line_exists( items[ amount = 0 ] )
                    OR REDUCE i( INIT n = 0 FOR i IN items WHERE ( amount < 0 ) NEXT n = n + 1 ) > 0 ).
ENDMETHOD.
```

> **Expert judgment:** The `REDUCE` in `has_non_positive_amount` is compact
> but not the most readable option; a `LOOP AT items TRANSPORTING NO FIELDS
> WHERE amount <= 0` followed by `result = xsdbool( sy-subrc = 0 )` is equally
> clean and many reviewers prefer it. Clean ABAP favours readability over
> cleverness.

### Example 2: booleans and conditions

| Attribute | Value |
| --- | --- |
| SAP product | Any AS ABAP |
| Target release | 7.40+ |
| ABAP language version | Standard ABAP or ABAP for Cloud Development |
| Deployment model | All |
| Required objects | Variables from surrounding method (placeholders) |
| Required released APIs | None |
| Clean Core | Not affected |
| Known limitations | Fragment. |
| Verification | Documentation-verified but unexecuted |

```abap
" Avoid
IF NOT supplier IS INITIAL AND blocked = 'X'.
  is_ok = space.
ELSE.
  is_ok = 'X'.
ENDIF.

" Prefer
DATA(is_ok) = xsdbool( supplier IS INITIAL OR blocked <> abap_true ).
```

## 10. Explanation of the code

- Example 1: the clean version has an intention-revealing name, raises
  exceptions instead of return codes, delegates reading and checking to small
  methods, removes the comment that repeated the method name, and uses no
  prefixes. The behaviour is the same except that errors now carry messages.
- Example 2: `xsdbool( )` returns `abap_bool`; the condition is stated
  positively. Note that the logic was transformed with De Morgan's law -
  reviewers must check such rewrites carefully.

## 11. Diagrams

```mermaid
%%{init: {"htmlLabels": false, "flowchart": {"htmlLabels": false}}}%%
flowchart LR
  G[Clean ABAP guide<br/>rules + reasons] --> T[Team rule subset]
  T --> P[ABAP Cleaner team profile]
  T --> C[code pal / ATC checks]
  T --> R[Review checklist]
  P --> CODE[Code]
  C --> CODE
  R --> CODE
  CODE -->|boy scout rule, clean islands| CODE
```

## 12. Best practices: code review checklist

| # | Check |
| --- | --- |
| 1 | Names describe intent; no prefixes in new code (unless team rule says otherwise) |
| 2 | Methods do one thing; length fits on a screen; few parameters |
| 3 | `RETURNING` used where one value is produced |
| 4 | Errors raised as class-based exceptions with messages; no silent failures |
| 5 | No magic numbers; constants or enums named |
| 6 | Tables have correct type and keys; no `DEFAULT KEY`; missing lines handled |
| 7 | Booleans use `abap_bool` and `xsdbool( )` |
| 8 | No commented-out code; comments explain why |
| 9 | Unit tests exist for new public behaviour |
| 10 | ABAP Cleaner run with team profile; ATC clean or exemptions documented |
| 11 | Released APIs used in ABAP Cloud code; classic access wrapped (Clean Core) |
| 12 | Performance: no `SELECT` in loops; only needed fields selected |

## 13. Common mistakes

| Mistake | Effect | Fix |
| --- | --- | --- |
| Running the cleaner on a whole legacy package at once | Unreviewable transport, merge conflicts | Clean on change, object by object |
| Mixing styles inside one method | Confusing code | Convert fully or keep legacy style (guide's advice) |
| Treating every rule as mandatory from day one | Team resistance | Start with a subset |
| Removing prefixes in a large legacy object only partly | Inconsistent names | Do it per object or not at all |

## 14. Anti-patterns

- "Clean code police" reviews focusing on formatting while ignoring design
  and tests.
- Excessively short methods that scatter simple logic across many classes.
- Copying the guide into a 100-page internal standard nobody reads.

## 15. Performance considerations

- Most Clean ABAP rules are neutral for performance; the guide itself says
  to mind performance and measure when in doubt (section "Mind the
  performance").
- Splitting methods has negligible runtime cost in ABAP.

## 16. Security considerations

- Clear error handling and small methods make authorisation checks easier to
  see and review.
- Do not put credentials, user names or customer data into comments or test
  data.

## 17. Testing strategies

- Clean ABAP's testing chapter aligns with
  [SAP-ABAP-UNIT-001](04-abap-unit-and-test-doubles.md): test public
  behaviour, inject doubles, use test seams only temporarily.
- Refactor with a test safety net: write characterisation tests before
  restructuring legacy methods.

## 18. Debugging and troubleshooting

| Problem | Hint |
| --- | --- |
| ABAP Cleaner changes semantics (suspected) | Use the interactive mode and diff; report rule and example to the project's issue tracker |
| code pal findings overwhelm the team | Start with a small check variant and priority filter |
| Disagreement on a rule | Document the team decision ("How to disagree" in the guide) |

## 19. Alternatives and trade-offs

| Option | Notes |
| --- | --- |
| SAP's older ABAP programming guidelines (book / documentation) | Official, conservative; some overlap |
| Company-specific naming conventions with prefixes | Common in legacy systems; acceptable if consistent and documented |
| abaplint rule sets | Strong CI integration; configurable |

## 20. Real-world enterprise scenarios

> **Expert judgment:** In on-premise teams with long-standing prefix naming
> conventions, a pragmatic compromise is: keep prefixes in legacy objects,
> drop them in new classes and ABAP Cloud objects, and let ABAP Cleaner handle
> formatting and syntax modernisation everywhere. This avoids the costly and
> risky mass rename while new code follows the guide.

## 21. Hands-on exercises

1. Pick a legacy method of 100+ lines and list five Clean ABAP violations
   with rule names.
2. Create an ABAP Cleaner profile with the `essential` rules plus two rules of
   your choice; apply it to the method and review each change.
3. Split the method into at most five methods with intention-revealing names.

## 22. Exercises with reference solutions

**Exercise 1 typical findings:** Hungarian prefixes; method does several
things (read, check, format output); return codes instead of exceptions;
nested `IF` deeper than three levels; commented-out code; magic numbers;
`'X'`/space booleans.

**Exercise 3 approach:** first extract pure functions (calculations, checks)
into private methods, then extract data access behind an interface, then name
methods after what they do (`read_open_items`, `ensure_supplier_not_blocked`,
`calculate_total`).

## 23. Interview questions and answers

1. **What is Clean ABAP?** SAP's open-source style guide adapting Clean Code
   to ABAP (SRC-ABAP-006).
2. **Clean ABAP vs Clean Core?** Code quality versus how extensions use SAP
   objects; independent dimensions.
3. **How do you introduce it in legacy code?** Four-step plan: team agreement,
   boy scout rule, clean islands, talk about it.
4. **What does ABAP Cleaner do?** Automates 100+ cleanup rules; profiles
   `default` and `essential`.
5. **Why avoid Hungarian notation?** IDE shows types; prefixes add noise and
   can lie after refactoring.
6. **Exceptions or return codes?** Exceptions (class-based); return codes are
   easily ignored.
7. **Which exception superclass for manageable errors?** `CX_STATIC_CHECK`.
8. **What tools check Clean ABAP automatically?** code pal for ABAP, ATC,
   abapOpenChecks, abaplint.
9. **Why `xsdbool( )`?** Returns a proper `abap_bool` from a logical
   expression.
10. **What does "do one thing" mean for a method?** All statements serve one
    purpose at one level of abstraction.

## 24. Mastery checklist

- [ ] I can name and justify ten Clean ABAP rules.
- [ ] I can refactor a legacy method in reviewable steps.
- [ ] I have a team ABAP Cleaner profile.
- [ ] I use a review checklist that covers design, tests and Clean Core.

## 25. Related topics

- [SAP-ABAP-SYNTAX-001](01-modern-abap-syntax.md)
- [SAP-ABAP-SQL-001](02-abap-sql.md)
- [SAP-ABAP-OO-001](03-object-oriented-abap.md)
- [SAP-ABAP-UNIT-001](04-abap-unit-and-test-doubles.md)
- [SAP-CLOUD-ONPREM-001](../04-ABAP-Cloud/03-developer-extensibility-on-premise-and-private-cloud.md)
- [SAP-CLOUD-TOOLING-001](../04-ABAP-Cloud/05-abap-cloud-tooling.md)

## 26. Official documentation and references

- SRC-ABAP-006 Clean ABAP style guide
- SRC-ABAP-007 ABAP Cleaner
- SRC-ABAP-008 code pal for ABAP
- SRC-ABAP-005 Exceptions cheat sheet
- SRC-ABAP-003 ABAP Unit cheat sheet

## 27. Verification

- Last verification date: 2026-12-15
- Confidence: High; rules paraphrased from the guide's current headings and text.
- Verified against: SRC-ABAP-006, SRC-ABAP-007, SRC-ABAP-008
- Not verified: ABAP Cleaner VS Code command names; code not executed.
