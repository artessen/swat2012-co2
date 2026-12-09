      subroutine readco2

!!     ~ ~ ~ PURPOSE ~ ~ ~
!!     reads in the input data for the yearly CO2 concentration
     
!!     ~ ~ ~ INCOMING VARIABLES ~ ~ ~
!!     name         |units         |definition
!!     ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~
!!     iyr          |year          |beginning year of simulation
!!     nbyr         |none          |number of years simulated
!!     ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~

!!     ~ ~ ~ OUTGOING VARIABLES ~ ~ ~
!!     name         |units         |definition
!!     ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~
!!     co2(:)       |ppmv          |atmospheric CO2 concentration
!!     ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~

!!     ~ ~ ~ LOCAL DEFINITIONS ~ ~ ~
!!     name         |units         |definition
!!     ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~
!!     i            |none          |counter
!!     iyear        |none          |current year being read
!!     filecheck    |logical       |file exist boolean
!!     ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~

!!     ~ ~ ~ ~ ~ ~ END SPECIFICATIONS ~ ~ ~ ~ ~ ~

      use parm
      implicit none

      integer :: ii, iyear
      logical :: filecheck

!!    initialize variables
      ii = 0
      iyear = 0
      
!!    read data from the co2.csv file
      inquire(file="co2.csv", exist=filecheck)
      if (filecheck) then
        open(9330, file="co2.csv", action='read', status='old')
!!      skip first line
        read(9330, *)
!!      read co2.csv file and attribute co2 values to co2(:) array
        do
          read (9330,*) iyear, co2(1)
!!        check if iyear is equal to iyr (beginning year of simulation)
          if (iyear == iyr) then
		        do ii = 2, nbyr
			        read (9330,*) iyear, co2(ii)
			      end do
        		exit  !! Quit reading the co2.csv file
		      end if
        end do
!!      close the co2.csv file
        close (9330)
      else
!!      Display error message and halt execution
        write(*,*) "File co2.csv not found."
        stop
      end if

      return
      
      end
