#!/bin/bash
source /gpfs/home/fortetenreiro/scratch/run/mod1.sh

sbatch scripts/R_a.sh
sbatch scripts/R_b.sh
sbatch scripts/R_c.sh
sbatch scripts/R_d.sh