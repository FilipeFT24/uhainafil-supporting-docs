#!/bin/bash
#SBATCH --job-name=Berkhoff
#SBATCH --output=Berkhoff-%A_%a.out-%N
#SBATCH --error=Berkhoff-%A_%a.err-%N
#SBATCH --partition=thin,fat
#SBATCH --nodes=1
#SBATCH --ntasks=32
#SBATCH --cpus-per-task=1
#SBATCH --time=0-06:00:00
#SBATCH --no-requeue
#SBATCH --array=0-7

HOME_DIR=/gpfs/scratch/fortetenreiro
TEST_DIR=${HOME_DIR}/run/${SLURM_JOB_NAME}
OPTS=(R1 R2 R2_opt R3 R4 R5 R6 R7)
OPT=${OPTS[$SLURM_ARRAY_TASK_ID]}_debug
JOB_NAME=${OPT}-${SLURM_NNODES}-${SLURM_NTASKS}
OUTPUT_FILE=${TEST_DIR}/${JOB_NAME}.out
EXE=/gpfs/scratch/fortetenreiro/uhainafil/build/Release/src/uhaina/Uhaina
EXE_ARGS="-i ${TEST_DIR}/xml/debug/${OPT}.xml"

export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export SCOTCH_PTHREAD_NUMBER=1
export SCOTCH_THREAD_NUMBER=1
export OMPI_MCA_coll_hcoll_enable=0
export UCX_RCACHE_ENABLE=n
export PAMPA_OVLP_NOGT=0

rm -f ${TEST_DIR}/visu/debug/${OPT}/*.{h5,loc,mem,report,xmf}
find ${TEST_DIR}/visu/debug/${OPT}/data -maxdepth 1 -name "*.txt" -delete
rm -f ${TEST_DIR}/restart/debug/${OPT}/*.{root,pampa,post}
srun --mpi=pmix_v5 --cpu-bind=cores,verbose --distribution=cyclic:cyclic --exact --verbose ${EXE} ${EXE_ARGS} > ${OUTPUT_FILE} 2>&1