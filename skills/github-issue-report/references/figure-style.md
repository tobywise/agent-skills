# Figure style and GitHub embedding

Style and upload specification for Matplotlib figures embedded in GitHub issue
reports.

## 1. Typography: DM Sans

Use **DM Sans** for all figure text.

### Variable-font gotcha in Matplotlib

Matplotlib does not automatically synthesize weight instances from a variable
`DMSans.ttf`; bold titles and annotations silently render as Regular unless
static weight files are registered first.

When only a variable `DMSans.ttf` is available, instantiate static Regular
(`400`) and Bold (`700`) files with `fontTools` before plotting:

```python
from pathlib import Path
import tempfile
import matplotlib as mpl
from matplotlib import font_manager

def register_dm_sans(ttf_path: Path) -> None:
    """Register static Regular (400) and Bold (700) DM Sans fonts with Matplotlib."""
    from fontTools.ttLib import TTFont
    from fontTools.varLib.instancer import instantiateVariableFont

    out_dir = Path(tempfile.mkdtemp(prefix="dm_sans_"))
    for weight, label in [(400, "Regular"), (700, "Bold")]:
        font = TTFont(ttf_path)
        if "fvar" in font:
            instantiateVariableFont(font, {"wght": weight}, inplace=True)
        out = out_dir / f"DMSans-{label}.ttf"
        font.save(out)
        font_manager.fontManager.addfont(str(out))

    mpl.rcParams["font.family"] = "sans-serif"
    mpl.rcParams["font.sans-serif"] = [
        "DM Sans",
        "Inter",
        "Helvetica Neue",
        "Arial",
        "DejaVu Sans",
    ]
```

If static `DMSans-Regular.ttf` and `DMSans-Bold.ttf` are already installed on
the system, register or select `"DM Sans"` directly and confirm in visual
inspection that panel titles actually render bold.

If DM Sans is unavailable or cannot be loaded (for example, `fontTools` is not
installed for a variable TTF), fall back to the first available clean
sans-serif font in the list above (`Inter`, `Helvetica Neue`, `Arial`, or
Matplotlib's default `DejaVu Sans`), verify that bold titles render bold, and
note the font fallback briefly when presenting the figures.

## 2. Layout, chrome, and palette

Apply these defaults across all panels:

- **Canvas:** 2–3 spacious panels per figure, `dpi=220`, pure white background
  (`#FFFFFF`), generous horizontal padding (`tight_layout(w_pad=2.4)` to `3.2`;
  note `tight_layout` `w_pad` is in font-size units).
- **Spines and text:**
  - Hide top and right spines.
  - Left and bottom spines: cool grey `#B8BFC9` (`linewidth=0.9`).
  - Primary text (titles, axis labels, focal annotations): dark charcoal `#2D3139`.
  - Ticks and secondary notes: muted slate `#636B78`.
- **Titles and legends:**
  - Left-aligned bold panel titles stating the takeaway (`A. Short takeaway`,
    `fontsize=11`, `loc="left"`, `fontweight="bold"`).
  - Frameless legends (`frameon=False`).

```python
PALETTE = {
    "spine": "#B8BFC9",
    "text": "#2D3139",
    "muted": "#636B78",
    "baseline_light": "#C5CCD6",
    "baseline_dark": "#8E97A4",
    "ref_band": "#F0F2F6",
    "focal_blue": "#0073FE",
    "focal_light_blue": "#8AB8FE",
    "focal_indigo": "#2A327C",
    "focal_magenta": "#D910B6",
}

mpl.rcParams.update({
    "figure.facecolor": "#FFFFFF",
    "axes.facecolor": "#FFFFFF",
    "axes.edgecolor": PALETTE["spine"],
    "axes.linewidth": 0.9,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.labelcolor": PALETTE["text"],
    "axes.titlecolor": PALETTE["text"],
    "text.color": PALETTE["text"],
    "xtick.color": PALETTE["muted"],
    "ytick.color": PALETTE["muted"],
    "legend.frameon": False,
    "savefig.dpi": 220,
    "savefig.facecolor": "#FFFFFF",
})
```

### Colour hierarchy

- Use neutral greys (`#C5CCD6`, `#8E97A4`, light band `#F0F2F6`) for baselines,
  reference ranges, and previous designs.
- Reserve 1–2 focal colours (`#0073FE`, `#8AB8FE`, `#2A327C`, `#D910B6`) for
  the proposed design or primary comparison. Keep all non-focal bars in neutral
  grey rather than multi-colour palettes.

## 3. Anti-clutter rules

- **One unit per axis:** keep counts, percentages, and different effect units on
  separate panels or axes.
- **Density cap:** at most 2–3 curves or 3–4 bars per panel.
- **Distributions and references:** use smooth density curves (KDE) instead of
  overlapping histograms, and a single subtle shaded reference band (`#F0F2F6`)
  instead of overlaid dashed background traces.
- **Direct annotations:** place short text labels directly in open whitespace
  with no borders or callout boxes, and omit floating value labels on every bar.
  Bold only the focal or proposed option.

## 4. Uploading PNGs to a GitHub figures branch

On private repositories, `raw.githubusercontent.com` links expire or 404 in
issue comments, whereas `blob/<branch>/<path>?raw=true` renders reliably for
logged-in collaborators.

Upload without switching your local branch by using the GitHub Contents API
(create the `figures` branch once if it does not exist):

```bash
# 1. Check whether the figures branch exists (create it from HEAD if needed)
gh api repos/<org>/<repo>/git/ref/heads/figures >/dev/null 2>&1 || \
  gh api repos/<org>/<repo>/git/refs -f ref="refs/heads/figures" -f sha="$(git rev-parse HEAD)"

# 2. Upload or update the PNG (pass sha=<existing_sha> if overwriting)
gh api -X PUT repos/<org>/<repo>/contents/issue-<num>/<file>.png \
  -f message="Add figure for issue #<num>" \
  -f branch="figures" \
  -f content="$(base64 -w 0 /path/to/<file>.png)"
```

Embed the uploaded figure in the issue comment as:

```markdown
![Descriptive alt text](https://github.com/<org>/<repo>/blob/figures/issue-<num>/<file>.png?raw=true)
```
