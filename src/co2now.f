      real function co2now(j)

!!    ~ ~ ~ PURPOSE ~ ~ ~
!!    returns the atmospheric CO2 concentration for HRU j on the current
!!    day: the annual value from co2.csv when that file was read, otherwise
!!    the value of the HRU's subbasin from the .sub file (stock behaviour)

!!    ~ ~ ~ INCOMING VARIABLES ~ ~ ~
!!    name        |units         |definition
!!    ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~
!!    co2(:)      |ppmv          |annual CO2 concentration (co2.csv)
!!    co2sub(:)   |ppmv          |CO2 concentration of each subbasin (.sub)
!!    curyr       |none          |current year in simulation (sequence)
!!    hru_sub(:)  |none          |subbasin number of HRU
!!    ico2file    |none          |1 if co2.csv was read, 0 otherwise
!!    j           |none          |HRU number
!!    ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~

!!    ~ ~ ~ ~ ~ ~ END SPECIFICATIONS ~ ~ ~ ~ ~ ~

      use parm
      implicit none

      integer, intent (in) :: j

      if (ico2file == 1) then
        co2now = co2(curyr)
      else
        co2now = co2sub(hru_sub(j))
      end if

      return
      end
