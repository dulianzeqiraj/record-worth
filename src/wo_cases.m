function c = wo_cases(w,wells,years)
% Cases of the first field test: one well in one year.
%   record  the 52 weekly levels up to the last week before 1 April (oldest first)
%   goal    mean level of September, October and November of the same year
% Both are in standard units of the well: its own mean and standard deviation
% over all observed weeks before the record begins. A case is used when all 52
% weeks of the record, at least 10 weeks of the autumn and at least 260 weeks
% before the record were observed.
c.record = zeros(0,52);  c.goal = zeros(0,1);  c.well = c.goal;  c.year = c.goal;  c.sd = c.goal;
for y = years
    last = find(w.day < datenum(y,4,1),1,'last');
    week = last-51:last;
    past = 1:last-52;
    [a,ok] = wo_autumn(w,wells,y);
    ok = ok & all(w.seen(week,wells),1) & sum(w.seen(past,wells),1) >= 260;
    i = wells(ok);
    s = w.seen(past,i);
    v = w.level(past,i);  v(~s) = 0;
    n = sum(s,1);
    m = sum(v,1)./n;
    d = sqrt(sum((v - m).^2.*s,1)./(n - 1));
    c.record = [c.record; ((w.level(week,i) - m)./d)'];
    c.goal = [c.goal; ((a(ok) - m)./d)'];
    c.well = [c.well; i(:)];  c.year = [c.year; y*ones(numel(i),1)];  c.sd = [c.sd; d(:)];
end
end
