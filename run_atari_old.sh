set -euo pipefail

# Games: Gymnasium v5 ALE IDs
GAMES=(
  "ALE/Qbert-v5"
  "ALE/Seaquest-v5"
  "ALE/MsPacman-v5"
  "ALE/BeamRider-v5"
  "ALE/Enduro-v5"
  "ALE/Pong-v5"
  "ALE/Breakout-v5"
  "ALE/SpaceInvaders-v5"
)

SEEDS=(1)                 
PROJECT="SLAC_Atari"          
GROUP="batch_$(date +%Y%m%d_%H%M)"
LOGDIR="logs_atari_batch"; mkdir -p "$LOGDIR"
ENTITY="Team_SLAC_POMDP"

export PYTHONUNBUFFERED=1
# Optional: keep CPU threads tame for dataload etc.
#export OMP_NUM_THREADS=2 MKL_NUM_THREADS=2

PHYS=$(sysctl -n hw.physicalcpu || echo 4)
export OMP_NUM_THREADS=$PHYS
export MKL_NUM_THREADS=$PHYS
export PYTORCH_NUM_THREADS=$PHYS
export KMP_BLOCKTIME=0   # nice-to-have for MKL/OpenMP scheduling

# for ENV_ID in "${GAMES[@]}"; do
#   # Pong-only toggles (your script supports these flags)
#   if [[ "$ENV_ID" == "ALE/Pong-v5" ]]; then
#     PONG_FLAGS=(--pong_rally_done True --use_action_subset True)
#   else
#     PONG_FLAGS=(--pong_rally_done False --use_action_subset False)
#   fi
for ENV_ID in "${GAMES[@]}"; do
  # Tyro-style boolean flags: --flag / --no-flag
  if [[ "$ENV_ID" == "ALE/Pong-v5" ]]; then
    PONG_FLAGS=(--pong_rally_done --use_action_subset)
  else
    PONG_FLAGS=(--no-pong_rally_done --no-use_action_subset)
  fi


  for SEED in "${SEEDS[@]}"; do
    NAME="$(basename "$ENV_ID")-s${SEED}"
    echo "=== Launching $ENV_ID (seed=$SEED) ==="
    python SLAC_atari_deterministic.py \
      --env_id "$ENV_ID" \
      --seed "$SEED" \
      --wandb_project_name "$PROJECT" \
    #   --wandb_entity "$ENTITY" \
      "${PONG_FLAGS[@]}" \
      2>&1 | tee "$LOGDIR/${NAME}.log"
  done
done

echo "All jobs finished. Logs in $LOGDIR/"