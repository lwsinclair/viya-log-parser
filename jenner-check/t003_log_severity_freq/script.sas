/* Severity classification of a Viya log - the analytical purpose of the parser.
   Reuses the =: prefix-matching idiom from mp_abort (runme.sas) to label each line
   ERROR / WARNING / NOTE / SOURCE, then summarises the mix and lists the lines that
   need attention. The sample log is seeded into the logloc fileref. */
/* Build a small sample Viya log in a temp fileref so the bundle is
   self-contained. These are representative log lines: NOTEs, source echoes,
   and the WARNING / ERROR lines a log parser exists to surface. */
filename logloc temp;
data _null_;
  file logloc;
  put "NOTE: Copyright (c) 2016 by SAS Institute Inc., Cary, NC, USA.";
  put "NOTE: SAS (r) Proprietary Software 9.4 (TS1M7)";
  put "NOTE: AUTOEXEC processing completed.";
  put "data work.demo;";
  put "  set sashelp.class;";
  put "  bmi = weight / (height**2);";
  put "run;";
  put "NOTE: There were 19 observations read from the data set SASHELP.CLASS.";
  put "proc means data=work.demo;";
  put "  var bmi badvar;";
  put "run;";
  put "WARNING: Variable badvar not found.";
  put "NOTE: The PROCEDURE MEANS used real time 0.01 seconds.";
  put "data fail;";
  put "  set nowhere.missing;";
  put "run;";
  put "ERROR: Libref NOWHERE is not assigned.";
  put "NOTE: The SAS System stopped processing this step.";
run;

data classified;
  infile logloc lrecl=5000 truncover;
  input;
  length line $5000 severity $8;
  line=_infile_;
  if line=:"ERROR" then severity='ERROR';
  else if line=:"WARNING" then severity='WARNING';
  else if line=:"NOTE" then severity='NOTE';
  else severity='SOURCE';
  keep severity line;
run;

proc freq data=classified order=freq;
  tables severity / nocum;
run;

proc print data=classified noobs;
  where severity in ('ERROR','WARNING');
  var severity line;
run;
