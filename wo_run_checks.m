% Tests of the programs: the flow model against two exact solutions and against a
% finer grid, the update and the leave-one-out errors against plain formulas, and
% Theorem 1 with members that have a strongly skewed distribution.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
s.flow = wo_check_flow(wo_setup());
s.update = wo_check_update();
wo_save(fullfile(here,'results'),'checks',s);
