#!/bin/bash
# Build the b-tagging efficiency maps of one era from the finished CRAB tasks of samples_btagEff.txt.
#
#   ./collect_btagEff.sh <era>          era = 2022, 2022EE, 2023, 2023BPix or 2024
#
# For every sample group (QCDMC, TTbarMC, STMC, WJetsMC, SuuToChiChi) the count files of all tasks of the group are
# added with hadd (unweighted sum, as the Run 2 RAW maps; one map for all signal mass points and decay modes, as in
# Run 2) and makeBtagEfficiencyMaps.C writes
#   clustering/data/btaggingEffMaps/btag_efficiency_map_<group>_combined_<era>.root
# A task is complete when "crab status" reports all its N jobs finished and N output files are on EOS. Any other
# task stops the script before anything is written: resubmit the failed jobs first. No task is dropped.
# Run after cmsenv and with a valid grid proxy.
# NOT YET RUN: no task has been submitted so far (2026-12-10).
set -u
cd "$(dirname "$0")"
ERA=${1:?usage: collect_btagEff.sh <era>}
EOS=root://cmseos.fnal.gov
BASE=/store/user/tjian/Run3_btagEff_20261210
TEST=$CMSSW_BASE/src/preprocess/clustering/test
MAPS=$CMSSW_BASE/src/preprocess/clustering/data/btaggingEffMaps
WORK=counts_$ERA
mkdir -p $WORK $MAPS
bad=0
for group in QCDMC TTbarMC STMC WJetsMC SuuToChiChi; do
  : > $WORK/files_$group.txt
  while read era g runType nFiles dataset; do
    [ "$era" = "$ERA" ] && [ "$g" = "$group" ] || continue
    name=btagEff_${runType}_${era}
    [ -d crab_projects/crab_$name ] || { echo "$name: NOT SUBMITTED (no crab_projects/crab_$name)"; bad=1; continue; }
    crab status -d crab_projects/crab_$name > $WORK/status_$name.txt 2>&1 < /dev/null
    # line of a fully finished task:  "Jobs status:   finished   100.0% (141/141)"
    njobs=$(grep 'finished' $WORK/status_$name.txt | grep -o '100\.0% *( *[0-9]*/ *[0-9]*)' | head -1 | sed 's/.*\/ *\([0-9]*\))/\1/')
    primary=$(echo $dataset | cut -d/ -f2)
    xrdfs $EOS ls -R $BASE/$primary/$name 2>/dev/null | grep '/btagCounts_[0-9]*\.root$' | sed "s|^|$EOS/|" > $WORK/files_$name.txt
    found=$(wc -l < $WORK/files_$name.txt)
    if [ -z "$njobs" ]; then echo "$name: NOT all jobs finished (see $WORK/status_$name.txt), $found output files"; bad=1
    elif [ "$found" -ne "$njobs" ]; then echo "$name: $found output files for $njobs finished jobs"; bad=1
    else echo "$name: complete, $njobs jobs"; fi
    cat $WORK/files_$name.txt >> $WORK/files_$group.txt
  done < <(grep -v '^ *#' samples_btagEff.txt)
done
[ $bad -eq 0 ] || { echo "Stopped: fix the tasks listed above, nothing was written."; exit 1; }
for group in QCDMC TTbarMC STMC WJetsMC SuuToChiChi; do
  [ -s $WORK/files_$group.txt ] || { echo "no tasks for $group $ERA"; continue; }
  out=$MAPS/btag_efficiency_map_${group}_combined_$ERA.root
  [ -e $out ] && { echo "exists, not overwritten: $out"; continue; }
  hadd -f $WORK/btagCounts_${group}_$ERA.root @$WORK/files_$group.txt > $WORK/hadd_$group.log 2>&1 || { echo "hadd failed for $group, see $WORK/hadd_$group.log"; exit 1; }
  root -l -b -q "$TEST/makeBtagEfficiencyMaps.C(\"$WORK/btagCounts_${group}_$ERA.root\",\"$out\")" > $WORK/map_$group.log 2>&1 && echo "wrote $out" || { echo "map macro failed for $group, see $WORK/map_$group.log"; exit 1; }
done
