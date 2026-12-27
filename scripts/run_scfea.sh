#!/bin/bash
# Estimate metabolic flux with scFEA (https://github.com/changwn/scFEA).
# On a Slurm cluster:  sbatch -A <account> -p <partition> -n 5 --time 12:00:00 scripts/run_scfea.sh
# usage: SCFEA_DIR=/path/to/scFEA bash scripts/run_scfea.sh   (inside the scFEA environment)
#
# scFEA trains a neural network, so a new run gives slightly different values.
# The flux table behind Figure 4I is data/scfea/Flux.csv; this writes to work/.
set -euo pipefail
: "${SCFEA_DIR:?set SCFEA_DIR to the scFEA checkout}"

input_dir="$PWD/work"
out_dir="$PWD/work/scfea_output"
mkdir -p "$out_dir"

python "$SCFEA_DIR/src/scFEA.py" \
    --data_dir "$SCFEA_DIR/data" \
    --input_dir "$input_dir" \
    --test_file scfea_input_173cells.csv \
    --res_dir "$out_dir" \
    --moduleGene_file module_gene_complete_mouse_m168.csv \
    --stoichiometry_matrix cmMat_complete_mouse_c70_m168.csv \
    --sc_imputation True \
    --output_flux_file "$out_dir/Flux.csv" \
    --output_balance_file "$out_dir/Metabolome_balance.csv"
