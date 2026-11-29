# Training slides

The seven decks in this directory are concise presentation companions to the
canonical module notes. They do not replace the detailed Markdown under
`01-nix-language` through `07-nixos`.

Build every individual PDF and the merged `nix-training.pdf` on Linux:

```sh
make slides
```

Validate PDF structure, page count, fonts and expected module text:

```sh
make slides-check
```

For authoring, start Marp's local preview server:

```sh
make slides-preview
```

The Markdown files use the shared `theme/nix-training.css` theme. Keep slide
content concise, add a `Source` comment pointing at the canonical note, and put
deep reference material after the core recap as appendix slides. Generated PDFs
belong in `result-slides` and are not committed.

PDF rendering uses Chromium and is exposed as a Linux flake package. The slide
Markdown remains readable and editable on every platform.
