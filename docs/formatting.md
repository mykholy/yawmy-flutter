# Formatting maintenance

The branch-only maintenance workflow runs Dart's official formatter on tracked Dart files, checks the formatted sources, and pushes the style-only commit back to the same maintenance branch. It never writes to main. Remove this temporary workflow before merging and enable a read-only formatter gate in standard CI. Verify the final exact commit before merge.
