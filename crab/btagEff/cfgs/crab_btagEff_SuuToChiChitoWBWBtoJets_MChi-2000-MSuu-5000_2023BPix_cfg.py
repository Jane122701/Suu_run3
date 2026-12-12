# b-tagging efficiency count task btagEff_SuuToChiChitoWBWBtoJets_MChi-2000-MSuu-5000_2023BPix (group SuuToChiChi): whole dataset, 19 files in DAS on 2026-12-10.
# Written by make_crab_cfgs.sh from samples_btagEff.txt. Run crab from crab/btagEff:  crab submit -c cfgs/crab_btagEff_SuuToChiChitoWBWBtoJets_MChi-2000-MSuu-5000_2023BPix_cfg.py
from CRABClient.UserUtilities import config
config = config()
config.General.requestName = 'btagEff_SuuToChiChitoWBWBtoJets_MChi-2000-MSuu-5000_2023BPix'
config.General.workArea = 'crab_projects'
config.General.transferOutputs = True
config.General.transferLogs = False
config.JobType.pluginName = 'Analysis'
config.JobType.psetName = '../../clustering/test/btagEfficiency_cfg.py'
config.JobType.pyCfgParams = ['year=2023BPix', 'runType=SuuToChiChitoWBWBtoJets_MChi-2000-MSuu-5000', 'output=btagCounts.root']
config.JobType.maxMemoryMB = 2000
config.Data.inputDataset = '/SuuToChiChitoWBWBtoJets_MChi-2000-MSuu-5000_TuneCP5_13p6TeV_madgraph-pythia8/Run3Summer23BPixMiniAODv4-130X_mcRun3_2023_realistic_postBPix_v6-v2/MINIAODSIM'
config.Data.splitting = 'FileBased'
config.Data.unitsPerJob = 5
config.Data.publication = False
config.Data.outputDatasetTag = 'btagEff_SuuToChiChitoWBWBtoJets_MChi-2000-MSuu-5000_2023BPix'
config.Data.outLFNDirBase = '/store/user/tjian/Run3_btagEff_20261210'
config.Site.storageSite = 'T3_US_FNALLPC'
