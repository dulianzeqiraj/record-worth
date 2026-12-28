function c = wo_runs(c,row,data,j)
% Runs of a model: a table with one line for each run and one column for each
% computed value. The table items.csv gives the place, the variable and the month
% of every column, counted from the date of the forecast.
t = wo_table(fullfile(data,row.file),wo_entry(row,'separator',','));
items = wo_table(fullfile(data,row.items));
name = wo_column(items,'item');  place = wo_column(items,'place');
use = strcmp(wo_column(items,'variable'),row.variable);
month = str2double(wo_column(items,'month'));  zero = wo_offset(row,c);
for k = 1:numel(c.place)
    i = find(use & strcmp(place,c.place{k}));
    if isempty(i), continue; end
    [m,o] = sort(month(i));  i = i(o);
    x = zeros(t.rows,numel(i));
    for q = 1:numel(i), x(:,q) = str2double(wo_column(t,name{i(q)})); end
    c.day{k,j} = m;  c.value{k,j} = x*str2double(wo_entry(row,'factor','1')) + zero(k);
end
c.members = t.rows;  c.model = true;
end
