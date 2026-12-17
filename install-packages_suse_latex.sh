#!/usr/bin/env bash

		set -euo pipefail

		zypper  install  -y git make cmake python313-pip texlive-beamer \
		texlive-dvips \
		texlive-amscls \
		texlive-amsaddr \
		texlive-amsfonts \
		texlive-amscdx \
		texlive-amslatex-primer \
		texlive-amsmath \
		texlive-amsrefs \
		texlive-amstex \
		texlive-xypic \
		texlive-bibtex \
		texlive-imakeidx \
		texlive-makeindex \
		texlive-latex-uni8 \
		texlive-ginpenc \
		texlive-german \
		texlive-hyperxmp \
		texlive-fancyhdr \
		ghostscript vim less dia && \
		python3 -m pip install --no-cache-dir --prefix=/usr wiki2beamer && \
		sync

		RC=$?
		echo "DONE installing packages"
		echo "return code: ${RC}"

		if [ ${RC} -eq 0 ]; then
				echo "SUCCESSfully installed packages."
		else
				echo "ERROR installing packages."
		fi


		exit ${RC}



