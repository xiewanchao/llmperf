
source .venv-3.10/bin/activate

export TRANSFORMERS_OFFLINE=1
export HF_HUB_OFFLINE=1
step_nums=3

export OPENAI_API_BASE="http://127.0.0.1:30000/v1"
export OPENAI_API_KEY="sk-test"
# 1 8 16 32
# 11111 22222 33333 44444
# 12800 16000
conc=1
seed=11111
python token_benchmark_ray.py \
  --model "/home/models/QwQ-32B" \
  --llm-api "openai" \
  --mean-input-tokens 16000 \
  --stddev-input-tokens 0 \
  --mean-output-tokens 1000 \
  --stddev-output-tokens 0 \
  --num-concurrent-requests $conc \
  --max-num-completed-requests $((conc * step_nums)) \
  --results-dir "result_outputs" \
  --timeout 36000 \
  --seed $seed 
