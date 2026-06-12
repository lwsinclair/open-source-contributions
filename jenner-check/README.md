# Jenner compatibility bundles

This directory was added by a pull request from the
[Jenner](https://jenneranalytics.com) project. Each `tNNN_*` subdirectory is a
self-contained SAS bundle derived from code in this repository, runnable on the
Jenner API so you can confirm it produces the results you expect.

## What's in here

```
jenner-check/
├── README.md            # this file
├── run_jenner.sas       # SAS-native runner (PROC HTTP + JSON libname)
├── run_jenner.sh        # mac/linux runner (curl)
├── run_jenner.bat       # Windows runner (curl)
├── t001_vacode_full_pipeline/
│   ├── script.sas       # the SAS under test
│   ├── autoexec.sas     # options applied before the script
│   ├── expected.json    # the stable fields a passing run pins
│   ├── meta.json        # which file in this repo the bundle came from
│   └── expected/        # human-readable snapshot (log, listing, file URLs)
└── t002_vacode_december_clean/
    └── …
```

## How to run it

From inside `jenner-check/`, run every bundle:

```bash
./run_jenner.sh --all
```

or one at a time:

```bash
./run_jenner.sh t001_vacode_full_pipeline
```

On Windows use `run_jenner.bat`; from base SAS (9.4 M5+):

```sas
%include 'run_jenner.sas';
%jenner_check_all();
```

Each runner concatenates `autoexec.sas` + `script.sas`, POSTs them to
`https://api.jenneranalytics.com/v1/run`, and compares the response to the
bundle's `expected.json`. Both bundles carry their sample data inline, so no
external files are needed.

## Don't want future PRs from us?

Reply to this PR with `no-more-prs` (case-insensitive) anywhere in a comment,
or open an issue titled `jenner-check: opt out`.
