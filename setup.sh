# setup.sh

# sl7
sh /exp/$(id -ng)/data/users/vito/podman/start_SL7dev_jsl.sh

# For ICARUS:
source /cvmfs/icarus.opensciencegrid.org/products/icarus/setup_icarus.sh

# Set up the required dependencies:
setup sbnana v10_01_02_01 -q e26:prof

setup cmake v3_27_4
cmake .. && make -j4

# ICARUS
htgettoken -a htvaultprod.fnal.gov  -i icarus

httokensh -a htvaultprod.fnal.gov -i icarus -- /bin/bash

# Running in the grid

# Create Project
rm -fr /pnfs/icarus/scratch/users/faabdalr/medulla_output/nue/nue_cvext_test
python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_cvext.toml -p /pnfs/icarus/scratch/users/faabdalr/medulla_output/nue/nue_cvext_test -b 10 --create-project

# Submit a test
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/medulla_output/nue/nue_cvext_test -e icarus --test-job --branch feature/nue_analysis --memory 12000 --disk 30 --lifetime 2

# Submit all jobs
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/medulla_output/nue/nue_cvext -e icarus --test-job --branch feature/nue_analysis --memory 12000 --disk 30

# Verify the test output 
ls -lh /pnfs/icarus/scratch/users/faabdalr/nueCC_inclusive_all_ntest/output/

#Open the ROOT file and check for TTrees with entries:
# spack env
. /cvmfs/larsoft.opensciencegrid.org/spack-v0.22.0-fermi/setup-env.sh

# root
# - hljl7gy root@6.28.12%gcc@12.2.0 arch=linux-almalinux9-x86_64_v3
spack load /hljl7gy

root -l /nueCC_inclusive_ext_ntest/output/output_jobid0000.root

#Inside ROOT:
_file0->ls()
events->cd("NuMIFull")
selected->GetEntries()


# Monitor 
jobsub_q -G icarus --jobid <JOBID>
jobsub_q -G icarus --jobid 85359048.0@jobsub01.fnal.gov

condor_q 70076075 -name jobsub03.fnal.gov


# Merge output files
hadd -f /exp/icarus/data/users/faabdalr/medulla_output/NueCC_Inclusive.root /pnfs/icarus/scratch/users/faabdalr/NueCC_Inclusive/output/*.root



# Clone the medulla repository:
git clone https://github.com/justinjmueller/medulla.git medulla
cd medulla && git checkout v1.0.3
mkdir build && cd build

# Configure and build medulla:
setup cmake v3_27_4
cmake .. && make -j4


# Running the Selection
./selection/medulla /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue


# Systematics
./build/systematics/run_systematics systematics/toml/NuMI_nue_CV_ext_det.toml
./build/systematics/run_systematics systematics/toml/NuMI_nue_CV_ext.toml
./build/systematics/run_systematics systematics/toml/NuMI_nue_Geant4.toml
./build/systematics/to_gundam systematics/toml/NuMI_nue_to_gundam.toml

rm -fr /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_null
python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_null_cv.toml -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_null -b 10 --create-project

# Submit a test
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_null -e icarus --test-job --branch feature/nue_analysis --memory 12000 --disk 30 

# Submit all jobs
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_null -e icarus --launch-jobs --branch feature/nue_analysis --memory 12000 --disk 30 


python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_gain.toml -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_gain -b 10 --create-project
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_gain -e icarus --launch-jobs --branch feature/nue_analysis --memory 12000 --disk 30

python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_coh.toml -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_coh -b 10 --create-project
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_coh -e icarus --launch-jobs --branch feature/nue_analysis --memory 12000 --disk 30

python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_cath_bend.toml -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_cath -b 10 --create-project
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_cath -e icarus --launch-jobs --branch feature/nue_analysis --memory 12000 --disk 30


python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_int.toml -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_int -b 10 --create-project
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_int -e icarus --launch-jobs --branch feature/nue_analysis --memory 12000 --disk 30

python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_liftime.toml -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_liftime -b 10 --create-project
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_liftime -e icarus --launch-jobs --branch feature/nue_analysis --memory 12000 --disk 30

python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_wire_recomb.toml -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_wire -b 10 --create-project
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_wire -e icarus --launch-jobs --branch feature/nue_analysis --memory 12000 --disk 30

python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_YZ_scint.toml -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_scint -b 10 --create-project
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_scint -e icarus --launch-jobs --branch feature/nue_analysis --memory 12000 --disk 30

python3 batch/medulla.py -t /exp/icarus/data/users/fatima/medulla_nue/selection/toml/nue_G4.toml -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_G4 -b 10 --create-project
python3 batch/medulla.py -p /pnfs/icarus/scratch/users/faabdalr/bNew_med/nue_G4 -e icarus --launch-jobs --branch feature/nue_analysis --memory 12000 --disk 30



Use job id 87075332@jobsub01.fnal.gov to retrieve output

for f in /pnfs/icarus/persistent/users/dcarber/spine/NuMI_CV_ext/v09_89_01_02p02_redo/*.flat.root; do
    echo "xroot://fndcadoor.fnal.gov:1094/pnfs/fnal.gov/usr/icarus/persistent/users/dcarber/spine/NuMI_CV_ext/v09_89_01_02p02_redo/$(basename $f)"
done > /exp/icarus/data/users/fatima/NuMI_CV_ext_weights.txt



for f in /pnfs/icarus/persistent/users/kyjung/G4Reweight/NuMI/icaruspro_production_v09_89_01_02p02_2025A_NuMI_nuCos_CV_detsys_nu_cos_CV_scrub/*.flat.root; do
    echo "xroot://fndcadoor.fnal.gov:1094/pnfs/fnal.gov/usr/icarus/persistent/users/kyjung/G4Reweight/NuMI/icaruspro_production_v09_89_01_02p02_2025A_NuMI_nuCos_CV_detsys_nu_cos_CV_scrub/$(basename $f)"
done >/exp/icarus/data/users/fatima/NuMI_CV_Ge_weights.txt


# Source root
. /cvmfs/larsoft.opensciencegrid.org/spack-v0.22.0-fermi/setup-env.sh
spack load /hljl7gy





