"""Predict the HSC score with the hscScore model (Hamey and Göttgens, 2019).

Needs scikit-learn 0.21.3, because the published model is a pickle from the
0.21 series. Get hscScore_model.pkl from https://github.com/fionahamey/hscScore

usage: python hscscore_calculate.py INPUT.csv MODEL.pkl OUTPUT.csv
"""
import pickle
import sys

import numpy as np
import pandas as pd

input_csv, model_pkl, output_csv = sys.argv[1:4]

with open(model_pkl, "rb") as handle:
    model = pickle.load(handle)

expression = pd.read_csv(input_csv, header=0, index_col=0)
scores = model.predict(np.array(expression))
pd.DataFrame(scores, index=expression.index).to_csv(output_csv, index=True)
