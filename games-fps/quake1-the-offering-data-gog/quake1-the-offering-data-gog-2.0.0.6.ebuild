# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit multiprocessing

DESCRIPTION="Data files for Quake: The Offering from gog.com"
HOMEPAGE="https://www.gog.com/en/game/quake_the_offering"
SRC_URI="setup_quake_the_offering_${PV}.exe"
S="${WORKDIR}/app"

LICENSE="GOG-EULA"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+cdda"
RESTRICT="bindist fetch"

BDEPEND="
	app-arch/innoextract
	cdda? (
		app-cdr/bchunk
		media-sound/vorbis-tools
	)
"
RDEPEND="
	!games-fps/quake1-data
	!games-fps/quake1-demodata
"

pkg_nofetch() {
	einfo "Please buy and download ${SRC_URI} from:"
	einfo "  ${HOMEPAGE}"
	einfo "and move it to your distfiles directory."
}

src_unpack() {
	innoextract --extract --lowercase "${DISTDIR}/${A}" || die
}

src_compile() {
	use cdda || return
	mkdir {id1,rogue,hipnotic}/music || die

	bchunk -v -w game.gog game.cue id1/music/track || die
	# https://musicbrainz.org/release/046d66a3-ec8f-4d24-873f-21a11f67b0fb
	env -C id1/music xargs -P "$(get_makeopts_jobs)" -t -L1 oggenc --quiet --quality 8 \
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
	rm -v game.gog id1/music/*.{iso,wav} || die

	bchunk -v -w gamea.gog gamea.cue hipnotic/music/track || die
	# https://musicbrainz.org/release/318a45be-5d92-4397-a157-7d052bf73824
	env -C hipnotic/music xargs -P "$(get_makeopts_jobs)" -t -L1 oggenc --quiet --quality 8 \
		--artist "Jeehun Hwang" --album "Quake Mission Pack No. 1: Scourge of Armagon" --date "1997-02-28" \
		--title "[untitled]" <<< "$(for X in {2..9}; do printf -- '-N %d track%02d.wav\n' $X $X; done)" || die
	rm -v gamea.gog hipnotic/music/*.{iso,wav} || die

	bchunk -v -w gamed.gog gamed.cue rogue/music/track || die
	# https://musicbrainz.org/release/7a7647e8-6eee-4f2e-9061-832cb5a64bd6
	env -C rogue/music xargs -P "$(get_makeopts_jobs)" -t -L1 oggenc --quiet --quality 8 \
		--artist "Jeehun Hwang" --album "Quake Mission Pack No. 2: Dissolution of Eternity" --date "1997-03-31" \
		--title "[untitled]" <<< "$(for X in {2..9}; do printf -- '-N %d track%02d.wav\n' $X $X; done)" || die
	rm -v gamed.gog rogue/music/*.{iso,wav} || die
}

src_install() {
	local dir="/usr/share/quake1"

	insinto "${dir}"/id1
	doins id1/pak{0,1}.pak
	newdoc docs/quake\ manual.pdf manual.pdf
	use cdda && doins -r id1/music

	insinto "${dir}"/hipnotic
	doins hipnotic/pak0.pak
	newdoc hipnotic/docs/manual.txt hipnotic.txt
	use cdda && doins -r hipnotic/music

	insinto "${dir}"/rogue
	doins rogue/pak0.pak
	newdoc rogue/docs/manual.txt rogue.txt
	dodoc rogue/docs/ctf.txt
	use cdda && doins -r rogue/music
}
