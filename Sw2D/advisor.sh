#!/bin/bash
#SBATCH --job-name=SwAbbott2D
#SBATCH --output=SwAbbott2D-%A-%a.out
#SBATCH --error=SwAbbott2D-%A-%a.err
#SBATCH --partition=fat
#SBATCH --ntasks=32
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --time=0-01:00:00
#SBATCH --no-requeue
#SBATCH --exclusive
#SBATCH --mem=0

HOME_DIR="/gpfs/scratch/fortetenreiro"
TEST_DIR="${HOME_DIR}/run/${SLURM_JOB_NAME}/advisor"
OPT="R2"
JOB_NAME="${SLURM_JOB_NAME}-${SLURM_NNODES}-${SLURM_NTASKS}-${OPT}"
OUTPUT_FILE="${TEST_DIR}/${JOB_NAME}.out"
EXE="${HOME_DIR}/uhainafil/build/Release/src/uhaina/Uhaina"
EXE_ARGS="-i ${TEST_DIR}/${OPT}.xml"
PROJ="${TEST_DIR}/ADV-${JOB_NAME}"
source /gpfs/softs/intel/oneapi/2024.2.1/advisor/2024.2/env/vars.sh

export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export SCOTCH_PTHREAD_NUMBER=1
export SCOTCH_THREAD_NUMBER=1
export OMPI_MCA_coll_hcoll_enable=0
export UCX_RCACHE_ENABLE=n
export PAMPA_OVLP_NOGT=0

rm -rf "${TEST_DIR}/restart/${OPT}/"* "${TEST_DIR}/visu/${OPT}/"*
advisor --collect roofline --project-dir=${PROJ} -- mpirun -np ${SLURM_NTASKS} ${EXE} ${EXE_ARGS} > ${OUTPUT_FILE} 2>&1
asvisor --collect survey --enable-cache-simulation --project-dir=${PROJ} -- mpirun -np ${SLURM_NTASKS} ${EXE} ${EXE_ARGS} > ${OUTPUT_FILE} 2>&1