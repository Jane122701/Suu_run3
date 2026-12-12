# b-tagging efficiency count task btagEff_WJetsMC_LNu-HT1500to2500_2024 (group WJetsMC): whole dataset, 795 files in DAS on 2026-12-10.
# Written by make_crab_cfgs.sh from samples_btagEff.txt. Run crab from crab/btagEff:  crab submit -c cfgs/crab_btagEff_WJetsMC_LNu-HT1500to2500_2024_cfg.py
from CRABClient.UserUtilities import config
config = config()
config.General.requestName = 'btagEff_WJetsMC_LNu-HT1500to2500_2024'
config.General.workArea = 'crab_projects'
config.General.transferOutputs = True
config.General.transferLogs = False
config.JobType.pluginName = 'Analysis'
config.JobType.psetName = '../../clustering/test/btagEfficiency_cfg.py'
config.JobType.pyCfgParams = ['year=2024', 'runType=WJetsMC_LNu-HT1500to2500', 'output=btagCounts.root']
config.JobType.maxMemoryMB = 2000
config.Data.inputDataset = '/WtoLNu-4Jets_Bin-HT-1500to2500-MLNu-0to120_TuneCP5_13p6TeV_madgraphMLM-pythia8/RunIII2024Summer24MiniAODv6-150X_mcRun3_2024_realistic_v2-v2/MINIAODSIM'
config.Data.splitting = 'FileBased'
config.Data.unitsPerJob = 5
config.Data.publication = False
config.Data.outputDatasetTag = 'btagEff_WJetsMC_LNu-HT1500to2500_2024'
config.Data.outLFNDirBase = '/store/user/tjian/Run3_btagEff_20261210'
config.Site.storageSite = 'T3_US_FNALLPC'
