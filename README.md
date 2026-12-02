# muse-data

Example data for [muse](https://github.com/LM-SAL/muse), stored as release assets.
Keep data files out of git.

- `main`: the data of muse's main branch, which development versions download.
- `vX.Y.Z`: the data of muse X.Y.Z, which that release and later ones with the same data download.
  Never changed after the release.

Every release holds the same file names; only their contents differ.

The tag `main` shares its name with the branch: in a clone, use plain `git pull` and `git push`,
or the full name (`git push origin HEAD:refs/heads/main`), as `git push origin main` is refused
and `git pull origin main` takes the tag.

## Adding or updating data

With an authenticated [GitHub CLI](https://cli.github.com/), run:

```bash
./upload_data.sh file1.zarr.zip file2.tar.gz
```

Write datasets with `muse.data.save_example_dataset`, as `.zarr.zip` files, and archive
other folders as a single `.tar.gz` file. The script replaces the files of the same name
in `main` and prints their SHA-256 hashes for `muse/data/__init__.py`: a `.zarr.zip` file's
goes into `_ZARR_HASHES` without the `sha256:` prefix, any other file's into `_REGISTRY`.
To retire a file, delete it from `main` as well (`gh release delete-asset main <file> --repo LM-SAL/muse-data`),
or `--release` copies it into every later release.
Until that change to muse is merged, muse's main branch refuses the new files.

## At a muse release whose data changed

When `main`'s files differ from those of the release `_DATA_RELEASE` in `muse/data/__init__.py` names,

```bash
./upload_data.sh --release 0.4.0
```

copies every `main` file to a new `v0.4.0` release; then set `_DATA_RELEASE = "v0.4.0"`, and
`python tools/check_example_data.py v0.4.0` in muse checks that it holds every file with its hash.
A muse release with the same data keeps the release it names.
