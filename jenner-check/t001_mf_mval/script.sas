/* mf_mval - safely resolve a macro variable's value, returning blank when the
   variable does not exist. Macro definition transcribed verbatim from runme.sas
   (the SASjs core utility shipped with viya-log-parser). This caller exercises it
   against the kind of app-configuration variables the streaming app resolves at
   startup. */
%macro mf_mval(var);
  %if %symexist(&var) %then %do;
    %superq(&var)
  %end;
%mend;

%global appLoc clientApp;
%let appLoc=/Public/sasjs/log-parser;
%let clientApp=SAS Studio;

%let resolvedLoc=%mf_mval(appLoc);
%let resolvedApp=%mf_mval(clientApp);
%let resolvedMiss=%mf_mval(notdefined);

%put NOTE: appLoc resolved to &resolvedLoc;
%put NOTE: clientApp resolved to &resolvedApp;

data appconfig;
  length setting $20 value $60;
  setting='appLoc';    value="&resolvedLoc"; output;
  setting='clientApp'; value="&resolvedApp"; output;
  setting='missing';   value="&resolvedMiss"; output;
run;

proc print data=appconfig noobs label;
  label setting='Setting' value='Resolved Value';
run;
