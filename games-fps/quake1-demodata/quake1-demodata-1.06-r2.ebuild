# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit multiprocessing

DESCRIPTION="Shareware (demo) data for Quake 1, also used by the full game"
HOMEPAGE="https://bethesda.net/en/game/quake"
SRC_URI="https://github.com/Jason2Brownlee/QuakeOfficialArchive/raw/refs/heads/main/bin/quake${PV//.}.zip"
S="${WORKDIR}"

LICENSE="quake1-demodata" # See LICINFO.TXT and SLICNSE.TXT
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="+lit +vis"

BDEPEND="
	app-arch/libarchive
	lit? (
		games-util/uhexen2-utils
	)
	vis? (
		games-util/hmap2
		games-util/uhexen2-utils
		games-util/vispatch
	)
"

RDEPEND="!=games-fps/quake1-data-2.40*"

src_unpack() {
	bsdtar -Oxf "${DISTDIR}/${A}" | bsdtar -xv ID1/PAK0.PAK || die
}

src_compile() {
	cd ID1 || die

	if use lit || use vis; then
		pakx PAK0.PAK maps/ || die
	fi

	local map maps
	maps=( maps/{e*,start}.bsp )

	if use lit; then
		for map in "${maps[@]}"; do
			jscolour -threads "$(get_makeopts_jobs)" -lit -extra "${map}" || die
		done
	fi

	if use vis; then
		printf "%s\0" "${maps[@]}" | xargs -P "$(get_makeopts_jobs)" -0 -L1 sh -xc \
			'hmap2 -bsp2prt "$1" && hmap2 -vis "$1" && vispatch -dir maps "${1##*/}" -data "${1%.bsp}.vis" -extract' -- >/dev/null || die
	fi
}

src_install() {
	cd ID1 || die

	insinto /usr/share/quake1/id1
	newins PAK0.PAK pak0.pak

	insinto /usr/share/quake1/id1/maps
	use lit && doins maps/*.lit
	use vis && doins maps/*.vis
}
