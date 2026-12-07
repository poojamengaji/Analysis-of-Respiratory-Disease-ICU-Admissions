/*========================================================
  1. IMPORT DATA AND INITIAL DATA EXPLORATION
========================================================*/

filename reffile '/home/u64599718/sasuser.v94/MIS dataset.csv';

proc import datafile=reffile dbms=csv out=WORK.ICU_ADMISSIONS replace;
    getnames=yes;
    guessingrows=max;
run;

proc contents data=WORK.ICU_ADMISSIONS;
run;

proc print data=WORK.ICU_ADMISSIONS(obs=20);
run;

proc freq data=WORK.ICU_ADMISSIONS;
    tables disease characteristic_category characteristic_group season;
run;

/*========================================================
  2. DATA CLEANING AND NUMERIC CONVERSION
========================================================*/

data WORK.ICU_ADMISSIONS_CLEAN;
    set WORK.ICU_ADMISSIONS;
    week_num = input(strip(week), best32.);
    count_num = input(strip(count), best32.);
    count_pct_num = input(strip(count_pct), best32.);
    count_cumulative_num = input(strip(count_cumulative), best32.);
    count_pct_cumulative_num = input(strip(count_pct_cumulative), best32.);
    rate_cumulative_num = input(strip(rate_cumulative), best32.);
run;

/*========================================================
  3. DUPLICATE RECORD AND MISSING VALUE CHECKS
========================================================*/

proc sql;
    create table WORK.ICU_DUPLICATES as
    select disease, mmwr_week, characteristic_category, characteristic_group,
           count(*) as duplicate_count
    from WORK.ICU_ADMISSIONS_CLEAN
    group by disease, mmwr_week, characteristic_category, characteristic_group
    having count(*) > 1;
quit;

proc print data=WORK.ICU_DUPLICATES;
run;

proc print data=WORK.ICU_ADMISSIONS_CLEAN;
    where missing(count_num) or missing(week_num) or week_num=0;
    var disease season week week_num characteristic_category characteristic_group count count_num;
run;

/*========================================================
  4. REMOVE INVALID TARGET AND WEEK RECORDS
========================================================*/

data WORK.ICU_ADMISSIONS_CLEAN2;
    set WORK.ICU_ADMISSIONS_CLEAN;
    if missing(count_num) then delete;
    if missing(week_num) or week_num=0 then delete;
run;

proc means data=WORK.ICU_ADMISSIONS_CLEAN2 n nmiss min max;
    var week_num count_num count_pct_num count_cumulative_num count_pct_cumulative_num rate_cumulative_num;
run;

/*========================================================
  5. CHECK CUMULATIVE RATE DATA AVAILABILITY
========================================================*/

data WORK.ICU_RATE_CHECK;
    set WORK.ICU_ADMISSIONS_CLEAN2;
    if missing(rate_cumulative_num) then rate_missing=1;
    else rate_missing=0;
run;

proc freq data=WORK.ICU_RATE_CHECK;
    tables rate_missing disease*rate_missing characteristic_category*rate_missing;
run;

/*========================================================
  6. CONVERT WEEK START AND END DATES
========================================================*/

data WORK.ICU_ADMISSIONS_DATES;
    set WORK.ICU_ADMISSIONS_CLEAN2;
    week_start_date = input(week_start, mmddyy10.);
    week_end_date = input(week_end, mmddyy10.);
    format week_start_date week_end_date mmddyy10.;
run;

proc means data=WORK.ICU_ADMISSIONS_DATES n nmiss min max;
    var week_start_date week_end_date;
run;

/*========================================================
  7. SEPARATE DATA BY CHARACTERISTIC CATEGORY
========================================================*/

data WORK.ICU_ALL_CASES;
    set WORK.ICU_ADMISSIONS_DATES;
    where characteristic_category="All Cases";
run;

data WORK.ICU_AGE_GROUPS;
    set WORK.ICU_ADMISSIONS_DATES;
    where characteristic_category="Age Group";
run;

data WORK.ICU_RACE_ETHNICITY;
    set WORK.ICU_ADMISSIONS_DATES;
    where characteristic_category="Race/Ethnicity";
run;

proc freq data=WORK.ICU_ALL_CASES;
    tables disease season;
