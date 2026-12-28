function x = wo_window(c,k,j,from,to,measure)
% One number for every member: the readings of variable j at place k between two
% times, in months from the date of the forecast. measure is mean, min or max. The
% mean is that of the monthly means. A number needs readings in two thirds of the
% months, otherwise it is NaN.
x = nan(c.members,1);
column = find(strcmp({'mean','min','max'},measure));
if isempty(column), error('The word %s is not known. It must be mean, min or max.',measure); end
if isfield(c,'model')                                     % members are runs of a model
    v = c.value{k,j}(:,c.day{k,j} >= from & c.day{k,j} < to);
    if isempty(v), return, end
    if column == 1, x = mean(v,2); elseif column == 2, x = min(v,[],2); else, x = max(v,[],2); end
    return
end
if isempty(c.month_table{k,j}), return, end
t = c.month_table{k,j}(:,column);
for i = 1:c.members                                       % members are years
    m = 12*c.year(i) + c.month + (from:to-1) - c.month_first(k,j) + 1;
    y = nan(1,numel(m));  in = m >= 1 & m <= numel(t);
    y(in) = t(m(in));
    y = y(~isnan(y));
    if numel(y) < 2/3*numel(m), continue, end
    if column == 1, x(i) = mean(y); elseif column == 2, x(i) = min(y); else, x(i) = max(y); end
end
end
