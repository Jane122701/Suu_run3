#!/bin/bash
# Submit (or dry-run) the b-tagging efficiency count tasks listed in samples_btagEff.txt.
#
#   ./submit_btagEff.sh                 list the tasks that would be submitted, submit nothing
#   ./submit_btagEff.sh --dryrun NAME   crab submit --dryrun for the task NAME (no grid jobs)
#   ./submit_btagEff.sh --submit        submit every task that has no crab_projects/crab_<NAME> directory yet
#   ./submit_btagEff.sh --submit NAME   submit only the task NAME
#
# samples_btagEff.txt columns: era  group  runType  nFiles  dataset     (lines starting with # are skipped)
# Task name: btagEff_<runType>_<era>. Run after cmsenv and with a valid grid proxy, from this directory.
set -u
cd "$(dirname "$0")"
MODE=${1:-list}; ONLY=${2:-}
LIST=samples_btagEff.txt
[ -n "${CMSSW_BASE:-}" ] || { echo "ERROR: run cmsenv first"; exit 1; }
grep -v '^ *#' $LIST | grep -v '^ *$' | while read era group runType nFiles dataset; do
  name=btagEff_${runType}_${era}
  [ -n "$ONLY" ] && [ "$ONLY" != "$name" ] && continue
  args=(-c crab_btagEff_cfg.py General.requestName=$name Data.outputDatasetTag=$name Data.inputDataset=$dataset
        Data.totalUnits=$nFiles "JobType.pyCfgParams=['year=$era','runType=$runType','output=btagCounts.root']")
  case "$MODE" in
    list)     echo "$name  $group  files=$nFiles  $dataset" ;;
    --dryrun) crab submit --dryrun "${args[@]}" < /dev/null ;;
    --submit) if [ -d crab_projects/crab_$name ]; then echo "[exists, skipped] $name"; else crab submit "${args[@]}" < /dev/null; fi ;;
    *)        echo "unknown mode $MODE"; exit 1 ;;
  esac
done