run;

/*========================================================
  8. CHECK WEEKLY DATE CONTINUITY
========================================================*/

proc sort data=WORK.ICU_ALL_CASES out=WORK.ICU_ALL_CASES_SORTED;
    by disease week_start_date;
run;

data WORK.ICU_DATE_GAPS;
    set WORK.ICU_ALL_CASES_SORTED;
    by disease;
    retain previous_date;
    if first.disease then previous_date=.;
    else do;
        days_between=week_start_date-previous_date;
        if days_between ne 7 then output;
    end;
    previous_date=week_start_date;
    format previous_date mmddyy10.;
run;

proc print data=WORK.ICU_DATE_GAPS;
    var disease previous_date week_start_date days_between;
run;

/*========================================================
  9. CREATE COMMON REPORTING PERIOD AND VISUALIZATIONS
========================================================*/

data WORK.ICU_ALL_CASES_COMMON;
    set WORK.ICU_ALL_CASES;
    where week_start_date >= '29SEP2024'd;
run;

proc sort data=WORK.ICU_ALL_CASES_COMMON;
    by disease week_start_date;
run;

proc sgplot data=WORK.ICU_ALL_CASES_COMMON;
    series x=week_start_date y=count_num / group=disease;
    xaxis label="Week Starting";
    yaxis label="Weekly ICU Admissions";
    title "Weekly ICU Admissions by Disease";
run;

proc sgplot data=WORK.ICU_ALL_CASES_COMMON;
    vbar season / response=count_num stat=sum group=disease groupdisplay=cluster;
    xaxis label="Respiratory Season";
    yaxis label="Total ICU Admissions";
    title "Total ICU Admissions by Disease and Season";
run;

proc means data=WORK.ICU_ALL_CASES_COMMON n mean median std;
    class disease season;
    var count_num;
run;

/*========================================================
10. RQ2: SUMMARIZE ICU ADMISSIONS BY AGE GROUP 
======================================================*/
/* Summarize ICU admissions by age group */

proc sql;
    create table WORK.AGE_GROUP_SUMMARY as
    select
        disease,
        characteristic_group,
        count(*) as Observations,
        sum(count_num) as Total_Admissions,
        mean(count_num) as Average_Weekly_Admissions,
        max(count_num) as Highest_Weekly_Admissions
    from WORK.ICU_AGE_GROUPS
    group by disease, characteristic_group
    order by disease, characteristic_group;
quit;

/* DISPLAY RESULTS */
proc print data=WORK.AGE_GROUP_SUMMARY noobs;
    title "ICU Admissions by Disease and Age Group";
    format Average_Weekly_Admissions 10.2;
run;
title;

proc sgplot data=WORK.AGE_GROUP_SUMMARY;
    where characteristic_group ne "Unknown";

    vbar characteristic_group /
        response=Average_Weekly_Admissions
        group=disease
        groupdisplay=cluster;

    title "Average Weekly ICU Admissions by Age Group and Disease";
    xaxis label="Age Group";
    yaxis label="Average Weekly ICU Admissions";
run;

title;

/*========================================================
 11. RQ3: SUMMARIZE ICU ADMISSIONS BY RACE/ETHNICITY 
======================================================*/
/* Summarize ICU admissions by age race/ethnicity */
proc sql;
    create table WORK.RACE_SUMMARY as
    select
        disease,
        characteristic_group,
        count(*) as Observations,
        sum(count_num) as Total_Admissions,
        mean(count_num) as Average_Weekly_Admissions,
        max(count_num) as Highest_Weekly_Admissions
    from WORK.ICU_RACE_ETHNICITY
    group by disease, characteristic_group
    order by disease, characteristic_group;
quit;

proc print data=WORK.RACE_SUMMARY noobs;
    title "ICU Admissions by Disease and Race/Ethnicity";
    format Average_Weekly_Admissions 10.2;
run;

title;

proc sgplot data=WORK.RACE_SUMMARY;
    where characteristic_group ne "Unknown-Race";

    vbar characteristic_group /
        response=Average_Weekly_Admissions
        group=disease
        groupdisplay=cluster;

    title "Average Weekly ICU Admissions by Race/Ethnicity and Disease";
    xaxis label="Race/Ethnicity" fitpolicy=rotate;
    yaxis label="Average Weekly ICU Admissions";
