#!/bin/bash

#SBATCH --job-name=formative_seq
#SBATCH --partition=teach_cpu
#SBATCH --account=SSCM040064
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=1
#SBATCH --time=00:10:00
#SBATCH --mem=1G
#SBATCH --output ./slurm_logs/%j.out

set -e #stop the script if a command fails (i.e., if conda does not activate)

cd "${SLURM_SUBMIT_DIR}"

#activate conda environment
source ~/initConda.sh
conda activate r_AHDS_form

#run snakemake
snakemake -c1 --rerun-incomplete 

