# AnTT Eats Lean on First Pair

slug: antt-eats-lean
shelf: programming
default_edition: full

## Ownership

This repository owns both manuscripts, examples, artwork and blog textpacks. First Pair hosts the catalog and readers. Keep the original artwork. Use the supplied cover and headboard in both editions.

## Build

Run the example checks from README.md. Run python3 scripts/build.py and python3 scripts/validate.py before the production build. Build both books from the same clean pushed source.

```sh
../firstpair/publishing/scripts/build-library-book.sh --repo-root "$PWD"
../firstpair/publishing/scripts/build-library-book.sh --repo-root "$PWD" --config book.build.dudley.json
```

## Publish

Follow First Pair’s MANUAL.md. After full release approval run each command with --dry-run first. Verify live routes and iCloud copies before continuing.

```sh
repo=$PWD
cd ../firstpair
npm run library:publish -- "$repo" --full --version-label "Original Edition" --kicker "Finished book" --tags "AnTT,Lean,Rattle,Formal verification,Proof assistants" --no-deploy
npm run library:publish -- "$repo/dudley/dist" --full --slug antt-eats-lean --shelf programming --version dudley --version-label "Dudley Edition" --no-deploy
```