run;
title;

/*========================================================
  12. RQ5: INTERRUPTED TIME SERIES ANALYSIS
========================================================*/
/* Create calendar-based time index using full influenza history */
data WORK.INFLUENZA_ITS2;
    set WORK.ICU_ALL_CASES;
    where disease = "Influenza";

    t_calendar = intck('week', '04OCT2015'd, week_start_date) + 1;
run;

/* Find interruption time: March 1, 2020 */
proc sql noprint;
    select min(t_calendar)
    into :intervention_t
    from WORK.INFLUENZA_ITS2
    where week_start_date >= '01MAR2020'd;
quit;

/* Create interrupted time series variables */
data WORK.INFLUENZA_ITS2;
    set WORK.INFLUENZA_ITS2;

    post_covid = (week_start_date >= '01MAR2020'd);
    t_after = (t_calendar - &intervention_t) * post_covid;
run;

/* Create calendar month */
data WORK.INFLUENZA_ITS3;
    set WORK.INFLUENZA_ITS2;
    month = month(week_start_date);
run;

/* ITS regression with monthly seasonal controls */
proc glm data=WORK.INFLUENZA_ITS3;
    class month;
    model count_num = t_calendar post_covid t_after month  month*post_covid / solution;
    title "Interrupted Time Series with Monthly Seasonal Controls";
run;
quit;

title;

/* Sort influenza data chronologically */
proc sort data=WORK.INFLUENZA_ITS3
          out=WORK.INFLUENZA_ITS3_SORTED;
    by week_start_date;
run;

/* Verify sorted dataset exists */
proc contents data=WORK.INFLUENZA_ITS3_SORTED;
run;

/* Graph 1: Influenza ICU Admissions Before and After COVID-19 */
proc sgplot data=WORK.INFLUENZA_ITS3_SORTED;
    series x=week_start_date y=count_num /
        lineattrs=(thickness=1);

    refline '01MAR2020'd / axis=x
        lineattrs=(color=red pattern=shortdash thickness=2)
        label="COVID-19 Intervention";

    xaxis label="Week Starting" fitpolicy=rotate;
    yaxis label="Weekly Influenza ICU Admissions";

    title "Influenza ICU Admissions Before and After COVID-19";
run;

/* Graph 2: Average Admissions Before and After COVID-19 */
proc sql;
    create table WORK.INFLUENZA_PREPOST as
    select
        case
            when post_covid=0 then "Pre-COVID"
            else "Post-COVID"
        end as Period length=12,
        mean(count_num) as Average_Admissions
    from WORK.INFLUENZA_ITS3
    group by post_covid;
quit;

proc sgplot data=WORK.INFLUENZA_PREPOST;
    vbar Period / response=Average_Admissions
        datalabel;

    xaxis label="Time Period";
    yaxis label="Average Weekly ICU Admissions";

    title "Average Influenza ICU Admissions: Pre-COVID vs. Post-COVID";
run;

title;
/*========================================================
  13. PREPARE MODELING DATASET AND VALIDATE VARIABLES
========================================================*/

data WORK.ICU_MODELING_BASE;
    set WORK.ICU_ALL_CASES_COMMON;
    if missing(count_num) then delete;
    if missing(week_start_date) then delete;
    if missing(week_num) then delete;
    keep count_num disease week_num week_start_date;
run;

proc contents data=WORK.ICU_MODELING_BASE;
run;

proc means data=WORK.ICU_MODELING_BASE n nmiss mean std min max;
    var count_num week_num week_start_date;
run;

proc freq data=WORK.ICU_MODELING_BASE;
    tables disease;
run;

/*========================================================
  14. CREATE CHRONOLOGICAL TRAINING AND TESTING DATASETS
========================================================*/

proc sort data=WORK.ICU_MODELING_BASE out=WORK.ICU_MODELING_SORTED;
    by week_start_date;
run;

proc sort data=WORK.ICU_MODELING_SORTED out=WORK.ICU_UNIQUE_DATES(keep=week_start_date) nodupkey;
    by week_start_date;
run;

