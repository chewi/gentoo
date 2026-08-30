# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit multilib toolchain-funcs

COMMIT="69460d80f177fb5d5f0a039f8cedef55b095daa8"
DESCRIPTION="Combination of qbsp, vis, light, bsp2prt, and bspinfo Quake mapping utilities"
HOMEPAGE="https://github.com/twolife/hmap2 https://hemebond.gitlab.io/darkplaces-www/other/"
SRC_URI="https://github.com/twolife/hmap2/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"

src_compile() {
	emake \
		CC="$(tc-getCC)" \
		CFLAGS="-pthread -Wall ${CFLAGS}" \
		LDFLAGS="-pthread -lm ${LDFLAGS}" \
		HMAP_EXE="${PN}$(get_exeext)" \
		"${PN}$(get_exeext)"
}

src_install() {
	dobin "${PN}$(get_exeext)"
	dodoc "${PN}readme.txt"
}
