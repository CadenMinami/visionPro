#!/bin/sh
# Downloads the sample 3D model the app shows by default.
# The model comes from Apple's AR Quick Look gallery and is not stored in this
# repository, because it is Apple's file to distribute, not ours.
# Run this once after cloning, from the repository root: ./Scripts/fetch-models.sh
set -e
mkdir -p Workbench/Resources/Models
curl --fail --location --silent --show-error \
  --output Workbench/Resources/Models/toy_biplane.usdz \
  https://developer.apple.com/quick-look-gallery/models/biplane/toy_biplane_realistic.usdz
echo "Saved Workbench/Resources/Models/toy_biplane.usdz"
