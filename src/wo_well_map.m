function s = wo_well_map(w,pilot,wells)
% Positions of the wells (km of the European grid, rounded) and the groups they
% belong to: 1 pilot wells, 2 test wells, 3 test wells that also enter the second test.
%   cases, case_wells   number of cases of the first test and of the wells in them
%   standard_unit       median standard unit of the cases, m
%   lowest_month        share of the test wells with the lowest mean level in each month
[~,i] = wo_autumns(w,wells);
s.x = round(w.x(:)'/1000);  s.y = round(w.y(:)'/1000);
s.group = 2*ones(1,numel(s.x));  s.group(pilot) = 1;  s.group(i) = 3;
c = wo_cases(w,wells,2001:2022);
s.cases = numel(c.goal);  s.case_wells = numel(unique(c.well));
s.standard_unit = median(c.sd);
seen = w.seen(:,wells);  level = w.level(:,wells);  level(~seen) = 0;
m = zeros(12,numel(wells));
for k = 1:12
    j = w.month == k;
    m(k,:) = sum(level(j,:),1)./sum(seen(j,:),1);
end
[~,k] = min(m,[],1);
s.lowest_month = accumarray(k(:),1,[12 1])'/numel(wells);
end
