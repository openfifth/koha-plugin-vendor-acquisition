# Maintaining the o5th branch

`o5th` is our line of the plugin for our customers. It is upstream's `main`
plus our commits, and CI builds an installable package from every push to it.
Changes that suit upstream are offered there as separate pull requests from
`pr/...` branches cut from `upstream/main`; `o5th` is never itself a PR branch.

## Remotes

- `upstream`: https://github.com/Kreablo/koha-plugin-vendor-acquisition (the original)
- `origin`: https://github.com/openfifth/koha-plugin-vendor-acquisition (our fork)

## Builds and versions

Every push to `o5th` runs `.github/workflows/o5th.yml`, which runs the tests,
builds a `.kpz` and publishes it as a GitHub pre-release.

Our version is **upstream's latest release plus a build counter**:

| upstream release | our builds                       |
| ---------------- | -------------------------------- |
| `3.5`            | `3.5.1`, `3.5.2`, `3.5.3` ...    |
| `3.6`            | `3.6.1`, `3.6.2` ... (counter restarts) |

- `tools/o5th-version.sh` works it out from the nearest upstream release tag
  (`vX.Y`) in the history and the `vX.Y.N-o5th` tags already made. The build
  is tagged `vX.Y.N-o5th`.
- The number is written into the package at build time only. The repository
  keeps upstream's number, so rebasing never conflicts on it.
- Koha compares plugin versions as dotted numbers, so `3.6.1` is an upgrade
  from `3.5.7` and `3.5.1` is an upgrade from upstream's own `3.5`. Keep the
  version purely numeric.
- To install a build: download the `.kpz` from the release and upload it in
  Koha under Administration > Manage plugins. Restart Plack afterwards
  unless the server reloads it automatically.

## When upstream makes a release

```sh
git fetch upstream --tags
git switch o5th
git rebase upstream/main          # or onto the release tag, e.g. v3.6
git push --force-with-lease origin o5th
git push origin upstream/main:main  # keep the fork's main level with upstream
git push origin v3.6                # push upstream's release tags to the fork
```

- Commits that upstream has since merged (our PRs) drop out of the rebase by
  themselves when their content is identical; if git stops on one that has
  become empty, `git rebase --skip` it.
- Resolve any conflicts in favour of upstream's new code and re-apply our
  change on top of it.
- The push builds `<new release>.1` automatically. The release tag must be
  present in the fork (the last command above) or the workflow also fetches it
  from `upstream`, so either is enough.
- Afterwards, check that the customer's Koha upgrades cleanly: the plugin's
  `upgrade()` runs when the version rises.

## Offering changes upstream

Make a branch from `upstream/main`, cherry-pick or rewrite the change so it
stands alone, push it to `origin`, and open the PR against the original
repository from there. Keep customer-specific details out of anything sent
upstream.

## Not covered by CI

The workflow runs only the static tests (`t/template-conventions.t`).
`t/00-load.t` needs a Koha environment and is skipped. Before handing a build
to a customer, install it on a test Koha and exercise a vendor POST, the
receive page and saving the configuration.
