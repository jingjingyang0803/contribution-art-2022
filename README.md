# JING — GitHub Contribution Art

A personal pixel art experiment on my 2022 GitHub contribution calendar. The design spells **JING** using historical Git commits as pixels.

## Design

| Setting | Value |
| --- | --- |
| Calendar year | 2022 |
| Start date | May 1, 2022 |
| Grid | 20 weeks × 7 days |
| Active pixels | 58 |
| Commits per pixel | 30 |
| Synthetic art commits | 1,740 |

The compact layout was chosen to avoid the areas of my calendar with existing activity. The original contributions were preserved.

[View my 2022 contribution calendar](https://github.com/jingjingyang0803?tab=overview&from=2022-12-01&to=2022-12-31).

## How it works

The Bash script maps each active pixel to a date using a Sunday-start calendar. It creates empty commits with explicit author and committer timestamps in a dedicated repository. GitHub then renders those dates on the contribution calendar.

The archived script, `jing-2022-compact.sh`, records the configuration used for this artwork, with an email-selection fix. It is not a general-purpose art generator. Existing contributions and GitHub's color scaling mean that the same pattern may look different on another account.

## Preview the design locally

On macOS with Git installed:

```bash
bash jing-2022-compact.sh --preview
```

This only prints the pixel pattern and commit count. It does not create commits or push anything. The full script is intended for an empty dedicated repository and should not be rerun against this completed project.

## Transparency

The backdated commits were intentionally generated for visual art and do not represent actual software development activity. The project is separate from my normal development repositories.

## Inspiration

[GitHub Contribution Art](https://github-art.0labs.dev/)
