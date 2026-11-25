# Handy shortcuts. Usage: make fmt | make validate | make validate-offline
.PHONY: fmt validate gifs
fmt:            ## format every .tf file
	terraform fmt -recursive
validate:       ## init (no backend) + validate every folder that has .tf files
	./scripts/validate-all.sh
gifs:           ## regenerate README animations
	python3 scripts/make_gifs.py
