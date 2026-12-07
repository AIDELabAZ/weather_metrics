* project: wb weather - metric
* created on: jan 2024
* created by: cda
* edited on: 30 Nov 2026
* edited by: jdm
* stata v.19.5

* does
	* take 8.5 hours to run, most (8 hrs) cleaning weather data
	* establishes an identical workspace between users
	* sets globals that define absolute paths
	* serves as the starting point to find any do-file, dataset or output
	* runs all do-files needed for data work
	* loads any user written packages needed for analysis

* assumes
	* access to all data and code

* TO DO:
	* done


**********************************************************************
**# 0 - setup
**********************************************************************

* set $pack to 0 to skip package installation
	global		pack 	0

* specify the stata version in use
	global		stataVersion	19.5
	version		$stataVersion


**********************************************************************
**## 0.1 - create user-specific paths
**********************************************************************

* copy a user block and edit its username and paths for another machine
	if `"`c(username)'"' == "jdmichler" {
		global		code	"C:/Users/jdmichler/git/AIDELabAZ/weather_metrics"
		global		base	"C:/Users/jdmichler/OneDrive - University of Arizona/weather_and_agriculture"
	}
	if `"`c(username)'"' == "jdmic" {
		global		code	"C:/Users/jdmic/git/weather_metrics"
		global		base	"C:/Users/jdmic/OneDrive - University of Arizona/weather_and_agriculture"
	}
	else if `"`c(username)'"' == "aljos" {
        global 		code  	"C:/Users/aljos/git/weather_metrics"
		global 		base	"C:/Users/aljos/OneDrive - University of Arizona/weather_and_agriculture"
    }	
	else if `"`c(username)'"' == "annal" {
		global		code	"C:/Users/annal/Documents/git/weather_metrics"
		global		base	"C:/Users/annal/OneDrive - University of Arizona/weather_and_agriculture"
	}
	else if `"`c(username)'"' == "ca558" {
		global		code	"C:/Users/ca558/Documents/GitHub/weather_metrics"
		global		base	"C:/Users/ca558/OneDrive - University of Arizona/weather_and_agriculture"
	}
	else {
		display		as error "Add your username and paths to section 0.1."
		error		198
	}

* define shared inputs and project outputs under this user's data root
	global		raw		"$base/raw_lsms_data"
	global		wraw	"$base/weather_data"
	global		data	"$base/weather_metrics_data"

* create the project output folders
	do			"$code/setup_paths.do"


**********************************************************************
**## 0.2 - check required packages
**********************************************************************

* install packages if global is set to 1
	if $pack == 1 {

	* for packages/commands, make a local containing any required packages
	* temporarily set delimiter to ; so can break the line
		#delimit ;
		loc userpack = "blindschemes mdesc estout distinct winsor2 unique
			palettes catplot colrspace carryforward missings coefplot" ;
		#delimit cr

	* install packages that are on ssc
		foreach package in `userpack' {
			capture : which `package', all

			if (_rc) {
				capture window stopbox rusure ///
					"You are missing some packages." ///
					"Do you want to install `package'?"

				if _rc == 0 {
					capture ssc install `package', replace

					if (_rc) {
						window stopbox rusure ///
							`"This package is not on SSC. Do you want to proceed without it?"'
					}
				}
				else {
					exit 199
				}
			}
		}

	* install -wxsum- package
		net install wxsum, ///
			from(https://raw.githubusercontent.com/jdavidm/wxsum/main/) replace

	* install -xfill and nwcommands packages
		net install xfill, replace from(https://www.sealedenvelope.com/)

	* update all ado files
		ado update, update

	* set graph and Stata preferences
		set			scheme plotplain, perm
		set			more off
		set			maxvar 120000, perm
	}


**********************************************************************
**# 1 - run weather data cleaning .do file
**********************************************************************

/*	this code requires access to the weather data sets, which are confidential
	and held by the World Bank. They are not publically available

	do			"$code/ethiopia/weather_code/eth_ess_masterdo.do"
	do			"$code/malawi/weather_code/mwi_ihs_masterdo.do"
	do			"$code/niger/weather_code/ngr_ecvma_masterdo.do"
	do			"$code/nigeria/weather_code/nga_ghs_masterdo.do"
	do			"$code/tanzania/weather_code/tza_nps_masterdo.do"
	do			"$code/uganda/weather_code/uga_unps_masterdo.do"
*/


**********************************************************************
**# 2 - run household data cleaning .do files and merge with weather data
**********************************************************************

/*	this code requires a user to have downloaded the publically available
	household data sets and placed them into the folder structure detailed
	in the readme file accompanying this repo. 

	do			"$code/ethiopia/household_code/eth_hh_masterdo.do"
	do			"$code/malawi/household_code/mwi_hh_masterdo.do"
	do			"$code/niger/household_code/ngr_hh_masterdo.do"
	do			"$code/nigeria/household_code/nga_hh_masterdo.do"
	do			"$code/tanzania/household_code/tza_hh_masterdo.do"
	do			"$code/uganda/household_code/uga_hh_masterdo.do"
*/


**********************************************************************
**# 3 - build panel and run regressions .do files
**********************************************************************
/*
	do			"$code/analysis/reg_code/panel_build.do"
	do			"$code/analysis/reg_code/regressions.do"
*/


**********************************************************************
**# 4 - run analysis .do files
**********************************************************************

	do			"$code/analysis/viz_code/metric_sum.do"
/*	do			"$code/analysis/reg_code/metric_boot.do"
	do			"$code/analysis/viz_code/metric_coeff_vis.do"
	do			"$code/analysis/viz_code/metric_comp_vis.do"

* build the selection-frontier and spatial estimates
	do			"$code/analysis/reg_code/metric_keys.do"
	do			"$code/analysis/reg_code/metric_front.do"
	do			"$code/analysis/reg_code/metric_geo.do"
	do			"$code/analysis/reg_code/metric_space.do"

* generate frontier, spatial and manuscript appendix exhibits
	do			"$code/analysis/viz_code/metric_front_vis.do"
	do			"$code/analysis/viz_code/metric_space_vis.do"
	do			"$code/analysis/viz_code/metric_app_fit.do"
	python script "$code/analysis/viz_code/metric_app_fit.py", args("$data")

* additional native Stata exhibits require the archived front_payoff_values.csv
	do			"$code/analysis/viz_code/metric_app_vis.do"

/* END */
