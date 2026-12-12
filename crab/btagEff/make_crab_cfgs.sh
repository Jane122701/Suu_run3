#!/bin/bash
# Write one CRAB configuration per row of samples_btagEff.txt:  cfgs/crab_btagEff_<runType>_<era>_cfg.py
# (whole dataset, FileBased, 5 files per job). The files are the record of what is submitted, so an existing
# file is never overwritten: delete it by hand to have it rewritten. Nothing is submitted.
#
#   ./make_crab_cfgs.sh            all rows
#   ./make_crab_cfgs.sh SEL        only rows whose task name, group or era equals SEL
set -u
cd "$(dirname "$0")"
ONLY=${1:-}
LIST=samples_btagEff.txt
OUTBASE=/store/user/tjian/Run3_btagEff_20261210
mkdir -p cfgs
new=0; kept=0
while read era group runType nFiles dataset; do
  name=btagEff_${runType}_${era}
  [ -n "$ONLY" ] && [ "$ONLY" != "$name" ] && [ "$ONLY" != "$group" ] && [ "$ONLY" != "$era" ] && continue
  [ ${#name} -le 100 ] || { echo "ERROR: task name longer than 100 characters: $name"; exit 1; }
  cfg=cfgs/crab_${name}_cfg.py
  if [ -e $cfg ]; then kept=$((kept+1)); continue; fi
  cat > $cfg <<END
# b-tagging efficiency count task $name (group $group): whole dataset, $nFiles files in DAS on $(date +%Y-%m-%d).
# Written by make_crab_cfgs.sh from samples_btagEff.txt. Run crab from crab/btagEff:  crab submit -c $cfg
from CRABClient.UserUtilities import config
config = config()
config.General.requestName = '$name'
config.General.workArea = 'crab_projects'
config.General.transferOutputs = True
config.General.transferLogs = False
config.JobType.pluginName = 'Analysis'
config.JobType.psetName = '../../clustering/test/btagEfficiency_cfg.py'
config.JobType.pyCfgParams = ['year=$era', 'runType=$runType', 'output=btagCounts.root']
config.JobType.maxMemoryMB = 2000
config.Data.inputDataset = '$dataset'
config.Data.splitting = 'FileBased'
config.Data.unitsPerJob = 5
config.Data.publication = False
config.Data.outputDatasetTag = '$name'
config.Data.outLFNDirBase = '$OUTBASE'
config.Site.storageSite = 'T3_US_FNALLPC'
END
  new=$((new+1))
done < <(grep -v '^ *#' $LIST | grep -v '^ *$')
echo "written: $new   already there, kept: $kept   (cfgs/ now holds $(ls cfgs | grep -c '_cfg.py$') files)"
