# Makefile providing useful commands to assist with cylc development.
# See the make manual for more information:
# https://www.gnu.org/software/make/manual/html_node/

# To make a command appear in the help, provide a line of documentation after
# the target/prerequisites with ##.

# Use micromamba if available, else fall back to conda.
CONDA_EXE := $(shell command -v micromamba || echo "conda")
CONDA_ENV := cylc-dev

help: ## Display this help message.
	@echo "Please provide a target from:"
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
	| sed -n 's/^\(.*:\) \(.*\)##\(.*\)/  \1\3/p'

clone: ## Create fresh clones of the needed repositories.
	@if [ -z "${fork}" ]; then echo "Please set your GitHub username. E.g. 'make clone fork=myuser'" ; false ; fi
	git clone "git@github.com:${fork}/cylc-flow.git" flow
	git -C flow remote add upstream "git@github.com:cylc/cylc-flow.git"
	git clone "git@github.com:${fork}/cylc-uiserver.git" uiserver
	git -C uiserver remote add upstream "git@github.com:cylc/cylc-uiserver.git"
	git clone "git@github.com:${fork}/cylc-ui.git" ui
	git -C ui remote add upstream "git@github.com:cylc/cylc-ui.git"
	git clone "git@github.com:${fork}/cylc-doc.git" doc
	git -C doc remote add upstream "git@github.com:cylc/cylc-doc.git"
	git clone "git@github.com:${fork}/cylc-rose.git" cylc-rose
	git -C cylc-rose remote add upstream "git@github.com:cylc/cylc-rose.git"
	git clone "git@github.com:${fork}/rose.git" rose
	git -C rose remote add upstream "git@github.com:metomi/rose.git"
	git clone "git@github.com:${fork}/release-actions.git" release-actions
	git -C release-actions remote add upstream "git@github.com:cylc/release-actions.git"

setup: ## Setup development environment.
	${CONDA_EXE} env create -n "${CONDA_ENV}" --file ./cylc-dev.yml --yes
	${CONDA_EXE} run -n "${CONDA_ENV}" --no-capture-output pip install \
	    -e ./flow[all] \
        -e ./uiserver[all] \
        -e ./cylc-rose[all] \
        -e ./rose[all] \
        -e ./doc[all]
	make ui
	@echo "Run '${CONDA_EXE} activate ${CONDA_ENV}' to use conda environment."

update:  ## Switch to and update the master branch of each repository.
	./update-master.sh

ui:  ## Built the UI dist files.
	cd ui \
	    && ${CONDA_EXE} run -n "${CONDA_ENV}" --no-capture-output yarn install \
	    && ${CONDA_EXE} run -n "${CONDA_ENV}" --no-capture-output yarn build --minify false

# Mark targets as 'phony' to indicate they don't actually produce a file with
# the same name as their target. Basically for actions rather than files.
.PHONY: help clone setup update ui
