#!/usr/bin/env bash
set -euo pipefail

pacman -S --noconfirm --needed \
	git \
	make \
	cmake \
	less \
	ghostscript \
	texlive-latex \
	texlive-latexextra \
	python-build \
	python-installer \
	base-devel \
	sudo

useradd --create-home --shell /bin/bash aur-builder
printf 'aur-builder ALL=(root) NOPASSWD: ALL\n' > /etc/sudoers.d/aur-builder
chmod 0440 /etc/sudoers.d/aur-builder

runuser -u aur-builder -- bash -c '
	git clone https://aur.archlinux.org/yay.git /tmp/yay &&
	cd /tmp/yay &&
	makepkg --syncdeps --rmdeps --install --noconfirm
'
runuser -u aur-builder -- yay --sync --needed --noconfirm wiki2beamer
rm -f /etc/sudoers.d/aur-builder


echo "successfully installed packages."