data _null_;
    if 0 then set WORK.ICU_UNIQUE_DATES nobs=total_dates;
    cutoff_obs=ceil(total_dates*0.80);
    set WORK.ICU_UNIQUE_DATES point=cutoff_obs;
    call symputx('training_cutoff',week_start_date);
    stop;
run;

data WORK.ICU_TRAINING WORK.ICU_TESTING;
    set WORK.ICU_MODELING_SORTED;
    if week_start_date <= &training_cutoff then output WORK.ICU_TRAINING;
    else output WORK.ICU_TESTING;
run;

/*========================================================
  15. CREATE DISEASE INDICATORS AND TIME INDEX
========================================================*/

data WORK.ICU_TRAINING_MODEL;
    set WORK.ICU_TRAINING;
    disease_influenza = (strip(disease)="Influenza");
    disease_rsv = (strip(disease)="RSV");
run;

data WORK.ICU_TESTING_MODEL;
    set WORK.ICU_TESTING;
    disease_influenza = (strip(disease)="Influenza");
    disease_rsv = (strip(disease)="RSV");
run;

data WORK.ICU_ALL_MODEL;
    set WORK.ICU_TRAINING_MODEL WORK.ICU_TESTING_MODEL;
run;

proc sort data=WORK.ICU_ALL_MODEL out=WORK.ICU_UNIQUE_DATES(keep=week_start_date) nodupkey;
    by week_start_date;
run;

data WORK.ICU_DATE_INDEX;
    set WORK.ICU_UNIQUE_DATES;
    t=_N_;
run;

proc sort data=WORK.ICU_TRAINING_MODEL;
    by week_start_date;
run;

proc sort data=WORK.ICU_TESTING_MODEL;
    by week_start_date;
run;

data WORK.ICU_TRAINING_FINAL;
    merge WORK.ICU_TRAINING_MODEL(in=a) WORK.ICU_DATE_INDEX;
    by week_start_date;
    if a;
run;

data WORK.ICU_TESTING_FINAL;
    merge WORK.ICU_TESTING_MODEL(in=a) WORK.ICU_DATE_INDEX;
    by week_start_date;
    if a;
run;

/*========================================================
  16. VALIDATE TRAINING AND TESTING DATASETS
========================================================*/

proc sql;
    title "Training and Testing Dataset Summary";
    select "Training" as Dataset, count(*) as Observations,
           min(week_start_date) as First_Week format=date9.,
           max(week_start_date) as Last_Week format=date9.
    from WORK.ICU_TRAINING_FINAL
    union all
    select "Testing", count(*), min(week_start_date), max(week_start_date)
    from WORK.ICU_TESTING_FINAL;
quit;

proc means data=WORK.ICU_TRAINING_FINAL n nmiss min max;
    var count_num week_num disease_influenza disease_rsv t;
run;

proc means data=WORK.ICU_TESTING_FINAL n nmiss min max;
    var count_num week_num disease_influenza disease_rsv t;
run;

/*========================================================
  17. TRAIN RANDOM FOREST REGRESSION MODEL
========================================================*/

proc hpforest data=WORK.ICU_TRAINING_FINAL;
    target count_num / level=interval;
    input disease_influenza disease_rsv / level=nominal;
    input week_num t / level=interval;
    ods output fitstatistics=WORK.ICU_RF_FIT;
    save file="%sysfunc(getoption(work))/ICU_rf_fit.bin";
    title "Random Forest Regression - ICU Admissions";
run;

/*========================================================
  18. SCORE TESTING DATASET USING TRAINED MODEL
========================================================*/

proc hp4score data=WORK.ICU_TESTING_FINAL;
    id count_num week_start_date disease;
    score file="%sysfunc(getoption(work))/ICU_rf_fit.bin" out=WORK.ICU_RF_SCORED;
    title "Random Forest Scoring - ICU Testing Dataset";
run;

proc contents data=WORK.ICU_RF_SCORED;
run;

proc print data=WORK.ICU_RF_SCORED(obs=20);
    title "Random Forest Predicted ICU Admissions";
run;

/*========================================================
  19. CALCULATE MODEL PERFORMANCE METRICS
========================================================*/

