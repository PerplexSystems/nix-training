"<!doctype html>\n<html lang=\"en\">\n<meta charset=\"utf-8\">\n<title>\(.title | @html)</title>\n<h1>\(.title | @html)</h1>\n<ul>\(.topics | map("<li>\(. | @html)</li>") | join(""))</ul>\n</html>"
