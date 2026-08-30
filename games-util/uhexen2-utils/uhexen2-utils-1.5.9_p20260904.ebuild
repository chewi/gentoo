# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit multilib toolchain-funcs

COMMIT="475c048b1c8b0806b8585f5cd2715f3ad60bf393"
MY_PN="${PN%-utils}"

DESCRIPTION="Utilities from the Quake-based uHexen2 engine"
HOMEPAGE="https://sourceforge.net/projects/uhexen2/"
SRC_URI="https://github.com/sezero/uhexen2/archive/${COMMIT}.tar.gz -> ${MY_PN}-${PV}.tar.gz"
S="${WORKDIR}/${MY_PN}-${COMMIT}"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=(
	"${FILESDIR}"/${PN}-quake1.patch
)

mymake() {
	emake "${@}" \
		CC="$(tc-getCC)" \
		LDFLAGS="${LDFLAGS}"
}

src_compile() {
	mymake -C utils/pak
	mymake -C utils/jsh2color
	mymake -C utils/jsh2color GAME=quake1
}

src_install() {
	dobin \
		utils/pak/{paklist,pakx}$(get_exeext) \
		utils/jsh2color/{jsh2colour,jscolour}$(get_exeext)

	newdoc utils/jsh2color/README jsh2colour.txt
}
