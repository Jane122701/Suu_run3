#!/bin/bash
# Submit (or dry-run) the b-tagging efficiency count tasks listed in samples_btagEff.txt, each with its own
# configuration cfgs/crab_btagEff_<runType>_<era>_cfg.py (written by make_crab_cfgs.sh).
#
#   ./submit_btagEff.sh                 list the tasks, submit nothing
#   ./submit_btagEff.sh list SEL        list only the tasks whose name, group or era equals SEL
#   ./submit_btagEff.sh --dryrun NAME   crab submit --dryrun for the task NAME (no grid jobs)
#   ./submit_btagEff.sh --submit        submit every task that has no crab_projects/crab_<NAME> directory yet
#   ./submit_btagEff.sh --submit SEL    the same, only tasks whose name, group or era equals SEL
#
# samples_btagEff.txt columns: era  group  runType  nFiles  dataset     (lines starting with # are skipped)
# Task name: btagEff_<runType>_<era>. Every submission is appended to submitted.txt (date, task, exit code).
# Run after cmsenv and with a valid grid proxy.
set -u
cd "$(dirname "$0")"
MODE=${1:-list}; ONLY=${2:-}
LIST=samples_btagEff.txt
[ -n "${CMSSW_BASE:-}" ] || { echo "ERROR: run cmsenv first"; exit 1; }
[ "$MODE" = "--dryrun" ] && [ -z "$ONLY" ] && { echo "ERROR: --dryrun needs a task name"; exit 1; }
grep -v '^ *#' $LIST | grep -v '^ *$' | while read era group runType nFiles dataset; do
  name=btagEff_${runType}_${era}
  [ -n "$ONLY" ] && [ "$ONLY" != "$name" ] && [ "$ONLY" != "$group" ] && [ "$ONLY" != "$era" ] && continue
  cfg=cfgs/crab_${name}_cfg.py
  case "$MODE" in
    list)     echo "$name  $group  files=$nFiles  $([ -e $cfg ] && echo cfg=ok || echo cfg=MISSING)  $dataset" ;;
    --dryrun) [ -e $cfg ] || { echo "[no cfg, skipped] $name: run ./make_crab_cfgs.sh"; continue; }
              crab submit --dryrun -c $cfg < /dev/null ;;
    --submit) [ -e $cfg ] || { echo "[no cfg, skipped] $name: run ./make_crab_cfgs.sh"; continue; }
              if [ -d crab_projects/crab_$name ]; then echo "[exists, skipped] $name"; continue; fi
              crab submit -c $cfg < /dev/null; rc=$?
              echo "$(date '+%Y-%m-%d %H:%M:%S')  $name  crab submit exit $rc" >> submitted.txt ;;
    *)        echo "unknown mode $MODE"; exit 1 ;;
  esac
done
