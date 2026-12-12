# b-tagging efficiency count task btagEff_ST_TbarWplustoLNu2QMC_ext1_2022 (group STMC): whole dataset, 228 files in DAS on 2026-12-11.
# Written by make_crab_cfgs.sh from samples_btagEff.txt. Run crab from crab/btagEff:  crab submit -c cfgs/crab_btagEff_ST_TbarWplustoLNu2QMC_ext1_2022_cfg.py
from CRABClient.UserUtilities import config
config = config()
config.General.requestName = 'btagEff_ST_TbarWplustoLNu2QMC_ext1_2022'
config.General.workArea = 'crab_projects'
config.General.transferOutputs = True
config.General.transferLogs = False
config.JobType.pluginName = 'Analysis'
config.JobType.psetName = '../../clustering/test/btagEfficiency_cfg.py'
config.JobType.pyCfgParams = ['year=2022', 'runType=ST_TbarWplustoLNu2QMC_ext1', 'output=btagCounts.root']
config.JobType.maxMemoryMB = 2000
config.Data.inputDataset = '/TbarWplustoLNu2Q_TuneCP5_13p6TeV_powheg-pythia8/Run3Summer22MiniAODv4-130X_mcRun3_2022_realistic_v5_ext1-v2/MINIAODSIM'
config.Data.splitting = 'FileBased'
config.Data.unitsPerJob = 5
config.Data.publication = False
config.Data.outputDatasetTag = 'btagEff_ST_TbarWplustoLNu2QMC_ext1_2022'
config.Data.outLFNDirBase = '/store/user/tjian/Run3_btagEff_20261210'
config.Site.storageSite = 'T3_US_FNALLPC'
