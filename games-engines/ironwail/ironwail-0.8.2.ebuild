# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake desktop prefix xdg

DESCRIPTION="QuakeSpasm fork with a focus on performance over compatibility"
HOMEPAGE="https://github.com/andrei-drexler/ironwail"
SRC_URI="https://github.com/andrei-drexler/ironwail/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"
IUSE=""
#RESTRICT="!test? ( test )"

RDEPEND="
"
DEPEND="
	${RDEPEND}
"

PATCHES=(
	"${FILESDIR}"/${PN}-0.8.2-alpha.patch
	"${FILESDIR}"/${PN}-0.8.2-paths.patch
)

src_prepare() {
	cmake_src_prepare
	hprefixify Quake/sys_sdl_unix.c
}

src_configure() {
	local mycmakeargs=(
		-DCMAKE_DISABLE_FIND_PACKAGE_opusfile=yes
	)
	cmake_src_configure
}

src_compile() {
	cmake_src_compile
	emake -C Misc/pak
}

src_install() {
	dobin "${BUILD_DIR}"/${PN}
	insinto /usr/share/${PN}
	doins Misc/pak/${PN}.pak

	dodoc README.md Quakespasm{,-Music}.txt
	docinto html
	dodoc Quakespasm.html

	newicon -s 512 Misc/QuakeSpasm_512.png QuakeSpasm.png
	make_desktop_entry --eapi9 ${PN} -n Ironwail -i QuakeSpasm
}
