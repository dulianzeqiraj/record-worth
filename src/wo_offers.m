function r = wo_offers(c)
% Records that can be planned, from the table records.csv. A line of the table
% stands for one record at each of its places. Columns:
%   name, place, variable
%   from, to    months from the date of the forecast, for example -12 and 0
%   step        all: one mean of the whole time; month: one mean for each month
%   error       standard deviation of the error of one value;   cost
% Results: G members by values, r the error variance of every value, block the
% record to which a value belongs, and name, place, kind and cost of every record;
% when contains the variable and the time, step the word of the table.
t = c.records;  G = {};  e = {};  r.name = {};  r.place = [];  r.kind = [];  r.cost = [];  r.when = [];  r.step = {};
r.dropped = 0;
name = wo_column(t,'name');  place = wo_column(t,'place');  variable = wo_column(t,'variable');
step = wo_column(t,'step','all');
from = str2double(wo_column(t,'from'));  to = str2double(wo_column(t,'to'));
noise = str2double(wo_column(t,'error'));  cost = str2double(wo_column(t,'cost','1'));
for i = 1:t.rows
    j = find(strcmp(c.variable,variable{i}));
    for k = wo_select(c.places,place{i})
        x = wo_values(c,k,j,from(i),to(i),step{i});
        gap = isnan(x);
        if any(mean(gap,1) > 0.1), r.dropped = r.dropped + 1;  continue, end
        for q = find(any(gap,1)), x(gap(:,q),q) = mean(x(~gap(:,q),q)); end      % a gap tells nothing
        G{end+1} = x;  e{end+1} = noise(i)^2*ones(1,size(x,2)); %#ok<AGROW>
        r.name{end+1} = [name{i} ', ' c.place{k}];
        r.place(end+1) = k;  r.kind(end+1) = i;  r.cost(end+1) = cost(i);
        r.when(end+1,:) = [j from(i) to(i)];  r.step{end+1} = step{i};
    end
end
if isempty(G), error('No record has enough readings.'); end
r.G = cat(2,G{:});  r.r = cat(2,e{:});
r.block = zeros(1,size(r.G,2));  q = 0;
for i = 1:numel(G)
    r.block(q + (1:size(G{i},2))) = i;  q = q + size(G{i},2);
end
end
