*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;
*
This file uses the following analytic dataset to address several research
questions regarding delayed flight for a bunch of carriers.

Dataset Name: DelayedFlight created in external file
STAT6250-02_s17-team-2_project1_data_preparation.sas, which is assumed to be
in the same directory as this file

See included file for dataset properties
;

* --- jenner-check adaptation ---------------------------------------------- ;
* The original file opens with an X "cd ..." OS command and then includes
* the data-prep script by relative path - that is replaced below with an
* inline sample carrying the columns flights_analytic_file needs, so the
* PROC MEANS/PROC SORT/PROC PRINT/PROC FREQ steps KV wrote run unmodified.
* Two mechanical fixes to KV's own code are applied below. First, the
* first research-question block's PROC FORMAT/PROC PRINT is missing a
* statement terminator and a closing RUN for PROC FORMAT in the repo
* version, added here without changing which carrier gets which label.
* Second, the PROC FORMAT VALUE label is quoted, since the repo version
* uses an unquoted label, which is invalid PROC FORMAT syntax in SAS 9.4.;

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
2008 1 4 YV . 265 SFO 0 2092 447 . 2030 1 . . .
2008 2 4 YV . 44 BOI 0 1403 335 . 1910 1 . . .
2008 2 5 AA 15 15 DFW 0 210 802 1010 955 0 0 15 0
2008 2 6 AQ 15 15 HNL 0 55 100 1330 1315 0 4 0 0
2008 2 7 AQ 10 5 OGG 0 56 90 730 720 0 6 0 0
2008 3 8 YV 30 30 PHX 0 88 370 1530 1500 0 5 0 0
2008 3 9 AA 15 15 ORD 0 300 802 1730 1715 0 9 0 0
;
run;

* --- end jenner-check adaptation -------------------------------------------;

title1
'Research Question: What is the average flight delay time for each carrier?'
;

title2
'Rationale: We want to know which carriers are better and have the lowest flight delay time.'
;

footnote1
'Based on the above output, Messa Airline Inc. (YV) has the longest flight delay time on average which is 62 minutes.'
;

footnote2
'Aloha Airlines has the lowest flight delay time which is 21 minutes.'
;

footnote3
'It would be interesting to look at the flight ticket cost to help with the question which airline is better but we do not have the access to those data.'
;


*
Methodology: Use PROC MEANS to compute the mean of ArrDelay (arrive delay time),
and output the results to a temporary dataset. Use PROC SORT extract and sort
just the means of the temporary dataset and we want to sort by UniqueCarrier.

Limitations: This methodology does not account for missing values for arrive
delay time and as well as missing labels for carrier names.

Possible Follow-up Steps: We can clean the data and convert missing values to
"." so that SAS knows it's a missing value and exclude it from the calculation
of Mean.
;

proc means mean noprint data=flights_analytic_file;
    class UniqueCarrier;
    var ArrDelay;
    output out=flights_analytic_file_temp;
run;

proc sort data=flights_analytic_file_temp(where=(_STAT_="MEAN"));
    by descending ArrDelay;
run;

proc format;
	value $UniqueCarrier
		'YV' = 'Messa Airline Inc. (YV)'
	;
run;
proc print noobs data=flights_analytic_file_temp;
    id UniqueCarrier;
    var ArrDelay;
    where not(missing(UniqueCarrier));
    format UniqueCarrier $UniqueCarrier.;
run;
title;
footnote;


title1
'Research Question: What is the average flight delay time correspoding to the month of the year?'
;

title2
'Rational: We want to know which months tend to have higher delay time so we can avoid traveling during those months.'
;

footnote1
'Janaury seems to be the month that has the lowest flight delay time which is about 42 minutes on average.'
;


footnote2
'March has the highest flight delay time which is about 45 minutes on average.'
;

footnote3
'So the best month to travel with the lowest flight delay time is Janaury. It would be interesting to look a bit deeper at the months across all the carriers.'
;

*
Methodology: Use PROC MEANS to compute mean of ArrDelay, and output the
results to a temporary dataset. use PROC SORT extract and sort by the month
from the temporary dataset.

Limitations: This methodology does not account for missing values for arrive
delay time and as well as missing labels for months.

Possible Follow-up Steps: We can clean the data and convert missing values cell
to "." so that SAS knows it's a missing value and exclude it from the
calculation of Mean.
;


proc means mean noprint data=flights_analytic_file;
    class Month UniqueCarrier;
    var ArrDelay;
    output out=flights_analytic_file_temp;
run;

proc sort data=flights_analytic_file_temp(where=(_STAT_="MEAN"));
    by descending ArrDelay;
run;

proc print noobs data=flights_analytic_file_temp;
    id Month;
    var ArrDelay;
    where not(missing(Month));
run;
title;
footnote;


title1
'Research Question: Number of flight for each carrier?'
;

title2
'Rationale: For investors who want to invest in airline stock, they might want to know which carrier has the most number of flights and which carrier has the lowest number of flights'
;

footnote1
'Southwest Airlines Co. (WN)  seems to have the highest number of flight with 114664 flights in three months compared to other carriers.'
;

footnote2
'Aloha Airlines Inc. (AQ) seems to have the lowest number of flight with only 750 flights in three months compared to other carriers.'
;

footnote3
'This might not be a good comparison by just looking at the lowest and highest number of flight. We also need to take into the account of how many aircrafs they have and the size of the aircraft and we do not access to those data.'
;


*
Methodology: Use PROC FREQ to count all the number of flight across all carriers.

Limitations: This methodology does not account for missing values for some carriers.

Possible Follow-up Steps: We can clean the data and convert missing values cell
to "." so that SAS knows it's a missing value and exclude it from the
calculation of Mean. We can also collect data regarding number of aircraft and
aircraft size to add more dept into this reserach question.
;

proc freq data = flights_analytic_file order=freq;
	table UniqueCarrier;
run;
title;
footnote;
