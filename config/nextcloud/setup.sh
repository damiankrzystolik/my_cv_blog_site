#!/bin/sh
# Konfiguracja Nextclouda po instalacji (`make cloud-setup`). Można uruchamiać wielokrotnie.
set -eu
cd /var/www/html
occ() { php occ "$@"; }

echo "== Ustawienia ogólne"
occ background:cron
occ config:system:set default_phone_region --value=PL
occ config:system:set default_language --value=pl
occ config:system:set default_locale --value=pl_PL
# Cięższe zadania w tle nocą (godzina w UTC)
occ config:system:set maintenance_window_start --type=integer --value=1
# Miniatury zużywają CPU i pamięć, a do arkuszy nie są potrzebne
occ config:system:set enable_previews --type=boolean --value=false

echo "== Wyłączanie zbędnych aplikacji"
for app in app_api circles contactsinteraction dashboard federation firstrunwizard \
    nextcloud_announcements photos recommendations related_resources sharebymail \
    support survey_client user_status weather_status; do
    # Lista domyślnych aplikacji zmienia się między wersjami — brak którejś nie jest błędem
    occ app:disable "$app" || true
done

echo "== Nextcloud Office"
occ app:install richdocuments || occ app:enable richdocuments
# Pliki przez WOPI może pobierać tylko Collabora, nie klient z internetu
occ config:app:set richdocuments wopi_allowlist --value="$WOPI_ALLOWLIST"
# Sprawdza też połączenie w obie strony; przy błędzie kończy skrypt
occ richdocuments:activate-config --wopi-url="$OFFICE_URL" --callback-url="$CLOUD_URL"

echo "== Porządki zalecane przez Nextclouda (na świeżej instalacji trwają chwilę)"
occ db:add-missing-indices
occ maintenance:repair --include-expensive

echo "Gotowe: $CLOUD_URL"
