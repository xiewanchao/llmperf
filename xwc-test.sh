#!/usr/bin/env bash
set -euo pipefail

# 激活环境
source .venv-3.10/bin/activate

# 环境变量
export TRANSFORMERS_OFFLINE=1
export HF_HUB_OFFLINE=1
step_nums=1

export OPENAI_API_BASE="http://127.0.0.1:30000/v1"
export OPENAI_API_KEY="sk-test"


python token_benchmark_ray.py \
    --model "/home/models/QwQ-32B" \
    --llm-api "openai" \
    --mean-input-tokens 16000 \
    --stddev-input-tokens 0 \
    --mean-output-tokens 1000 \
    --stddev-output-tokens 0 \
    --num-concurrent-requests 16 \
    --max-num-completed-requests 16 \
    --results-dir "result_outputs_measure" \
    --timeout 36000 \
    --seed 11111


# echo "==== 清除l1 l2 l3 缓存 ===="
# curl -X POST http://127.0.0.1:30000/flush_cache
# curl -X POST http://127.0.0.1:30000/clear_hicache_storage_backend



