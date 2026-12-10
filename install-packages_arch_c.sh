#!/usr/bin/env bash

set -euo pipefail

pacman -S --noconfirm --needed \
	git \
	gcc \
	make \
	cmake \
	automake \
	autoconf \
	vim \
	less \
	python

echo "successfully installed packages."
