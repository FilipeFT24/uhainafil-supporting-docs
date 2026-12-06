#SBATCH --job-name=Vortex
#SBATCH --output=Vortex-%A_%a-%N.out
#SBATCH --error=Vortex-%A_%a-%N.err
#SBATCH --partition=thin
#SBATCH --nodelist=hpc-thin[01-04]
#SBATCH --nodes=4
#SBATCH --ntasks=512
#SBATCH --cpus-per-task=1
#SBATCH --time=0-01:00:00
#SBATCH --no-requeue
#SBATCH --array=0-11

HOME_DIR="/gpfs/scratch/fortetenreiro"
TEST_DIR="${HOME_DIR}/run/${SLURM_JOB_NAME}"
OPTS1=("0500by0500" "0708by0708" "1000by1000" "2000by2000")
OPTS2=("P1" "P2" "P3")
MESH="${OPTS1[$((SLURM_ARRAY_TASK_ID/${#OPTS2[@]}))]}"
CASE="${OPTS2[$((SLURM_ARRAY_TASK_ID%${#OPTS2[@]}))]}"
NTASKS=$((1000+SLURM_NTASKS))
NTASKS="${NTASKS:1}"
OPT="${MESH}/${CASE}/scalab_${MESH}_${CASE}_${NTASKS}"
OUTPUT_FILE="${TEST_DIR}/${MESH}/${CASE}/${MESH}_${CASE}_${NTASKS}_${SLURM_ARRAY_JOB_ID}.out"
EXE="/gpfs/scratch/fortetenreiro/uhainafil/build/Release/src/uhaina/Uhaina"
EXE_ARGS="-i ${TEST_DIR}/xml/scalab/${OPT}.xml"

export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export SCOTCH_PTHREAD_NUMBER=1
export SCOTCH_THREAD_NUMBER=1
export OMPI_MCA_coll_hcoll_enable=0
export UCX_RCACHE_ENABLE=n
export PAMPA_OVLP_NOGT=0

rm -f "${TEST_DIR}/visu/${OPT}"/*.{h5,loc,mem,report,xmf}
rm -f "${TEST_DIR}/restart/${OPT}"/*.{root,pampa,post}
srun --mpi=pmix_v5 --cpu-bind=cores,verbose --distribution=cyclic:cyclic --exact --verbose ${EXE} ${EXE_ARGS} > "${OUTPUT_FILE}" 2>&1