# Code review: time-varying CO2 fertilisation effect in SWAT2012

Review of the 2015-2017 code (second commit of this repository), carried out in December 2026 with an AI coding assistant (Claude) and checked by the author. Findings come from reading the code.

## Status in this repository

| Item | Status |
|---|---|
| C1, C2 CO2 range of the conductance term | fixed (CO2 limited to 330-660 ppmv in `etpot.f`) |
| C3 `readco2.f` error handling | fixed |
| C4 `co2.csv` mandatory | fixed (fallback to `.sub` values) |
| C5, C6 PM-only effect, CO2-adjusted reference PET | documented |
| gfortran crash in `std3.f` format (found while testing) | fixed |

## 1. What was reviewed

Files changed relative to stock rev 664: `readco2.f` (new), `co2now.f` (new, added with the fixes), `etpot.f`, `grow.f`, `readsub.f`, `allocate_parms.f`, `main.f`, `modparm.f`, plus portability fixes for gfortran (`x ** -a` to `x ** (-a)`, removed stray continuation characters) in `bmp_ri_pond.f`, `bmp_sed_pond.f`, `carbon_zhang2.f90`, `pminrl2.f`, `soil_chem.f`, `tran.f`, `std3.f`, and variable initialisation in `zeroini.f`.

## 2. Findings

The modification replaces the per-subbasin, time-invariant `co2(hru_sub(j))` read from `.sub` with a single annual series `co2(curyr)` read from `co2.csv`, used in the Penman-Monteith canopy resistance (`etpot.f`, Easterling et al. 1992 form) and in the radiation-use-efficiency curve (`grow.f`, Stockle et al. 1992 form). The design is sound and matches the thesis description. The issues below are mostly robustness and range-of-validity problems, several of which are inherited from stock SWAT and also present in SWAT+.

**C1. Conductance factor has a singularity inside the scenario range (high, inherited).** The term $(1.4 - 0.4\,\mathrm{CO_2}/330)$ multiplies leaf conductance. It reaches zero at $\mathrm{CO_2} = 1155$ ppm and turns negative above, so canopy resistance becomes infinite and then negative. At RCP8.5 end-of-century values (roughly 900 to 950 ppm) the factor is already about 0.27, i.e. canopy resistance rises almost fourfold, far beyond the 330 to 660 ppm range for which the relation was derived (as the thesis itself notes). SSP5-8.5 concentrations approach the singularity. Fix: evaluate the factor with $\mathrm{CO_2}$ clamped to $[330, 660]$ ppm (or to a user-set ceiling) and document the clamp. The same expression is in SWAT2012 rev 693 and in SWAT+ `et_pot.f90`.

**C2. Asymmetric gating below 330 ppm (medium, inherited, contradicts the thesis text).** `grow.f` applies the RUE adjustment only when $\mathrm{CO_2} > 330$, but `etpot.f` applies the conductance factor for any value. The shipped `co2.csv` starts in 1765 at 278 ppm, so any pre-1974 year raises conductance (factor 1.06 at 278 ppm) and therefore transpiration, while RUE stays at the 330 ppm value. The thesis states that no adjustment is made below 330 ppm, which is true for RUE only. Fix: apply the same clamp as in C1 to both terms.

**C3. `readco2.f` has no I/O error handling (medium).** Reads use no `iostat`. If the start year `iyr` is absent from the file, or the file ends before `iyr + nbyr - 1`, the run aborts with a runtime end-of-file error and no explanation. The reader also assumes consecutive years after the start year and never checks the year column. An earlier rev 637 variant used a fixed `(i4,f6.2)` format with no delimiter, which cannot hold values of 1000 ppm or more. Fix: read the whole file into year and value arrays with `iostat`, look values up by year, stop with a clear message on gaps, and optionally hold the last value beyond the end of the record (SWAT+ does this).

**C4. Backward compatibility (low).** `co2.csv` is now mandatory and the CO2 value in `.sub` is read and discarded. Existing projects stop with "File co2.csv not found". Fix: when `co2.csv` is absent, fall back to the stock per-subbasin behaviour, and write the series actually used to an output file.

**C5. Effect is limited to Penman-Monteith (documentation).** CO2 enters ET only in the `ipet = 1` branch. Projects using Hargreaves or Priestley-Taylor get the RUE effect but no transpiration effect, which biases water-use efficiency. This is stock design, but users of the modification should be told.

**C6. Reference PET is also CO2-adjusted (documentation, inherited).** Line 229 of `etpot.f` applies the factor to the alfalfa reference crop, so reported PET falls with rising CO2 and is no longer comparable with an FAO-56 style reference ET. This matters whenever SWAT PET is used to build a drought index.

## 3. Status upstream

**SWAT2012** (latest release rev 695, 2025-02-12, still maintained with bug fixes; source checked at rev 693 on `swat-model/swat2012`, revision notes read for rev 638 to 695). Neither modification is present in the form developed here. Since rev 668 SWAT2012 can vary CO2 in time, but parametrically: two `basins.bsn` coefficients `CO2_X2` and `CO2_X` (default 0) add $\mathrm{CO_2X2}\cdot n^2 + \mathrm{CO_2X}\cdot n$ to each subbasin's CO2 at the end of simulation year $n$ (`simulate.f`), cumulatively. This cannot reproduce a prescribed observed or scenario series (e.g. RCP or SSP concentrations) except by fitting, so the `co2.csv` approach remains a distinct and more general option for SWAT2012. The `1.4 - 0.4*CO2/330` singularity (C1) is unchanged.

**SWAT+** (`swat-model/swatplus`, branch `main`, checked 2026-12-09). Time-varying CO2 already exists: `co2_read.f90` reads an annual `co2_yr.dat`, falls back to the basin constant `bsn_prm%co2` (default 400 ppm) when the file is absent, holds the last value beyond the record, and writes `co2.out`. `et_pot.f90` and `pl_biomass_gro.f90` use `co2y(time%yrs)`, so this development is functionally superseded in SWAT+. Two residual issues are drafted in [upstream_issues_swatplus.md](upstream_issues_swatplus.md): `pl_biomass_gro.f90` gates the RUE adjustment on the basin constant (`bsn_prm%co2 > 350.`) instead of the annual value, and the conductance factor has the same 1155 ppm singularity as C1.

## 4. Possible developments

- Make the upper limit of the conductance term an input rather than a constant.
- Optional monthly or daily CO2 series, using the same reader with a time-step column.
- Port to the current SWAT2012 revision (695), where the `co2.csv` series could coexist with the parametric `CO2_X2`/`CO2_X` increment.
