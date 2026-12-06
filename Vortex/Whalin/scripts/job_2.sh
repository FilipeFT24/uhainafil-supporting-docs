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
OPTS=(R1_c R1_d R1_e R2_c R2_d R2_e R2_opt_c R2_opt_d R2_opt_e R3_c R3_d R3_e R4_c R4_d R4_e R5_c R5_d R5_e R6_c R6_d R6_e R7_c R7_d R7_e)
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