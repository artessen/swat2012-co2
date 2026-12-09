      subroutine readco2

!!    ~ ~ ~ PURPOSE ~ ~ ~
!!    reads the annual atmospheric CO2 concentration from co2.csv
!!    (first line: header; then one 'year, ppmv' pair per line, in any
!!    order, list-directed). Years outside the simulation are ignored.
!!    If co2.csv is absent the CO2 value of each subbasin (.sub) is used,
!!    as in stock SWAT. Every simulated year must be present in the file.

!!    ~ ~ ~ INCOMING VARIABLES ~ ~ ~
!!    name         |units         |definition
!!    ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~
!!    iyr          |year          |beginning year of simulation
!!    nbyr         |none          |number of years simulated
!!    ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~

!!    ~ ~ ~ OUTGOING VARIABLES ~ ~ ~
!!    name         |units         |definition
!!    ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~
!!    co2(:)       |ppmv          |atmospheric CO2 concentration by year
!!    co2_gl_max   |ppmv          |upper limit of CO2 in the leaf-conductance
!!                 |              |term (etpot.f)
!!    ico2file     |none          |1 if co2.csv was read, 0 otherwise
!!    ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~

!!    ~ ~ ~ ~ ~ ~ END SPECIFICATIONS ~ ~ ~ ~ ~ ~

      use parm
      implicit none

      integer :: ii, iyear, eof
      real :: xco2
      logical :: filecheck

!!    upper limit of the Easterling et al. (1992) leaf-conductance relation
      co2_gl_max = 660.

      ico2file = 0
      co2 = 0.

      inquire (file="co2.csv", exist=filecheck)
      if (.not. filecheck) then
        write (*,*) "co2.csv not found: using the CO2 value of each",
     &              " subbasin (.sub file)"
        return
      end if

      open (9330, file="co2.csv", action='read', status='old')
      read (9330, *, iostat=eof)                    !! header line
      do
        read (9330, *, iostat=eof) iyear, xco2
        if (eof < 0) exit
        if (eof > 0) then
          write (*,*) "co2.csv: cannot read a 'year, ppmv' line"
          stop
        end if
        ii = iyear - iyr + 1
        if (ii >= 1 .and. ii <= nbyr) co2(ii) = xco2
      end do
      close (9330)

      do ii = 1, nbyr
        if (co2(ii) <= 0.) then
          write (*,*) "co2.csv: no positive CO2 value for year ",
     &                iyr + ii - 1
          stop
        end if
      end do

      ico2file = 1
      write (*,'(a,i5,a,f8.2,a,i5,a,f8.2,a)') " CO2 from co2.csv:",
     &  iyr, " =", co2(1), " ppmv ...", iyr + nbyr - 1, " =",
     &  co2(nbyr), " ppmv"

      return
      end
