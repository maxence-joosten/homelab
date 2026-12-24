#!/bin/sh
# "New in Jellyfin" notifications, Netflix-style, for Radarr and Sonarr.
#
# Runs inside the radarr/sonarr container as a Connect > Custom Script, on
# import ("On File Import"). Uses the metadata title the app knows (TMDB/TVDB),
# never the file name. Sends to ntfy on the Pi.
NTFY_URL=${NTFY_URL:-http://192.168.1.40:8222/homelab}

send() {  # send <title> <message> <tag>
    curl -s -m 10 -H "Title: $1" -H "Tags: $3" -d "$2" "$NTFY_URL" >/dev/null
}

if [ -n "${radarr_eventtype:-}" ]; then
    case $radarr_eventtype in
        Test) send "Test" "Meldingen voor nieuwe films werken." white_check_mark ;;
        Download)
            [ "${radarr_isupgrade:-False}" = True ] && exit 0
            title=$radarr_movie_title
            [ -n "${radarr_movie_year:-}" ] && title="$title ($radarr_movie_year)"
            send "Nieuwe film" "$title" movie_camera ;;
    esac
elif [ -n "${sonarr_eventtype:-}" ]; then
    case $sonarr_eventtype in
        Test) send "Test" "Meldingen voor nieuwe afleveringen werken." white_check_mark ;;
        Download)
            [ "${sonarr_isupgrade:-False}" = True ] && exit 0
            season=$(printf '%02d' "${sonarr_episodefile_seasonnumber:-0}")
            # Several episodes in one file come as "1,2" and "Title A|Title B".
            eps=$(echo "${sonarr_episodefile_episodenumbers:-}" | awk -F, '{for (i=1;i<=NF;i++) printf "E%02d", $i}')
            name=$(echo "${sonarr_episodefile_episodetitles:-}" | sed 's/|/ \/ /g')
            msg="$sonarr_series_title – S${season}${eps}"
            [ -n "$name" ] && msg="$msg · $name"
            send "Nieuwe aflevering" "$msg" tv ;;
    esac
fi
exit 0
