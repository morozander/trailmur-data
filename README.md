# trailmur-data

Public data repository for Trailmur, a voice companion for a hiking day on Android.

The Trailmur app's code is private. Its map data is not: each Region, which the app downloads from Google Play as an asset pack, is a derived database of OpenStreetMap data, so it is published here under the ODbL.

## What is here

- **Region data releases.** Each app release that changes the Region file attaches that file to a release of this repository, under the [Open Database License (ODbL) 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Map data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
- **The Region build script**, which turns a Geofabrik extract into the Region file. It moves here from the app repository as a separate step.
- **The privacy policy** in Ukrainian and English, [`privacy/index.html`](privacy/index.html), served by GitHub Pages at https://trailmur.app/privacy/ (the `CNAME` file sets the custom domain).
- **The website.** GitHub Pages builds the site from this repository's root with Jekyll. This README, the data tooling and the tests stay out of it.

## Building and checking the site

With [mise](https://mise.jdx.dev) installed:

```bash
mise install                     # Ruby, pinned in mise.toml
bundle config set --local path vendor/bundle
bundle install                   # the github-pages gem set, as Pages uses it
bundle exec rake                 # build the site into _site/, then check it
bundle exec jekyll serve         # preview at http://localhost:4000
```

The `site` workflow runs the same build and checks on every push and pull request.

## Why

ODbL asks that a derived database used in public be offered under the same licence (sections 4.4 and 4.6). Publishing the build script and each generated file meets that while the app's code, which ODbL does not cover, stays private. The decision is recorded as ADR 0002 ("Region data ships in the app under ODbL; the code stays private") in the app repository.
