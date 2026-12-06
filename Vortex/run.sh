#!/bin/bash
source /gpfs/home/fortetenreiro/scratch/run/mod1.sh

for n in 016 032 064 128 256 512; do
    for r in {1..10}; do
        jid=$(sbatch --parsable ${jid:+--dependency=afterany:$jid} scripts/scalab/job$n.sh)
    done
done