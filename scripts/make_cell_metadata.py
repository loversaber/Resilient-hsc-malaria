"""Build data/cell_metadata.csv and data/biotin_label_corrections.csv.

Run once by the authors from the internal lab tables; the two output files are
in the repository, so nobody else needs to run this. It keeps only the columns
that the analysis uses.

usage: python make_cell_metadata.py METATABLE.csv INDEX_SORT_TABLE.csv EXCLUDED.csv OUTDIR
"""
import sys
import pandas as pd

metatable, index_table, reviewed, outdir = sys.argv[1:5]

meta = pd.read_csv(metatable, index_col=0)
index_sort = pd.read_csv(index_table, index_col=0).set_index("sample_id")

out = pd.DataFrame({
    "plate": meta["Plate_number"],
    "well": meta["Position_in_96_well_plate_sorted"],
    "condition": meta["Condition"],
    "biotin_gate": meta["Biotin"],
})
out["Biotin BV421 DAPI-A"] = index_sort["P7 Biotin BV421 DAPI-A Median"].reindex(out.index)
out["EPCR PE PE-A"] = index_sort["P7 EPCR PE PE-A Median"].reindex(out.index)
out.index.name = "sample_id"
out.to_csv(f"{outdir}/cell_metadata.csv")

# The first nine reviewed cells have a sorting gate that contradicts their
# biotin intensity. The last two have no gate label and are dropped instead.
r = pd.read_csv(reviewed, index_col=0).head(9)
corr = pd.DataFrame({
    "biotin_gate": r["Biotin_CLC"],
    "biotin_corrected": r["Biotin_CLC"].map({"HI": "LO", "LO": "HI"}),
    "biotin_value": r["biotin value"],
})
corr.index.name = "sample_id"
corr.to_csv(f"{outdir}/biotin_label_corrections.csv")
