#!/usr/bin/env bash
# Build and optionally publish the ios-spec Ollama model.
# Usage:
#   ./build.sh            # pull base + create ios-spec + smoke test
#   ./build.sh --push     # also copy to byescaleira/ios-spec and push (requires `ollama login` first)
set -euo pipefail

MODEL=ios-spec
REMOTE=byescaleira/ios-spec
BASE=qwen3-coder:30b
MODFILE=Modelfile.ios-spec

echo "==> Ensuring base model is present: $BASE (~18GB, one-time)"
ollama pull "$BASE"

echo "==> Creating $MODEL from $MODFILE"
ollama create "$MODEL" -f "$MODFILE"

echo "==> Smoke test"
ollama run "$MODEL" "Em poucas frases: o que e a configuracao Sendable struct + @Sendable handler + .with* no Nebula, e por que NebulaErrorConfiguration nao e Equatable?"

if [[ "${1:-}" == "--push" ]]; then
  echo "==> Publishing $REMOTE"
  ollama cp "$MODEL" "$REMOTE"
  ollama push "$REMOTE"
  echo "==> Done. Pull anywhere with: ollama pull $REMOTE"
else
  echo "==> Done locally. To publish: ollama login && ./build.sh --push"
fi