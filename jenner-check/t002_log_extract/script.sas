/* Log extraction around the first diagnostic line.
   Logic transcribed from the log-scanning DATA steps in mp_abort (runme.sas):
   a Viya log line that begins with WARNING or ERROR marks where a problem starts;
   mp_abort records that line number and captures the surrounding context so the
   message can be returned to the caller. Here the same two-pass approach runs over
   a sample log seeded into the logloc fileref (mp_abort reads logloc the same way). */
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

%let logline=0;
data _null_;
  infile logloc lrecl=5000;
  input; putlog _infile_;
  i=1;
  retain logonce 0;
  if (_infile_=:"WARNING" or _infile_=:"ERROR") and logonce=0 then do;
    call symputx('logline',_n_);
    logonce+1;
  end;
run;

%put NOTE: First diagnostic line is &logline;

data extract;
  infile logloc lrecl=5000;
  input;
  length logmsg $500;
  retain logmsg '';
  if _n_ ge &logline-2 and _n_ le &logline+2 then do;
    logmsg=catx('|',logmsg,_infile_);
    output;
  end;
  keep _n_ logmsg;
run;

proc print data=extract noobs; var _n_ logmsg; run;
