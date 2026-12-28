function c = wo_case(folder,data,sources)
% Reads a case: a folder with text tables that describe the users and the data.
%   settings.csv  month of the forecast, first and last year, names of files
%   places.csv    place, x, y and any further columns (or another table, wo_places)
%   sources.csv   where the readings are and how their files are written
%   records.csv   the records that can be planned
%   goals.csv     what every user wants to know
% data is the folder of the readings (standard: the folder of the case), sources
% another name for the table sources.csv.
if nargin < 2 || isempty(data), data = folder; end
if nargin < 3, sources = 'sources.csv'; end
t = wo_table(fullfile(folder,'settings.csv'));
name = wo_column(t,'name');  value = wo_column(t,'value');
for i = 1:t.rows
    x = str2double(value{i});
    if isnan(x), x = value{i}; end
    c.(name{i}) = x;
end
c.places = wo_places(c,folder,data);
c.place = wo_column(c.places,'place');
c.records = wo_table(fullfile(folder,'records.csv'));
c.goals = wo_table(fullfile(folder,'goals.csv'));
t = wo_table(fullfile(folder,sources));
c.variable = unique(wo_column(t,'variable'));
n = numel(c.place);  m = numel(c.variable);
c.day = cell(n,m);  c.value = cell(n,m);
for i = 1:t.rows
    row = struct();
    for j = 1:numel(t.name), row.(t.name{j}) = t.column{j}{i}; end
    j = find(strcmp(c.variable,row.variable));
    if strcmp(row.layout,'runs')
        c = wo_runs(c,row,data,j);
    else
        [day,value] = wo_source(row,data,c);
        for k = 1:n
            if ~isempty(day{k})
                [d,o] = sort([c.day{k,j}; day{k}]);  v = [c.value{k,j}; value{k}];
                c.day{k,j} = d;  c.value{k,j} = v(o);
            end
        end
    end
end
if ~isfield(c,'members')
    c.year = (c.first_year:c.last_year)';
    c.members = numel(c.year);
    c = wo_months(c);
end
end
