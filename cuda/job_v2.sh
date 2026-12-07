#!/bin/bash
#SBATCH --job-name=petsc
#SBATCH --output=petsc-%j.out-%N
#SBATCH --error=petsc-%j.err-%N
#SBATCH --partition=gpu
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
##SBATCH --gres=gpu:1
#SBATCH --gres=gpu:nvidia_h100_nvl_1g.12gb
#SBATCH --time=0-12:00:00
#SBATCH --no-requeue

HOME_DIR="/gpfs/scratch/fortetenreiro"
OUTPUT_FILE="${HOME_DIR}/run/petsc/file.out"
EXE="${HOME_DIR}/run/petsc/test_cuda"
EXE_ARGS="-n 10 -vec_type cuda"

module purge
module load physics/uhaina_env/02.07.2026
mpicc -o test_cuda test_cuda.c $(pkg-config --cflags --libs PETSc) -I${CUDAHOME}/include -I${PETSC_DIR}/include -I${PETSC_DIR}/include -L${PETSC_DIR}/${PETSC_ARCH}/lib -lpetsc -L${CUDAHOME}/lib64 -lcudart -lcublas -lcusparse -lm
srun --cpu-bind=cores,verbose --distribution=cyclic:cyclic --exact --verbose ${EXE} ${EXE_ARGS} > "${OUTPUT_FILE}" 2>&1

#mpicc -o test_cuda test_cuda.c $(pkg-config --cflags --libs PETSc) -I${CUDAHOME}/include -I${PETSC_DIR}/include -I${PETSC_DIR}/include -L${PETSC_DIR}/${PETSC_ARCH}/lib -lpetsc -L${CUDAHOME}/lib64 -lcudart -lcublas -lcusparse -lm
#mpicc -o test_gpu_long test_gpu_long.c $(pkg-config --cflags --libs PETSc) -I${CUDAHOME}/include -I${PETSC_DIR}/include -I${PETSC_DIR}/${PETSC_ARCH}/include -L${PETSC_DIR}/${PETSC_ARCH}/lib -lpetsc -L${CUDAHOME}/lib64 -lcudart -lcublas -lcusparse -lm
#./test_cuda -n 10 -vec_type cuda
#./test_gpu_long -n 5000000 -vec_type cuda -ksp_monitor
