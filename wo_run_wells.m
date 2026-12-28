% The two field tests at 2807 wells in Germany. The rules are in the file
% notes/field_test_plan.md, which was written before the first run.
% The levels of the wells have to be unpacked into the folder data/gems_ger, see
% README.md.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
work = fullfile(here,'work');  results = fullfile(here,'results');
if ~exist(work,'dir'), mkdir(work); end
w = wo_wells(wo_data(here),work);
pilot = load(fullfile(here,'notes','pilot_wells.txt'))';
for task = 1:12
    wo_field(w,pilot,results,task);
    fprintf('wells: task %d of 12 done\n',task);
end
