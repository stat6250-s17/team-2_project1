*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

*******************************************************************************
This file uses the following analytic dataset to address several research
questions regarding flight delay in US airports
Dataset Name: DelayedFlight.csv created in external file
STAT6250-02_s17-team-02_project1_data_preparation.sas, which is assumed to be
in the same directory as this file
See included file for dataset properties
*******************************************************************************
;

* --- jenner-check adaptation ---------------------------------------------- ;
* The original file opens with an X "cd ..." OS command and then
* %include's '.\STAT6250-02_s17-team-02_project1_data_preparation.sas' by
* relative path to build flights_analytic_file and Delay15. Both are inlined
* below as a small sample carrying the same columns the prep file builds, so
* every PROC step from this file - the one AA actually wrote - runs
* unmodified beneath it;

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

data Delay15;
	set flights_analytic_file;
	where ArrDelay<15;
run;

* --- end jenner-check adaptation -------------------------------------------;


title1
'Research Question: What is the number of delayed departure flights arrived within 15 minutes of the scheduled arrival time?'
;

title2
'Rationale: To identify the number of flight that made an acceptable delay (arrived within 15 min. of the scheduled time)'
;

footnote1
'Based on the above output, the number of delayed flights that arrived within 15 minutes of the scheduled time is 193374 )'
;

footnote2
'this number is obtained from the number of observation in the dataset Delay15 '
;

*
Methodology: using PROC CONTENTS to get then number of observation on the
subset dataset Delay15.

Limitations: it will be helpful to know the precentage of flights that meets our
condition because the presentage tells more than the number by it self. Also,
PROC CONTENTS lists all the information about the dataset not the number of rows
only.

Possible Follow-up Steps: find the precentage of flights that meet the
condition
;

proc contents
    data=Delay15 varnum
    ;
run;

title;
footnote;




title1
'Research Question: Considering delayed departure time, which three airports have the worst performance?'
;

title2
'Rationale: To identify the 3 airports that have the highest frequency of delayed flights)'
;

footnote1
'Based on the above output,  CMX , PLN, and SPI have the highest number of delayed departure time '
;

*
Methodology: Use PROC PRINT to print just the first 3 observations from the
temporary dataset.

Limitations: This methodology does not account for Origion with missing data.

Possible Follow-up Steps: checking the number of missing values in DepDelay
so that the means computed is more accurate.
;

proc means noprint data=flights_analytic_file;
	class Origin;
	var DepDelay;
	output out=temp;
run;

proc sort
	nodupkey
	data=temp (where=(_STAT_="MEAN"))
	;
	by
	descending DepDelay
	;
run;

proc print
    noobs
        data=temp(obs=3)
    ;
    id
        Origin
    ;
    var
        DepDelay
    ;
run;
title;
footnote;




title1
'Research Question: What is the percentage of the delayed flights were cancelled per carrier?'
;

title2
'Rationale: To identify the frequency of cancelled flights per carrier)'
;

footnote1
'The table above shows the frequency and the precentage of cancelled flights based on the total number of cancelled flights'
;

*
Methodology: Using PROC FREQ to create a table of frequency for cancelled
 flights per carrier.

Limitations: This methodology does not account for missing data nor the number
of total flights per carrier .

Possible Follow-up Steps: checking the Cancelled variable for any missing data
so that the means computed is more accurate.
;

proc freq
        data=flights_analytic_file
    ;
    table
        Cancelled*UniqueCarrier
    ;
run;
title;
footnote;
