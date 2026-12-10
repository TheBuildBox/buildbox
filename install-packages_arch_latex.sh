#!/usr/bin/env bash
set -euo pipefail

pacman -S --noconfirm --needed \
	git \
	make \
	cmake \
	less \
	ghostscript \
	texlive-latex \
	texlive-latexextra

echo "successfully installed packages."

