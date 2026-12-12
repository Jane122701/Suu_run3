# b-tagging efficiency count task btagEff_SuuToChiChitoWBWBtoJets_MChi-2250-MSuu-6000_2022EE (group SuuToChiChi): whole dataset, 19 files in DAS on 2026-12-10.
# Written by make_crab_cfgs.sh from samples_btagEff.txt. Run crab from crab/btagEff:  crab submit -c cfgs/crab_btagEff_SuuToChiChitoWBWBtoJets_MChi-2250-MSuu-6000_2022EE_cfg.py
from CRABClient.UserUtilities import config
config = config()
config.General.requestName = 'btagEff_SuuToChiChitoWBWBtoJets_MChi-2250-MSuu-6000_2022EE'
config.General.workArea = 'crab_projects'
config.General.transferOutputs = True
config.General.transferLogs = False
config.JobType.pluginName = 'Analysis'
config.JobType.psetName = '../../clustering/test/btagEfficiency_cfg.py'
config.JobType.pyCfgParams = ['year=2022EE', 'runType=SuuToChiChitoWBWBtoJets_MChi-2250-MSuu-6000', 'output=btagCounts.root']
config.JobType.maxMemoryMB = 2000
config.Data.inputDataset = '/SuuToChiChitoWBWBtoJets_MChi-2250-MSuu-6000_TuneCP5_13p6TeV_madgraph-pythia8/Run3Summer22EEMiniAODv4-130X_mcRun3_2022_realistic_postEE_v6-v2/MINIAODSIM'
config.Data.splitting = 'FileBased'
config.Data.unitsPerJob = 5
config.Data.publication = False
config.Data.outputDatasetTag = 'btagEff_SuuToChiChitoWBWBtoJets_MChi-2250-MSuu-6000_2022EE'
config.Data.outLFNDirBase = '/store/user/tjian/Run3_btagEff_20261210'
config.Site.storageSite = 'T3_US_FNALLPC'
