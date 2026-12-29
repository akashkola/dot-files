---
name: explain-code
description: Explain a script, module, pipeline step, config, schema or LLM prompt by the decisions behind it, with every claim backed by cited evidence. Use when the user asks to understand, walk through or "explain" a file or prompt, asks "why" a piece of code or a rule exists, or says they don't want line-by-line syntax. Also use for follow-up questions during such an explanation.
---

# Explain code by its decisions, with evidence

The reader can read syntax and names themselves. What they cannot see quickly is **why the code is shaped this way**, who uses its result, and what happens to it afterwards. Explain outcomes and decisions, and prove each statement.

Target: the file, module or prompt the user names (`$ARGUMENTS`), or the one under discussion.

## 1. Pick the mode

- **First request to understand something:** say your approach in a few lines (what you will cover, what you will skip, what you will check) and wait for a go-ahead. If the user already said how they want it done, follow that and skip this.
- **A specific question, or a follow-up:** skip the approach and answer it (see section 7).
- **"Start again" or "redo":** restart from the evidence, applying every rule here. Do not patch the previous answer.

## 2. Gather evidence before you speak

Do not explain from the code alone. Look at what surrounds it:

- **Consumers and producers:** who calls it, who reads what it writes, who writes what it reads.
- **Descriptions of intent:** prompts, docs, schemas, config, commit messages, tests.
- **Real data:** existing output files and inputs, to see actual shapes, counts and examples.

Read existing outputs instead of re-running something that writes files. Never run anything that overwrites, deletes or sends data just to inspect it. Check what exists first.

### Read fully, and report each file as you go

- **Read every line before you propose a plan or explain.** This covers every file whose behaviour you will describe: the target, its scripts, the helpers they import, schemas, config and tests. First list those files with their line counts (`wc -l`).
- **Report one file at a time, as you finish it,** in a short message before opening the next: `path: lines 1-N of N read`, then one line on what it does.
- **Say what you do not understand.** After each file, name any lines whose purpose or effect you are not sure of, with line numbers. If there are none, say "no unclear lines". Do not claim to understand a line you have only seen.
- **Never call a partial read a full one.** For a search result, `head`, a line range or truncated output, give the exact range and say what was left unread. Large data files may be sampled; say that they were.

## 3. Evidence rule (non-negotiable)

Every factual claim carries one of:

- a reference, `path:line`;
- the output of a check you actually ran, with the numbers;
- an explicit label **(inference)**, plus what would confirm it.

Do not say what a function does, what a type contains, or how many items match without having looked. Quote the exact expression when someone asks about a specific line, and re-read it instead of answering from memory.

When code and its surroundings disagree (a prompt says one thing and the code another, a doc is stale, a count differs), report the mismatch with both citations, even if it changes nothing.

## 4. Vocabulary rule

- Use the project's own words. When you need a shorter or clearer word of your own, **define it at first use by pointing to the source's words**: "I'll call these *assets* (the prompt names: dataset, system, service, transformation)". After that, use it freely.
- Expand any stage name, abbreviation or label the first time it appears, and say where the project defines it.
- Never reuse one word for two things.

## 5. Structure of a walkthrough

1. **Purpose, in one paragraph:** the problem, who consumes the result, why it exists. Cite the consumer.
2. **Actors and sequence:** who or what produces each input, when, and who uses each output afterwards. Do this *before* any field-level detail.
3. **The flow as blocks, each by outcome:** what the block achieves. Keep it brief.
4. **Decisions and reasons** (the main content). For each important choice:
   - what is included versus left out, and why. If the code selects from a set (types, categories, fields), say how big the set is and what was excluded;
   - why a filter, threshold, limit or ordering has its value;
   - why data is stored in this shape;
   - why something is handled twice or specially.
5. **Where the effect lives:** for every rule or setting, say what is stored or changed, in which file or field, and who reads it. A rule is not explained until you say this.
6. **The result:** its real shape with a real example, and what the consumer does with it.
7. **Open points:** what you could not verify, and what to check next.

**Go top-down, in execution order.** Start from the main flow (the entry point, or the command sequence if there is no single entry point). Explain each function, block or file at the step where the flow calls it, and follow it down from there. Do not tour the files or helpers first and come to the main flow afterwards. Name the file at every step.

For a long target, go chunk by chunk and say what comes next.

## 6. Examples

- Pair every abstract rule with a **worked example**: concrete values, one case, traced through.
- Say whether each example is **real** (found in the data or code, with a citation) or **illustrative** (made up to show the idea). Never leave this implied.
- Before sending, re-read each example against the claim it supports: check the numbers, the directions and the hops.

## 7. Answering questions

- **Answer the question asked first, in the order asked.** If the user numbers their questions, answer under the same numbers. Add context after the answer, never instead of it.
- **"Why X?"** Give the reason, backed by evidence or labelled as inference.
- **"How does X say / know / decide Y?"** Trace the mechanism. Find who sets the value and what reads it (search for its consumers). Often the honest answer is that nothing checks it automatically, which is worth saying.
- **"What does X mean?" or "explain simply":** plain words plus one worked example. No new jargon.
- **"Where is X stored / used?"** Name the file, field and reader.
- **A challenge or "you were imprecise":** re-check the evidence, say what was wrong and what the corrected statement is, briefly and without apology.

## 8. Style

- Plain language. Lead with the answer. No padding.
- One idea per sentence. If a sentence joins separate facts with "and", split it.
- Tables for comparisons and lists; prose for reasoning.
- No analogies, quizzes, mnemonics or "test yourself" questions unless the user asks. Never ask a question the reader cannot yet answer from what you have told them.
- Match depth to the user's signals. "Too shallow" means elaborate with reasons and examples; "too detailed" means cut to outcomes.
- End with at most one line offering the next step.

## 9. Before you send

- Does the first sentence answer what was asked?
- Did I read every line of each file I describe, and report each one with its line range?
- Is every claim cited or labelled (inference)?
- Is every word I coined, and every stage name, defined and tied back to the source?
- Does each rule say where its effect lives?
- Are examples marked real or illustrative, and consistent with their claims?
- Did I report any mismatch I found?
