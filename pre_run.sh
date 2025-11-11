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
# input_token_list=(4000 8000 16000 32000)
input_token_list=(16000)

# 并发列表
concurrencies=(1 8 16 24 32)

# 输入长度 + 并发 -> seed
declare -A seed_map=(
  # 4k
  ["4000_1"]=61111
  ["4000_8"]=62222
  ["4000_16"]=63333
  ["4000_24"]=64444
  ["4000_32"]=65555

  # 8k
  ["8000_1"]=71111
  ["8000_8"]=72222
  ["8000_16"]=73333
  ["8000_24"]=74444
  ["8000_32"]=75555

  # 16k（沿用原先 1/8/16 的 seed）
  ["16000_1"]=11111
  ["16000_8"]=22222
  ["16000_16"]=33333
  ["16000_24"]=44444
  ["16000_32"]=55555

  # 32k
  ["32000_1"]=81111
  ["32000_8"]=82222
  ["32000_16"]=83333
  ["32000_24"]=84444
  ["32000_32"]=85555
)



# 对每个输入长度做预埋（80% 长度）
for input_tokens in "${input_token_list[@]}"; do
  # 预埋长度 = 测试长度 * 0.8
  pre_input_tokens=$(( input_tokens * 8 / 10 ))

  echo "==== 预埋: mean-input-tokens=${pre_input_tokens} (80% of ${input_tokens}) ===="



  # 按并发列表跑预埋，结果放到 add_pc_result
  for conc in "${concurrencies[@]}"; do
    key="${input_tokens}_${conc}"
    seed="${seed_map[$key]}"

    echo ">> 预埋: input=${pre_input_tokens}, conc=${conc}, seed=${seed}"

    python token_benchmark_ray.py \
      --model "/home/models/QwQ-32B" \
      --llm-api "openai" \
      --mean-input-tokens "${pre_input_tokens}" \
      --stddev-input-tokens 0 \
      --mean-output-tokens 1000 \
      --stddev-output-tokens 0 \
      --num-concurrent-requests "${conc}" \
      --max-num-completed-requests $(( conc * step_nums )) \
      --results-dir "add_pc_result" \
      --timeout 36000 \
      --seed "${seed}"
  done
done

# 将最后数据dump
python token_benchmark_ray.py \
--model "/home/models/QwQ-32B" \
--llm-api "openai" \
--mean-input-tokens "${pre_input_tokens}" \
--stddev-input-tokens 0 \
--mean-output-tokens 1000 \
--stddev-output-tokens 0 \
--num-concurrent-requests 1 \
--max-num-completed-requests 1 \
--results-dir "result_outputs" \
--timeout 36000 \
--seed 99999
