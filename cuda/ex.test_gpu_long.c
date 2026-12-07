#include <petscksp.h>
int main(int argc, char **argv)
{
  KSP            ksp;
  Mat            A;
  Vec            x, b;
  PetscInt       n = 5000000, i, its;
  PetscReal      norm;
  PC             pc;
  PetscCall(PetscInitialize(&argc, &argv, NULL, "Test GPU longue durée"));
  PetscCall(PetscOptionsGetInt(NULL, NULL, "-n", &n, NULL));
  /* Vecteurs sur GPU */
  PetscCall(VecCreate(PETSC_COMM_WORLD, &x));
  PetscCall(VecSetSizes(x, PETSC_DECIDE, n));
  PetscCall(VecSetFromOptions(x));
  PetscCall(VecDuplicate(x, &b));
  /* Matrice : laisser MatSetFromOptions gérer le type (cuda/aijcusparse) */
  PetscCall(MatCreate(PETSC_COMM_WORLD, &A));
  PetscCall(MatSetSizes(A, PETSC_DECIDE, PETSC_DECIDE, n, n));
  PetscCall(MatSetFromOptions(A));
  PetscCall(MatSeqAIJSetPreallocation(A, 1, NULL));
  PetscCall(MatMPIAIJSetPreallocation(A, 1, NULL, 0, NULL));
  /* A = diag(1, 2, 3, ..., n) */
  for (i = 0; i < n; i++) {
    PetscScalar val = (PetscScalar)(i + 1);
    PetscCall(MatSetValue(A, i, i, val, INSERT_VALUES));
  }
  PetscCall(MatAssemblyBegin(A, MAT_FINAL_ASSEMBLY));
  PetscCall(MatAssemblyEnd(A, MAT_FINAL_ASSEMBLY));
  /* b = 1.0 */
  PetscCall(VecSet(b, 1.0));
  /* x = 0 */
  PetscCall(VecSet(x, 0.0));
  /* KSP : GMRES + Jacobi */
  PetscCall(KSPCreate(PETSC_COMM_WORLD, &ksp));
  PetscCall(KSPSetOperators(ksp, A, A));
  PetscCall(KSPGetPC(ksp, &pc));
  PetscCall(PCSetType(pc, PCJACOBI));
  PetscCall(KSPSetType(ksp, KSPGMRES));
  PetscCall(KSPSetTolerances(ksp, 1e-10, 1e-12, 1e-12, 1000));
  PetscCall(KSPSetFromOptions(ksp));
  /* Résoudre 5 fois pour maintenir le GPU actif */
  for (i = 0; i < 5; i++) {
    PetscCall(VecSet(x, 0.0));
    PetscCall(KSPSolve(ksp, b, x));
    PetscCall(KSPGetIterationNumber(ksp, &its));
    PetscCall(VecNorm(x, NORM_2, &norm));
    PetscCall(PetscPrintf(PETSC_COMM_WORLD,
      "Itération %d : norme L2 de x = %g (KSP itérations: %d)\n",
      (int)i, (double)norm, (int)its));
  }
  PetscCall(KSPDestroy(&ksp));
  PetscCall(MatDestroy(&A));
  PetscCall(VecDestroy(&x));
  PetscCall(VecDestroy(&b));
  PetscCall(PetscFinalize());
  return 0;
}
