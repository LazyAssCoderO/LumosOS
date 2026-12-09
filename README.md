# LumosOS build kit

## Get the ISO without a Linux machine
1. Create a new GitHub repository and upload everything in this folder (build.sh, flashcards/, .github/) to its root.
2. Open the Actions tab, choose "Build LumosOS ISO", and click Run workflow.
3. When it finishes (about 30-60 minutes), open Releases and copy the link of lumosos.iso.
4. Paste that link into ISO_URL in the website, and the Download button turns on.

## Build on your own Debian/Ubuntu machine
sudo ./build.sh   (creates lumosos.iso, needs about 10 GB free)

## Flash
Use balenaEtcher, or Rufus in DD mode, with a USB stick of 4 GB or more.
