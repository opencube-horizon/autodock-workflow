#!/bin/sh
set -e

[ $# != 1 ] && echo "usage: $0 pdbid" && exit 1

PDBID=$(echo $1 | tr '[:upper:]' '[:lower:]')
RECEPTOR_PDB=${PDBID}.pdb

# 1- Retrieve protein, and convert it to PDBQT
wget https://files.rcsb.org/download/${PDBID}.pdb -O $RECEPTOR_PDB

grep '^HETATM' $RECEPTOR_PDB > ${PDBID}_orig_ligand.pdb

# only keep the longest chain (-r)
obabel $RECEPTOR_PDB -o pdb -O ${PDBID}_receptor.pdb -r

# prepare receptor
# {pdbid}.pdb -> ({pdbid}.pdbqt, {pdbid}.gpf, ...)
mk_prepare_receptor.py -i ${PDBID}_receptor.pdb -o $PDBID -p -v -g \
	--box_enveloping ${PDBID}_orig_ligand.pdb --padding 5 \
	--default_altloc A -a

# add Ca atom type to the .gpf
grep 'ligand_types.*Ca' $PDBID.gpf || \
	sed -i "/^ligand_types/ s/$/ Ca/" "$PDBID.gpf" && \
	sed -i "/^elecmap/ s/^/map ${PDBID}.Ca.map\n/" "$PDBID.gpf"

# 3- Perform autogrid
autogrid4 -p $PDBID.gpf
