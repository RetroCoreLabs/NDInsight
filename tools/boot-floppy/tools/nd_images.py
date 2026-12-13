#!/usr/bin/env python3
"""Find the ND image folder: the collection of floppy images, disc images and
extracted files that these scripts read. It is not part of the repository.

Say where it is in one of two ways:
    1. pass it to the script as --images FOLDER
    2. set the environment variable ND_IMAGES to it

There is no default. Without either, the script stops and says so.

The scripts write file names RELATIVE to this folder (for example S/VSXL1.IMG),
so their output is the same on every machine.
"""
import os
import sys


def image_root(argument=None):
    """Return the image folder, or stop with a clear message."""
    root = argument or os.environ.get('ND_IMAGES')
    if not root:
        sys.exit('No ND image folder given. Pass --images FOLDER, or set the '
                 'environment variable ND_IMAGES to the folder that holds the '
                 'ND floppy and disc images.')
    if not os.path.isdir(root):
        sys.exit(f'The ND image folder does not exist: {root}')
    return root


def image_file(root, relative):
    """Return the full path of one file in the image folder, or stop."""
    path = os.path.join(root, *relative.split('/'))
    if not os.path.isfile(path):
        sys.exit(f'Not found in the ND image folder: {relative} (looked for {path})')
    return path
