#!/bin/sh
# Appelle l'URL reçue ; curl --fail échoue si la réponse n'est pas un succès (404, 500…).
statut=$(curl --silent --output /dev/null --write-out '%{http_code}' --fail "$1")
resultat=$?
echo "Code HTTP reçu : $statut"
echo "statut=$statut" >> "$GITHUB_OUTPUT"
exit $resultat
