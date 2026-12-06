#!/bin/bash
#SBATCH --job-name=Whalin
#SBATCH --output=Whalin-%A_%a.out-%N
#SBATCH --error=Whalin-%A_%a.err-%N
#SBATCH --partition=thin,fat
#SBATCH --nodes=1
#SBATCH --ntasks=64
#SBATCH --cpus-per-task=1
#SBATCH --time=4-00:00:00
#SBATCH --no-requeue
#SBATCH --array=0-23

HOME_DIR=/gpfs/scratch/fortetenreiro
TEST_DIR=${HOME_DIR}/run/${SLURM_JOB_NAME}
OPTS=(R1_f R1_g R1_h R2_f R2_g R2_h R2_opt_f R2_opt_g R2_opt_h R3_f R3_g R3_h R4_f R4_g R4_h R5_f R5_g R5_h R6_f R6_g R6_h R7_f R7_g R7_h)
OPT=${OPTS[$SLURM_ARRAY_TASK_ID]}
JOB_NAME=${OPT}-${SLURM_NNODES}-${SLURM_NTASKS}
OUTPUT_FILE=${TEST_DIR}/${JOB_NAME}.out
EXE=/gpfs/scratch/fortetenreiro/uhainafil/build/Release/src/uhaina/Uhaina
EXE_ARGS="-i ${TEST_DIR}/xml/${OPT}.xml"

export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export SCOTCH_PTHREAD_NUMBER=1
export SCOTCH_THREAD_NUMBER=1
export OMPI_MCA_coll_hcoll_enable=0
export UCX_RCACHE_ENABLE=n
export PAMPA_OVLP_NOGT=0

rm -f ${TEST_DIR}/visu/${OPT}/*.{h5,loc,mem,report,xmf}
find ${TEST_DIR}/visu/${OPT}/data -maxdepth 1 -name "*.txt" -delete
rm -f ${TEST_DIR}/restart/${OPT}/*.{root,pampa,post}
srun --mpi=pmix_v5 --cpu-bind=cores,verbose --distribution=cyclic:cyclic --exact --verbose ${EXE} ${EXE_ARGS} > ${OUTPUT_FILE} 2>&1