data WORK.ICU_RF_ERRORS;
    set WORK.ICU_RF_SCORED;
    Predicted_Count=P_count_num;
    Absolute_Error=abs(count_num-Predicted_Count);
    Squared_Error=(count_num-Predicted_Count)**2;
run;

proc sql noprint;
    select mean(count_num) into :validation_mean trimmed
    from WORK.ICU_RF_ERRORS;
quit;

data WORK.ICU_RF_ERRORS;
    set WORK.ICU_RF_ERRORS;
    Total_Squared_Deviation=(count_num-&validation_mean)**2;
run;

proc means data=WORK.ICU_RF_ERRORS noprint;
    var Absolute_Error Squared_Error Total_Squared_Deviation;
    output out=WORK.ICU_RF_METRICS_RAW
        n=Validation_N
        sum=Total_Absolute_Error Total_Squared_Error Total_Squared_Deviation;
run;

data WORK.ICU_RF_METRICS;
    set WORK.ICU_RF_METRICS_RAW;
    MAE=Total_Absolute_Error/Validation_N;
    MSE=Total_Squared_Error/Validation_N;
    RMSE=sqrt(MSE);
    if Total_Squared_Deviation > 0 then R_Square=1-(Total_Squared_Error/Total_Squared_Deviation);
    else R_Square=.;
    keep Validation_N MAE MSE RMSE R_Square;
    label MAE="Mean Absolute Error"
          MSE="Mean Squared Error"
          RMSE="Root Mean Squared Error"
          R_Square="R-Square";
run;

proc print data=WORK.ICU_RF_METRICS noobs;
    title "Random Forest Regression - Validation Performance";
    format MAE MSE RMSE R_Square 10.4;
run;

/*========================================================
  20. VISUALIZE ACTUAL VERSUS PREDICTED ADMISSIONS
========================================================*/

proc sgplot data=WORK.ICU_RF_ERRORS;
    series x=week_start_date y=count_num / legendlabel="Actual Admissions";
    series x=week_start_date y=Predicted_Count / legendlabel="Predicted Admissions";
    xaxis label="Week Starting" fitpolicy=rotate;
    yaxis label="Weekly ICU Admissions";
    title "Random Forest: Actual vs Predicted ICU Admissions";
run;

title;

/********************************************************/
/******** LINEAR REGRESSION MODEL - ICU ADMISSIONS *******/
/********************************************************/

/*******************************************************
  21. LINEAR REGRESSION MODEL
*******************************************************/

proc reg data=WORK.ICU_TRAINING_FINAL
         outest=WORK.ICU_LR_PARAMS;

    model1: model count_num =
        disease_influenza
        disease_rsv
        week_num
        t
        / selection=none
          vif
          stb;

    output out=WORK.ICU_LR_TRAIN_PRED
        predicted=predicted
        residual=residual;

run;
quit;

/*******************************************************
  22. VIEW MODEL PARAMETERS
*******************************************************/

proc print data=WORK.ICU_LR_PARAMS;
    title "Linear Regression Model Parameters";
run;

data WORK.ICU_LR_COEFFS;
    set WORK.ICU_LR_PARAMS;
    if _TYPE_ = 'PARMS';
    drop _RMSE_ Intercept;
run;

proc print data=WORK.ICU_LR_COEFFS;
    title "Linear Regression Coefficients";
run;

/*******************************************************
  23. MODEL VALIDATION
*******************************************************/
proc score data=WORK.ICU_TESTING_FINAL
           type=parms
           score=WORK.ICU_LR_COEFFS
           out=WORK.ICU_LR_PRED;
run;

proc print data=WORK.ICU_LR_PRED(obs=20);
    title "Linear Regression Predicted ICU Admissions";
run;

/*******************************************************
  24. RESIDUAL ANALYSIS
*******************************************************/

data WORK.ICU_LR_RESIDUALS;
    set WORK.ICU_LR_PRED;

    residual = count_num - model1;
    abs_residual = ABS(residual);

    if count_num ne 0 then
        percent_error = ABS(residual/count_num) * 100;
    else percent_error = .;

run;

proc means data=WORK.ICU_LR_RESIDUALS N MEAN STD MIN MAX;
    var residual abs_residual percent_error;
    title "Linear Regression Error Summary";
