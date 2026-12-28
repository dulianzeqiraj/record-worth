% Numbers of the article that are derived from the results.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'src'));
results = fullfile(here,'results');
wo_save(results,'text_values',wo_text(wo_setup(),results));
wo_save(results,'text_users',wo_text_users(results));
