#include <petscvec.h>
#include <petscdevice_cuda.h>
int main(int argc, char **argv)
{
  Vec            x, y;
  PetscInt       n = 10, i;
  PetscScalar    *array_x, *array_y;
  PetscReal      norm;
  PetscCall(PetscInitialize(&argc, &argv, NULL, "Test PETSc + CUDA"));
  PetscCall(PetscOptionsGetInt(NULL, NULL, "-n", &n, NULL));
  /* Créer deux vecteurs sur GPU */
  PetscCall(VecCreate(PETSC_COMM_WORLD, &x));
  PetscCall(VecSetSizes(x, PETSC_DECIDE, n));
  PetscCall(VecSetFromOptions(x));   /* -vec_type cuda => vecteur GPU */
  PetscCall(VecDuplicate(x, &y));
  /* Remplir x avec 1.0 */
  PetscCall(VecSet(x, 1.0));
  /* y = 2 * x */
  PetscCall(VecScale(x, 2.0));
  PetscCall(VecCopy(x, y));
  /* Afficher le vecteur */
  PetscCall(VecView(x, PETSC_VIEWER_STDOUT_WORLD));
  /* Norme de y */
  PetscCall(VecNorm(y, NORM_2, &norm));
  PetscCall(PetscPrintf(PETSC_COMM_WORLD, "Norme L2 de y = %g (attendu: %g)\n",
                         (double)norm, (double)(2.0 * PetscSqrtReal((PetscReal)n))));
  /* Accès direct au pointeur GPU via thrust::device_vector */
  PetscCall(VecCUDAGetArray(x, &array_x));
  PetscCall(VecCUDAGetArray(y, &array_y));
  PetscCall(VecCUDARestoreArray(x, &array_x));
  PetscCall(VecCUDARestoreArray(y, &array_y));
  PetscCall(VecDestroy(&x));
  PetscCall(VecDestroy(&y));
  PetscCall(PetscFinalize());
  return 0;
}