run;

proc univariate data=WORK.ICU_LR_RESIDUALS PLOT;
    var residual;
    histogram residual / normal;
    title "Linear Regression Residual Distribution";
run;

proc sgplot data=WORK.ICU_LR_RESIDUALS;
    scatter x=model1 y=residual;
    refline 0 / axis=y;
    xaxis label="Predicted ICU Admissions";
    yaxis label="Residuals";
    title "Linear Regression Residual Analysis";
run;

/*******************************************************
  25. ACTUAL VS. PREDICTED ICU ADMISSIONS
*******************************************************/
proc sgplot data=WORK.ICU_LR_RESIDUALS;

    series x=week_start_date y=count_num /
        group=disease
        legendlabel="Actual Admissions";

    series x=week_start_date y=model1 /
        group=disease
        legendlabel="Predicted Admissions";

    xaxis label="Week Starting" fitpolicy=rotate;
    yaxis label="Weekly ICU Admissions";

    title "Linear Regression: Actual vs. Predicted ICU Admissions";

run;

title;

/*========================================================
  26. TRAIN DECISION TREE REGRESSION MODEL
========================================================*/
proc hpsplit data=WORK.ICU_TRAINING_FINAL MAXDEPTH=8 SEED=0 PLOTS=(WHOLETREE);
    class disease_influenza disease_rsv;
    model count_num = week_num t disease_influenza disease_rsv;
    prune costcomplexity(leaves=6);
    code file="%sysfunc(getoption(work))/score_icu_tree.sas";
    title "Pruned Decision Tree - ICU Admissions";
run;

/*========================================================
  27. SCORE TESTING DATASET USING THE TREE
========================================================*/

data WORK.ICU_TREE_SCORED;
    set WORK.ICU_TESTING_FINAL;
    %include "%sysfunc(getoption(work))/score_icu_tree.sas";
run;

/*========================================================
  28. CALCULATE MODEL PERFORMANCE METRICS
========================================================*/

data WORK.ICU_TREE_ERRORS;
    set WORK.ICU_TREE_SCORED;
    Predicted_Count=P_count_num;
    Absolute_Error=abs(count_num-Predicted_Count);
    Squared_Error=(count_num-Predicted_Count)**2;
run;

proc sql noprint;
    select mean(count_num) into :validation_mean trimmed
    from WORK.ICU_TREE_ERRORS;
quit;

data WORK.ICU_TREE_ERRORS;
    set WORK.ICU_TREE_ERRORS;
    Total_Squared_Deviation=(count_num-&validation_mean)**2;
run;

proc means data=WORK.ICU_TREE_ERRORS noprint;
    var Absolute_Error Squared_Error Total_Squared_Deviation;
    output out=WORK.ICU_TREE_METRICS_RAW
        n=Validation_N
        sum=Total_Absolute_Error Total_Squared_Error Total_Squared_Deviation;
run;

data WORK.ICU_TREE_METRICS;
    set WORK.ICU_TREE_METRICS_RAW;
    MAE=Total_Absolute_Error/Validation_N;
    MSE=Total_Squared_Error/Validation_N;
    RMSE=sqrt(MSE);
    if Total_Squared_Deviation > 0 then R_Square=1-(Total_Squared_Error/Total_Squared_Deviation);
    else R_Square=.;
    keep Validation_N MAE MSE RMSE R_Square;
    label MAE="Mean Absolute Error"
          MSE="Mean Squared Error"
          RMSE="Root Mean Squared Error"
          R_Square="R-Square";
run;

proc print data=WORK.ICU_TREE_METRICS noobs;
    title "Decision Tree Regression - Validation Performance";
    format MAE MSE RMSE R_Square 10.4;
run;

/*========================================================
  29. VISUALIZE ACTUAL VERSUS PREDICTED ADMISSIONS
========================================================*/

proc sgplot data=WORK.ICU_TREE_ERRORS;
    series x=week_start_date y=count_num / group=disease lineattrs=(pattern=solid)
           legendlabel="Actual";
    series x=week_start_date y=Predicted_Count / group=disease lineattrs=(pattern=shortdash)
           legendlabel="Predicted";
    xaxis label="Week Starting" fitpolicy=rotate;
    yaxis label="Weekly ICU Admissions";
    title "Decision Tree: Actual vs Predicted ICU Admissions";
