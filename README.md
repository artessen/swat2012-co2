# SWAT2012 with a time-varying CO2 fertilisation effect

Modified source code of the Soil and Water Assessment Tool, SWAT2012 revision 664. Stock SWAT2012 rev 664 holds atmospheric CO2 constant in time (one value per subbasin, read from the `.sub` files). Here CO2 is read as an annual series from `co2.csv` and used in the Penman-Monteith canopy resistance (leaf conductance, Easterling et al., 1992) and in the radiation-use efficiency of plants (Stockle et al., 1992), so that observed or scenario concentrations (e.g. RCP or SSP pathways) drive plant growth and transpiration year by year.

The development was made for the PhD thesis *Climate change and watershed planning: understanding the related impacts and risks* (Hrast Essenfelder, Ca' Foscari University of Venice) and used, together with a revised irrigation process ([swat2012-irrigation](https://github.com/artessen/swat2012-irrigation)) and an artificial-neural-network coupling not included here, in Essenfelder et al. (2018), *Earth's Future*, [doi:10.1029/2018EF000826](https://doi.org/10.1029/2018EF000826).

This is not an official SWAT release and is not endorsed by the SWAT development team.

## History

| Commit | Content |
|---|---|
| Import stock SWAT2012 rev 664 source | unmodified base |
| Add time-varying CO2 fertilisation effect (2015-2017) | the code as developed for the thesis |
| Build with current gfortran | `build.sh`, and a format fix in `std3.f` without which gfortran 13 builds crash at the first annual summary |
| CO2: robust reader, `.sub` fallback, valid range of conductance term | fixes from the code review |

The code review is in [docs/code_review.md](docs/code_review.md).

## CO2 input

Place `co2.csv` in the model folder (`TxtInOut`). The first line is a header, then one `year, ppmv` pair per line:

```
Annual atmospheric CO2 (ppmv)
1994, 358.13
1995, 359.84
...
```

Every simulated year must be present. Years outside the simulation are ignored and the order does not matter. If `co2.csv` is absent, the model falls back to the CO2 value of each subbasin in the `.sub` files, as stock SWAT2012 does. CO2 is updated on 1 January and held constant through the year.

The leaf-conductance factor $1.4 - 0.4\,\mathrm{CO_2}/330$ is evaluated with CO2 limited to $[330, 660]$ ppmv, the range for which the relation was derived. Without the upper limit the factor reaches zero at 1155 ppmv and becomes negative above it, which high-emission scenarios approach. The radiation-use-efficiency curve is applied for CO2 above 330 ppmv, as in stock SWAT, and saturates on its own. CO2 affects evapotranspiration only when Penman-Monteith is selected (`IPET = 1`), and it also lowers the alfalfa reference PET, so SWAT PET is not comparable with an FAO-56 reference ET under rising CO2.

`data/co2.csv` is the series used with the 2017 code: global-mean CO2 from the CMIP5 RCP concentration data set (Meinshausen et al., 2011), historical values to 2005 followed by RCP4.5 to 2500 (538.36 ppmv in 2100, stabilising at 542.96 ppmv). Being a global mean it runs about 0.5 to 1.2 ppmv below the Mauna Loa annual means of the NOAA Global Monitoring Laboratory, which are the usual observational alternative for historical runs. Replace the file with any other series in the same format, for example SSP concentrations or Mauna Loa observations.

## Build

Requires gfortran (tested with 13.3 on Ubuntu).

```bash
./build.sh            # build/swat_co2
```

```bash
./build.sh debug      # build/swat_co2_debug, with bounds checking and FPE traps
```

## Testing done

An 11-year, 476-HRU project from the thesis work (input data not included) runs to completion with the annual series (CO2 358 to 377 ppmv). With `co2.csv` removed the `.sub` fallback is used and the run completes. A year missing from `co2.csv` stops the run with a message naming the year. There is no automated test suite yet.

## Relation to current SWAT versions

SWAT2012 is maintained with bug fixes only (latest rev 695, February 2025). Since rev 668 it can vary CO2 in time through two `basins.bsn` coefficients (`CO2_X2`, `CO2_X`) that add a quadratic increment each year, which cannot follow a prescribed concentration series. [SWAT+](https://github.com/swat-model/swatplus) already reads an annual CO2 series (`co2_yr.dat`), so this development is superseded there. Two points of the review still apply to SWAT+; draft issue texts are in [docs/upstream_issues_swatplus.md](docs/upstream_issues_swatplus.md).

## Citation

If you use this code, please cite the article and this repository (see [CITATION.cff](CITATION.cff)):

Essenfelder, A. H., Pérez-Blanco, C. D., Mayer, A. S. (2018). Rationalizing systems analysis for the evaluation of adaptation strategies in complex human-water systems. *Earth's Future*, 6(9), 1181-1206. https://doi.org/10.1029/2018EF000826

## Acknowledgements

The development of `swat2012-co2` was assisted by Claude (Anthropic), see [`ACKNOWLEDGEMENTS.md`](ACKNOWLEDGEMENTS.md).

## Licence

The base code is SWAT2012 revision 664, developed by the USDA Agricultural Research Service and Texas A&M AgriLife Research and distributed with its source code at [swat.tamu.edu](https://swat.tamu.edu/software/swat/). It is published there without an explicit licence, and its terms are those set by its developers. The GNU Lesser General Public License applies only to the modifications. The modifications in this repository are © 2015-2026 Arthur Hrast Essenfelder and are released under the GNU Lesser General Public License, version 2.1 or (at your option) any later version, the licence used by SWAT+. See [LICENSE](LICENSE).

## References

Easterling, W. E., Rosenberg, N. J., McKenney, M. S., Jones, C. A., Dyke, P. T., Williams, J. R. (1992). Preparing the erosion productivity impact calculator (EPIC) model to simulate crop response to climate change and the direct effects of CO2. *Agricultural and Forest Meteorology*, 59, 17-34. https://doi.org/10.1016/0168-1923(92)90084-H

Stockle, C. O., Williams, J. R., Rosenberg, N. J., Jones, C. A. (1992). A method for estimating the direct and climatic effects of rising atmospheric carbon dioxide on growth and yield of crops: Part I. Modification of the EPIC model for climate change analysis. *Agricultural Systems*, 38, 225-238. https://doi.org/10.1016/0308-521X(92)90067-X

Meinshausen, M., Smith, S. J., Calvin, K., et al. (2011). The RCP greenhouse gas concentrations and their extensions from 1765 to 2300. *Climatic Change*, 109, 213-241. https://doi.org/10.1007/s10584-011-0156-z

NOAA Global Monitoring Laboratory. Mauna Loa CO2 annual mean data (data before April 1974 from C. D. Keeling, Scripps Institution of Oceanography). https://gml.noaa.gov/ccgg/trends/ (cite the version and access date used).
