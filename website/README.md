# George Parisis

[Academic website](https://georgeparisis.github.io/) · [Maintenance guide and BibTeX reference](docs/Website-Maintenance-Guide.pdf) · [Actions](https://github.com/georgeparisis/georgeparisis.github.io/actions)

## Where to edit

| Change | Source |
| --- | --- |
| Papers, preprints, selected papers, grant links, announcements | [papers.bib](_bibliography/papers.bib) |
| Research areas, homepage summaries and detailed prose | [One Markdown file per area](_research/) |
| Topic labels and IDs | [research.yml](_data/research.yml) |
| Grants and resource labels | [Projects](_data/projects.yml) · [Resources](_data/research_resources.yml) |
| Standalone news | [News](_news/) |
| Profile, career and background | [Profile](_data/profile.yml) · [About](_pages/about.md) |
| Profile photo | Replace [gp.jpg](assets/img/gp.jpg). The build crops and resizes the image. |
| Teaching, service, supervision | [Teaching](_data/teaching.yml) · [Service](_data/service.yml) · [Supervisions](_data/supervisions.yml) |
| CV-specific records and formatting | [CV data](_data/cv.yml) · [Word template](_cv/template.docx) |
| Reviewed exceptions | [Review rules](_data/review_exceptions.yml) |

## Publishing

Open a pull request against master to test before merging. The Pages workflow builds Jekyll and the CV once, validates both and checks accessibility. Only a successful master build can deploy. A failed run leaves the previous deployment in place. For a rollback, revert the merged pull request.

Weekly maintenance runs on Mondays at 07:23 UTC and checks external links. Monthly research review runs on the first at 08:17 UTC. Check the summary and download the report from the run’s Artifacts section. Both workflows also support manual runs. Repository documentation remains public on GitHub and is excluded from Pages.

## Local checks

Use Linux x86-64, Ruby 3.2.9 with Bundler, Python 3 with venv, LibreOffice Writer, Liberation fonts, ImageMagick 6, Poppler utilities, Node 22 and Chrome. Follow the [build workflow](.github/workflows/test-scholar.yml) for the runner setup.

```sh
bundle install
bash _checks/build.sh
npm ci --prefix _checks --ignore-scripts
BROWSER_PATH="$(command -v google-chrome)" node _checks/browser.cjs
```

Keep Gemfile.lock under version control. Run bundle update for specific gems when testing upgrades on a branch. Use math: true in page front matter only if TeX rendering is needed.

Originally based on [*folio](https://github.com/bogoli/-folio) by Lia Bogoev, under the [MIT licence](LICENSE). Local font and icon notices are in [assets/fonts](assets/fonts/).
