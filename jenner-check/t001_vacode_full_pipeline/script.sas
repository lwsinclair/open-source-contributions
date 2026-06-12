/* Race-and-Ethnicity VA code: wide-to-long converter (after Jessica Song's VAcode_July.sas).
   The original two PROC IMPORT steps loaded local XLSX workbooks; here a small sample of the
   same column shape is supplied inline so the bundle is self-contained. The transpose / merge /
   conversion / proportion logic is carried over unchanged. Sample scaled to three days of counts. */

/* Sample wide-format counts (stands in for July_Wide.xlsx); counts kept character as the original XLSX import produced, so the downstream INPUT() conversion runs. */
data Wider;
  length Health_District $20 County_Name $20 White_Count $8 White_Count_1 $8 White_Count_2 $8
         Black_Count $8 Black_Count_1 $8 Black_Count_2 $8 Asian_Count $8 Asian_Count_1 $8
         Asian_Count_2 $8 Native_Count $8 Native_Count_1 $8 Native_Count_2 $8 Pacific_Count $8
         Pacific_Count_1 $8 Pacific_Count_2 $8 TwoPlus_Count $8 TwoPlus_Count_1 $8
         TwoPlus_Count_2 $8 Other_Count $8 Other_Count_1 $8 Other_Count_2 $8 Unk_Count $8
         Unk_Count_1 $8 Unk_Count_2 $8 Hispanic_Count $8 Hispanic_Count_1 $8 Hispanic_Count_2 $8
         NonHispanic_Count $8 NonHispanic_Count_1 $8 NonHispanic_Count_2 $8 Unspec_Count $8
         Unspec_Count_1 $8 Unspec_Count_2 $8;
  input Health_District $ County_Name $ White_Count $ White_Count_1 $ White_Count_2 $
        Black_Count $ Black_Count_1 $ Black_Count_2 $ Asian_Count $ Asian_Count_1 $
        Asian_Count_2 $ Native_Count $ Native_Count_1 $ Native_Count_2 $ Pacific_Count $
        Pacific_Count_1 $ Pacific_Count_2 $ TwoPlus_Count $ TwoPlus_Count_1 $ TwoPlus_Count_2 $
        Other_Count $ Other_Count_1 $ Other_Count_2 $ Unk_Count $ Unk_Count_1 $ Unk_Count_2 $
        Hispanic_Count $ Hispanic_Count_1 $ Hispanic_Count_2 $ NonHispanic_Count $
        NonHispanic_Count_1 $ NonHispanic_Count_2 $ Unspec_Count $ Unspec_Count_1 $
        Unspec_Count_2 $;
datalines;
Central Richmond 120 131 142 80 84 88 15 16 17 3 3 4 1 1 2 9 10 11 12 13 14 5 5 6 40 42 44 150 158 166 8 9 10
Eastern Norfolk 95 99 104 140 146 153 22 23 24 5 6 6 2 2 3 13 14 15 18 19 20 9 9 10 48 50 53 170 178 187 9 10 11
Northern Fairfax 200 210 221 60 63 66 30 31 33 2 2 3 1 1 1 14 15 16 20 21 22 7 7 8 55 57 60 210 219 229 11 12 13
;
run;

/* Sample county proportions (stands in for Virginia_Proportions.xlsx). */
data County;
  length Health_District $20 County_Name $20;
  input Health_District $ County_Name $ White_Prop Black_Prop Asian_Prop Native_Prop
        Pacific_Prop Other_Prop TwoPlus_Prop Hispanic_Prop NonHispanic_Prop;
datalines;
Central Richmond 0.45 0.47 0.04 0.005 0.001 0.02 0.014 0.07 0.93
Eastern Norfolk 0.42 0.43 0.05 0.008 0.002 0.03 0.06 0.08 0.92
Northern Fairfax 0.60 0.28 0.07 0.004 0.001 0.02 0.025 0.09 0.91
;
run;

proc sort data=wider; by Health_District; run;
proc contents data=wider; run;


data wide; merge wider County; by Health_District;
if Health_District = "" then delete; run;


proc sort data=wide; by County_Name; run;


proc transpose data=wide out=longWhite prefix=White_Count;
by County_Name;
var White_Count White_Count_1-White_Count_2;
run; /*This code has all the counts for whites in each health district. Also has _LABEL_ & _NAME_*/

/*Repeating code for each Race/Ethnicity field*/
proc transpose data=wide out=longBlack prefix=Black_Count;
by County_Name;
var Black_Count Black_Count_1-Black_Count_2;
run;

proc transpose data=wide out=longAsian prefix=Asian_Count;
by County_Name;
var Asian_Count Asian_Count_1-Asian_Count_2;
run;

proc transpose data=wide out=longNative prefix=Native_Count;
by County_Name;
var Native_Count Native_Count_1-Native_Count_2;
run;

proc transpose data=wide out=longPacific prefix=Pacific_Count;
by County_Name;
var Pacific_Count Pacific_Count_1-Pacific_Count_2;
run;

proc transpose data=wide out=longTwoPlus prefix=TwoPlus_Count;
by County_Name;
var TwoPlus_Count TwoPlus_Count_1-TwoPlus_Count_2;
run;

proc transpose data=wide out=longOther prefix=Other_Count;
by County_Name;
var Other_Count Other_Count_1-Other_Count_2;
run;

