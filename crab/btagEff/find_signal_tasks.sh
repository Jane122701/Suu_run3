#!/bin/bash
# Print the signal rows for samples_btagEff.txt from DAS. Nothing is submitted and the task list is not changed.
# Default pattern: the all-hadronic "toJets" datasets only; the signal datasets without toJets are not used.
#
#   ./find_signal_tasks.sh                              all eras, primary datasets matching SuuToChiChi*toJets*
#   ./find_signal_tasks.sh 'SuuToChiChi*' 2024          another primary-dataset pattern and/or one era
#   ./find_signal_tasks.sh 'SuuToChiChi*' 2024 rec.txt  also append "era group runType nFiles nEvents dataset" to rec.txt
#
# For every valid MINIAODSIM dataset of the era's campaign it prints one row
#   era  SuuToChiChi  runType  nFiles  dataset
# with runType = primary dataset name up to "_Tune" (it contains "Suu", which is what the cfgs test for) and
# nFiles = number of files of the whole dataset (DAS summary). Datasets with 0 events are reported on stderr and
# left out. Two datasets with the same runType in one era (for example two versions) stop the script: only one
# of them can be a task.
# Run after cmsenv and with a valid grid proxy.
set -u
PATTERN=${1:-SuuToChiChi*toJets*}; ONLY=${2:-}; RECORD=${3:-}
CAMPAIGNS="2022:Run3Summer22MiniAODv4 2022EE:Run3Summer22EEMiniAODv4 2023:Run3Summer23MiniAODv4 2023BPix:Run3Summer23BPixMiniAODv4 2024:RunIII2024Summer24MiniAODv6"
rows=$(mktemp); rec=$(mktemp); trap 'rm -f $rows $rec' EXIT
for ec in $CAMPAIGNS; do
  era=${ec%%:*}; campaign=${ec##*:}
  [ -n "$ONLY" ] && [ "$ONLY" != "$era" ] && continue
  datasets=$(dasgoclient -query="dataset dataset=/$PATTERN/$campaign-*/MINIAODSIM") || { echo "ERROR: DAS query failed for $era" >&2; exit 1; }
  [ -n "$datasets" ] || { echo "no dataset /$PATTERN/$campaign-*/MINIAODSIM ($era)" >&2; continue; }
  for dataset in $datasets; do
    summary=$(dasgoclient -query="summary dataset=$dataset") || { echo "ERROR: DAS summary failed for $dataset" >&2; exit 1; }
    nfiles=$(echo "$summary" | grep -o '"\(nfiles\|num_file\)":[0-9]*' | head -1 | cut -d: -f2)
    nevents=$(echo "$summary" | grep -o '"\(nevents\|num_event\)":[0-9]*' | head -1 | cut -d: -f2)
    [ -n "$nfiles" ] && [ -n "$nevents" ] || { echo "ERROR: cannot read the DAS summary of $dataset: $summary" >&2; exit 1; }
    [ "$nevents" -gt 0 ] && [ "$nfiles" -gt 0 ] || { echo "0 events, left out: $dataset" >&2; continue; }
    primary=$(echo $dataset | cut -d/ -f2)
    runType=${primary%%_Tune*}
    case "$runType" in *Suu*) ;; *) echo "ERROR: runType $runType has no 'Suu' (the cfgs would not treat it as signal): $dataset" >&2; exit 1 ;; esac
    printf "%-9s %-11s %-46s %5d  %s\n" $era SuuToChiChi $runType $nfiles $dataset >> $rows
    echo "$era SuuToChiChi $runType $nfiles $nevents $dataset" >> $rec
  done
done
dup=$(awk '{print $1, $3}' $rows | sort | uniq -d)
[ -z "$dup" ] || { echo "ERROR: more than one dataset for (era runType):" >&2; echo "$dup" >&2; exit 1; }
[ -n "$RECORD" ] && cat $rec >> "$RECORD"
cat $rows
