NAME    := software-architect
OUT_DIR := build
PDF     := $(OUT_DIR)/$(NAME).pdf
PAGES   := $(OUT_DIR)/gh-pages

.PHONY: all build watch open deploy clean distclean

all: build

# latexmk reads .latexmkrc (out_dir, pdflatex flags) and tracks dependencies itself.
build:
	latexmk $(NAME).tex

watch:
	latexmk -pvc -view=none $(NAME).tex

open: build
	open $(PDF)

# Publish the PDF to the gh-pages branch under the same filename, so existing links keep working.
deploy: build
	git fetch origin gh-pages
	rm -rf $(PAGES) && git worktree prune
	git worktree add --detach $(PAGES) origin/gh-pages
	cd $(PAGES) && git rm -rq --ignore-unmatch .
	cp $(PDF) $(PAGES)/
	cd $(PAGES) && git add $(NAME).pdf && \
	  (git diff --cached --quiet && echo "No changes to deploy." || \
	   (git commit -qm "Deploy $$(git -C $(CURDIR) rev-parse --short HEAD)" && git push origin HEAD:gh-pages))
	git worktree remove --force $(PAGES)

clean:
	latexmk -c $(NAME).tex

distclean:
	rm -rf $(OUT_DIR)
