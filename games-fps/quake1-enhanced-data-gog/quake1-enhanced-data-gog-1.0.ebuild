# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

DESCRIPTION="Data files for the enhanced 2021 release of Quake 1 from gog.com"
HOMEPAGE="https://www.gog.com/en/game/quake_the_offering"
SRC_URI="setup_quake_enhanced_${PV}_(60828).exe"
S="${WORKDIR}"

LICENSE="GOG-EULA"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+cdda"
RESTRICT="bindist fetch"

BDEPEND="app-arch/innoextract"

pkg_nofetch() {
	einfo "Please buy and download ${SRC_URI} from:"
	einfo "  ${HOMEPAGE}"
	einfo "and move it to your distfiles directory."
}

src_unpack() {
	innoextract --extract "${DISTDIR}/${A}" || die
}

src_prepare() {
	default

	if ! use cdda; then
		rm -rv */music/ || die
	fi
}

src_install() {
	insinto /usr/share/quake1-enhanced
	# The movies are uninteresting and not used by the Ironwail engine.
	doins -r QuakeEX.kpf ctf/ dopa/ hipnotic/ id1/ mg1/ rogue/
}
