#!/usr/bin/env python3
"""Make a directory with lower-case copies of the headers of the given
directories (the DOS sources #include <portab.h> for PORTAB.H)."""
import os, sys, shutil
out = sys.argv[1]
os.makedirs(out, exist_ok=True)
for d in sys.argv[2:]:
    for n in os.listdir(d):
        if n.lower().endswith('.h'):
            shutil.copyfile(os.path.join(d, n), os.path.join(out, n.lower()))