run;

title;

/*========================================================
30. DECISION TREE COMPARISON: UNPRUNED VS PRUNED
========================================================*/

%macro tree_eval(model=, depth=, prune=, tag=);

    proc hpsplit data=WORK.ICU_TRAINING_FINAL MAXDEPTH=&depth SEED=0 PLOTS=(WHOLETREE);
        class disease_influenza disease_rsv;
        model count_num = week_num t disease_influenza disease_rsv;
        &prune;
        code file="%sysfunc(getoption(work))/score_&tag..sas";
        title "&model";
    run;

    data WORK.scored_&tag;
        set WORK.ICU_TESTING_FINAL;
        %include "%sysfunc(getoption(work))/score_&tag..sas";
    run;

    proc sql;
        create table WORK.metrics_&tag as
        select "&model" as Model length=30,
               count(*) as Validation_N,
               mean(abs(count_num - P_count_num)) as MAE,
               sqrt(mean((count_num - P_count_num)**2)) as RMSE,
               1 - sum((count_num - P_count_num)**2) / css(count_num) as R_Square
        from WORK.scored_&tag;
    quit;

%mend tree_eval;

/* Run the three versions */
%tree_eval(model=Unpruned Tree (depth 4), depth=4, prune=prune none, tag=t_unpruned4);
%tree_eval(model=Unpruned Tree (depth 8), depth=8, prune=prune none, tag=t_unpruned8);
%tree_eval(model=Pruned Tree (depth 8), depth=8, prune=prune costcomplexity(leaves=6), tag=t_pruned);

/* Stack into one comparison table */
data WORK.TREE_COMPARISON;
    set WORK.metrics_t_unpruned4
        WORK.metrics_t_unpruned8
        WORK.metrics_t_pruned;
run;

proc print data=WORK.TREE_COMPARISON noobs;
    format MAE RMSE R_Square 10.4;
    title "Decision Tree Comparison - Validation Performance";
run;
title;

/*========================================================
 31. Ensemble Model
======================================================*/
/* Prepare testing data */
data WORK.ICU_TESTING_BAG;
    set WORK.ICU_TESTING_FINAL;
    _bag_id = _N_;
run;

/* BAGGING ENSEMBLE: 20 DECISION TREES */
%macro bagging(n=20);

/* Remove previous prediction dataset if it exists */
proc datasets library=WORK nolist;
    delete BAG_PREDICTIONS;
quit;

%do i=1 %to &n.;

/* Create bootstrap sample */
proc surveyselect data=WORK.ICU_TRAINING_FINAL
    out=WORK.BAG_&i.
    method=urs
    samprate=1
    outhits
    seed=%eval(12345+&i.);
run;

/* Fit regression decision tree */
proc hpsplit data=WORK.BAG_&i. noprint;
    target count_num / level=interval;
    input disease_influenza disease_rsv week_num t
        / level=interval;
    grow variance;
    prune none;
    code file="%sysfunc(getoption(work))/bag_&i..sas";
    output importance=WORK.VAR_IMP_&i.;
run;

data WORK.VAR_IMP_&i.;
    set WORK.VAR_IMP_&i.;
    tree = &i.;
run;

/* Score testing data */
data WORK.TEST_&i.;
    set WORK.ICU_TESTING_BAG;

    %include "%sysfunc(getoption(work))/bag_&i..sas";

    keep _bag_id count_num P_count_num;
    rename P_count_num=prediction;
run;

/* Combine predictions from each tree */
%if &i.=1 %then %do;
    data WORK.BAG_PREDICTIONS;
        set WORK.TEST_&i.;
    run;
%end;
%else %do;
    proc append base=WORK.BAG_PREDICTIONS
                data=WORK.TEST_&i. force;
    run;
%end;

%end;

/* COMBINE VARIABLE IMPORTANCE FROM ALL 20 TREES */
data WORK.BAG_IMPORTANCE_ALL;
    set
    %do i=1 %to &n.;
        WORK.VAR_IMP_&i.
    %end;
    ;
run;

