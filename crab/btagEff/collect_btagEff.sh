#!/bin/bash
# Build the b-tagging efficiency maps of one era from the finished CRAB tasks of samples_btagEff.txt.
#
#   ./collect_btagEff.sh <era>          era = 2022, 2022EE, 2023, 2023BPix or 2024
#
# For every sample group (QCDMC, TTbarMC, STMC, WJetsMC) the count files of all tasks of the group are added
# with hadd (unweighted sum, as the Run 2 RAW maps) and makeBtagEfficiencyMaps.C writes
#   clustering/data/btaggingEffMaps/btag_efficiency_map_<group>_combined_<era>.root
# A task with fewer output files than jobs (jobs = ceil(nFiles/5)) stops the script: resubmit the failed jobs
# first. Run after cmsenv and with a valid grid proxy, from this directory.
# NOT YET RUN: written on 2026-11-24 before any task was submitted.
set -u
cd "$(dirname "$0")"
ERA=${1:?usage: collect_btagEff.sh <era>}
EOS=root://cmseos.fnal.gov
BASE=/store/user/tjian/Run3_btagEff_20261124
TEST=$CMSSW_BASE/src/preprocess/clustering/test
MAPS=$CMSSW_BASE/src/preprocess/clustering/data/btaggingEffMaps
WORK=counts_$ERA
mkdir -p $WORK $MAPS
bad=0
for group in QCDMC TTbarMC STMC WJetsMC; do
  : > $WORK/files_$group.txt
  while read era g runType nFiles dataset; do
    [ "$era" = "$ERA" ] && [ "$g" = "$group" ] || continue
    name=btagEff_${runType}_${era}
    primary=$(echo $dataset | cut -d/ -f2)
    xrdfs $EOS ls -R $BASE/$primary/$name 2>/dev/null | grep '/btagCounts_[0-9]*\.root$' | sed "s|^|$EOS/|" > $WORK/files_$name.txt
    found=$(wc -l < $WORK/files_$name.txt); expected=$(( (nFiles + 4) / 5 ))
    echo "$name: $found of $expected output files"
    [ "$found" -eq "$expected" ] || { echo "  INCOMPLETE or duplicated outputs: $name"; bad=1; }
    cat $WORK/files_$name.txt >> $WORK/files_$group.txt
  done < <(grep -v '^ *#' samples_btagEff.txt)
done
[ $bad -eq 0 ] || { echo "Stopped: fix the tasks listed above, nothing was written."; exit 1; }
for group in QCDMC TTbarMC STMC WJetsMC; do
  [ -s $WORK/files_$group.txt ] || { echo "no tasks for $group $ERA"; continue; }
  hadd -f $WORK/btagCounts_${group}_$ERA.root @$WORK/files_$group.txt > $WORK/hadd_$group.log 2>&1 || { echo "hadd failed for $group, see $WORK/hadd_$group.log"; exit 1; }
  out=$MAPS/btag_efficiency_map_${group}_combined_$ERA.root
  [ -e $out ] && { echo "exists, not overwritten: $out"; continue; }
  root -l -b -q "$TEST/makeBtagEfficiencyMaps.C(\"$WORK/btagCounts_${group}_$ERA.root\",\"$out\")" > $WORK/map_$group.log 2>&1 && echo "wrote $out"
done
