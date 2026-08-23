# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

CDROM_OPTIONAL="yes"
inherit cdrom multiprocessing

DESCRIPTION="Data files for Quake 1"
HOMEPAGE="https://bethesda.net/en/game/quake https://www.gog.com/en/game/quake_the_offering"
GOG="setup_quake_the_offering_2.0.0.6.exe"
SRC_URI="!cdinstall? ( ${GOG} )"
S="${WORKDIR}"

LICENSE="
	cdinstall? ( all-rights-reserved )
	!cdinstall? ( GOG-EULA )
"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="+cdda +lit +vis"
RESTRICT="bindist !cdinstall? ( fetch ) mirror"

BDEPEND="
	cdda? (
		media-sound/vorbis-tools
	)
	cdinstall? (
		app-arch/libarchive
		cdda? ( media-sound/cdparanoia )
	)
	!cdinstall? (
		app-arch/innoextract
		cdda? ( app-cdr/bchunk )
	)
	lit? (
		games-util/uhexen2-utils
	)
	vis? (
		games-util/hmap2
		games-util/uhexen2-utils
		games-util/vispatch
	)
"

RDEPEND=">=games-fps/quake1-demodata-1.06-r2" # Provides pak0.pak

pkg_nofetch() {
	einfo "Please buy and download ${SRC_URI} from:"
	einfo "  ${GOG}"
	einfo "and move it to your distfiles directory."
}

src_unpack() {
	if use cdinstall; then
		mkdir docs id1 || die
		cdrom_get_cds id1/pak1.pak:Setup/ID1/PAK1.PAK:Data/ID1/PAK1.PAK:q101_int.1:resource.1
		case ${CDROM_SET} in
			0)
				einfo "Found existing install"
				cp -v "${CDROM_ABSMATCH}" id1/pak1.pak || die ;;
			1)
				einfo "Found Ultimate Quake Collection"
				cp -v "${CDROM_ABSMATCH}" id1/pak1.pak || die
				cp -v "${CDROM_ROOT}"/Docs/QUAKE\ Manual.pdf docs/quake\ manual.pdf || die ;;
			2)
				einfo "Found Quake: The Offering"
				cp -v "${CDROM_ABSMATCH}" id1/pak1.pak || die
				cp -v "${CDROM_ROOT}"/Data/DOCS/DOS/MANUAL.TXT . || die ;;
			3)
				einfo "Found Quake CD (v1.01)"
				cat "${CDROM_ABSMATCH}" "${CDROM_ABSMATCH%.1}.2" | bsdtar -xv MANUAL.TXT ID1/PAK1.PAK || die
				mv -v ID1/PAK1.PAK id1/pak1.pak || die ;;
			4)
				einfo "Found Quake CD (v1.06)"
				bsdtar -xvf "${CDROM_ABSMATCH}" MANUAL.TXT ID1/PAK1.PAK || die
				mv -v ID1/PAK1.PAK id1/pak1.pak || die ;;
		esac
	else
		innoextract --extract --lowercase "${DISTDIR}/${A}" \
			--include=app/{id1/pak1.pak,docs/quake\ manual.pdf} \
			$(usev cdda "--include=game.gog --include=game.cue") || die
		S="${WORKDIR}/app"
		cd "${S}" || die
	fi

	if use cdda; then
		mkdir id1/music || die
		cd id1/music || die

		if ! use cdinstall; then
			bchunk -v -w ../../game.{gog,cue} track || die
			rm -v *.iso || die
		elif [[ ${CDROM_SET} != 0 ]]; then
			addwrite /dev/cdrom
			cdparanoia -B -z=1 ${CD_SPEED:+-S${CD_SPEED}} 2-11 || die
			rename -v .cdda. . track*.cdda.wav || die
		fi
	fi
}

src_compile() {
	cd id1 || die

	if use lit || use vis; then
		pakx pak1.pak maps/ || die
	fi

	local map maps
	maps=( maps/{dm,e}*.bsp )

	if use lit; then
		for map in "${maps[@]}"; do
			jscolour -threads "$(get_makeopts_jobs)" -lit -extra "${map}" || die
		done
	fi

	if use vis; then
		printf "%s\0" "${maps[@]}" | xargs -P "$(get_makeopts_jobs)" -0 -L1 sh -xc \
			'hmap2 -bsp2prt "$1" && hmap2 -vis "$1" && vispatch -dir maps "${1##*/}" -data "${1%.bsp}.vis" -extract' -- >/dev/null || die
	fi

	if ! use cdda || [[ ${CDROM_SET} == 0 ]]; then
		return
	fi

	cd music || die

	# Don't fall for the pre-emphasised conspiracy! The music sounds better and
	# matches the standalone soundtrack when taken from the CD as-is.

	# https://musicbrainz.org/release/046d66a3-ec8f-4d24-873f-21a11f67b0fb
	xargs -P "$(get_makeopts_jobs)" -t -L1 oggenc --quiet --quality 8 \
		--artist "Trent Reznor and Nine Inch Nails" --album "Quake" --date "1996-06-22" <<-EOF || die
			-N  2 -t "Quake Theme" track02.wav
			-N  3 -t "Aftermath" track03.wav
			-N  4 -t "The Hall of Souls" track04.wav
			-N  5 -t "It Is Raped" track05.wav
			-N  6 -t "Parallel Dimensions" track06.wav
			-N  7 -t "Life" track07.wav
			-N  8 -t "Damnation" track08.wav
			-N  9 -t "Focus" track09.wav
			-N 10 -t "Falling" track10.wav
			-N 11 -t "The Reaction" track11.wav
	EOF

	rm -v *.wav || die
}

src_install() {
	insinto /usr/share/quake1/id1
	doins id1/pak1.pak

	if ! use cdinstall || [[ ${CDROM_SET} -eq 1 ]]; then
		newdoc docs/quake\ manual.pdf manual.pdf
	elif [[ ${CDROM_SET} -ge 2 ]]; then
		newdoc MANUAL.TXT manual.txt
	fi

	if use cdda; then
		if [[ ${CDROM_SET} == 0 ]]; then
			doins -r "${CDROM_ABSMATCH%/*}"/music
		else
			doins -r id1/music
		fi
	fi

	insinto /usr/share/quake1/id1/maps
	use lit && doins id1/maps/*.lit
	use vis && doins id1/maps/*.vis
}
