# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

CDROM_OPTIONAL="yes"
inherit cdrom multiprocessing

DESCRIPTION="Data files for Quake 1 Mission Pack No. 1: Scourge of Armagon"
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
	virtual/libiconv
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

pkg_nofetch() {
	einfo "Please buy and download ${SRC_URI} from:"
	einfo "  ${GOG}"
	einfo "and move it to your distfiles directory."
}

src_unpack() {
	if use cdinstall; then
		mkdir -p hipnotic/docs || die
		cdrom_get_cds dos/armagon.bat:Armagon/HIPNOTIC/PAK0.PAK:hipnotic/pak0.pak
		case ${CDROM_SET} in
			0)
				einfo "Found standalone Scourge of Armagon"
				cp -v "${CDROM_ROOT}"/hipnotic/pak0.pak hipnotic/ || die
				cp -v "${CDROM_ROOT}"/manual.txt hipnotic/docs/ || die ;;
			1)
				einfo "Found Quake: The Offering"
				cp -v "${CDROM_ABSMATCH}" hipnotic/pak0.pak || die
				cp -v "${CDROM_ROOT}"/Armagon/MANUAL.txt hipnotic/docs/manual.txt || die ;;
			2)
				einfo "Found existing install"
				cp -v "${CDROM_ABSMATCH}" hipnotic/pak0.pak || die ;;
		esac
	else
		innoextract --extract --lowercase "${DISTDIR}/${A}" \
			--include=app/{hipnotic/pak0.pak,hipnotic/docs/manual.txt} \
			$(usev cdda "--include=gamea.gog --include=gamea.cue") || die
		S="${WORKDIR}/app"
		cd "${S}" || die
	fi

	if use cdda; then
		mkdir hipnotic/music || die
		cd hipnotic/music || die

		if ! use cdinstall; then
			bchunk -v -w ../../gamea.{gog,cue} track || die
			rm -v *.iso || die
		elif [[ ${CDROM_SET} != 2 ]]; then
			addwrite /dev/cdrom
			cdparanoia -B -z=1 ${CD_SPEED:+-S${CD_SPEED}} 2-9 || die
			rename -v .cdda. . track*.cdda.wav || die
		fi
	fi
}

src_compile() {
	cd hipnotic || die

	if use lit || use vis; then
		pakx pak0.pak maps/ || die
	fi

	local map maps
	maps=( maps/{hip*,start}.bsp )

	if use lit; then
		for map in "${maps[@]}"; do
			jscolour -threads "$(get_makeopts_jobs)" -lit -extra "${map}" || die
		done
	fi

	if use vis; then
		printf "%s\0" "${maps[@]}" | xargs -P "$(get_makeopts_jobs)" -0 -L1 sh -xc \
			'hmap2 -bsp2prt "$1" && hmap2 -vis "$1" && vispatch -dir maps "${1##*/}" -data "${1%.bsp}.vis" -extract' -- >/dev/null || die
	fi

	if ! use cdda || [[ ${CDROM_SET} == 2 ]]; then
		return
	fi

	cd music || die

	if ! use cdinstall || [[ ${CDROM_SET} != 1 ]]; then
		# https://musicbrainz.org/release/318a45be-5d92-4397-a157-7d052bf73824
		xargs -P "$(get_makeopts_jobs)" -t -L1 oggenc --quiet --quality 8 \
			--artist "Jeehun Hwang" --album "Quake Mission Pack No. 1: Scourge of Armagon" --date "1997-02-28" \
			--title "[untitled]" <<< "$(for X in {2..9}; do printf -- '-N %d track%02d.wav\n' $X $X; done)" || die
	else
		einfo "The CD release of Quake: The Offering features a mixture of select"
		einfo "tracks from each mission pack rather than the full SoA soundtrack."
		xargs -P "$(get_makeopts_jobs)" -t -L1 oggenc --quiet --quality 8 --artist "Jeehun Hwang" --title "[untitled]" <<-EOF || die
			-N 2 -d "1997-02-28" -l "Quake Mission Pack No. 1: Scourge of Armagon" track02.wav
			-N 4 -d "1997-02-28" -l "Quake Mission Pack No. 1: Scourge of Armagon" track03.wav
			-N 6 -d "1997-02-28" -l "Quake Mission Pack No. 1: Scourge of Armagon" track04.wav
			-N 8 -d "1997-02-28" -l "Quake Mission Pack No. 1: Scourge of Armagon" track05.wav
			-N 9 -d "1997-02-28" -l "Quake Mission Pack No. 1: Scourge of Armagon" track06.wav
			-N 4 -d "1997-03-31" -l "Quake Mission Pack No. 2: Dissolution of Eternity" track07.wav
			-N 5 -d "1997-03-31" -l "Quake Mission Pack No. 2: Dissolution of Eternity" track08.wav
			-N 7 -d "1997-03-31" -l "Quake Mission Pack No. 2: Dissolution of Eternity" track09.wav
		EOF
	fi

	rm -v *.wav || die
}

src_install() {
	insinto /usr/share/quake1/hipnotic
	doins hipnotic/pak0.pak

	if ! use cdinstall || [[ ${CDROM_SET} -le 1 ]]; then
		newdoc <(iconv -f WINDOWS-1252 -t UTF-8 hipnotic/docs/manual.txt || die) manual.txt
	fi

	if use cdda; then
		if [[ ${CDROM_SET} == 2 ]]; then
			doins -r "${CDROM_ABSMATCH%/*}"/music
		else
			doins -r hipnotic/music
		fi
	fi

	insinto /usr/share/quake1/hipnotic/maps
	use lit && doins hipnotic/maps/*.lit
	use vis && doins hipnotic/maps/*.vis
}
