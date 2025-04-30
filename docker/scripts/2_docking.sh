#!/bin/sh
set -e

# docking: (pdbid:str, batch_label:str) -> ()

[ $# != 2 ] && echo "usage: $0 pdbid batch_label" && exit 1

PDBID=$1
BATCH_LABEL=$2

# TODO: smart naming for ligands.pdbqt to avoid conflicts in shared storage,
# which may (???) be used for several docking workloads
vina --maps $PDBID.maps.fld --scoring ad4 --batch ${BATCH_LABEL}.pdbqt
