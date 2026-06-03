#!/bin/sh
set -e

# Build headroom proxy command from environment variables
CMD="headroom proxy"

# Backend selection: if HEADROOM_BACKEND is set, use --backend; otherwise use --openai-api-url
if [ -n "$HEADROOM_BACKEND" ]; then
  CMD="$CMD --backend $HEADROOM_BACKEND"
elif [ -n "$OPENAI_BASE_URL" ]; then
  CMD="$CMD --openai-api-url $OPENAI_BASE_URL"
fi

# Host and port
[ -n "$HEADROOM_HOST" ] && CMD="$CMD --host $HEADROOM_HOST"
[ -n "$HEADROOM_PORT" ] && CMD="$CMD --port $HEADROOM_PORT"

# Mode
[ -n "$HEADROOM_MODE" ] && CMD="$CMD --mode $HEADROOM_MODE"

# Code-aware: HEADROOM_CODE_AWARE_ENABLED=1 enables --code-aware
if [ "$HEADROOM_CODE_AWARE_ENABLED" = "1" ]; then
  CMD="$CMD --code-aware"
fi

# Memory: HEADROOM_MEMORY=1 enables --memory
if [ "$HEADROOM_MEMORY" = "1" ]; then
  CMD="$CMD --memory"
fi

# Learning: HEADROOM_LEARN=1 enables --learn
if [ "$HEADROOM_LEARN" = "1" ]; then
  CMD="$CMD --learn"
fi

# Memory settings
[ -n "$HEADROOM_MIN_EVIDENCE" ] && CMD="$CMD --min-evidence $HEADROOM_MIN_EVIDENCE"
[ -n "$HEADROOM_MEMORY_TOP_K" ] && CMD="$CMD --memory-top-k $HEADROOM_MEMORY_TOP_K"

exec $CMD
