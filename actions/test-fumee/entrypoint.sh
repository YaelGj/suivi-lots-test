#!/bin/sh
# Appelle l'URL reçue. L'option de curl qui échoue sur une réponse 404 ou 500 est à écrire.
statut=$(curl --silent --output /dev/null --write-out '%{http_code}' TODO(TP4.4-i) "$1")
resultat=$?
echo "Code HTTP reçu : $statut"
echo "statut=$statut" >> "$GITHUB_OUTPUT"
exit $resultat
