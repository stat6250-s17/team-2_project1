*******************************************************************************;
**************** 80-character banner for column width reference ***************;
* (set window width to banner width to calibrate line length to 80 characters *;
*******************************************************************************;

*
[Dataset Name] Airlines Delay

[Experimental Units] Flight

[Number of Observations] 573,903   *(Changes: we picked 3 months of data flights
from Jan to March 2008)*

[Number of Features] 29

[Data Source] http://stat-computing.org/dataexpo/2009/2008.csv.bz2

[Data Dictionary] https://www.kaggle.com/giovamata/airlinedelaycauses

[Unique ID Schema] Composite key, a combination of the columns: UniqueCarrier,
FlightNum, Year, Month and DayofMonth .
;

* create output formats;

* jenner-check note: the original repo script has this as
  Low-0=Not Diverted / 0-1=Diverted (unquoted labels), which is invalid
  PROC FORMAT syntax in SAS 9.4 (VALUE labels must be quoted text), quoted
  here so the step parses - the range logic itself is unchanged;
proc format;
	value Diverted_Fmt
		Low-0='Not Diverted'
		0-1='Diverted'
	;
run;


* --- jenner-check adaptation ---------------------------------------------- ;
* The original step here used PROC HTTP to fetch DelayedFlight.csv (the full
* ~574K-row 2008 ASA DataExpo airline on-time performance extract) from GitHub
* over the wire. That download is replaced with a small inline sample carrying
* the exact same 29 columns so the rest of the script's logic - the dedup
* check, the analytic-file build, and every downstream PROC MEANS/PROC SORT
* step used by all three analysis files in this repo - runs unmodified below;
data flights_raw;
	length UniqueCarrier $2 TailNum $6 Origin $3 Dest $3 CancellationCode $1;
	infile datalines dsd missover;
	input Year Month DayofMonth DayOfWeek DepTime CRSDepTime ArrTime CRSArrTime
		UniqueCarrier $ FlightNum TailNum $ ActualElapsedTime CRSElapsedTime
		AirTime ArrDelay DepDelay Origin $ Dest $ Distance TaxiIn TaxiOut
		Cancelled CancellationCode $ Diverted CarrierDelay WeatherDelay
		NASDelay SecurityDelay LateAircraftDelay;
	datalines;
2008,1,3,4,2003,1955,2211,2225,WN,335,N712SW,128,150,116,-14,8,IAD,TPA,810,4,8,0,N,0,.,.,.,.,.
2008,1,3,4,754,735,1002,1000,WN,3231,N772SW,128,145,113,2,19,IAD,TPA,810,5,10,0,N,0,.,.,.,.,.
2008,1,3,4,1829,1755,1959,1925,WN,3920,N464WN,90,90,77,34,34,IND,BWI,515,3,10,0,N,0,2,0,0,0,32
2008,1,3,4,1937,1830,2037,1940,WN,509,N763SW,240,250,230,57,67,IND,LAS,1591,3,7,0,N,0,10,0,0,0,47
2008,1,3,4,1644,1510,1845,1725,WN,1333,N334SW,121,135,107,80,94,IND,MCO,828,6,8,0,N,0,8,0,0,0,72
2008,1,3,4,1452,1425,1640,1625,WN,675,N286WN,228,240,213,15,27,IND,PHX,1489,7,8,0,N,0,3,0,0,0,12
2008,1,3,4,1323,1255,1526,1510,AA,4,N674AA,123,135,110,16,28,IND,TPA,838,4,9,0,N,0,0,0,0,0,16
2008,1,4,5,922,915,.,1050,WN,1069,N630WN,.,95,.,.,7,SAN,SMF,480,.,12,0,N,1,.,.,.,.,.
2008,1,4,5,2325,1900,.,2030,DL,2092,N302SW,.,90,.,.,265,SFO,SAN,447,.,11,0,N,1,.,.,.,.,.
2008,2,4,5,1949,1905,.,1910,YV,1403,N504SW,.,65,.,.,44,BOI,RNO,335,.,11,0,N,1,.,.,.,.,.
2008,2,5,2,845,830,1010,955,AA,210,N123AA,85,85,70,15,15,DFW,ORD,802,5,10,0,N,0,0,0,15,0,0
2008,2,6,3,1200,1145,1330,1315,AQ,55,N201AQ,90,90,78,15,15,HNL,OGG,100,3,9,0,N,0,4,0,0,0,15
2008,2,7,4,600,555,730,720,AQ,56,N202AQ,90,85,75,10,5,OGG,HNL,100,3,7,0,N,0,6,0,0,0,10
2008,3,8,6,1400,1330,1530,1500,YV,88,N505SW,90,90,75,30,30,PHX,LAX,370,4,11,0,N,0,5,0,0,0,25
2008,3,9,7,1600,1545,1730,1715,AA,300,N124AA,90,90,78,15,15,ORD,DFW,802,3,9,0,N,0,9,0,0,0,15
;
run;

* check raw flights dataset for duplicates with respect to its composite key;
proc sort
	nodupkey
	data=flights_raw
	dupout=flights_raw_dups
	out=_null_
   ;
   by
        Month
        DayofMonth
        FlightNum
   ;
run;

* build analytic dataset from flights dataset with the least number of columns
and minimal cleaning/transformation needed to address research questions in
corresponding data-analysis files;

data flights_analytic_file;
	retain
		Year
		Month
		DayofMonth
		UniqueCarrier
		ArrDelay
		DepDelay
		Origin
		Cancelled
		FlightNum
		Distance
		ArrTime
		CRSArrTime
		DepDelay
		Diverted
		WeatherDelay
		SecurityDelay
		LateAircraftDelay
		;
	keep
		Year
		Month
		DayofMonth
		UniqueCarrier
		ArrDelay
		DepDelay
		Origin
		Cancelled
		FlightNum
		Distance
		ArrTime
		CRSArrTime
		DepDelay
		Diverted
		WeatherDelay
		SecurityDelay
		LateAircraftDelay
		;
	set flights_raw;
run;


*
Use Where to create a subset data that meets our criteria "arrived
within 15 minutes of the scheduled arrival time".
;

data Delay15;
	set flights_analytic_file;
	where ArrDelay<15;
run;

*
Use PROC MEANS to compute the mean of DepDelay for each Origin
"Departure Airports", and output the results to a temportatry dataset "temp".
Use PROC SORT extract and sort just the means the temporary dateset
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


*
Use DATA statement to create new weather dataset flights_analytics_weather
having only required field UniqueCarrier, Origin and WeatherDelay to analyze
the weather delay impact on each Origin Airport UniqueCarrier and by excluding
the records where there is no delay due to weather.
;

data flights_analytics_weather;
	set  flights_analytic_file;
	keep UniqueCarrier Origin WeatherDelay;
	if WeatherDelay not in (0);
run;

*
Use PROC MEANS to compute the mean of WeatherDelay for each Airline, and
output the results to a temporary dataset "flights_analytic_file_temp_q1".

Use PROC SORT extract and sort just the means the temporary dataset.
;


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

*
Use PROC MEANS to compute the mean of WeatherDelay for each Origin Airport, and
output the results to a temporary dataset "flights_analytic_file_temp_q2".

Use PROC SORT extract and sort just the means the temporary dataset.
;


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




*
Use PROC SORT to sort the flights_analytic_file datset by Unique Airline Code and
save sorted dataset as flights_analytic_file_sorted.
;



proc sort
	nodupkey
	data=flights_analytic_file
	out=flights_analytic_file_sorted
	;
	by
	UniqueCarrier
	;
run;

proc print data=flights_analytic_file_sorted noobs;
run;
