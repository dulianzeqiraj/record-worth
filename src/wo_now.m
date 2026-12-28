function [G,absent] = wo_now(c,o,record,year)
% Readings of the planned records in another year, for the forecast of this year.
%   c   case;   o   records (wo_offers);   record   numbers of the planned records
% G is one row with all values of o; absent lists the records without readings.
d = c;  d.year = year;  d.members = 1;
G = nan(1,numel(o.block));  absent = [];
for i = record(:)'
    x = wo_values(d,o.place(i),o.when(i,1),o.when(i,2),o.when(i,3),o.step{i});
    if any(isnan(x)), absent(end+1) = i;  continue, end %#ok<AGROW>
    G(o.block == i) = x;
end
end
