#!/bin/bash
source /gpfs/home/fortetenreiro/scratch/run/mod1.sh

sbatch scripts/job_00X0.sh
sbatch scripts/job_0100.sh
sbatch scripts/job_1000.sh