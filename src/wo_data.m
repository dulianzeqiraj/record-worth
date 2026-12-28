function data = wo_data(here)
% Folder with the levels of the wells. Stops with a message if they are missing.
%   here   folder of the main programs
data = fullfile(here,'data','gems_ger');
if ~exist(fullfile(data,'dynamic'),'dir') && ~exist(fullfile(here,'work','wells.mat'),'file')
    error('The levels of the wells are missing. Unpack GEMS-GER_data.zip into %s, see README.md.',data);
end
end
