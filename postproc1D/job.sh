#!/bin/bash
#SBATCH --job-name=postproc1D
#SBATCH --output=postproc1D-%j.out-%N
#SBATCH --error=postproc1D-%j.err-%N
#SBATCH --partition=visu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --time=0-00:30:00
#SBATCH --no-requeue

HOME_DIR=/gpfs/scratch/fortetenreiro
TEST_DIR=${HOME_DIR}/run/${SLURM_JOB_NAME}
OPT=run
HOME_DIR=/gpfs/scratch/fortetenreiro
TEST_DIR=${HOME_DIR}/run/${SLURM_JOB_NAME}
JOB_NAME=${SLURM_JOB_ID}-${OPT}-${SLURM_NNODES}-${SLURM_NTASKS}
OUTPUT_FILE=${TEST_DIR}/${JOB_NAME}.out

matlab -nodisplay -nosplash -nodesktop -r run('main_rem.m');exit; > ${OUTPUT_FILE} 2>&1