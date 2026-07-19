# ios-spec

A local Ollama model — an iOS software engineering specialist that follows the architecture, testing, documentation, and versioning conventions of two sibling Swift packages: **Cosmos** (SwiftUI design system) and **Nebula** (Swift foundation/architecture library).

Built on top of [`qwen3-coder:30b`](https://ollama.com/library/qwen3-coder) — the strongest coding model in the official Ollama library (MoE 30B / 3.3B active per token, 256K context, Apache 2.0).

## What's in the system prompt

The `SYSTEM` in [`Modelfile.ios-spec`](./Modelfile.ios-spec) is a curated merge of two sources:

1. **Behavioral sections from the leaked Claude Fable 5 system prompt** (de-Claude-ified): `tone_and_formatting`, `lists_and_bullets`, `evenhandedness`, `responding_to_mistakes`. Stripped: the false "I am Claude / Anthropic" identity, the silent handoff to Opus 4.8, the `end_conversation` / thumbs-down tooling, and the consumer-chat crisis-helpline rules — none of which make sense for a local coding model. Replaced the wellbeing section with an `<epistemology_and_honesty>` block focused on not fabricating Apple API availability.
2. **Cosmos + Nebula guidelines** distilled from Nebula's `CLAUDE.md`: Swift 6.3+/v6, five platforms at `.v26`, no-UIKit / no-SwiftUI (Nebula) contracts, Sendable config structs + `@Sendable` handler + `.with*`, `Mutex`/`Atomic` concurrency, typed throws, Nebula↔OS versioning, the Obsidian vault research workflow, Swift Testing, build/verify.

## Why `qwen3-coder:30b`

It is the consensus #1 local coding model in the Ollama library (Jul 2026) and the most powerful *usable* base here. The `qwen3-coder:480b` tag (290 GB) exists but is impractical even with partial offload on a 16 GB Mac (<1 tok/s). The 30B MoE keeps only 3.3B params active per token, so it stays responsive even when the 19 GB Q4 weights don't fully fit in memory.

### Running on a 16 GB-RAM Mac

Ollama is built on **llama.cpp** and already does partial GPU/CPU offload via `mmap`: it loads as many layers as fit in Metal GPU memory and runs the rest on the CPU. So `qwen3-coder:30b` runs on 16 GB — slower than on a 32 GB+ Mac (where the whole model fits in unified memory), but functional. No separate tool needed.

## Build & publish

```bash
# 1. Build locally (pulls the ~19GB base once, then creates ios-spec + smoke test)
./build.sh

# 2. Test interactively
ollama run ios-spec

# 3. Publish to your namespace (requires `ollama login` first — interactive)
ollama login
./build.sh --push
# or manually:
ollama cp ios-spec byescaleira/ios-spec
ollama push byescaleira/ios-spec
```

Others can then `ollama pull byescaleira/ios-spec` and run it (running still requires the 19 GB base, which Ollama dedupes against `registry.ollama.ai`).

## Sampling

`temperature 0.7`, `top_p 0.8`, `top_k 20`, `repeat_penalty 1.05` — the recommended Qwen3-Coder sampling. `num_ctx 131072` for large code + guideline context.

## IP note

The Fable 5 prompt content is an **unofficial extraction** (originally Anthropic's, mirrored in a CC0-licensed GitHub repo). The Nebula guidelines are distilled from the Nebula project's own `CLAUDE.md`. This Modelfile is for personal use; don't treat the Fable 5 sections as an "official" prompt.

## Sources

- [Ollama Modelfile reference](https://github.com/ollama/ollama/blob/main/docs/modelfile.mdx)
- [Ollama API (create / push / blobs)](https://github.com/ollama/ollama/blob/main/docs/api.md)
- [qwen3-coder on Ollama](https://ollama.com/library/qwen3-coder) · [Qwen3-Coder repo](https://github.com/qwenlm/qwen3-coder)
- [Leaked Fable 5 system prompt (CC0 mirror)](https://github.com/asgeirtj/system_prompts_leaks/blob/main/Anthropic/claude-fable-5.md)
- [llama.cpp](https://github.com/ggml-org/llama.cpp) — the partial-offload engine Ollama is built on

## Project layout

```
ios-spec/
├── Modelfile.ios-spec   # the model definition (FROM + SYSTEM + PARAMETERs)
├── build.sh             # pull base, create ios-spec, smoke test, optional --push
├── README.md            # this file
└── .gitignore
```