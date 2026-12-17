#!/usr/bin/env bash

if [[ ! -f "/config/sabnzbd.ini" ]]; then
    printf "Copying over default configuration ...\n"
    mkdir -p /config/sabnzbd
    cp /defaults/sabnzbd.ini /config/sabnzbd.ini

    printf "Creating api keys ...\n"
    api_key=$(tr -dc 'a-z0-9' < /dev/urandom | fold -w 32 | head -n 1)
    nzb_key=$(tr -dc 'a-z0-9' < /dev/urandom | fold -w 32 | head -n 1)
    sed -i -e "s|^api_key *=.*$|api_key = ${api_key}|g" /config/sabnzbd.ini
    sed -i -e "s|^nzb_key *=.*$|nzb_key = ${nzb_key}|g" /config/sabnzbd.ini
fi

[[ -n "${SABNZBD__API_KEY}" ]] && sed -i -e "s|^api_key *=.*$|api_key = ${SABNZBD__API_KEY}|g" /config/sabnzbd.ini
[[ -n "${SABNZBD__NZB_KEY}" ]] && sed -i -e "s|^nzb_key *=.*$|nzb_key = ${SABNZBD__NZB_KEY}|g" /config/sabnzbd.ini
[[ -n "${SABNZBD__HOST_WHITELIST_ENTRIES}" ]] && sed -i -e "s|^host_whitelist *=.*$|host_whitelist = ${HOSTNAME:-sabnzbd}, ${SABNZBD__HOST_WHITELIST_ENTRIES}|g" /config/sabnzbd.ini
[[ -n "${SABNZBD__LOCAL_RANGES_ENTRIES}" ]] && sed -i -e "s|^local_ranges *=.*$|local_ranges = ${SABNZBD__LOCAL_RANGES_ENTRIES}|g" /config/sabnzbd.ini
[[ -n "${SABNZBD__VERIFY_XFF_HEADER}" ]] && sed -i -e "s|^verify_xff_header *=.*$|verify_xff_header = ${SABNZBD__VERIFY_XFF_HEADER}|g" /config/sabnzbd.ini
if [[ -n "${SABNZBD__XFF_TRUSTED_HOSTS}" ]]; then
    # xff_trusted_hosts is new in SABnzbd 5.2.0, so a config written by an older version has no line to replace.
    grep -q "^xff_trusted_hosts *=" /config/sabnzbd.ini || sed -i -e "/^\[misc\]$/a xff_trusted_hosts = ," /config/sabnzbd.ini
    sed -i -e "s|^xff_trusted_hosts *=.*$|xff_trusted_hosts = ${SABNZBD__XFF_TRUSTED_HOSTS}|g" /config/sabnzbd.ini
fi

exec \
    /usr/local/bin/python \
        /app/SABnzbd.py \
        --browser 0 \
        --server ${SABNZBD__ADDRESS}:${SABNZBD__PORT} \
        --config-file /config/sabnzbd.ini \
        --console \
        "$@"