proc transpose data=wide out=longUnk prefix=Unk_Count;
by County_Name;
var Unk_Count Unk_Count_1-Unk_Count_2;

run;
proc transpose data=wide out=longHispanic prefix=Hispanic_Count;
by County_Name;
var Hispanic_Count Hispanic_Count_1-Hispanic_Count_2;
run;

proc transpose data=wide out=longNonHispanic prefix=NonHispanic_Count;
by County_Name;
var NonHispanic_Count NonHispanic_Count_1-NonHispanic_Count_2;
run;

proc transpose data=wide out=longUnspec prefix=Unspec_Count;
by County_Name;
var Unspec_Count Unspec_Count_1-Unspec_Count_2;
run;


/*Now, merging long datasets together and dropping variables that are unneeded*/

data long_Aug;
	merge longwhite (rename=(White_Count1=White_Count) drop=_name_ _label_)
			longBlack (rename=(Black_Count1=Black_Count) drop=_name_ _label_)
			longAsian (rename=(Asian_Count1=Asian_Count) drop=_name_ _label_)
			longNative (rename=(Native_Count1=Native_Count) drop=_name_ _label_)
			longPacific (rename=(Pacific_Count1=Pacific_Count) drop=_name_ _label_)
			longTwoPlus (rename=(TwoPlus_Count1=TwoPlus_Count) drop=_name_ _label_)
			longwhite (rename=(White_Count1=White_Count) drop=_name_ _label_)
			longOther (rename=(Other_Count1=Other_Count) drop=_name_ _label_)
			longUnk (rename=(Unk_Count1=Unk_Count) drop=_name_ _label_)
			longHispanic (rename=(Hispanic_Count1=Hispanic_Count) drop=_name_ _label_)
			longNonHispanic (rename=(NonHispanic_Count1=NonHispanic_Count) drop=_name_ _label_)
			longUnspec (rename=(Unspec_Count1=Unspec_Count) drop= _label_);
	by County_Name;
		If _name_ = "Unspec_Count" then Day = 1;
		If _name_ = "Unspec_Count_1" then Day = 2;
		If _name_ = "Unspec_Count_2" then Day = 3;
   drop _name_;
	run;

	proc contents data=long_aug; run;/*All are character variables which will be an issue. Need to resolve.*/

data long_aug1; set long_aug;
   White_Count1 = input(White_Count, 8.);
   drop White_Count;
   rename White_Count1=White_Count;
   Black_Count1 = input(Black_Count, 8.);
   drop Black_Count;
   rename Black_Count1=Black_Count;
      Asian_Count1 = input(Asian_Count, 8.);
   drop Asian_Count;
   rename Asian_Count1=Asian_Count;
      Native_Count1 = input(Native_Count, 8.);
   drop Native_Count;
   rename Native_Count1=Native_Count;
      Pacific_Count1 = input(Pacific_Count, 8.);
   drop Pacific_Count;
   rename Pacific_Count1=Pacific_Count;
      TwoPlus_Count1 = input(TwoPlus_Count, 8.);
   drop TwoPlus_Count;
   rename TwoPlus_Count1=TwoPlus_Count;
      Other_Count1 = input(Other_Count, 8.);
   drop Other_Count;
   rename Other_Count1=Other_Count;
      Unk_Count1 = input(Unk_Count, 8.);
   drop Unk_Count;
   rename Unk_Count1=Unk_Count;
     Hispanic_Count1 = input(Hispanic_Count, 8.);
   drop Hispanic_Count;
   rename Hispanic_Count1=Hispanic_Count;
     NonHispanic_Count1 = input(NonHispanic_Count, 8.);
   drop NonHispanic_Count;
   rename NonHispanic_Count1=NonHispanic_Count;
     Unspec_Count1 = input(Unspec_Count, 8.);
   drop Unspec_Count;
   rename Unspec_Count1=Unspec_Count;
run;

proc contents data=long_aug1; run;/*Fixed. All are numeric now*/

/*Now that this is long, I need to clean and import the proportions worksheet and then do some math*/
proc sort data = County; by County_Name; run;

data final; merge County (drop=Health_District) long_aug1; by County_Name;
White = round(White_Prop*White_Count, 1);
Black = round(Black_Prop*Black_Count, 1);
Asian = round(Asian_Prop*Asian_Count, 1);
Native = round(Native_Prop*Native_Count, 1);
Pacific = round(Pacific_Prop*Pacific_Count, 1);
Other = round(Other_Prop*Other_Count, 1);
TwoPlus = round(TwoPlus_Prop*TwoPlus_Count, 1);
Hispanic = round(Hispanic_Prop*Hispanic_Count, 1);
NonHispanic = round(NonHispanic_Prop*NonHispanic_Count, 1);

drop White_Prop Black_Prop Asian_Prop Native_Prop Pacific_Prop Other_Prop TwoPlus_Prop Hispanic_Prop NonHispanic_Prop
		White_Count Black_Count Asian_Count Native_Count Pacific_Count Other_Count TwoPlus_Count Hispanic_Count NonHispanic_Count
		Unspec_Count Unk_Count; /*We lose all data on unspecified ethnicity and unknown race when doing it this way*/
run;

/*Final adjusted counts, long by County_Name and Day*/
proc print data=final; run;