/* Keep the training variable importance results */
data WORK.BAG_IMPORTANCE_TRAIN;
    set WORK.BAG_IMPORTANCE_ALL;
    where upcase(ITYPE) = "IMPORT";
run;

/* Convert predictor columns into rows */
proc sort data=WORK.BAG_IMPORTANCE_TRAIN;
    by tree;
run;

proc transpose data=WORK.BAG_IMPORTANCE_TRAIN
    out=WORK.BAG_IMPORTANCE_LONG
    name=Predictor;
    by tree;
    var disease_influenza disease_rsv week_num t;
run;

/* Calculate average importance across 20 trees */
proc sql;
    create table WORK.BAG_AVG_IMPORTANCE as
    select Predictor,
           mean(COL1) as Average_Importance
    from WORK.BAG_IMPORTANCE_LONG
    group by Predictor
    order by Average_Importance desc;
quit;

/* Display average variable importance */
title "Average Variable Importance - Bagging Ensemble";

proc print data=WORK.BAG_AVG_IMPORTANCE noobs;
    format Average_Importance 10.4;
run;

proc sgplot data=WORK.BAG_AVG_IMPORTANCE;
    hbar Predictor / response=Average_Importance datalabel;
    xaxis label="Average Variable Importance (Loss Reduction, MSE)";
    yaxis label="Input Variables";
    title "Average Variable Importance - Bagging Ensemble";
run;
title;


/* Average predictions across all trees */
proc sql;
    create table WORK.BAG_FINAL_PRED as
    select _bag_id,
           mean(count_num) as actual,
           mean(prediction) as bag_prediction
    from WORK.BAG_PREDICTIONS
    group by _bag_id
    order by _bag_id;
quit;

/* Add observation ID to original testing dataset */
data WORK.ICU_TESTING_DATES;
    set WORK.ICU_TESTING_FINAL;
    _bag_id = _N_;
run;

/* Sort datasets by observation ID */
proc sort data=WORK.BAG_FINAL_PRED;
    by _bag_id;
run;

proc sort data=WORK.ICU_TESTING_DATES;
    by _bag_id;
run;

/* Match predictions with their corresponding dates and diseases */
data WORK.BAG_GRAPH_DATA;
    merge WORK.BAG_FINAL_PRED(in=a)
          WORK.ICU_TESTING_DATES
          (keep=_bag_id week_start_date disease);
    by _bag_id;
    if a;
run;

/* Actual vs. Predicted Admissions by Disease */
proc sgpanel data=WORK.BAG_GRAPH_DATA;
    panelby disease / columns=1
                      novarname
                      spacing=10;

    series x=week_start_date y=actual /
        lineattrs=(thickness=2)
        legendlabel="Actual Admissions";

    series x=week_start_date y=bag_prediction /
        lineattrs=(pattern=shortdash thickness=2)
        legendlabel="Predicted Admissions";

    colaxis label="Week"
            fitpolicy=rotate;

    rowaxis label="Weekly ICU Admissions";

    keylegend / position=bottom;

    title "Actual vs. Predicted ICU Admissions - Bagging Ensemble";
    format week_start_date mmddyy10.;
run;

title;

/* Calculate prediction errors */
data WORK.BAG_ERRORS;
    set WORK.BAG_FINAL_PRED;

    abs_error = abs(actual - bag_prediction);
    squared_error = (actual - bag_prediction)**2;
run;

/* Calculate actual testing mean */
proc sql noprint;
    select mean(actual)
    into :test_mean
    from WORK.BAG_FINAL_PRED;
quit;

/* Calculate evaluation metrics */
proc sql;
    create table WORK.BAG_METRICS as
    select
        count(*) as Validation_N,
        mean(abs_error) as MAE,
        mean(squared_error) as MSE,
        sqrt(mean(squared_error)) as RMSE,
        1 - sum(squared_error) /
            sum((actual - &test_mean.)**2) as R_Square
    from WORK.BAG_ERRORS;
quit;

/* Display results */
title "Bagging Ensemble Regression - Validation Performance";

proc print data=WORK.BAG_METRICS noobs;
    format MAE MSE RMSE R_Square 8.4;
run;

title;

%mend bagging;

/* Call the Bagging macro */
%bagging(n=20);


