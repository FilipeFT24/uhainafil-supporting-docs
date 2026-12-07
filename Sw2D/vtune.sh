#!/bin/bash
#SBATCH --job-name=SwAbbott2D
#SBATCH --output=SwAbbott2D-%j.out-%N
#SBATCH --error=SwAbbott2D-%j.err-%N
#SBATCH --partition=fat
#SBATCH --ntasks=32
#SBATCH --ntasks-per-node=32
#SBATCH --cpus-per-task=1
#SBATCH --time=0-01:00:00
#SBATCH --no-requeue
#SBATCH --exclusive
#SBATCH --mem=0

HOME_DIR="/gpfs/scratch/fortetenreiro"
TEST_DIR="${HOME_DIR}/run/${SLURM_JOB_NAME}/vtune"
OPT="R2"
JOB_NAME="${SLURM_JOB_NAME}-${SLURM_NNODES}-${SLURM_NTASKS}-${OPT}"
OUTPUT_FILE="${TEST_DIR}/${JOB_NAME}.out"
EXE="${HOME_DIR}/uhainafil/build/RelWithDebInfo/src/uhaina/Uhaina"
EXE_ARGS="-i ${TEST_DIR}/${OPT}.xml"
PROJ="${TEST_DIR}/VT-${JOB_NAME}"
VTUNE_ARGS="-collect hotspots -result-dir ${PROJ}"
#         ="-collect hotspots -collect memory-consumption -result-dir ${PROJ}"

export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export SCOTCH_PTHREAD_NUMBER=1
export SCOTCH_THREAD_NUMBER=1
export OMPI_MCA_coll_hcoll_enable=0
export UCX_RCACHE_ENABLE=n
export PAMPA_OVLP_NOGT=0

rm -rf "${TEST_DIR}/restart/${OPT}/"* "${TEST_DIR}/visu/${OPT}/"*
vtune ${VTUNE_ARGS} -- mpirun -np ${SLURM_NTASKS} ${EXE} ${EXE_ARGS} > ${OUTPUT_FILE} 2>&1