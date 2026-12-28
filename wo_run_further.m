% Further analysis of the wells, made after the field tests and not part of their
% plan: spread between the wells, other ways to use the 52 weeks, distance of the
% substitute wells, the example of Figure 1, the map of the wells and further draws
% of the test with substitute wells.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
work = fullfile(here,'work');  results = fullfile(here,'results');
if ~exist(work,'dir'), mkdir(work); end
w = wo_wells(wo_data(here),work);
pilot = load(fullfile(here,'notes','pilot_wells.txt'))';
for task = 1:10
    wo_further(w,pilot,results,task);
    fprintf('further analysis: task %d of 10 done\n',task);
end
