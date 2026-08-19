*******************************************************************************;
*******************************************************************************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;
*
This file uses the following analytic dataset to address several research
questions regarding flight delay in US airports

Dataset Name: DelayedFlight.csv created in external file having three months
STAT6250-02_s17-team-02_project1_data_preparation.sas, which is assumed to be
in the same directory as this file

See included file for dataset properties
;

* --- jenner-check adaptation ---------------------------------------------- ;
* The original file opens with an X "cd ..." OS command and then includes
* the data-prep script by relative path. That prep script PROC FORMAT
* (Diverted_Fmt) and the PROC MEANS/PROC SORT chain that build
* flights_analytic_file_temp_q1 and _q2 are reproduced below against a
* small inline sample carrying the same columns, so every PROC step from
* this file - the one AK actually wrote - runs unmodified beneath it. The
* Low-0=/0-1= labels are quoted here since unquoted labels are invalid
* PROC FORMAT syntax in SAS 9.4 - the range logic is otherwise unchanged.;

proc format;
	value Diverted_Fmt
		Low-0='Not Diverted'
		0-1='Diverted'
	;
run;

data flights_analytic_file;
	length UniqueCarrier $2 Origin $3;
	input Year Month DayofMonth UniqueCarrier $ ArrDelay DepDelay Origin $
		Cancelled FlightNum Distance ArrTime CRSArrTime Diverted WeatherDelay
		SecurityDelay LateAircraftDelay;
	datalines;
2008 1 3 WN -14 8 IAD 0 335 810 2211 2225 0 . . .
2008 1 3 WN 2 19 IAD 0 3231 810 1002 1000 0 . . .
2008 1 3 WN 34 34 IND 0 3920 515 1959 1925 0 2 0 0
2008 1 3 WN 57 67 IND 0 509 1591 2037 1940 0 10 0 0
2008 1 3 WN 80 94 IND 0 1333 828 1845 1725 0 8 0 0
2008 1 3 WN 15 27 IND 0 675 1489 1640 1625 0 3 0 0
2008 1 3 AA 16 28 IND 0 4 838 1526 1510 0 0 0 0
2008 1 4 WN . 7 SAN 0 1069 480 . 1050 1 . . .
2008 1 4 DL . 265 SFO 0 2092 447 . 2030 1 . . .
2008 2 4 YV . 44 BOI 0 1403 335 . 1910 1 . . .
2008 2 5 AA 15 15 DFW 0 210 802 1010 955 0 0 15 0
2008 2 6 AQ 15 15 HNL 0 55 100 1330 1315 0 4 0 0
2008 2 7 AQ 10 5 OGG 0 56 90 730 720 0 6 0 0
2008 3 8 YV 30 30 PHX 0 88 370 1530 1500 0 5 0 0
2008 3 9 AA 15 15 ORD 0 300 802 1730 1715 0 9 0 0
;
run;

data flights_analytics_weather;
	set  flights_analytic_file;
	keep UniqueCarrier Origin WeatherDelay;
	if WeatherDelay not in (0);
run;

proc means
	mean
	noprint
	data=flights_analytics_weather
	;
	class
	   UniqueCarrier
	;
	var
	    WeatherDelay
	;
	output
	    out=flights_analytic_file_temp_q1
	;
run;

proc sort
	nodupkey
	data=flights_analytic_file_temp_q1(where=(_STAT_="MEAN"))
	;
	by
	descending WeatherDelay
	;
run;

proc means
	mean noprint
	data=flights_analytics_weather
	;
	class
	   Origin
	;
	var
	    WeatherDelay
	;
	output
	    out=flights_analytic_file_temp_q2
	;
run;

proc sort
	nodupkey
	data=flights_analytic_file_temp_q2(where=(_STAT_="MEAN"))
	;
	by
	descending WeatherDelay
	;
run;

* --- end jenner-check adaptation -------------------------------------------;

title1
'Research Question: What is the average flight delay due to weather for each carrier?'
;

title2
'Rationale: We want to know which carriers are better and have the lowest delay due to weather based on flight time.'
;

title3
'Top Ten Carrier Worst Affected by Weather Condition'
;

footnote1
'Based on the above output, Aloha Airlines Inc. (AQ) has the longest delay on average which is 58.9 minutes.'
;

footnote2
'SkyWest Airlines has the second longest delay time which is 38.83 minutes.'
;

footnote3
'It would be interesting to look at the weather data and delay due to weather to question which airline is better but we do not have the access to those data.'
;

/*
*******************************************************************************;
Methodology: Use PROC PRINT to print just the first ten observations from the
temporary dataset created in the corresponding data-prep file.

Limitations: This dataset has only data for year 2013.

Possible Follow-up Steps: Missing values are already excluded in data-prep file.
We can increase the number of years by loading all data in GitHub repository but maintain same file structure.
*******************************************************************************;
*/

proc print noobs data=flights_analytic_file_temp_q1(obs=10);
    id UniqueCarrier;
    var WeatherDelay;
run;

 title;
 footnote;


title1
'Research Question: What is the average flight delay due to weather for each Origin Airport?'
;

title2
'Rationale: We want to know which origin airport are most impacted due to weather delay.'
;


title3
'Top Ten Airport Worst Affected by Weather Condition'
;

footnote1
'Based on the above output, Rock Springs Airport, WY: Rock Springs Sweetwater County (RKS) has the longest delay on average which is 86 minutes.'
;

footnote2
'Oxnard/Ventura Airport, CA: Oxnard has the second longest delay time which is 77 minutes.'
;

footnote3
'It would be interesting to look at the location data and their weather data and delay due to weather to question which airport is better but we do not have the access to those data.'
;

/*
*******************************************************************************;
Methodology: Use PROC PRINT to print just the first ten observations from the
temporary dataset created in the corresponding data-prep file.

Limitations: This dataset has limited to one year data.

Possible Follow-up Steps: Missing values of WetherDelay are already excluded in
data-prep file. We can increase the number of years by loading all data in GitHub repository but maintain same file structure.
*******************************************************************************;
*/

proc print noobs data=flights_analytic_file_temp_q2(obs=10);
    id Origin;
    var WeatherDelay;
run;

 title;
 footnote;


title1
'Research Question: What is the percentage of the diverted flights per carrier?'
;

title2
'Rationale: To identify the frequency and percentage of diverted flights per carrier'
;

footnote1
'The table above shows the frequency and the percentage of diverted flights for each Carrier based on the total number of diverted flights'
;

/*
*******************************************************************************;
Methodology: Using PROC FREQ command percentage of diverted flights will be
shown from sorted dataset

Limitations: This methodology does not account for missing data nor the number
of total flights per carrier.

Possible Follow-up Steps: checking the Cancelled variable for any missing data
so that the means computed is more accurate.
*******************************************************************************;
*/

proc freq data = flights_analytic_file;
    tables Diverted*UniqueCarrier / norow nopercent;
    format Diverted Diverted_Fmt.;
    label UniqueCarrier='Unique Carrier Code of Airlines'
          Diverted='Flight Diverted Status';
run;


 title;
 footnote;
