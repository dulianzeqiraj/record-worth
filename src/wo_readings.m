function [day,value,use] = wo_readings(row,t)
% Dates and values in the table t of a source; use marks the lines with a good reading.
value = str2double(wo_column(t,row.value));
use = ~isnan(value);
flag = wo_entry(row,'flag','');
if ~isempty(flag), use = use & strcmp(wo_column(t,flag),row.keep); end
time = wo_column(t,row.time);
day = wo_day(time(use),wo_entry(row,'time_format','yyyy-mm-dd'));
value = value(use)*str2double(wo_entry(row,'factor','1'));
end
