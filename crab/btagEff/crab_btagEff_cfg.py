# CRAB configuration for the b-tagging efficiency count jobs (clustering/test/btagEfficiency_cfg.py).
# One file for all tasks: submit_btagEff.sh sets the task name, dataset, era and number of input files
# on the crab command line. Run crab from this directory.
from CRABClient.UserUtilities import config
config = config()

config.General.requestName     = 'btagEff_SAMPLE_YEAR'            # set by submit_btagEff.sh
config.General.workArea        = 'crab_projects'
config.General.transferOutputs = True
config.General.transferLogs    = False

config.JobType.pluginName  = 'Analysis'
config.JobType.psetName    = '../../clustering/test/btagEfficiency_cfg.py'
config.JobType.pyCfgParams = ['year=2022', 'runType=SAMPLE', 'output=btagCounts.root']   # set by submit_btagEff.sh
config.JobType.maxMemoryMB = 2000

config.Data.inputDataset     = '/SET/BY/SUBMIT'                  # set by submit_btagEff.sh
config.Data.splitting        = 'FileBased'
config.Data.unitsPerJob      = 5
config.Data.totalUnits       = -1                                # set by submit_btagEff.sh (number of input files)
config.Data.publication      = False
config.Data.outputDatasetTag = 'btagEff_SAMPLE_YEAR'             # set by submit_btagEff.sh
config.Data.outLFNDirBase    = '/store/user/tjian/Run3_btagEff_20261124'

config.Site.storageSite = 'T3_US_FNALLPC'
