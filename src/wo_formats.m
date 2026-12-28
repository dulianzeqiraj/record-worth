function [d,name] = wo_formats(here)
% The levels of three French wells in four structures of files. d: for each of them
% the largest difference from the first one in the records and goals of the case.
folder = fullfile(here,'cases','formats');
file = {'sources.csv','sources_json.csv','sources_files.csv','sources_depth.csv'};
name = {'one table','table until 2021, then a list of a data service', ...
        'one file for each well, other dates, centimetres','depth to water instead of level'};
d = zeros(1,numel(file));
for i = 1:numel(file)
    c = wo_case(folder,folder,file{i});
    o = wo_offers(c);  w = wo_wishes(c);
    x = [o.G w.Z];
    if i == 1, first = x; end
    d(i) = max(abs(x(:) - first(:)));
end
end
