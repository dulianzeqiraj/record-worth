% Simulated coastal aquifers: 20,000 runs of the flow model, then the tests of
% single instruments (tasks 1 to 4), the numbers that all runs give (task 5) and
% the choice of one to six loggers by 50, 100 and 200 members (tasks 6 to 8).
% Runs that are already in the folder work are not repeated.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
work = fullfile(here,'work');  results = fullfile(here,'results');
if ~exist(work,'dir'), mkdir(work); end
p = wo_setup();
wo_pool(p,work,1,1);
for task = 1:8
    wo_aquifer(p,work,results,task);
    fprintf('aquifer: task %d of 8 done\n',task);
end
