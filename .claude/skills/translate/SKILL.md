---
name: translate
description: Use when Daniel's message is long, dictated, rambly or uses vague words ("the thing", "make it feel better"), or when he says "translate this". Rewrites it into a precise Godot 4 / game-dev prompt with correct terminology, then waits for his confirmation before doing anything.
---

# Translate a rough request into a precise build prompt

1. Read the request plus CLAUDE.md, DESIGN.md and the relevant scenes/scripts, so the rewrite matches what already exists.
2. Rewrite it using correct Godot 4 and game-dev terms. Use glossary.md in this folder; add new mappings to it when you learn one.
3. Output exactly this, short:
   - **Goal:** one sentence.
   - **Prompt:** the rewritten request in precise terms (node types, scenes, signals, resources, input actions, files).
   - **Acceptance criteria:** 2-5 checks that prove it works (what I should see or test).
   - **Out of scope:** what this will NOT change.
   - **Questions:** only real ambiguities (max 3). If there are none, say so.
4. Stop and wait. Only build after Daniel says yes or corrects it.
5. Never invent features he didn't ask for. If something he said is technically wrong, say so in one line and propose the correct version.
