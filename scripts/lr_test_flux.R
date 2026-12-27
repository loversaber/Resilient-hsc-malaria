###############################################
# Likelihood ratio test on scFEA flux, Biotin-Hi against Biotin-Lo.
# usage: Rscript scripts/lr_test_flux.R FLUX.csv METADATA.csv OUTDIR/
# Uses Seurat 4 (FindMarkers, test.use = "LR").
options(warn=-1)
library(Seurat)

###############################################
# params
args = commandArgs(trailingOnly = TRUE)
input_flux = args[1]
input_metadata = args[2]
outdir = args[3]
test_condition = "HI"
ctrl_condition = "LO"
outname_prefix = "LR_test"

###############################################
# Load data
print("!Input Flux file:")
flux = read.csv(input_flux,row.names=1)
df = as.data.frame(t(flux))
width = apply(df,1,function(x){max(x)-min(x)})
df.filt = df[which(width>=1e-6),]
print("!Input metadata:")
cell_meta = read.csv(input_metadata,row.names=1)

###############################################
# Create object
obj = CreateSeuratObject(counts = df.filt, meta.data = cell_meta)

Idents(obj) = 'celltype'
for (ct in setdiff(unique(obj$celltype),"Unassigned")){
  obj.tmp = subset(obj, idents = ct)
  
  Idents(obj.tmp)='Condition'
  
  # LR test
  if (length(unique(obj$dataset))==1){
    markers = FindMarkers(obj.tmp, ident.1=test_condition, ident.2=ctrl_condition,
                          test.use = "LR",
                          min.cells.group = 1,
                          min.cells.feature = 1,
                          min.pct = 0,
                          logfc.threshold = 0)
  } else {
    markers = FindMarkers(obj.tmp, ident.1=test_condition, ident.2=ctrl_condition,
                          test.use = "LR",
                          min.cells.group = 1,
                          min.cells.feature = 1,
                          min.pct = 0,
                          logfc.threshold = 0,
                          latent.vars = "dataset")
  }
  
  markers$avg_log2FC = NULL
  markers$pct.1 = NULL
  markers$pct.2 = NULL
  
  write.table(markers,paste0(outdir,outname_prefix,"_",ct,"_metab_",test_condition,"_vs_",ctrl_condition,".csv"),sep=",",quote=F,row.names=T,col.names=NA)
  
}

cat("Analysis completed\n")
