# Rare Hematopoietic Stem Cells resilient to infection-induced stress sense yet withstand inflammation

Single cell RNA sequencing analysis code for:

Georgiou C, Liu Q, Bruno F, Mai C, Tissot F, Fan X, Gonzalez-Anton S, Birch F,
Mukhopadhyay D, Kinston SJ, Chabra S, Sergi C, van Gastel N, Malanchi I,
Wilson NK, Duffy KR, Pospori C, Blagborough AM, Göttgens B, Luis TC, Lo Celso C.
*Rare Hematopoietic Stem Cells resilient to infection-induced stress sense yet
withstand inflammation.* **Blood**, 2026. DOI: [10.1182/blood.2025032368](https://doi.org/10.1182/blood.2025032368)

Preprint: bioRxiv, DOI [10.1101/2025.04.09.647965](https://doi.org/10.1101/2025.04.09.647965)

## Overview

This repository holds the single cell RNA sequencing analysis code for the paper
above. The experimental design, the infection model and the biological
conclusions are described in the paper, and this README covers only what the
code does.

CD48-negative haematopoietic stem cells were index sorted from control and
*Plasmodium berghei* infected mice. Each cell was assigned to a group
afterwards, using the biotin label intensity that index sorting recorded. The
analysis compares three groups.

| Group | Cells | Average genes per cell |
|---|---|---|
| Biotin-Hi Control | 58 | 7490 |
| Biotin-Hi Infected | 64 | 8067 |
| Biotin-Lo Infected | 43 | 8520 |
| Total | 165 | 8026 |

The code covers Figure 4, Figure 5A, and Supplemental Figure 5A and 5B. Panels
that come from flow cytometry are not in this repository, because they were
analysed and plotted in other software, as the paper describes.

## Data availability

Single cell transcriptomics data are deposited in the Gene Expression Omnibus
under accession [GSE297047](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE297047).

The UMAP coordinates that Figure 4C plots are provided as
`results/umap_coordinates_250303.csv`. Use that file rather than recomputing the
embedding, for the reason given under **Reproducibility** below.

## Repository structure

```
notebooks/
  01_quality_control.ipynb          raw counts to 175 cells
  02_biotin_groups.ipynb            index sorting values, Biotin groups, Figure 4A and 4B
  03_umap_cell_cycle.ipynb          normalisation, UMAP, cell cycle, Figure 4C and 4D
  04_differential_expression.ipynb  Figure 4F to 4H
  04b_dot_plots.ipynb               Figure 4E, Supplemental Figure 5B
  05_gene_scores.ipynb              Figure 4I right, Figure 5A, Supplemental Figure 5A
  06_metabolic_flux.ipynb           Figure 4I left
scripts/       steps that run outside the notebooks
data/          cell metadata, gene lists, and the results of the external steps
results/       tables that the notebooks write
figures/       figures that the notebooks write
envs/          the software environment
archive/       earlier working version of the code
work/          large intermediate objects, not tracked by git
```

`archive/Fig4_organised_v3.ipynb` is an earlier working version and does not run
from top to bottom. The numbered notebooks replace it.

## How to run

```
conda env create -f envs/analysis.yml
conda activate hsc-malaria

export HSC_COUNT_DIR=/path/to/counts          # holds fcounts/fcounts.txt
export HSC_FEATURE_TABLE=/path/to/feature.tsv # gene id, gene name, gene type

for n in notebooks/0*.ipynb; do
    jupyter nbconvert --to notebook --execute --inplace "$n"
done
```

Run 01 and then 02 first. Notebooks 03 to 06 only need the output of 02, and can
run in any order. All paths are relative to the repository root.

**1. Quality control.** Keeps 175 of 288 wells, with 55414 genes. The thresholds
are in the notebook.

**2. Biotin groups.** Removes 28310 genes with no counts, which leaves 27104.
Keeps the 173 cells that have a sorting gate label; two wells have none. The
Biotin-Hi or Biotin-Lo label comes from the sorting gate, and is then corrected
for the 9 cells whose gate contradicts their biotin intensity: 8 move to
Biotin-Lo and 1 moves to Biotin-Hi. They are listed in
`data/biotin_label_corrections.csv`.

**3. UMAP and cell cycle.** Removes the 8 Biotin-Lo Control cells, which leaves
the 165 cells that the paper reports, and 165 further genes with no counts, which
leaves 26939. Normalises with `smqpp.normalise_data`. Selects 2163 highly variable
genes with `smqpp.tech_var`, at `meanForFit=10` and without the ERCC spike-ins.
Scales, runs principal component analysis, builds the neighbourhood graph with 10
principal components and 10 neighbours, then runs UMAP and Leiden clustering at a
resolution of 0.6, all with `random_state=0`.

**4. Differential expression.** t-tests with `sc.tl.rank_genes_groups`.

**5. Gene scores.** `sc.tl.score_genes`, and the hscScore model.

**6. Metabolic flux.** scFEA, a likelihood ratio test, and Cohen's d.

## Panel map

| Panel | Notebook | What it shows |
|---|---|---|
| 4A | 02 | table of cell numbers and average genes per cell |
| 4B | 02 | violin plots of Biotin BV421 and EPCR PE from index sorting. The input table holds all 173 cells, and the plot shows the three groups |
| 4C | 03 | UMAP of the 165 cells |
| 4D | 03 | cell cycle phase proportions |
| 4E | 04b | dot plot of the top 20 genes per group, each group against the other two |
| 4F | 04 | volcano plot, Biotin-Hi Infected against Biotin-Hi Control |
| 4G | 04 | Gene Ontology bar plot, from the genes upregulated in 4F |
| 4H | 04 | volcano plot, Biotin-Hi Infected against Biotin-Lo Infected |
| 4I left | 06 | metabolic flux, glycolysis and TCA cycle |
| 4I right | 05 | OXPHOS gene score |
| 4J | not in this repository | MitoSOX Red flow cytometry |
| 5A | 05 | MHC Class II core enrichment gene score, 122 Biotin-Hi cells |
| S5A | 05 | HSC score and Repopulation score |
| S5B | 04b | dot plot of the top 50 genes per group |

## Statistical settings

These describe the tests that the analysis uses.

- Figure 4B, 4I right, 5A and S5A, the Wilcoxon rank sum test, through
  `geom_pwc` in `ggpubr`.
- Figure 4D, Fisher's exact test, two-sided, on a two by two table of cycling
  cells against non-cycling cells. Cycling means S plus G2M, and non-cycling
  means G0 and G1. The comparison is Biotin-Hi Infected against Biotin-Hi
  Control, and it gives an odds ratio of 1.76 and a p-value of 0.17.
- Figure 4F, a gene is called differentially expressed when the adjusted p-value
  is below 0.05 and the absolute log2 fold change is above 1.5.
- Figure 4H, the same rule with the adjusted p-value below 0.1.
- Figure 4I left, a likelihood ratio test on the flux of each metabolic module.
  The dashed lines mark a p-value of 0.05 and a Cohen's d of 0.15 in either
  direction. The labelled points are the TCA cycle modules beyond both
  thresholds. These p-values are not corrected for multiple testing, and no TCA
  cycle module has an adjusted p-value below 0.05.

## The cell set used for Figure 4I left

Figure 4I left uses all 173 cells that have a Biotin label, and not the 165 cells
of the other panels. The test compares 122 Biotin-Hi cells (58 control and 64
infected) with 51 Biotin-Lo cells (8 control and 43 infected). The input to scFEA
is the raw counts of its metabolic genes, without normalisation for sequencing
depth.

## Steps that run outside the notebooks

The results of these steps are in `data/`, so the notebooks run without them.

| Step | Script | Environment | Result |
|---|---|---|---|
| [hscScore](https://github.com/fionahamey/hscScore) model | `scripts/hscscore_calculate.py` | Python 3.6, scikit-learn 0.21.3 | `data/hscscore_result.csv` |
| [scFEA](https://github.com/changwn/scFEA) metabolic flux | `scripts/run_scfea.sh` | scFEA's own | `data/scfea/Flux.csv` |
| Likelihood ratio test on the flux modules | `scripts/lr_test_flux.R` | R 4.0.5, Seurat 4.1.1 | `data/scfea/LR_test_SLAM_metab_HI_vs_LO.csv` |
| Gene Ontology enrichment | [Enrichr](https://maayanlab.cloud/Enrichr/) website | | `data/enrichr_GO_BP_2025_HI_vs_HC_up.txt` |

`scripts/make_cell_metadata.py` records how `data/cell_metadata.csv` was derived
from the internal sample sheets. It does not need to be run again.

## Gene sets used

The table gives the gene list that each score reads, and the function that
computes it. The paper cites the original publications for these lists.

| Score | Gene list | Function |
|---|---|---|
| Cell cycle | `data/gene_lists/cell_cycle_genes_mouse.txt` | `sc.tl.score_genes_cell_cycle` |
| Repopulation score | `data/gene_lists/repopulation_signature.txt` | `sc.tl.score_genes` |
| OXPHOS score | `data/gene_lists/GOBP_OXIDATIVE_PHOSPHORYLATION_mouse.txt`, Molecular Signatures Database. 128 of the 148 genes are in the 165 cell object | `sc.tl.score_genes` |
| MHC Class II score | Cd74, H2-Aa, H2-Eb1, H2-Ab1, Ctss, Tubb1 | `sc.tl.score_genes` |
| HSC score | not a gene set score. The hscScore model reads the genes in `data/gene_lists/hscscore_model_genes.txt` | `scripts/hscscore_calculate.py` |

The HSC score and the Repopulation score are computed on all 173 cells. The
plots show the three groups, because the plotting code sets the group levels and
leaves out the Biotin-Lo Control cells. The MHC Class II score is computed in the
122 Biotin-Hi cells, after normalisation of all 173 cells together.

## Reproducibility

A UMAP embedding does not reproduce exactly across software versions, even with
a fixed random seed. For that reason the coordinates are provided as a file, and
Figure 4C is drawn from the file rather than from a fresh computation. scFEA
trains a neural network, so its flux table is provided for the same reason.

With the versions in `envs/analysis.yml`, the seven notebooks run from the raw counts
and reproduce the result tables of the original analysis: the same cells, groups
and variable genes, the same UMAP coordinates, and the same differential
expression, gene score and flux statistics. The hscScore step and the likelihood
ratio test were checked separately. scFEA was not run again.

The notebooks run under Python 3.11, and the R code runs inside them through
`rpy2` and the `%%R` cell magic. The versions are in `envs/analysis.yml`.

## Contact

For questions about the single cell analysis code, contact Qi Liu, Cambridge Stem Cell Institute, University of Cambridge, lq2021cambridge@gmail.com.

For questions about the study, contact Cristina Lo Celso, Imperial College
London, c.lo-celso@imperial.ac.uk.
