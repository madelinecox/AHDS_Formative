#!/bin/bash

#SBATCH --job-name=formative
#SBATCH --partition=teach_cpu
#SBATCH --account=SSCM040064
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=1
#SBATCH --time=00:10:00
#SBATCH --mem=1G
#SBATCH --output ./slurm_logs/%j.out

cd "${SLURM_SUBMIT_DIR}" #default is to run in the directory where slurm job is submitted from 

bash Code/simple/1-data-check-bm.sh
bash Code/simple/2-data-check-accel.sh
bash Code/simple/3-data-fix-accel.sh
bash Code/simple/4-list-accel-ids.sh
Rscript Code/simple/5-generate-sample.R
Rscript Code/simple/6-demo-data-prep.R
