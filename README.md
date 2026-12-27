# Resilient HSCs in malaria: scRNA-seq analysis

Code for the single-cell RNA-seq figures in:

> Georgiou C, Liu Q, Bruno F, et al. *Rare Hematopoietic Stem Cells resilient to
> infection-induced stress sense yet withstand inflammation.* **Blood**, 2026.
> [10.1182/blood.2025032368](https://doi.org/10.1182/blood.2025032368)

Raw data: GEO [GSE297047](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE297047).
Methods are described in the paper and its supplement.

## Notebooks

| Notebook | Content | Figures |
|---|---|---|
| `01_quality_control` | 288 wells to 175 cells | |
| `02_biotin_groups` | Biotin-Hi and Biotin-Lo labels, index sorting values | 4A, 4B |
| `03_umap_cell_cycle` | normalisation, UMAP, cell cycle | 4C, 4D |
| `04_differential_expression` | volcano plots, Gene Ontology | 4F, 4G, 4H |
| `04b_dot_plots` | top genes per group | 4E, S5B |
| `05_gene_scores` | OXPHOS, MHC class II, HSC and repopulation scores | 4I right, 5A, S5A |
| `06_metabolic_flux` | scFEA flux, glycolysis and TCA cycle | 4I left |

Inputs are in `data/`, output tables in `results/` and plots in `figures/`.
`archive/` holds an earlier version of the code.

## How to run

You need git and conda (or mamba).

**1. Get the code and install the environment**

```
git clone https://github.com/loversaber/Resilient-hsc-malaria.git
cd Resilient-hsc-malaria
conda env create -f envs/analysis.yml
conda activate hsc-malaria
```

**2. Download the counts from GEO** (7 MB)

```
mkdir -p work/counts/fcounts
curl -L https://ftp.ncbi.nlm.nih.gov/geo/series/GSE297nnn/GSE297047/suppl/GSE297047_fcounts.txt.gz \
    | gunzip > work/counts/fcounts/fcounts.txt
cp data/fcounts.txt.summary work/counts/fcounts/
```

**3. Run the notebooks in order**

```
for n in notebooks/0*.ipynb; do
    jupyter nbconvert --to notebook --execute --inplace "$n"
done
```

Notebooks 03 to 06 only need the output of 01 and 02.

Three steps run outside the notebooks, and their results are already in `data/`:
hscScore (`scripts/hscscore_calculate.py`), scFEA and its likelihood ratio test
(`scripts/run_scfea.sh`, `scripts/lr_test_flux.R`), and Gene Ontology enrichment on
the [Enrichr](https://maayanlab.cloud/Enrichr/) website.

## Notes

- UMAP and scFEA can change between software versions or runs, so the published UMAP
  coordinates and flux values are provided and used for the figures.
- Figure 4I left uses all 173 labelled cells: 122 Biotin-Hi (58 control, 64 infected)
  and 51 Biotin-Lo (8 control, 43 infected). scFEA was given raw counts, and the
  p-values in the plot are not corrected for multiple testing.

## Contact

Code: Qi Liu, Cambridge Stem Cell Institute, lq2021cambridge@gmail.com  
Study: Cristina Lo Celso, Imperial College London, c.lo-celso@imperial.ac.uk
