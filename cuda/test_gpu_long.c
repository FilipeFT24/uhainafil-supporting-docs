#include <petscksp.h>
int main(int argc, char **argv)
{
  KSP            ksp;
  PC             pc;
  Mat            A;
  Vec            x, b;
  PetscInt       n = 5000000, i, its;
  PetscReal      norm;
  PetscCall(PetscInitialize(&argc, &argv, NULL, "Test GPU longue durée"));
  PetscCall(PetscOptionsGetInt(NULL, NULL, "-n", &n, NULL));
  /* --- Vecteurs sur GPU --- */
  PetscCall(VecCreate(PETSC_COMM_WORLD, &x));
  PetscCall(VecSetSizes(x, PETSC_DECIDE, n));
  PetscCall(VecSetFromOptions(x));
  PetscCall(VecDuplicate(x, &b));
  /* --- Matrice Laplacien 1D (tridiagonale) en CPU --- */
  PetscCall(MatCreate(PETSC_COMM_WORLD, &A));
  PetscCall(MatSetSizes(A, PETSC_DECIDE, PETSC_DECIDE, n, n));
  PetscCall(MatSetType(A, MATMPIAIJ));
  PetscCall(MatSeqAIJSetPreallocation(A, 3, NULL));
  PetscCall(MatMPIAIJSetPreallocation(A, 3, NULL, 0, NULL));
  for (i = 0; i < n; i++) {
    PetscScalar v_diag = 2.0, v_off = -1.0;
    PetscCall(MatSetValue(A, i, i, v_diag, INSERT_VALUES));
    if (i > 0)   PetscCall(MatSetValue(A, i, i-1, v_off, INSERT_VALUES));
    if (i < n-1) PetscCall(MatSetValue(A, i, i+1, v_off, INSERT_VALUES));
  }
  PetscCall(MatAssemblyBegin(A, MAT_FINAL_ASSEMBLY));
  PetscCall(MatAssemblyEnd(A, MAT_FINAL_ASSEMBLY));
  /* --- Convertir vers GPU après assemblage --- */
  PetscCall(MatConvert(A, MATAIJCUSPARSE, MAT_INPLACE_MATRIX, &A));
  /* --- b = 1.0, x = 0 --- */
  PetscCall(VecSet(b, 1.0));
  PetscCall(VecSet(x, 0.0));
  /* --- KSP : CG + sans préconditionneur (force les itérations GPU) --- */
  PetscCall(KSPCreate(PETSC_COMM_WORLD, &ksp));
  PetscCall(KSPSetOperators(ksp, A, A));
  PetscCall(KSPGetPC(ksp, &pc));
  PetscCall(PCSetType(pc, PCNONE));
  PetscCall(KSPSetType(ksp, KSPCG));
  PetscCall(KSPSetTolerances(ksp, 1e-10, PETSC_DEFAULT, PETSC_DEFAULT, 10000));
  PetscCall(KSPSetFromOptions(ksp));
  /* --- Résoudre 5 fois pour maintenir le GPU actif --- */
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
