SHELL := /bin/bash
.SHELLFLAGS := -eo pipefail -c

.PHONY: help preview build publish

help:
	@echo "make preview   Lokale Vorschau mit Entwürfen (Strg+C zum Beenden)"
	@echo "make build     Produktionsversion in public/ bauen"
	@echo "make publish   Beiträge und Bilder committen und auf main pushen"

preview:
	hugo server --buildDrafts --renderToMemory

build:
	hugo --environment production

publish: build
	@test "$$(git branch --show-current)" = main || { echo "Bitte auf main veröffentlichen."; exit 1; }
	@git diff --cached --quiet || { echo "Es sind bereits Änderungen für einen Commit vorgemerkt. Abbruch."; exit 1; }
	@hugo list published --environment production | \
		python3 -c 'import csv, sys; print("static/images/", *(r["path"] for r in csv.DictReader(sys.stdin) if r["path"].endswith(".md")), sep="\0", end="\0")' | \
		git --literal-pathspecs add --ignore-removal --pathspec-from-file=- --pathspec-file-nul
	@if ! git diff --cached --quiet; then git commit -m "Update blog content"; fi
	git push origin main
