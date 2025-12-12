#!/bin/sh
set -ex

# prepare_ligands: (pdbid:str, batch_label:str) -> ()

[ $# != 2 ] && echo "usage: $0 pdbid batch_label" && exit 1

PDBID=$1
BATCH_LABEL=$2

# Convert SDF to PDBQT
obabel ${BATCH_LABEL}.sdf -O ${BATCH_LABEL}.pdbqt

vina_split --input ${BATCH_LABEL}.pdbqt --ligand ${BATCH_LABEL}_
