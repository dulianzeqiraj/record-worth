function t = wo_places(c,folder,data)
% Table of the places of a case with the columns place, x, y and all others. The
% settings of the case may contain
%   places_file                    table of the places (standard places.csv)
%   place_column, x_column, y_column    names of these columns in it
%   more_places                    second table with further columns for some places
%   x_from, x_to, y_from, y_to     only the places inside this rectangle are kept
%   only                           conditions as in wo_select, separated by semicolons
% Both tables are looked for in the folder of the case and then in that of the data.
t = wo_table(find_file(wo_entry(c,'places_file','places.csv'),folder,data));
for key = {'place','x','y'}
    name = wo_entry(c,[key{1} '_column'],key{1});
    j = strcmp(t.name,name);
    if ~any(j), error('The table of the places has no column "%s".',name); end
    t.name{j} = key{1};
end
x = str2double(wo_column(t,'x'));  y = str2double(wo_column(t,'y'));
keep = ~(x < wo_entry(c,'x_from',-Inf) | x > wo_entry(c,'x_to',Inf) | ...
         y < wo_entry(c,'y_from',-Inf) | y > wo_entry(c,'y_to',Inf));      % keeps places without x, y
only = strsplit(wo_entry(c,'only','*'),';');
for i = 1:numel(only)
    in = false(t.rows,1);  in(wo_select(t,only{i})) = true;
    keep = keep & in;
end
if ~any(keep), error('No place fulfils the conditions of the settings.'); end
for j = 1:numel(t.column), t.column{j} = t.column{j}(keep); end
t.rows = sum(keep);
more = wo_entry(c,'more_places','');
if ~isempty(more)
    q = wo_table(find_file(more,folder,data));
    [here,k] = ismember(wo_column(q,'place'),wo_column(t,'place'));
    for j = find(~strcmp(q.name,'place'))
        v = repmat({''},t.rows,1);  v(k(here)) = q.column{j}(here);
        t.name{end+1} = q.name{j};  t.number(end+1) = NaN;  t.column{end+1} = v;
    end
end
end

function file = find_file(name,folder,data)
file = fullfile(folder,name);
if ~exist(file,'file'), file = fullfile(data,name); end
end
