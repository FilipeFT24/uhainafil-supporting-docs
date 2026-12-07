#!/bin/bash
#SBATCH --job-name=Wg2D
#SBATCH --output=Wg2D-%A_%a.out-%N
#SBATCH --error=Wg2D-%A_%a.err-%N
#SBATCH --partition=thin,fat
#SBATCH --nodes=1
#SBATCH --ntasks=32
#SBATCH --cpus-per-task=1
#SBATCH --time=0-00:30:00
#SBATCH --no-requeue
#SBATCH --array=0-35

HOME_DIR=/gpfs/scratch/fortetenreiro
TEST_DIR=${HOME_DIR}/run/${SLURM_JOB_NAME}
OPTS=(R2_opt_a_0010 R2_opt_c_0010 R2_opt_f_0010 R6_a_0010 R6_c_0010 R6_f_0010 R2_opt_a_0020 R2_opt_c_0020 R2_opt_f_0020 R6_a_0020 R6_c_0020 R6_f_0020 R2_opt_a_0030 R2_opt_c_0030 R2_opt_f_0030 R6_a_0030 R6_c_0030 R6_f_0030 R2_opt_a_0040 R2_opt_c_0040 R2_opt_f_0040 R6_a_0040 R6_c_0040 R6_f_0040 R2_opt_a_0050 R2_opt_c_0050 R2_opt_f_0050 R6_a_0050 R6_c_0050 R6_f_0050 R2_opt_a_0100 R2_opt_c_0100 R2_opt_f_0100 R6_a_0100 R6_c_0100 R6_f_0100)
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