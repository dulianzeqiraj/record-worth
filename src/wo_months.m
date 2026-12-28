function c = wo_months(c)
% Table of the months for every place and variable: mean, lowest and highest reading.
% first is the number of the first month, counted from the year 0; NaN: no reading.
[n,m] = size(c.day);
c.month_first = nan(n,m);  c.month_table = cell(n,m);
for k = 1:n
    for j = 1:m
        if isempty(c.day{k,j}), continue, end
        d = datevec(c.day{k,j});  i = 12*d(:,1) + d(:,2);
        a = i(1);  i = i - a + 1;  v = c.value{k,j};  M = i(end);   % the days are sorted
        t = nan(M,3);
        t(:,1) = accumarray(i,v,[M 1])./accumarray(i,1,[M 1]);
        t(:,2) = accumarray(i,v,[M 1],@min,NaN);
        t(:,3) = accumarray(i,v,[M 1],@max,NaN);
        c.month_first(k,j) = a;  c.month_table{k,j} = t;
    end
end
end
