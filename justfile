list:
	just --list

clean:
	rm -rf public/ .org-timestamps/

publish:
	emacs --batch -Q -l publish.el -f org-publish-all

serve:
	python -m http.server --directory public/
