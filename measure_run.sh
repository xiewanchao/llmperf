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

# 所有输入 token 长度（测试侧）
input_token_list=(16000)

# 并发列表
concurrencies=(16)


for input_tokens in "${input_token_list[@]}"; do
  pre_input_tokens=$(( input_tokens * 8 / 10 ))
  seed=11111
  
  for conc in "${concurrencies[@]}"; do
    

    echo "==== 预埋: mean-input-tokens=${pre_input_tokens}  ===="

    python token_benchmark_ray.py \
      --model "/home/models/QwQ-32B" \
      --llm-api "openai" \
      --mean-input-tokens "${input_tokens}" \
      --stddev-input-tokens 0 \
      --mean-output-tokens 1000 \
      --stddev-output-tokens 0 \
      --num-concurrent-requests "${conc}" \
      --max-num-completed-requests $(( conc * step_nums )) \
      --results-dir "result_outputs_pre" \
      --timeout 36000 \
      --seed "${seed}"

    python token_benchmark_ray.py \
      --model "/home/models/QwQ-32B" \
      --llm-api "openai" \
      --mean-input-tokens "${input_tokens}" \
      --stddev-input-tokens 0 \
      --mean-output-tokens 1000 \
      --stddev-output-tokens 0 \
      --num-concurrent-requests 1 \
      --max-num-completed-requests 1 \
      --results-dir "result_outputs_pre" \
      --timeout 36000 \
      --seed "${seed}"

    echo "==== 清除 l1 l2 缓存 ===="
    curl -X POST http://127.0.0.1:30000/flush_cache
    
    echo "==== 测试: mean-input-tokens=${input_tokens}  num-concurrent-requests=${num-concurrent-requests}===="
    python token_benchmark_ray.py \
      --model "/home/models/QwQ-32B" \
      --llm-api "openai" \
      --mean-input-tokens "${input_tokens}" \
      --stddev-input-tokens 0 \
      --mean-output-tokens 1000 \
      --stddev-output-tokens 0 \
      --num-concurrent-requests "${conc}" \
      --max-num-completed-requests $(( conc * step_nums )) \
      --results-dir "result_outputs_measure" \
      --timeout 36000 \
      --seed "${seed}"
    
    
    echo "==== 清除l1 l2 l3 缓存 ===="
    curl -X POST http://127.0.0.1:30000/flush_cache
    curl -X POST http://127.0.0.1:30000/clear_hicache_storage_backend
  done
done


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