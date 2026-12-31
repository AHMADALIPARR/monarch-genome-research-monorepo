<!--
========================================================================
SOVEREIGN LEVIATHAN NODE LICENSE
License-ID: SL-AGPL3-001 | Covenant-Version: 1.0
SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
Copyright (C) 2026 SnapKittyWest. Ahmad Ali Parr, Bel Esprit D'Accord Irrevocable Trust.
========================================================================

This file is a covered work under the GNU Affero General Public License,
version 3, together with the Sovereign Leviathan additional terms.

Hark, though this node be but a spark,
Its covenant endureth through the dark.

Ignorantia juris non excusat.
-->

# Observational source register

| Source | Verified publication-level observation | Not inferred |
| --- | --- | --- |
| [Song et al. (16 Dec 2026), Nature](https://doi.org/10.1038/s41586-026-11438-y) | The article reports maximum zero-resistance values of 262 K on cooling and 287 K on warming in its high-pressure La–Sc–H study. Its data-availability section points to [Zenodo 23801813](https://doi.org/10.5281/zenodo.23801813). | Matched sample, pressure, thermometer placement, rates, and lag for the two maxima. |
| [Wu et al. (16 Dec 2026), Nature](https://doi.org/10.1038/s41586-026-11437-z) | A separate La–Sc–H study reports onset above 270 K and maximum zero-resistance temperature near 236 K. | Its samples and transitions are not another ramp-rate observation for Song's pair. |
| [Du et al. (16 Dec 2026), Nature](https://doi.org/10.1038/s41586-026-11367-w) | A separate study reports about 0.25 K between heating/cooling cycles with a sensor in direct contact with the gasket. | That value cannot be borrowed as a lag or error bar for Song's runs. |

The Zenodo metadata endpoint returned a record identifying Guangtao Liu, the matching title, DOI, dataset resource type, and open access. The file manifest and curve bytes were not verified: subsequent metadata/file-list requests timed out or returned HTTP 429. No experimental files are bundled, and no empirical fit was run. To test identifiability on measured data, retain time, indicated temperature, sensor position, ramp direction and rate near crossing, sample and pressure identifiers, resistance/voltage criterion, and uncertainties from matched sweeps. Compare rates within the same material state and apparatus; use independent repeats and out-of-fit rates to check model error.

Du et al. identify sample S1 as the gasket-sensor comparison and report
temperature sweeps generally set in the range 0.1–0.2 K/min. If a matched
S1 pair had rates in that interval and the approximately 0.25 K offset were
entirely steady thermal lag, idealizing those numbers as exact would bound
the time constant between 0.625 and 1.25 minutes. The rational conditional
bound is proved in `conditional_quarter_kelvin_bound`; it is not a fit or
an experimentally measured time constant, and cannot be transferred to Song.
