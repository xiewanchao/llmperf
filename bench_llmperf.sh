#!/bin/bash
# 文件名：run_llmperf_batch.sh
# 功能：批量测试不同输入长度和并发数下的性能

# 激活虚拟环境
source .venv-3.10/bin/activate

# 固定环境变量
export TRANSFORMERS_OFFLINE=1
export HF_HUB_OFFLINE=1
export OPENAI_API_BASE="http://127.0.0.1:30000/v1"
export OPENAI_API_KEY="sk-test"

# 创建顶层结果目录
mkdir -p result_outputs_nopd

step_nums = 3

seed_base=1000  # 起始种子
seed=$seed_base

for in_tokens in 4000 8000 16000 32000; do
  for conc in 1 8 16 24 32; do
    outdir="result_outputs_nopd/in${in_tokens}_c${conc}"
    mkdir -p "$outdir"
    echo ">>> Running test: input=${in_tokens}, concurrency=${conc}, seed=${seed}"

    python token_benchmark_ray.py \
      --model "/home/models/QwQ-32B" \
      --llm-api "openai" \
      --mean-input-tokens $in_tokens \
      --stddev-input-tokens 0 \
      --mean-output-tokens 1000 \
      --stddev-output-tokens 0 \
      --max-num-completed-requests $((conc * step_nums)) \
      --num-concurrent-requests $conc \
      --timeout 36000 \
      --results-dir "$outdir" \
      --seed $seed

    echo ">>> Finished test: results saved to $outdir (seed=$seed)"
    echo

    # 每次执行后递增 seed
    seed=$((seed + 1))
  done
done

echo "所有批量测试完成，结果已保存到 result_outputs_nopd/ 目录下。"
