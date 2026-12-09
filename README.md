# LumosOS build kit

## Get the ISO (no Linux machine needed)
1. Upload everything in this folder (build.sh, flashcards/, .github/) to the root of a GitHub repository.
2. Actions tab > "Build LumosOS ISO" > Run workflow. Leave "Enable the fade-in boot animation" OFF for the first run.
3. When it finishes (30-60 min), the ISO is under Releases, and the run page has a "boot-screenshots" file showing the ISO starting in a test machine.
4. Once it boots fine in your VM, run the workflow again with the animation switched ON.

## VM settings
4 GB RAM or more, 2 CPUs, 128 MB video memory. VirtualBox: graphics controller VMSVGA.

## Flash
balenaEtcher, or Rufus in DD mode, USB stick of 4 GB or more.
