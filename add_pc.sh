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

# 并发与对应 seed
concurrencies=(1 8 16)
declare -A seed_map=(
  [1]=11111
  [8]=22222
  [16]=33333
)
input_tokens=12800

# 依次跑 1、8、16 并发（按要求使用对应 seed）
for conc in "${concurrencies[@]}"; do
  seed="${seed_map[$conc]}"

  python token_benchmark_ray.py \
    --model "/home/models/QwQ-32B" \
    --llm-api "openai" \
    --mean-input-tokens $input_tokens \
    --stddev-input-tokens 0 \
    --mean-output-tokens 1000 \
    --stddev-output-tokens 0 \
    --num-concurrent-requests "$conc" \
    --max-num-completed-requests $(( conc * step_nums )) \
    --results-dir "add_pc_result" \
    --timeout 36000 \
    --seed "$seed"
done

# 并发结束后再跑一个：1 并发、seed=99999
python token_benchmark_ray.py \
  --model "/home/models/QwQ-32B" \
  --llm-api "openai" \
  --mean-input-tokens $input_tokens \
  --stddev-input-tokens 0 \
  --mean-output-tokens 1000 \
  --stddev-output-tokens 0 \
  --num-concurrent-requests 1 \
  --max-num-completed-requests $(( 1 * step_nums )) \
  --results-dir "result_outputs" \
  --timeout 36000 \
  --seed 99999
