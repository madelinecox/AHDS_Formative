#!/bin/bash

#SBATCH --job-name=formative
#SBATCH --partition=teach_cpu
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --time=0:30:00
#SBATCH --mem=2G
#SBATCH --account=SSCM040064
#SBATCH --output ./slurm_logs/%j.out

cd "${SLURM_SUBMIT_DIR}" #default is to run in the directory where slurm job is submitted from 

bash Code/simple/1-data-check-bm.sh
bash Code/simple/2-data-check-accel.sh
bash Code/simple/3-data-fix-accel.sh
bash Code/simple/4-list-accel-ids.sh
Rscript Code/simple/5-generate-sample.R
Rscript Code/simple/6-demo_data_prep.R
