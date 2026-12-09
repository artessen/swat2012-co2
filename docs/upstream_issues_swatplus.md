# Draft issues for SWAT+ (swat-model/swatplus)

Drafts only, not filed. They were written from reading the `main` branch on 2026-12-09 and have not been reproduced with a SWAT+ run. Before filing: confirm each one with a small test case, check the open and closed issues for duplicates, and quote the commit hash you tested.

## 1. RUE CO2 adjustment is gated on the basin constant, not on the annual CO2

**File:** `src/pl_biomass_gro.f90`

The radiation-use-efficiency adjustment is applied only when `bsn_prm%co2 > 350.`, but the curve itself uses the annual value `co2y(time%yrs)` read from `co2_yr.dat`:

```fortran
if (bsn_prm%co2 > 350.) then
  beadj = 100. * co2y(time%yrs) / (co2y(time%yrs) +        &
      Exp(plcp(idp)%ruc1 - co2y(time%yrs) * plcp(idp)%ruc2))
else
  beadj = pldb(idp)%bio_e
end if
```

Consequences: with `co2_yr.dat` present and a basin value at or below 350 ppm, the CO2 effect on RUE is off for the whole run even when the annual series rises well above it. With the default basin value (400 ppm) the curve is applied in every year, including historical years below the 330 ppm anchor of the curve. The 350 ppm threshold also differs from the 330 ppm anchor used by the curve and by the conductance term in `et_pot.f90`.

**Suggested fix:** gate on the annual value and on the curve anchor, `if (co2y(time%yrs) > 330.) then`.

## 2. Leaf-conductance factor has no range limit

**File:** `src/et_pot.f90`

```fortran
rc = 49. / (1.4 - 0.4 * co2y(time%yrs) / 330.)
rc = rc / (0.5 * (pcom(j)%lai_sum + 0.01) * (1.4 - 0.4 * co2y(time%yrs) / 330.))
```

The factor `1.4 - 0.4*CO2/330` (Easterling et al., 1992) was derived for 330 to 660 ppm. It reaches zero at 1155 ppm and becomes negative above, so canopy resistance becomes infinite and then negative. At about 940 ppm (RCP8.5 around 2100) it is already 0.26, almost a fourfold increase in canopy resistance. SSP5-8.5 concentrations approach the singularity. Below 330 ppm the factor exceeds 1, while the RUE term (issue 1) is meant to be inactive there.

**Suggested fix:** evaluate the factor with `max(330., min(co2_max, co2y(time%yrs)))`, with `co2_max = 660.` by default (optionally a basin parameter), and document the limit.

## Reference

Easterling, W. E., Rosenberg, N. J., McKenney, M. S., Jones, C. A., Dyke, P. T., Williams, J. R. (1992). Preparing the erosion productivity impact calculator (EPIC) model to simulate crop response to climate change and the direct effects of CO2. *Agricultural and Forest Meteorology*, 59, 17-34. https://doi.org/10.1016/0168-1923(92)90084-H
