function wo_run_all()
% Repeats all results and figures of the article. The programs for the German wells
% need the data set GEMS-GER in the folder data/gems_ger, see README.md. Without it
% the program stops at once. Flow runs already in the folder work are not repeated.
here = fileparts(mfilename('fullpath'));
addpath(here);  addpath(fullfile(here,'src'));
wo_data(here);
wo_run_theory();
wo_run_tests();
script(here,{'wo_run_aquifer','wo_run_wells','wo_run_further','wo_run_checks'});
wo_run_users();
wo_run_first();
wo_run_pairs();
wo_run_costs();
wo_run_districts('germany');
wo_run_districts('france');
wo_run_ried();
wo_plan_case(fullfile(here,'cases','coast'));
script(here,{'wo_run_text'});
for i = 1:10
    script(here,{sprintf('wo_figure%d',i)});
end
wo_graphical_abstract();
end

function script(here,name)
% Every script in a workspace of its own.
for i = 1:numel(name)
    fprintf('%s\n',name{i});
    run(fullfile(here,[name{i} '.m']));
end
end
