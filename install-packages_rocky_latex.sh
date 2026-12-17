#!/usr/bin/env bash
		set -euo pipefail



# Install packages:
# Note: this uses the legacy fedora 38 RPM for wiki2beamer.

	dnf --refresh upgrade -y && \
	dnf group install -y "Development Tools" && \
	dnf install -y \
	ghostscript \
	texlive \
	texlive-beamer \
	texlive-amscls \
	texlive-amsmath \
	texlive-amsfonts \
	texlive-bibtex \
	texlive-makeindex \
	texlive-metafont \
	texlive-cm-super \
	texlive-dvips \
	texlive-bibtex\
	texlive-makeindex \
	texlive-fancyhdr \
	texlive-cm \
	texlive-metafont\
	texlive-ec \
	texlive-cm-super && \
	dnf clean all && \
	echo "DONE dnf install and clean. now syncing." && \

	dnf -y install "https://kojipkgs.fedoraproject.org//packages/wiki2beamer/0.10.0/9.fc38/noarch/wiki2beamer-0.10.0-9.fc38.noarch.rpm" && \
	sync

	RC=$?


		if [ ${RC} -eq 0 ]; then
				echo "SUCCESSfully installed packages."
		else
				echo "ERROR installing packages."
		fi

		exit ${RC}

