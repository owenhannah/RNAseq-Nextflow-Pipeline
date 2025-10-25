#!/usr/bin/env python

import argparse
import pandas as pd
import os

# --- Argument parsing ---
parser = argparse.ArgumentParser(description="Concatenate VERSE exon count files into one matrix")
parser.add_argument(
    "-i", "--input", 
    help="List of VERSE output exon count files", 
    dest="input", 
    required=True, 
    nargs='+'
)
parser.add_argument(
    "-o", "--output", 
    help="Output file name for combined counts matrix", 
    dest="output", 
    required=True
)
args = parser.parse_args()

# --- Read and merge all VERSE files ---
dfs = []
for f in args.input:
    # Extract sample name safely (everything before .exon.txt)
    sample_name = os.path.basename(f).replace(".exon.txt", "")
    df = pd.read_csv(f, sep='\t', header=None, names=['gene', sample_name], index_col='gene')
    dfs.append(df)

# Merge on gene column
concat = pd.concat(dfs, axis=1, join='outer')

# --- Write final matrix ---
concat.to_csv(args.output, sep='\t')